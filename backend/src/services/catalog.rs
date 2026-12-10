//! Cached access to the provider catalogue.
//!
//! All catalogue reads go through here so caching, "not found" handling and
//! song hydration for library views are consistent.

use std::{collections::HashMap, future::Future, sync::Arc, time::Duration};

use futures::{StreamExt, stream};
use serde::{Deserialize, Serialize, de::DeserializeOwned};

use crate::{
    cache::{
        Cache,
        keys::{self, ttl},
    },
    error::{AppError, AppResult},
    models::music::{
        Album, Artist, ArtistRef, ArtistTracks, Chart, HomeFeed, NewReleases, PopularArtist, ProviderPlaylist,
        SearchResults, SearchType, Song,
    },
    services::gaana::{GaanaClient, GaanaError},
};

/// Cached value or a remembered "not found" answer.
#[derive(Serialize, Deserialize)]
#[serde(tag = "state", content = "value", rename_all = "snake_case")]
enum Cached<T> {
    Found(T),
    Missing,
}

#[derive(Clone)]
pub struct CatalogService {
    gaana: Arc<GaanaClient>,
    cache: Cache,
    hydrate_concurrency: usize,
}

/// Maps provider "no results" to an empty list for list-style endpoints.
fn empty_on_not_found<T>(result: Result<Vec<T>, GaanaError>) -> Result<Vec<T>, GaanaError> {
    match result {
        Err(GaanaError::NotFound(_)) => Ok(Vec::new()),
        other => other,
    }
}

impl CatalogService {
    pub fn new(gaana: Arc<GaanaClient>, cache: Cache, hydrate_concurrency: usize) -> Self {
        Self { gaana, cache, hydrate_concurrency: hydrate_concurrency.max(1) }
    }

    pub fn client(&self) -> &GaanaClient {
        &self.gaana
    }

    /// Read-through cache helper. `NotFound` results are cached briefly.
    async fn cached<T, F, Fut>(&self, key: String, ttl: Duration, fetch: F) -> AppResult<T>
    where
        T: Serialize + DeserializeOwned,
        F: FnOnce() -> Fut,
        Fut: Future<Output = Result<T, GaanaError>>,
    {
        match self.cache.get_json::<Cached<T>>(&key).await {
            Some(Cached::Found(value)) => return Ok(value),
            Some(Cached::Missing) => return Err(AppError::NotFound("No results found in the music catalogue".into())),
            None => {}
        }
        match fetch().await {
            Ok(value) => {
                self.cache.set_json(&key, &Cached::Found(&value), ttl).await;
                Ok(value)
            }
            Err(GaanaError::NotFound(message)) => {
                self.cache.set_json(&key, &Cached::<()>::Missing, ttl::NEGATIVE).await;
                Err(AppError::NotFound(message))
            }
            Err(other) => Err(other.into()),
        }
    }

    /// Stores full song records returned by list endpoints so later hydration
    /// (favourites, playlists, history) does not need extra provider calls.
    fn prime_songs(&self, songs: &[Song]) {
        if songs.is_empty() {
            return;
        }
        let cache = self.cache.clone();
        let songs = songs.to_vec();
        tokio::spawn(async move {
            for song in songs {
                cache.set_json(&keys::song(&song.seokey), &Cached::Found(&song), ttl::SONG).await;
            }
        });
    }

