//! Discovery reads over the server-owned catalogue, cached per catalogue
//! generation. A sync run bumps the generation, so clients see new languages,
//! artists and genres right after it finishes; operator edits made directly
//! in the database show up within [`TTL`].

use std::{future::Future, time::Duration};

use serde::{Serialize, de::DeserializeOwned};

use crate::{
    error::AppResult,
    models::{
        discovery::{
            ArtistFilter, DiscoveryArtist, DiscoveryGenre, DiscoveryLanguage, DiscoverySearchResults,
            DiscoverySearchType,
        },
        music::{Artwork, SearchType, Song},
    },
    repositories::catalog::{self as repo, ArtistRow, GenreRow, LanguageRow},
    services::catalog_normalize::slugify,
    state::AppState,
    utils::{PageMeta, PageRequest},
};

const GENERATION_KEY: &str = "discovery:generation";
const GENERATION_TTL: Duration = Duration::from_secs(30 * 86_400);
/// Lifetime of cached discovery answers.
pub const TTL: Duration = Duration::from_secs(10 * 60);

async fn generation(state: &AppState) -> String {
    state.cache.get_raw(GENERATION_KEY).await.unwrap_or_else(|| "0".into())
}

/// Starts a new cache generation (called after every sync run).
pub async fn invalidate(state: &AppState) {
    let next = chrono::Utc::now().timestamp_millis().to_string();
    state.cache.set_raw(GENERATION_KEY, &next, GENERATION_TTL).await;
}

async fn cached<T, F, Fut>(state: &AppState, key: &str, fetch: F) -> AppResult<T>
where
    T: Serialize + DeserializeOwned,
    F: FnOnce() -> Fut,
    Fut: Future<Output = AppResult<T>>,
{
    let key = format!("discovery:{}:{key}", generation(state).await);
    if let Some(value) = state.cache.get_json::<T>(&key).await {
        return Ok(value);
    }
    let value = fetch().await?;
    state.cache.set_json(&key, &value, TTL).await;
    Ok(value)
}

fn language_dto(row: LanguageRow) -> DiscoveryLanguage {
    DiscoveryLanguage {
        id: row.provider_name,
        slug: row.id,
        name: row.name,
        native_name: row.native_name,
        image_url: row.image_url,
        available_tracks: row.track_count.max(0) as u32,
        available_artists: row.artist_count.max(0) as u32,
    }
}

pub fn artist_dto(row: ArtistRow) -> DiscoveryArtist {
    // Fill missing sizes from the sizes that exist so clients always get the
    // closest available artwork.
    let small = row.image_small.clone().or_else(|| row.image_medium.clone()).or_else(|| row.image_large.clone());
    let medium = row.image_medium.clone().or_else(|| row.image_large.clone()).or_else(|| row.image_small.clone());
    let large = row.image_large.or(row.image_medium).or(row.image_small);
    let catalog_tracks = row.track_count.max(0) as u32;
    DiscoveryArtist {
        id: row.seokey,
        name: row.name,
        artwork: Artwork { small, medium, large },
        languages: row.languages.0,
        genres: row.genres.0,
        popularity: (row.popularity * 100.0).round() / 100.0,
        available_songs: row.provider_song_count.map(|n| n.max(0) as u32).unwrap_or(0).max(catalog_tracks),
        is_trending: row.trending_score > 0.0,
        provider_url: row.provider_url,
    }
}

fn genre_dto(row: GenreRow) -> DiscoveryGenre {
    DiscoveryGenre {
        id: row.id,
        name: row.name,
        available_tracks: u32::try_from(row.track_count).unwrap_or(u32::MAX),
        image_url: row.image_url,
    }
}

/// Active languages with music available, in catalogue order.
pub async fn languages(state: &AppState) -> AppResult<Vec<DiscoveryLanguage>> {
    cached(state, "languages", || async {
        Ok(repo::list_languages(&state.db).await?.into_iter().map(language_dto).collect())
    })
    .await
}

/// A page of artists matching `filter`.
pub async fn artists(
    state: &AppState,
    filter: &ArtistFilter,
    page: PageRequest,
) -> AppResult<(Vec<DiscoveryArtist>, PageMeta)> {
    let fetch = || async {
        let (rows, total) = repo::list_artists(&state.db, filter, page).await?;
        Ok((rows.into_iter().map(artist_dto).collect::<Vec<_>>(), total))
    };
    // Exclusion lists vary per client and are not worth caching.
    let (artists, total): (Vec<DiscoveryArtist>, i64) = if filter.exclude.is_empty() {
        let key = format!(
            "artists:{}:{}:{}:{}:{}:{}",
            filter.languages.join(","),
            filter.genres.join(","),
            filter.query.as_deref().unwrap_or_default().to_lowercase(),
            filter.trending_only,
            page.page,
            page.per_page
        );
        cached(state, &key, fetch).await?
    } else {
        fetch().await?
    };
    Ok((artists, page.meta(total)))
}

