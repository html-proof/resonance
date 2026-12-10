//! Favourites, listening history, recently played and followed artists.

use std::collections::HashMap;

use futures::{StreamExt, stream};
use uuid::Uuid;

use crate::{
    error::{AppError, AppResult},
    models::{
        library::{
            AddFavoriteResponse, FavoriteDto, FavoriteStatus, FollowedArtistDto, HistoryEntryDto, PlaylistRef,
            RecentlyPlayedDto, RecentlyPlayedRecord,
        },
        music::Artist,
    },
    repositories::{library, playlists},
    services::{catalog_fallback, recommendations::Signal},
    state::AppState,
    utils::{PageMeta, PageRequest},
};

pub async fn favorites(state: &AppState, user_id: Uuid, page: PageRequest) -> AppResult<(Vec<FavoriteDto>, PageMeta)> {
    let (records, total) = library::list_favorites(&state.db, user_id, page).await?;
    let keys: Vec<String> = records.iter().map(|r| r.song_seokey.clone()).collect();
    let mut songs = catalog_fallback::songs(state, &keys).await;
    let items = records
        .into_iter()
        .map(|r| FavoriteDto { song: songs.remove(&r.song_seokey), song_seokey: r.song_seokey, added_at: r.created_at })
        .collect();
    Ok((items, page.meta(total)))
}

pub async fn add_favorite(state: &AppState, user_id: Uuid, seokey: String) -> AppResult<AddFavoriteResponse> {
    // Only songs the provider or the synced catalogue knows can be favourited.
    catalog_fallback::song(state, &seokey).await?;
    let created = library::add_favorite(&state.db, user_id, &seokey).await?;
    if created {
        state.signals.send(Signal::Favorite { user_id, seokey: seokey.clone(), added: true });
    }
    Ok(AddFavoriteResponse { song_seokey: seokey, created })
}

pub async fn remove_favorite(state: &AppState, user_id: Uuid, seokey: &str) -> AppResult<()> {
    if !library::remove_favorite(&state.db, user_id, seokey).await? {
        return Err(AppError::NotFound("Song is not in your favourites".into()));
    }
    state.signals.send(Signal::Favorite { user_id, seokey: seokey.to_owned(), added: false });
    Ok(())
}

pub async fn favorite_status(state: &AppState, user_id: Uuid, keys: Vec<String>) -> AppResult<FavoriteStatus> {
    let liked: std::collections::HashSet<String> =
        library::favorite_subset(&state.db, user_id, &keys).await?.into_iter().collect();
    Ok(keys
        .into_iter()
        .map(|k| {
            let is_fav = liked.contains(&k);
            (k, is_fav)
        })
        .collect())
}

pub async fn history(
    state: &AppState,
    user_id: Uuid,
    page: PageRequest,
) -> AppResult<(Vec<HistoryEntryDto>, PageMeta)> {
    let (records, total) = library::list_history(&state.db, user_id, page).await?;
    let keys: Vec<String> = records.iter().map(|r| r.song_seokey.clone()).collect();
    let songs = catalog_fallback::songs(state, &keys).await;
    let items = records
        .into_iter()
        .map(|r| HistoryEntryDto {
            song: songs.get(&r.song_seokey).cloned(),
            id: r.id,
            song_seokey: r.song_seokey,
            played_at: r.played_at,
            progress_seconds: r.progress_seconds,
            duration_seconds: r.duration_seconds,
            completed: r.completed,
        })
        .collect();
    Ok((items, page.meta(total)))
}

pub async fn clear_history(state: &AppState, user_id: Uuid) -> AppResult<u64> {
    Ok(library::clear_history(&state.db, user_id).await?)
}