    pub async fn search(&self, query: &str, kind: SearchType, limit: u32) -> AppResult<SearchResults> {
        let want = |t: SearchType| kind == SearchType::All || kind == t;
        let songs = async {
            if !want(SearchType::Songs) {
                return Ok(Vec::new());
            }
            self.cached(keys::search("songs", query, limit), ttl::SEARCH, || async {
                let raw = empty_on_not_found(self.gaana.search_songs(query, limit).await)?;
                Ok(raw.into_iter().map(Song::from).collect::<Vec<_>>())
            })
            .await
        };
        let albums = async {
            if !want(SearchType::Albums) {
                return Ok(Vec::new());
            }
            self.cached(keys::search("albums", query, limit), ttl::SEARCH, || async {
                let raw = empty_on_not_found(self.gaana.search_albums(query, limit).await)?;
                Ok(raw.into_iter().map(|a| Album::from_gaana(a, false)).collect::<Vec<_>>())
            })
            .await
        };
        let artists = async {
            if !want(SearchType::Artists) {
                return Ok(Vec::new());
            }
            self.cached(keys::search("artists", query, limit), ttl::SEARCH, || async {
                let raw = empty_on_not_found(self.gaana.search_artists(query, limit).await)?;
                Ok(raw.into_iter().map(|a| Artist::from_gaana(a, false)).collect::<Vec<_>>())
            })
            .await
        };
        let (songs, albums, artists) = tokio::join!(songs, albums, artists);

        // A combined search only fails if every section failed.
        let all_failed = songs.is_err() && albums.is_err() && artists.is_err();
        if kind != SearchType::All || all_failed {
            let (songs, albums, artists) = (songs?, albums?, artists?);
            self.prime_songs(&songs);
            return Ok(SearchResults { query: query.to_owned(), songs, albums, artists });
        }
        let log_err = |section: &str, r: AppResult<()>| {
            if let Err(error) = r {
                tracing::warn!(section, %error, "search section failed");
            }
        };
        let songs = songs.unwrap_or_else(|e| {
            log_err("songs", Err(e));
            Vec::new()
        });
        let albums = albums.unwrap_or_else(|e| {
            log_err("albums", Err(e));
            Vec::new()
        });
        let artists = artists.unwrap_or_else(|e| {
            log_err("artists", Err(e));
            Vec::new()
        });
        self.prime_songs(&songs);
        Ok(SearchResults { query: query.to_owned(), songs, albums, artists })
    }

    /// The provider's record of a song (cached). Provider only: features
    /// use `catalog_fallback::song`, which also reads the synced catalogue;
    /// the catalogue sync uses this to re-check stored tracks.
    pub async fn song(&self, seokey: &str) -> AppResult<Song> {
        self.cached(keys::song(seokey), ttl::SONG, || async { self.gaana.song_info(seokey).await.map(Song::from) })
            .await
            .map_err(|e| match e {
                AppError::NotFound(_) => AppError::not_found("Song"),
                other => other,
            })
    }

    /// Fetches many songs, using the cache first and the provider for misses
    /// (bounded concurrency). Songs that cannot be fetched are omitted and the
    /// failure is logged; callers render them as unavailable.
    pub async fn songs(&self, seokeys: &[String]) -> HashMap<String, Song> {
        let mut unique: Vec<String> = seokeys.to_vec();
        unique.sort();
        unique.dedup();
        let cache_keys: Vec<String> = unique.iter().map(|s| keys::song(s)).collect();
        let cached = self.cache.get_many_json::<Cached<Song>>(&cache_keys).await;

        let mut found = HashMap::with_capacity(unique.len());
        let mut misses = Vec::new();
        for (seokey, entry) in unique.into_iter().zip(cached) {
            match entry {
                Some(Cached::Found(song)) => {
                    found.insert(seokey, song);
                }
                Some(Cached::Missing) => {}
                None => misses.push(seokey),
            }
        }
        let fetched: Vec<(String, AppResult<Song>)> = stream::iter(misses)
            .map(|seokey| async move {
                let result = self.song(&seokey).await;
                (seokey, result)
            })
            .buffer_unordered(self.hydrate_concurrency)
            .collect()
            .await;
        for (seokey, result) in fetched {
            match result {
                Ok(song) => {
                    found.insert(seokey, song);
                }
                Err(AppError::NotFound(_)) => tracing::debug!(seokey, "song no longer in catalogue"),
                Err(error) => tracing::warn!(seokey, %error, "failed to hydrate song"),
            }
        }
        found
    }

    pub async fn album(&self, seokey: &str) -> AppResult<Album> {
        let album = self
            .cached(keys::album(seokey), ttl::ALBUM, || async {
                self.gaana.album_info(seokey).await.map(|a| Album::from_gaana(a, true))
            })
            .await
            .map_err(|e| match e {
                AppError::NotFound(_) => AppError::not_found("Album"),
                other => other,
            })?;
        if let Some(tracks) = &album.tracks {
            self.prime_songs(tracks);
        }
        Ok(album)
    }

    pub async fn artist(&self, seokey: &str, limit: u32, page: u32) -> AppResult<Artist> {
        let artist = self
            .cached(keys::artist(seokey, limit, page), ttl::ARTIST, || async {
                self.gaana.artist_info(seokey, limit, page).await.map(|a| Artist::from_gaana(a, true))
            })
            .await
            .map_err(|e| match e {
                AppError::NotFound(_) => AppError::not_found("Artist"),
                other => other,
            })?;
        if let Some(tracks) = &artist.top_tracks {
            self.prime_songs(tracks);
        }
        Ok(artist)
    }