/// Genres present in `languages` (every language when empty).
pub async fn genres(state: &AppState, languages: &[String], limit: u32) -> AppResult<Vec<DiscoveryGenre>> {
    let key = format!("genres:{}:{limit}", languages.join(","));
    cached(state, &key, || async {
        Ok(repo::list_genres(&state.db, languages, i64::from(limit)).await?.into_iter().map(genre_dto).collect())
    })
    .await
}

/// Trending tracks in `languages` (every language when empty).
pub async fn trending(state: &AppState, languages: &[String], limit: u32) -> AppResult<Vec<Song>> {
    let key = format!("trending:{}:{limit}", languages.join(","));
    cached(state, &key, || async { Ok(repo::trending_tracks(&state.db, languages, i64::from(limit)).await?) }).await
}

/// Searches the catalogue. Artists the catalogue does not have yet are looked
/// up at the provider and added, so any artist can be found and chosen; the
/// sync job fills in their languages and genres later.
pub async fn search(
    state: &AppState,
    query: &str,
    kind: DiscoverySearchType,
    languages: &[String],
    limit: u32,
) -> AppResult<DiscoverySearchResults> {
    let page = PageRequest { page: 1, per_page: limit };
    let mut artists = Vec::new();
    if kind != DiscoverySearchType::Tracks {
        let filter =
            ArtistFilter { languages: languages.to_vec(), query: Some(query.to_owned()), ..ArtistFilter::default() };
        let (rows, _) = repo::list_artists(&state.db, &filter, page).await?;
        artists = rows.into_iter().map(artist_dto).collect::<Vec<_>>();
        if artists.len() < limit as usize {
            add_provider_artists(state, query, languages, limit, &mut artists).await?;
        }
    }
    let tracks = if kind == DiscoverySearchType::Artists {
        Vec::new()
    } else {
        repo::search_tracks(&state.db, query, languages, i64::from(limit)).await?
    };
    Ok(DiscoverySearchResults { query: query.to_owned(), artists, tracks })
}

/// Provider search results carry no language, so with a language filter an
/// artist is left out only when the catalogue already knows its languages and
/// none of them match; artists of unknown language are kept.
async fn add_provider_artists(
    state: &AppState,
    query: &str,
    languages: &[String],
    limit: u32,
    artists: &mut Vec<DiscoveryArtist>,
) -> AppResult<()> {
    let found = match state.catalog.search(query, SearchType::Artists, limit).await {
        Ok(results) => results.artists,
        Err(error) => {
            // The catalogue answer is still useful without the provider.
            tracing::warn!(%error, "provider artist search unavailable for discovery");
            return Ok(());
        }
    };
    let mut new_keys = Vec::new();
    let mut conn = state.db.acquire().await?;
    for artist in &found {
        if artists.iter().any(|a| a.id == artist.seokey) {
            continue;
        }
        if repo::upsert_artist(&mut conn, artist, false).await? {
            new_keys.push(artist.seokey.clone());
        }
    }
    drop(conn);
    let mut rows = repo::artists_by_seokeys(&state.db, &new_keys).await?;
    if !languages.is_empty() {
        rows.retain(|row| {
            row.languages.0.is_empty()
                || row.languages.0.iter().any(|l| slugify(&l.id, 60).is_some_and(|id| languages.contains(&id)))
        });
    }
    artists.extend(rows.into_iter().map(artist_dto));
    artists.truncate(limit as usize);
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use sqlx::types::Json;

    #[test]
    fn artist_artwork_falls_back_between_sizes() {
        let row = ArtistRow {
            seokey: "x".into(),
            name: "X".into(),
            image_small: None,
            image_medium: Some("https://img/m.jpg".into()),
            image_large: None,
            popularity: 1.23456,
            trending_score: 0.0,
            track_count: 4,
            provider_song_count: Some(2),
            provider_url: None,
            languages: Json(vec![]),
            genres: Json(vec![]),
        };
        let dto = artist_dto(row);
        assert_eq!(dto.artwork.small.as_deref(), Some("https://img/m.jpg"));
        assert_eq!(dto.artwork.large.as_deref(), Some("https://img/m.jpg"));
        assert_eq!(dto.popularity, 1.23);
        assert_eq!(dto.available_songs, 4, "the larger of provider and catalogue counts");
        assert!(!dto.is_trending);
    }
}