pub async fn recently_played(
    state: &AppState,
    user_id: Uuid,
    entity_type: Option<&str>,
    limit: u32,
) -> AppResult<Vec<RecentlyPlayedDto>> {
    let records = library::list_recently_played(&state.db, user_id, entity_type, i64::from(limit)).await?;

    let song_keys: Vec<String> =
        records.iter().filter(|r| r.entity_type == "song").map(|r| r.entity_id.clone()).collect();
    let songs = catalog_fallback::songs(state, &song_keys).await;

    let playlist_ids: Vec<Uuid> = records
        .iter()
        .filter(|r| r.entity_type == "playlist")
        .filter_map(|r| Uuid::parse_str(&r.entity_id).ok())
        .collect();
    // Only show playlists the user can still see (own or public).
    let playlist_names: HashMap<Uuid, String> = playlists::names(&state.db, &playlist_ids)
        .await?
        .into_iter()
        .filter(|(_, _, owner, is_public)| *owner == user_id || *is_public)
        .map(|(id, name, _, _)| (id, name))
        .collect();

    let concurrency = state.config.gaana.hydrate_concurrency;
    let hydrated: Vec<RecentlyPlayedDto> = stream::iter(records)
        .map(|record| {
            let song = songs.get(&record.entity_id).cloned();
            let playlist = Uuid::parse_str(&record.entity_id)
                .ok()
                .and_then(|id| playlist_names.get(&id).map(|name| PlaylistRef { id, name: name.clone() }));
            async move { hydrate_recent(state, record, song, playlist).await }
        })
        .buffered(concurrency)
        .collect()
        .await;
    Ok(hydrated)
}

async fn hydrate_recent(
    state: &AppState,
    r: RecentlyPlayedRecord,
    song: Option<crate::models::music::Song>,
    playlist: Option<PlaylistRef>,
) -> RecentlyPlayedDto {
    let mut dto = RecentlyPlayedDto {
        entity_type: r.entity_type.clone(),
        entity_id: r.entity_id.clone(),
        play_count: r.play_count,
        last_played_at: r.last_played_at,
        song: None,
        album: None,
        artist: None,
        playlist: None,
        chart: None,
    };
    match r.entity_type.as_str() {
        "song" => dto.song = song,
        "album" => match state.catalog.album(&r.entity_id).await {
            Ok(album) => dto.album = Some(album.summary()),
            Err(error) => tracing::debug!(%error, album = r.entity_id, "recently played album unavailable"),
        },
        "artist" => match state.catalog.artist(&r.entity_id, 1, 1).await {
            Ok(artist) => dto.artist = Some(artist.summary()),
            Err(error) => tracing::debug!(%error, artist = r.entity_id, "recently played artist unavailable"),
        },
        "chart" => dto.chart = state.catalog.find_chart(&r.entity_id).await,
        "playlist" => dto.playlist = playlist,
        _ => {}
    }
    dto
}

pub async fn followed_artists(
    state: &AppState,
    user_id: Uuid,
    page: PageRequest,
) -> AppResult<(Vec<FollowedArtistDto>, PageMeta)> {
    let (records, total) = library::list_follows(&state.db, user_id, page).await?;
    let concurrency = state.config.gaana.hydrate_concurrency;
    let items = stream::iter(records)
        .map(|r| async move {
            let artist: Option<Artist> = match state.catalog.artist(&r.artist_seokey, 1, 1).await {
                Ok(a) => Some(a.summary()),
                Err(error) => {
                    tracing::debug!(%error, artist = r.artist_seokey, "followed artist unavailable");
                    None
                }
            };
            FollowedArtistDto { artist, artist_seokey: r.artist_seokey, followed_at: r.created_at }
        })
        .buffered(concurrency)
        .collect()
        .await;
    Ok((items, page.meta(total)))
}

pub async fn follow(state: &AppState, user_id: Uuid, seokey: &str) -> AppResult<bool> {
    let artist = state.catalog.artist(seokey, 1, 1).await?;
    let created = library::follow(&state.db, user_id, seokey).await?;
    if created {
        state.signals.send(Signal::Follow {
            user_id,
            artist_seokey: seokey.to_owned(),
            artist_name: Some(artist.name),
            followed: true,
        });
    }
    Ok(created)
}

pub async fn unfollow(state: &AppState, user_id: Uuid, seokey: &str) -> AppResult<()> {
    if !library::unfollow(&state.db, user_id, seokey).await? {
        return Err(AppError::NotFound("You are not following this artist".into()));
    }
    state.signals.send(Signal::Follow {
        user_id,
        artist_seokey: seokey.to_owned(),
        artist_name: None,
        followed: false,
    });
    Ok(())
}