    async fn artist_id(&self, seokey: &str) -> AppResult<(Artist, String)> {
        let artist = self.artist(seokey, 1, 1).await?;
        let id = artist.artist_id.clone().ok_or_else(|| AppError::ProviderError("Artist has no provider id".into()))?;
        Ok((artist, id))
    }

    /// GaanaPy's `/artists/tracks/` needs the numeric artist id, so the seokey is
    /// resolved through `/artists/info/` (cached) first.
    pub async fn artist_tracks(&self, seokey: &str, limit: u32, page: u32) -> AppResult<ArtistTracks> {
        let (artist, artist_id) = self.artist_id(seokey).await?;
        let artist_ref =
            ArtistRef { seokey: artist.seokey.clone(), id: Some(artist_id.clone()), name: artist.name.clone() };
        let tracks = self
            .cached(keys::artist_tracks(&artist_id, limit, page), ttl::ARTIST_TRACKS, || async {
                match self.gaana.artist_tracks(&artist_id, limit, page).await {
                    Ok(raw) => Ok(ArtistTracks::from_gaana(artist_ref.clone(), raw, page, limit)),
                    Err(GaanaError::NotFound(_)) => {
                        Ok(ArtistTracks { artist: artist_ref.clone(), tracks: Vec::new(), total: Some(0), page, limit })
                    }
                    Err(other) => Err(other),
                }
            })
            .await?;
        self.prime_songs(&tracks.tracks);
        Ok(tracks)
    }

    pub async fn similar_artists(&self, seokey: &str, limit: u32) -> AppResult<Vec<Artist>> {
        let (_, artist_id) = self.artist_id(seokey).await?;
        self.cached(keys::similar_artists(&artist_id, limit), ttl::SIMILAR, || async {
            let raw = empty_on_not_found(self.gaana.similar_artists(&artist_id, limit).await)?;
            Ok(raw.into_iter().map(|a| Artist::from_gaana(a, false)).collect())
        })
        .await
    }

    pub async fn similar_albums_by_id(&self, album_id: &str, limit: u32) -> AppResult<Vec<Album>> {
        self.cached(keys::similar_albums(album_id, limit), ttl::SIMILAR, || async {
            let raw = empty_on_not_found(self.gaana.similar_albums(album_id, limit).await)?;
            Ok(raw.into_iter().map(|a| Album::from_gaana(a, false)).collect())
        })
        .await
    }

    pub async fn similar_albums(&self, seokey: &str, limit: u32) -> AppResult<Vec<Album>> {
        let album = self.album(seokey).await?;
        let album_id = album.album_id.ok_or_else(|| AppError::ProviderError("Album has no provider id".into()))?;
        self.similar_albums_by_id(&album_id, limit).await
    }

    pub async fn trending(&self, language: &str, limit: u32) -> AppResult<Vec<Song>> {
        let songs: Vec<Song> = self
            .cached(keys::trending(language, limit), ttl::TRENDING, || async {
                let raw = empty_on_not_found(self.gaana.trending(language, limit).await)?;
                Ok(raw.into_iter().map(Song::from).collect())
            })
            .await?;
        self.prime_songs(&songs);
        Ok(songs)
    }

    pub async fn new_releases(&self, language: &str, limit: u32) -> AppResult<NewReleases> {
        let releases: NewReleases = self
            .cached(keys::releases(language, limit), ttl::RELEASES, || async {
                match self.gaana.new_releases(language, limit).await {
                    Ok(raw) => Ok(NewReleases::from_gaana(language.to_owned(), raw)),
                    Err(GaanaError::NotFound(_)) => {
                        Ok(NewReleases { language: language.to_owned(), tracks: Vec::new(), albums: Vec::new() })
                    }
                    Err(other) => Err(other),
                }
            })
            .await?;
        self.prime_songs(&releases.tracks);
        Ok(releases)
    }

    pub async fn charts(&self, limit: u32) -> AppResult<Vec<Chart>> {
        self.cached(keys::charts(limit), ttl::CHARTS, || async {
            let raw = empty_on_not_found(self.gaana.charts(limit).await)?;
            Ok(raw.into_iter().map(Chart::from).collect())
        })
        .await
    }

