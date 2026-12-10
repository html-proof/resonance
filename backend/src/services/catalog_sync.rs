//! Catalogue synchronisation: keeps the server-owned catalogue (`catalog_*`)
//! fresh from the music provider.
//!
//! One run:
//! 1. **Languages**: configured seed languages, languages of the provider's
//!    charts, and languages already in the catalogue (including ones an
//!    operator inserted) are upserted; at most `max_languages` are synced.
//! 2. **Per language**: trending tracks and new releases are fetched and
//!    normalised (language, artists, genres, album, popularity, release date).
//!    A track's own language metadata wins over the list it came from, so a
//!    Punjabi song in a Hindi chart is filed under Punjabi.
//! 3. **Artists**: details (artwork, counts, top tracks) for artists that lack
//!    them or are stale, followed artists first; then similar-artist edges.
//! 4. **Availability**: tracks the provider has not confirmed for a while are
//!    re-checked; ones it misses on two consecutive runs are hidden, not
//!    deleted. (GaanaPy reports CDN blocks as "not found", so a single miss
//!    proves nothing; for the same reason an empty trending answer keeps the
//!    previous list.)
//! 5. **Aggregates**: artist languages/genres, counts and popularity.
//!
//! Provider traffic is deliberately low: requests are paced, every provider
//! read goes through the cached `CatalogService`, and a run stops as soon as
//! the provider reports itself unavailable (the client's circuit breaker is
//! open) instead of retrying. Because GaanaPy reports a provider that refuses
//! its requests as "not found", a run also stops after `max_misses_in_a_row`
//! such answers, and the removals a run saw are applied only when it finishes
//! normally. The job never works around provider blocks.
//! A PostgreSQL advisory lock ensures one run at a time across API replicas.

use std::{env, time::Duration};

use anyhow::Context;
use chrono::Utc;
use serde::Serialize;

use crate::{
    error::AppError,
    models::music::{Album, Song},
    repositories::catalog::{self as repo, LanguageSource, SyncLanguage, TrackWrite},
    services::catalog_normalize::{
        LanguageKey, normalize_genres, normalize_language, parse_release_date, track_popularity,
    },
    state::AppState,
    utils::validation::validate_language,
};

/// `pg_try_advisory_lock` key ("RSNCATLG").
const SYNC_LOCK_KEY: i64 = 0x5253_4e43_4154_4c47;

/// Settings for the sync job (environment variables in brackets).
#[derive(Clone, Debug)]
pub struct CatalogSyncConfig {
    /// Run the background loop in this process [`CATALOG_SYNC_ENABLED`, default true].
    pub enabled: bool,
    /// [`CATALOG_SYNC_INTERVAL_SECS`, default 6 h, minimum 5 min]
    pub interval: Duration,
    /// Delay before the first run after start-up [`CATALOG_SYNC_INITIAL_DELAY_SECS`, default 15].
    pub initial_delay: Duration,
    /// Provider language names synced even before tracks reveal them
    /// [`CATALOG_SEED_LANGUAGES`, comma separated, default `DEFAULT_LANGUAGE`].
    pub seed_languages: Vec<String>,
    /// Most languages synced per run [`CATALOG_MAX_LANGUAGES`, default 40].
    pub max_languages: usize,
    /// Trending tracks and new releases fetched per language [`CATALOG_TRACKS_PER_LANGUAGE`, default 50].
    pub tracks_per_language: u32,
    /// [`CATALOG_ARTIST_DETAILS_PER_RUN`, default 40]
    pub artist_details_per_run: usize,
    /// [`CATALOG_SIMILAR_ARTISTS_PER_RUN`, default 20]
    pub similar_artists_per_run: usize,
    /// [`CATALOG_AVAILABILITY_CHECKS_PER_RUN`, default 25]
    pub availability_checks_per_run: usize,
    /// Pause between provider requests [`CATALOG_SYNC_REQUEST_DELAY_MS`, default 2000].
    pub request_delay: Duration,
    /// "Not found" or empty answers in a row after which the provider is taken
    /// to be refusing requests and the run stops
    /// [`CATALOG_SYNC_MAX_MISSES_IN_A_ROW`, default 10, minimum 1].
    pub max_misses_in_a_row: usize,
    /// Artist details older than this are refreshed [`CATALOG_ARTIST_REFRESH_DAYS`, default 7].
    pub artist_refresh_after: Duration,
    /// Tracks unconfirmed for this long are re-checked [`CATALOG_TRACK_RECHECK_DAYS`, default 14].
    pub track_recheck_after: Duration,
}

