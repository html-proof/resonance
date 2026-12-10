//! User playlists.
//!
//! Access rules: owners can do everything; other users may read public
//! playlists. Reading someone else's private playlist returns 404 (its existence
//! is not revealed); modifying someone else's public playlist returns 403.

use std::collections::HashSet;

use futures::{StreamExt, stream};
use uuid::Uuid;

use crate::{
    error::{AppError, AppResult},
    models::{
        music::Artwork,
        playlist::{
            AddTracksRequest, AddTracksResponse, CreatePlaylistRequest, MAX_PLAYLIST_TRACKS, PlaylistDetailDto,
            PlaylistDto, PlaylistTrackDto, ReorderOperation, ReorderTracksRequest, UpdatePlaylistRequest,
        },
    },
    repositories::playlists,
    services::{catalog_fallback, recommendations::Signal},
    state::AppState,
    utils::{PageMeta, PageRequest},
};

fn not_found() -> AppError {
    AppError::not_found("Playlist")
}

/// Ownership check for a locked playlist row.
fn ensure_owner(owner: Uuid, is_public: bool, viewer: Uuid) -> AppResult<()> {
    if owner == viewer {
        Ok(())
    } else if is_public {
        Err(AppError::Forbidden("You can only modify your own playlists".into()))
    } else {
        Err(not_found())
    }
}

async fn load(state: &AppState, id: Uuid, viewer: Uuid) -> AppResult<PlaylistDto> {
    let record = playlists::find(&state.db, id).await?.ok_or_else(not_found)?;
    if record.user_id != viewer && !record.is_public {
        return Err(not_found());
    }
    Ok(PlaylistDto::from_record(record, viewer))
}

pub async fn create(state: &AppState, user_id: Uuid, req: CreatePlaylistRequest) -> AppResult<PlaylistDto> {
    let id = playlists::create(
        &state.db,
        user_id,
        &req.name,
        req.description.as_deref(),
        req.cover_image.as_deref(),
        req.is_public,
    )
    .await?;
    state.signals.send(Signal::PlaylistCreated { user_id, name: req.name.clone() });
    load(state, id, user_id).await
}

pub async fn list(state: &AppState, user_id: Uuid, page: PageRequest) -> AppResult<(Vec<PlaylistDto>, PageMeta)> {
    let (records, total) = playlists::list_for_user(&state.db, user_id, page).await?;
    let items = records.into_iter().map(|r| PlaylistDto::from_record(r, user_id)).collect();
    Ok((items, page.meta(total)))
}

pub async fn detail(
    state: &AppState,
    id: Uuid,
    viewer: Uuid,
    page: PageRequest,
) -> AppResult<(PlaylistDetailDto, PageMeta)> {
    let playlist = load(state, id, viewer).await?;
    let records = playlists::tracks(&state.db, id, page).await?;
    let keys: Vec<String> = records.iter().map(|r| r.song_seokey.clone()).collect();
    let mut songs = catalog_fallback::songs(state, &keys).await;

    let tracks: Vec<PlaylistTrackDto> = records
        .into_iter()
        .map(|r| PlaylistTrackDto {
            song: songs.remove(&r.song_seokey),
            position: r.position,
            song_seokey: r.song_seokey,
            added_at: r.added_at,
        })
        .collect();

    let artwork = match &playlist.cover_image {
        Some(cover) => Artwork::from_single(cover),
        None => tracks
            .iter()
            .filter_map(|t| t.song.as_ref())
            .map(|s| s.artwork.clone())
            .find(|a| !a.is_empty())
            .unwrap_or_default(),
    };
    let meta = page.meta(playlist.track_count);
    Ok((PlaylistDetailDto { playlist, artwork, tracks }, meta))
}

pub async fn update(state: &AppState, id: Uuid, user_id: Uuid, req: UpdatePlaylistRequest) -> AppResult<PlaylistDto> {
    let changes = req.into_changes()?;
    let mut tx = state.db.begin().await?;
    let (owner, is_public) = playlists::lock(&mut tx, id).await?.ok_or_else(not_found)?;
    ensure_owner(owner, is_public, user_id)?;
    playlists::update(&mut tx, id, &changes).await?;
    tx.commit().await?;
    load(state, id, user_id).await
}

pub async fn delete(state: &AppState, id: Uuid, user_id: Uuid) -> AppResult<()> {
    let mut tx = state.db.begin().await?;
    let (owner, is_public) = playlists::lock(&mut tx, id).await?.ok_or_else(not_found)?;
    ensure_owner(owner, is_public, user_id)?;
    playlists::delete(&mut *tx, id, user_id).await?;
    tx.commit().await?;
    Ok(())
}

/// Verifies that every seokey exists at the provider or in the synced
/// catalogue (provider errors propagate when the catalogue lacks the song).
async fn ensure_songs_exist(state: &AppState, keys: &[String]) -> AppResult<()> {
    let results: Vec<(String, AppResult<()>)> = stream::iter(keys.iter().cloned())
        .map(|key| async move {
            let result = catalog_fallback::song(state, &key).await.map(|_| ());
            (key, result)
        })
        .buffer_unordered(state.config.gaana.hydrate_concurrency)
        .collect()
        .await;
    for (key, result) in results {
        match result {
            Ok(()) => {}
            Err(AppError::NotFound(_)) => return Err(AppError::NotFound(format!("Song '{key}' not found"))),
            Err(other) => return Err(other),
        }
    }
    Ok(())
}