    pub async fn provider_playlist(&self, seokey: &str) -> AppResult<ProviderPlaylist> {
        let tracks: Vec<Song> = self
            .cached(keys::provider_playlist(seokey), ttl::PROVIDER_PLAYLIST, || async {
                let raw = self.gaana.playlist_info(seokey).await?;
                Ok(raw.into_iter().map(Song::from).collect())
            })
            .await
            .map_err(|e| match e {
                AppError::NotFound(_) => AppError::not_found("Playlist"),
                other => other,
            })?;
        self.prime_songs(&tracks);
        let chart = self.find_chart(seokey).await;
        Ok(ProviderPlaylist { seokey: seokey.to_owned(), chart, tracks })
    }

    /// Looks a chart up in the (cached) charts listing.
    pub async fn find_chart(&self, seokey: &str) -> Option<Chart> {
        match self.charts(50).await {
            Ok(charts) => charts.into_iter().find(|c| c.seokey == seokey),
            Err(error) => {
                tracing::debug!(%error, "charts unavailable while resolving chart metadata");
                None
            }
        }
    }

    /// Aggregated home feed. Sections fail independently.
    pub async fn home(&self, language: &str) -> HomeFeed {
        let (trending, releases, charts) =
            tokio::join!(self.trending(language, 20), self.new_releases(language, 20), self.charts(12));
        let mut unavailable = Vec::new();
        let trending = trending.unwrap_or_else(|error| {
            tracing::warn!(%error, "home: trending unavailable");
            unavailable.push("trending".to_owned());
            Vec::new()
        });
        let releases = releases.unwrap_or_else(|error| {
            tracing::warn!(%error, "home: new releases unavailable");
            unavailable.push("new_releases".to_owned());
            NewReleases { language: language.to_owned(), tracks: Vec::new(), albums: Vec::new() }
        });
        let charts = charts.unwrap_or_else(|error| {
            tracing::warn!(%error, "home: charts unavailable");
            unavailable.push("charts".to_owned());
            Vec::new()
        });
        let popular_artists = popular_artists(&trending, 12);
        HomeFeed {
            language: language.to_owned(),
            trending,
            new_releases: releases.albums,
            new_tracks: releases.tracks,
            charts,
            popular_artists,
            unavailable_sections: unavailable,
        }
    }
}

/// Derives distinct lead artists from trending songs. The image is the song's
/// `artist_image`, which GaanaPy takes from the first artist.
pub fn popular_artists(songs: &[Song], limit: usize) -> Vec<PopularArtist> {
    let mut seen = std::collections::HashSet::new();
    songs
        .iter()
        .filter_map(|song| {
            let lead = song.artists.first()?;
            seen.insert(lead.seokey.clone()).then(|| PopularArtist {
                seokey: lead.seokey.clone(),
                name: lead.name.clone(),
                image: song.artist_image.clone(),
            })
        })
        .take(limit)
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::models::music::{ArtistRef, Artwork};

    fn song(seokey: &str, artist: &str) -> Song {
        Song {
            seokey: seokey.into(),
            track_id: None,
            title: seokey.into(),
            artist_names: artist.into(),
            artists: vec![ArtistRef { seokey: artist.into(), id: None, name: artist.into() }],
            album: None,
            duration_seconds: None,
            genres: vec![],
            language: None,
            label: None,
            release_date: None,
            is_explicit: false,
            play_count: None,
            favorite_count: None,
            artwork: Artwork::default(),
            artist_image: Some(format!("https://img/{artist}.jpg")),
            provider_url: None,
        }
    }

    #[test]
    fn popular_artists_are_distinct() {
        let songs = vec![song("a", "x"), song("b", "y"), song("c", "x")];
        let artists = popular_artists(&songs, 10);
        assert_eq!(artists.iter().map(|a| a.seokey.as_str()).collect::<Vec<_>>(), vec!["x", "y"]);
        assert_eq!(popular_artists(&songs, 1).len(), 1);
    }

    #[test]
    fn cached_enum_round_trip() {
        let json = serde_json::to_string(&Cached::Found(vec![1])).unwrap();
        assert!(matches!(serde_json::from_str::<Cached<Vec<i32>>>(&json).unwrap(), Cached::Found(v) if v == vec![1]));
        let json = serde_json::to_string(&Cached::<()>::Missing).unwrap();
        assert!(matches!(serde_json::from_str::<Cached<Vec<i32>>>(&json).unwrap(), Cached::Missing));
    }
}