fn var(name: &str) -> Option<String> {
    env::var(name).ok().map(|v| v.trim().to_owned()).filter(|v| !v.is_empty())
}

fn number<T: std::str::FromStr>(name: &str, default: T) -> anyhow::Result<T>
where
    T::Err: std::fmt::Display,
{
    match var(name) {
        Some(raw) => raw.parse::<T>().map_err(|e| anyhow::anyhow!("invalid value for {name}: {e}")),
        None => Ok(default),
    }
}

impl CatalogSyncConfig {
    pub fn from_env(default_language: &str) -> anyhow::Result<Self> {
        let enabled = match var("CATALOG_SYNC_ENABLED").map(|v| v.to_ascii_lowercase()).as_deref() {
            None | Some("1" | "true" | "yes" | "on") => true,
            Some("0" | "false" | "no" | "off") => false,
            Some(other) => anyhow::bail!("invalid boolean for CATALOG_SYNC_ENABLED: '{other}'"),
        };
        let seed_languages: Vec<String> = var("CATALOG_SEED_LANGUAGES")
            .unwrap_or_else(|| default_language.to_owned())
            .split(',')
            .map(|l| l.split_whitespace().collect::<Vec<_>>().join(" "))
            .filter(|l| !l.is_empty())
            .collect();
        for language in &seed_languages {
            validate_language(language).map_err(|e| anyhow::anyhow!("CATALOG_SEED_LANGUAGES: '{language}' {e}"))?;
        }
        Ok(Self {
            enabled,
            interval: Duration::from_secs(number("CATALOG_SYNC_INTERVAL_SECS", 6 * 3600u64)?.max(300)),
            initial_delay: Duration::from_secs(number("CATALOG_SYNC_INITIAL_DELAY_SECS", 15u64)?),
            seed_languages,
            max_languages: number("CATALOG_MAX_LANGUAGES", 40usize)?.clamp(1, 200),
            tracks_per_language: number("CATALOG_TRACKS_PER_LANGUAGE", 50u32)?.clamp(1, 100),
            artist_details_per_run: number("CATALOG_ARTIST_DETAILS_PER_RUN", 40usize)?.min(1000),
            similar_artists_per_run: number("CATALOG_SIMILAR_ARTISTS_PER_RUN", 20usize)?.min(1000),
            availability_checks_per_run: number("CATALOG_AVAILABILITY_CHECKS_PER_RUN", 25usize)?.min(1000),
            request_delay: Duration::from_millis(number("CATALOG_SYNC_REQUEST_DELAY_MS", 2000u64)?.min(60_000)),
            max_misses_in_a_row: number("CATALOG_SYNC_MAX_MISSES_IN_A_ROW", 10usize)?.max(1),
            artist_refresh_after: Duration::from_secs(number("CATALOG_ARTIST_REFRESH_DAYS", 7u64)?.max(1) * 86_400),
            track_recheck_after: Duration::from_secs(number("CATALOG_TRACK_RECHECK_DAYS", 14u64)?.max(1) * 86_400),
        })
    }

    /// Settings for tests: no pacing, small batches, background loop off.
    pub fn for_tests() -> Self {
        Self {
            enabled: false,
            interval: Duration::from_secs(3600),
            initial_delay: Duration::ZERO,
            seed_languages: vec!["English".into()],
            max_languages: 10,
            tracks_per_language: 20,
            artist_details_per_run: 10,
            similar_artists_per_run: 5,
            availability_checks_per_run: 10,
            request_delay: Duration::ZERO,
            max_misses_in_a_row: 10,
            artist_refresh_after: Duration::from_secs(7 * 86_400),
            track_recheck_after: Duration::from_secs(14 * 86_400),
        }
    }
}