pub async fn add_tracks(
    state: &AppState,
    id: Uuid,
    user_id: Uuid,
    req: AddTracksRequest,
) -> AppResult<AddTracksResponse> {
    // Cheap ownership check before slow provider lookups; re-checked under lock.
    let playlist = load(state, id, user_id).await?;
    ensure_owner(playlist.owner.id, playlist.is_public, user_id)?;
    ensure_songs_exist(state, &req.song_seokeys).await?;

    let mut tx = state.db.begin().await?;
    let (owner, is_public) = playlists::lock(&mut tx, id).await?.ok_or_else(not_found)?;
    ensure_owner(owner, is_public, user_id)?;

    let existing: HashSet<String> =
        playlists::existing_keys(&mut tx, id, &req.song_seokeys).await?.into_iter().collect();
    let (skipped, added): (Vec<String>, Vec<String>) = req.song_seokeys.into_iter().partition(|k| existing.contains(k));

    let count = playlists::count(&mut *tx, id).await?;
    if count + added.len() as i64 > MAX_PLAYLIST_TRACKS {
        return Err(AppError::validation(format!("A playlist can contain at most {MAX_PLAYLIST_TRACKS} tracks")));
    }
    let position = req.position.map(|p| i64::from(p).min(count)).unwrap_or(count) as i32;
    playlists::insert_at(&mut tx, id, &added, position).await?;
    if !added.is_empty() {
        playlists::touch(&mut tx, id).await?;
    }
    tx.commit().await?;
    if !added.is_empty() {
        state.signals.send(Signal::PlaylistAdd { user_id, seokeys: added.clone() });
    }

    Ok(AddTracksResponse { track_count: count + added.len() as i64, added, skipped_duplicates: skipped })
}

pub async fn remove_track(state: &AppState, id: Uuid, user_id: Uuid, seokey: &str) -> AppResult<()> {
    let mut tx = state.db.begin().await?;
    let (owner, is_public) = playlists::lock(&mut tx, id).await?.ok_or_else(not_found)?;
    ensure_owner(owner, is_public, user_id)?;
    if !playlists::remove(&mut tx, id, seokey).await? {
        return Err(AppError::NotFound("Track is not in this playlist".into()));
    }
    playlists::touch(&mut tx, id).await?;
    tx.commit().await?;
    Ok(())
}

/// Applies a reorder operation to the current order.
pub fn apply_reorder(current: Vec<String>, operation: ReorderOperation) -> AppResult<Vec<String>> {
    match operation {
        ReorderOperation::Full(order) => {
            let same_len = order.len() == current.len();
            let order_set: HashSet<&String> = order.iter().collect();
            let current_set: HashSet<&String> = current.iter().collect();
            if !same_len || order_set.len() != order.len() || order_set != current_set {
                return Err(AppError::field("song_seokeys", "must contain every track of the playlist exactly once"));
            }
            Ok(order)
        }
        ReorderOperation::Move { from, to } => {
            if from >= current.len() || to >= current.len() {
                return Err(AppError::validation(format!(
                    "positions must be between 0 and {}",
                    current.len().saturating_sub(1)
                )));
            }
            let mut order = current;
            let item = order.remove(from);
            order.insert(to, item);
            Ok(order)
        }
    }
}

pub async fn reorder(state: &AppState, id: Uuid, user_id: Uuid, req: ReorderTracksRequest) -> AppResult<Vec<String>> {
    let operation = req.into_operation()?;
    let mut tx = state.db.begin().await?;
    let (owner, is_public) = playlists::lock(&mut tx, id).await?.ok_or_else(not_found)?;
    ensure_owner(owner, is_public, user_id)?;
    let current = playlists::ordered_keys(&mut tx, id).await?;
    let order = apply_reorder(current, operation)?;
    playlists::set_order(&mut tx, id, &order).await?;
    playlists::touch(&mut tx, id).await?;
    tx.commit().await?;
    Ok(order)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn keys(v: &[&str]) -> Vec<String> {
        v.iter().map(|s| s.to_string()).collect()
    }

    #[test]
    fn move_reorder() {
        let order = apply_reorder(keys(&["a", "b", "c"]), ReorderOperation::Move { from: 2, to: 0 }).unwrap();
        assert_eq!(order, keys(&["c", "a", "b"]));
        assert!(apply_reorder(keys(&["a"]), ReorderOperation::Move { from: 1, to: 0 }).is_err());
    }

    #[test]
    fn full_reorder_requires_permutation() {
        let current = keys(&["a", "b", "c"]);
        assert_eq!(
            apply_reorder(current.clone(), ReorderOperation::Full(keys(&["b", "c", "a"]))).unwrap(),
            keys(&["b", "c", "a"])
        );
        assert!(apply_reorder(current.clone(), ReorderOperation::Full(keys(&["a", "b"]))).is_err());
        assert!(apply_reorder(current.clone(), ReorderOperation::Full(keys(&["a", "a", "b"]))).is_err());
        assert!(apply_reorder(current, ReorderOperation::Full(keys(&["a", "b", "d"]))).is_err());
    }

    #[test]
    fn ownership_rules() {
        let (me, other) = (Uuid::new_v4(), Uuid::new_v4());
        assert!(ensure_owner(me, false, me).is_ok());
        assert!(matches!(ensure_owner(other, true, me), Err(AppError::Forbidden(_))));
        assert!(matches!(ensure_owner(other, false, me), Err(AppError::NotFound(_))));
    }
}
