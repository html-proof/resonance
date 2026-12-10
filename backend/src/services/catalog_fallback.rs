//! The synced catalogue (`catalog_*`) standing in for the provider.
//!
//! GaanaPy answers "not found" when the provider's CDN refuses it, at times
//! to everything but the charts. Features that read the provider live (the
//! personal home, onboarding, and every song lookup behind playback, the
//! library, playlists, song pages and taste learning) use these reads when
//! the provider has nothing, so they keep working from what the last sync
//! stored. A database error is logged and read as "nothing stored": a
//! fallback never turns a degraded answer into a failed one.
//!
//! The catalogue sync itself must not use these: it asks the provider
//! whether stored tracks still exist, and the catalogue would answer "yes".

use std::collections::HashMap;

use sqlx::PgPool;

use crate::{
    error::AppResult,
    models::{
        discovery::ArtistFilter,
        music::{Album, Artist, Song},
    },
    repositories::catalog::{self as repo, ArtistRow},
    services::{catalog::CatalogService, catalog_normalize::slugify, discovery::artist_dto},
    state::AppState,
    utils::PageRequest,
};

/// Catalogue id of a provider language name (`"Hindi"` → `"hindi"`).
fn language_id(language: &str) -> Option<[String; 1]> {
    slugify(language, 50).map(|id| [id])
}

fn soft<T: Default>(read: &'static str, result: sqlx::Result<T>) -> T {
    result.unwrap_or_else(|error| {
        tracing::warn!(read, %error, "catalogue fallback unavailable");
        T::default()
    })
}

fn artist_from_row(row: ArtistRow, top_tracks: Option<Vec<Song>>) -> Artist {
    let dto = artist_dto(row);
    Artist {
        seokey: dto.id,
        artist_id: None,
        name: dto.name,
        song_count: (dto.available_songs > 0).then_some(dto.available_songs),
        album_count: None,
        favorite_count: None,
        artwork: dto.artwork,
        provider_url: dto.provider_url,
        top_tracks,
        total_tracks: None,
    }
}

/// Trending tracks in `language`, as of the last sync.
pub async fn trending(state: &AppState, language: &str, limit: u32) -> Vec<Song> {
    let Some(ids) = language_id(language) else { return Vec::new() };
    soft("trending", repo::trending_tracks(&state.db, &ids, i64::from(limit)).await)
}

/// The newest tracks and albums in `language`.
pub async fn new_releases(state: &AppState, language: &str, limit: u32) -> (Vec<Song>, Vec<Album>) {
    let Some(ids) = language_id(language) else { return Default::default() };
    let (tracks, albums) = tokio::join!(
        repo::newest_tracks(&state.db, &ids, i64::from(limit)),
        repo::newest_albums(&state.db, &ids, i64::from(limit)),
    );
    (soft("new tracks", tracks), soft("new albums", albums))
}

/// The most popular tracks in `language`.
pub async fn popular_tracks(state: &AppState, language: &str, limit: u32) -> Vec<Song> {
    let Some(ids) = language_id(language) else { return Vec::new() };
    soft("popular tracks", repo::popular_tracks(&state.db, &ids, i64::from(limit)).await)
}

/// An available artist with up to `limit` of their tracks as top tracks.
pub async fn artist(state: &AppState, seokey: &str, limit: u32) -> Option<Artist> {
    let row = soft("artist", repo::available_artist(&state.db, seokey).await)?;
    let tracks = soft("artist tracks", repo::artist_tracks(&state.db, seokey, i64::from(limit)).await);
    Some(artist_from_row(row, Some(tracks)))
}

/// Available artists similar to `seokey` (without tracks).
pub async fn similar_artists(state: &AppState, seokey: &str, limit: u32) -> Vec<Artist> {
    soft("similar artists", repo::similar_artists(&state.db, seokey, i64::from(limit)).await)
        .into_iter()
        .map(|row| artist_from_row(row, None))
        .collect()
}

/// Available artists whose name matches `query` (without tracks).
pub async fn search_artists(state: &AppState, query: &str, limit: u32) -> Vec<Artist> {
    let filter = ArtistFilter { query: Some(query.to_owned()), ..ArtistFilter::default() };
    let page = PageRequest { page: 1, per_page: limit };
    soft("artist search", repo::list_artists(&state.db, &filter, page).await.map(|(rows, _)| rows))
        .into_iter()
        .map(|row| artist_from_row(row, None))
        .collect()
}

/// Songs by seokey: the provider's records, and the catalogue's for songs
/// the provider would not return. Unknown songs are left out.
pub async fn songs(state: &AppState, seokeys: &[String]) -> HashMap<String, Song> {
    find_songs(&state.db, &state.catalog, seokeys).await
}

/// [`songs`] for callers without an [`AppState`] (the signal workers).
pub async fn find_songs(db: &PgPool, catalog: &CatalogService, seokeys: &[String]) -> HashMap<String, Song> {
    let mut found = catalog.songs(seokeys).await;
    let mut missing: Vec<String> = seokeys.iter().filter(|k| !found.contains_key(*k)).cloned().collect();
    missing.sort();
    missing.dedup();
    if !missing.is_empty() {
        for song in soft("songs", repo::tracks_by_seokeys(db, &missing).await) {
            found.entry(song.seokey.clone()).or_insert(song);
        }
    }
    found
}

/// A song by seokey: the provider's record or, when the provider does not
/// return it, the catalogue's. When neither has it, the provider's error
/// stands: "not found" for an unknown song, "unavailable" when the provider
/// is down and the catalogue cannot help.
pub async fn song(state: &AppState, seokey: &str) -> AppResult<Song> {
    find_song(&state.db, &state.catalog, seokey).await
}

/// [`song`] for callers without an [`AppState`] (the signal workers).
pub async fn find_song(db: &PgPool, catalog: &CatalogService, seokey: &str) -> AppResult<Song> {
    let error = match catalog.song(seokey).await {
        Ok(song) => return Ok(song),
        Err(error) => error,
    };
    let stored = soft("song", repo::tracks_by_seokeys(db, &[seokey.to_owned()]).await);
    match stored.into_iter().next() {
        Some(song) => {
            tracing::debug!(seokey, %error, "provider did not return the song; using the catalogue's record");
            Ok(song)
        }
        None => Err(error),
    }
}