#[derive(Debug, Default, Clone, Serialize, PartialEq, Eq)]
pub struct SyncStats {
    pub languages_synced: usize,
    pub tracks_upserted: usize,
    pub albums_upserted: usize,
    pub artists_detailed: usize,
    pub artists_unavailable: usize,
    pub similar_synced: usize,
    pub tracks_rechecked: usize,
    pub tracks_unavailable: usize,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum SyncOutcome {
    /// Another replica holds the sync lock.
    Skipped,
    Completed {
        run_id: i64,
        status: &'static str,
        stats: SyncStats,
        errors: Vec<String>,
    },
}

/// Why a step stopped early.
enum Stop {
    /// The provider is unavailable; the rest of the run is skipped.
    ProviderDown(String),
    /// A database failure; the run fails.
    Database(anyhow::Error),
}

impl From<sqlx::Error> for Stop {
    fn from(error: sqlx::Error) -> Self {
        Self::Database(anyhow::Error::new(error))
    }
}

struct Run<'a> {
    state: &'a AppState,
    config: &'a CatalogSyncConfig,
    stats: SyncStats,
    errors: Vec<String>,
    provider_calls: usize,
    /// Provider answers that carried data.
    answers: usize,
    /// "Not found" or empty answers since the last one that carried data.
    misses_in_a_row: usize,
    /// Artists and tracks the provider said it no longer has. Applied only
    /// once the run has finished (see [`Run::apply_removals`]).
    missing_artists: Vec<String>,
    missing_tracks: Vec<String>,
}

impl Run<'_> {
    /// Paces provider requests.
    async fn pace(&mut self) {
        if self.provider_calls > 0 && !self.config.request_delay.is_zero() {
            tokio::time::sleep(self.config.request_delay).await;
        }
        self.provider_calls += 1;
    }

    /// The provider answered with data.
    fn answered(&mut self) {
        self.answers += 1;
        self.misses_in_a_row = 0;
    }

    /// The provider answered "not found" or with an empty list. GaanaPy
    /// reports a provider that refuses its requests (CDN blocks) exactly the
    /// same way, so a long run of these stops the sync: it is not taken as
    /// the catalogue shrinking, and the provider is not asked again.
    fn missed(&mut self, context: &str) -> Result<(), Stop> {
        self.misses_in_a_row += 1;
        if self.misses_in_a_row >= self.config.max_misses_in_a_row {
            return Err(Stop::ProviderDown(format!(
                "{} 'not found' or empty answers in a row (last: {context}); the provider is probably refusing requests",
                self.misses_in_a_row
            )));
        }
        Ok(())
    }

    /// Records a provider error. `Err` means the run must stop.
    fn provider_error(&mut self, context: &str, error: AppError) -> Result<(), Stop> {
        match error {
            AppError::ProviderUnavailable(message) => Err(Stop::ProviderDown(format!("{context}: {message}"))),
            AppError::Internal(error) => Err(Stop::Database(error.context(context.to_owned()))),
            other => {
                tracing::warn!(context, error = %other, "catalogue sync step failed");
                self.errors.push(format!("{context}: {other}"));
                Ok(())
            }
        }
    }

    async fn store_tracks(&mut self, songs: &[Song], fallback: Option<&LanguageKey>) -> Result<Vec<String>, Stop> {
        let mut stored = Vec::with_capacity(songs.len());
        let mut tx = self.state.db.begin().await?;
        for song in songs {
            // The track's own metadata wins; the list's language is a fallback.
            let own = song.language.as_deref().and_then(normalize_language);
            let language = own.as_ref().or(fallback);
            let genres = normalize_genres(&song.genres);
            let write = TrackWrite {
                song,
                language,
                genres: &genres,
                popularity: track_popularity(song.play_count.as_deref(), song.favorite_count),
                release_date: song.release_date.as_deref().and_then(parse_release_date),
            };
            if repo::upsert_track(&mut tx, write).await? {
                stored.push(song.seokey.clone());
            }
        }
        tx.commit().await?;
        self.stats.tracks_upserted += stored.len();
        Ok(stored)
    }

    async fn store_albums(&mut self, albums: &[Album], fallback: &LanguageKey) -> Result<(), Stop> {
        let mut tx = self.state.db.begin().await?;
        for album in albums {
            let own = album.language.as_deref().and_then(normalize_language);
            let popularity = track_popularity(album.play_count.as_deref(), album.favorite_count);
            let release = album.release_date.as_deref().and_then(parse_release_date);
            if repo::upsert_album(&mut tx, album, Some(own.as_ref().unwrap_or(fallback)), popularity, release).await? {
                self.stats.albums_upserted += 1;
            }
        }
        tx.commit().await?;
        Ok(())
    }

    async fn discover_languages(&mut self) -> Result<(), Stop> {
        let mut conn = self.state.db.acquire().await?;
        for raw in &self.config.seed_languages {
            if let Some(key) = normalize_language(raw) {
                repo::upsert_language(&mut conn, &key, LanguageSource::Seed).await?;
            }
        }
        drop(conn);
        self.pace().await;
        match self.state.catalog.charts(50).await {
            Ok(charts) if charts.is_empty() => self.missed("charts")?,
            Ok(charts) => {
                self.answered();
                let mut conn = self.state.db.acquire().await?;
                for chart in charts {
                    if let Some(key) = chart.language.as_deref().and_then(normalize_language) {
                        repo::upsert_language(&mut conn, &key, LanguageSource::Chart).await?;
                    }
                }
            }
            Err(error) => self.provider_error("charts", error)?,
        }
        Ok(())
    }

    async fn sync_language(&mut self, language: &SyncLanguage) -> Result<(), Stop> {
        let key = LanguageKey {
            id: language.id.clone(),
            name: language.name.clone(),
            provider_name: language.provider_name.clone(),
        };
        let limit = self.config.tracks_per_language;

        self.pace().await;
        match self.state.catalog.trending(&language.provider_name, limit).await {
            // The provider reports CDN blocks as "no results", so an empty
            // answer keeps the previous list instead of clearing it.
            Ok(songs) if songs.is_empty() => self.missed(&format!("trending {}", language.provider_name))?,
            Ok(songs) => {
                self.answered();
                let stored = self.store_tracks(&songs, Some(&key)).await?;
                if !stored.is_empty() {
                    let mut tx = self.state.db.begin().await?;
                    repo::replace_trending(&mut tx, &key.id, &stored).await?;
                    tx.commit().await?;
                }
            }
            Err(error) => self.provider_error(&format!("trending {}", language.provider_name), error)?,
        }

        self.pace().await;
        match self.state.catalog.new_releases(&language.provider_name, limit).await {
            Ok(releases) if releases.tracks.is_empty() && releases.albums.is_empty() => {
                self.missed(&format!("new releases {}", language.provider_name))?
            }
            Ok(releases) => {
                self.answered();
                self.store_tracks(&releases.tracks, Some(&key)).await?;
                self.store_albums(&releases.albums, &key).await?;
            }
            Err(error) => self.provider_error(&format!("new releases {}", language.provider_name), error)?,
        }

        repo::mark_language_synced(&self.state.db, &key.id).await?;
        self.stats.languages_synced += 1;
        Ok(())
    }

    async fn sync_artist_details(&mut self) -> Result<(), Stop> {
        let older_than = Utc::now() - chrono::Duration::from_std(self.config.artist_refresh_after).unwrap_or_default();
        let limit = self.config.artist_details_per_run as i64;
        for seokey in repo::artists_needing_details(&self.state.db, older_than, limit).await? {
            self.pace().await;
            match self.state.catalog.artist(&seokey, 20, 1).await {
                Ok(artist) => {
                    self.answered();
                    let mut conn = self.state.db.acquire().await?;
                    repo::upsert_artist(&mut conn, &artist, true).await?;
                    drop(conn);
                    if let Some(tracks) = &artist.top_tracks {
                        self.store_tracks(tracks, None).await?;
                    }
                    self.stats.artists_detailed += 1;
                }
                Err(AppError::NotFound(_)) => {
                    self.missing_artists.push(seokey.clone());
                    self.missed(&format!("artist {seokey}"))?;
                }
                Err(error) => self.provider_error(&format!("artist {seokey}"), error)?,
            }
        }
        Ok(())
    }

    async fn sync_similar_artists(&mut self) -> Result<(), Stop> {
        let older_than = Utc::now() - chrono::Duration::from_std(self.config.artist_refresh_after).unwrap_or_default();
        let limit = self.config.similar_artists_per_run as i64;
        for seokey in repo::artists_needing_similar(&self.state.db, older_than, limit).await? {
            self.pace().await;
            let similar = match self.state.catalog.similar_artists(&seokey, 12).await {
                Ok(similar) => similar,
                // The artist's page is missing; the details step decides
                // whether the artist is gone.
                Err(AppError::NotFound(_)) => {
                    self.missed(&format!("similar artists {seokey}"))?;
                    continue;
                }
                Err(error) => {
                    self.provider_error(&format!("similar artists {seokey}"), error)?;
                    continue;
                }
            };
            // The artist lookup behind this succeeded. An empty list keeps
            // the previous one, as an empty trending answer does.
            self.answered();
            if similar.is_empty() {
                repo::touch_similar(&self.state.db, &seokey).await?;
                self.stats.similar_synced += 1;
                continue;
            }
            let mut tx = self.state.db.begin().await?;
            let mut keys = Vec::with_capacity(similar.len());
            for artist in &similar {
                if repo::upsert_artist(&mut tx, artist, false).await? {
                    keys.push(artist.seokey.clone());
                }
            }
            repo::replace_similar(&mut tx, &seokey, &keys).await?;
            tx.commit().await?;
            self.stats.similar_synced += 1;
        }
        Ok(())
    }

    async fn recheck_tracks(&mut self) -> Result<(), Stop> {
        let older_than = Utc::now() - chrono::Duration::from_std(self.config.track_recheck_after).unwrap_or_default();
        let limit = self.config.availability_checks_per_run as i64;
        for seokey in repo::tracks_to_recheck(&self.state.db, older_than, limit).await? {
            self.pace().await;
            // Provider only: the catalogue fallback would answer from the
            // very row being re-checked, and nothing would be marked missing.
            match self.state.catalog.song(&seokey).await {
                Ok(song) => {
                    self.answered();
                    self.store_tracks(std::slice::from_ref(&song), None).await?;
                    self.stats.tracks_rechecked += 1;
                }
                Err(AppError::NotFound(_)) => {
                    self.stats.tracks_rechecked += 1;
                    self.missing_tracks.push(seokey.clone());
                    self.missed(&format!("song {seokey}"))?;
                }
                Err(error) => self.provider_error(&format!("song {seokey}"), error)?,
            }
        }
        Ok(())
    }

    async fn steps(&mut self) -> Result<(), Stop> {
        self.discover_languages().await?;
        let languages = repo::languages_to_sync(&self.state.db, self.config.max_languages as i64).await?;
        for language in &languages {
            self.sync_language(language).await?;
        }
        self.sync_artist_details().await?;
        self.sync_similar_artists().await?;
        self.recheck_tracks().await?;
        self.apply_removals().await
    }

    /// Hides what the provider said it no longer has. Only a run that was not
    /// stopped early gets here, and only answers in a run where the provider
    /// also returned data count: a provider refusing every request looks just
    /// like an empty catalogue.
    async fn apply_removals(&mut self) -> Result<(), Stop> {
        let artists = std::mem::take(&mut self.missing_artists);
        let tracks = std::mem::take(&mut self.missing_tracks);
        if self.answers == 0 {
            if !artists.is_empty() || !tracks.is_empty() {
                self.errors.push("the provider returned no data, so its 'not found' answers were ignored".into());
            }
            return Ok(());
        }
        for seokey in artists {
            if repo::artist_not_found(&self.state.db, &seokey).await? {
                self.stats.artists_unavailable += 1;
            }
        }
        for seokey in tracks {
            if repo::record_track_missing(&self.state.db, &seokey).await? {
                self.stats.tracks_unavailable += 1;
            }
        }
        Ok(())
    }
}

/// Runs one sync pass. Returns [`SyncOutcome::Skipped`] when another process
/// is already syncing.
pub async fn run_once(state: &AppState, config: &CatalogSyncConfig) -> anyhow::Result<SyncOutcome> {
    // The lock belongs to this connection, which is held for the whole run.
    // If the process dies the connection closes and the lock is released.
    let mut lock_conn = state.db.acquire().await.context("acquiring sync lock connection")?;
    let locked: bool = sqlx::query_scalar("SELECT pg_try_advisory_lock($1)")
        .bind(SYNC_LOCK_KEY)
        .fetch_one(&mut *lock_conn)
        .await
        .context("taking sync lock")?;
    if !locked {
        tracing::info!("catalogue sync already running elsewhere; skipping");
        return Ok(SyncOutcome::Skipped);
    }

    let result = run_locked(state, config).await;

    if let Err(error) = sqlx::query("SELECT pg_advisory_unlock($1)").bind(SYNC_LOCK_KEY).execute(&mut *lock_conn).await
    {
        tracing::warn!(%error, "failed to release catalogue sync lock; closing its connection");
        let _ = lock_conn.detach();
    }
    result
}

async fn run_locked(state: &AppState, config: &CatalogSyncConfig) -> anyhow::Result<SyncOutcome> {
    let started = std::time::Instant::now();
    let run_id = repo::start_run(&state.db).await.context("recording sync run")?;
    tracing::info!(run_id, "catalogue sync started");

    let mut run = Run {
        state,
        config,
        stats: SyncStats::default(),
        errors: Vec::new(),
        provider_calls: 0,
        answers: 0,
        misses_in_a_row: 0,
        missing_artists: Vec::new(),
        missing_tracks: Vec::new(),
    };
    let stop = run.steps().await.err();

    let status = match &stop {
        Some(Stop::Database(error)) => {
            run.errors.push(format!("database: {error:#}"));
            "failed"
        }
        Some(Stop::ProviderDown(message)) => {
            run.errors.push(format!("provider unavailable, run stopped early: {message}"));
            if run.stats.tracks_upserted > 0 { "partial" } else { "failed" }
        }
        None if run.errors.is_empty() => "succeeded",
        // Every step failed and nothing was stored.
        None if run.stats.tracks_upserted == 0 => "failed",
        None => "partial",
    };

    // Aggregates are refreshed even after a partial run so whatever was
    // stored becomes discoverable.
    if !matches!(stop, Some(Stop::Database(_)))
        && let Err(error) = repo::refresh_aggregates(&state.db).await
    {
        run.errors.push(format!("aggregates: {error}"));
    }
    crate::services::discovery::invalidate(state).await;

    let stats = serde_json::to_value(&run.stats).unwrap_or_default();
    repo::finish_run(&state.db, run_id, status, &stats, &run.errors).await.context("recording sync result")?;
    tracing::info!(
        run_id,
        status,
        elapsed_ms = started.elapsed().as_millis() as u64,
        provider_calls = run.provider_calls,
        stats = %stats,
        errors = run.errors.len(),
        "catalogue sync finished"
    );
    if let Some(Stop::Database(error)) = stop {
        return Err(error.context("catalogue sync failed"));
    }
    Ok(SyncOutcome::Completed { run_id, status, stats: run.stats, errors: run.errors })
}

/// Background loop: first run after `initial_delay`, then every `interval`.
pub fn spawn_catalog_sync(state: AppState, config: CatalogSyncConfig) -> tokio::task::JoinHandle<()> {
    tokio::spawn(async move {
        tokio::time::sleep(config.initial_delay).await;
        let mut ticker = tokio::time::interval(config.interval);
        ticker.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Delay);
        loop {
            ticker.tick().await;
            if let Err(error) = run_once(&state, &config).await {
                tracing::error!(error = format!("{error:#}"), "catalogue sync failed");
            }
        }
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_config_is_unpaced() {
        let config = CatalogSyncConfig::for_tests();
        assert!(!config.enabled);
        assert!(config.request_delay.is_zero());
    }
}
