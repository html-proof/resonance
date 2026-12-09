//! HTTP client for the GaanaPy catalogue service.
//!
//! Endpoints and parameters follow GaanaPy's `app.py` (commit 64bf3be):
//!
//! | Method                 | GaanaPy route            | Parameters                        |
//! |------------------------|--------------------------|-----------------------------------|
//! | [`search_songs`]       | `GET /songs/search/`     | `query`, `limit` (1-100)          |
//! | [`song_info`]          | `GET /songs/info/`       | `seokey`                          |
//! | [`search_albums`]      | `GET /albums/search/`    | `query`, `limit`                  |
//! | [`album_info`]         | `GET /albums/info/`      | `seokey`                          |
//! | [`similar_albums`]     | `GET /albums/similar/`   | `album_id` (numeric), `limit`     |
//! | [`search_artists`]     | `GET /artists/search/`   | `query`, `limit`                  |
//! | [`artist_info`]        | `GET /artists/info/`     | `seokey`, `limit`, `page` (1-1000)|
//! | [`artist_tracks`]      | `GET /artists/tracks/`   | `artist_id` (numeric), `limit`, `page` |
//! | [`similar_artists`]    | `GET /artists/similar/`  | `artist_id`, `limit`              |
//! | [`trending`]           | `GET /trending`          | `language`, `limit`               |
//! | [`new_releases`]       | `GET /newreleases`       | `language`, `limit`               |
//! | [`charts`]             | `GET /charts`            | `limit`                           |
//! | [`playlist_info`]      | `GET /playlists/info/`   | `seokey`                          |
//! | [`health_check`]       | `GET /health`            | —                                 |
//!
//! GaanaPy answers "no results" with HTTP 404 `{"detail": "..."}`, validation
//! failures with 400/422, and upstream (gaana.com) failures with 502
//! `{"error": "..."}`. Info endpoints return a one element list.
//!
//! GaanaPy has no authentication. It must only be reachable on the internal
//! network; clients never talk to it directly.
//!
//! [`search_songs`]: GaanaClient::search_songs
//! [`song_info`]: GaanaClient::song_info
//! [`search_albums`]: GaanaClient::search_albums
//! [`album_info`]: GaanaClient::album_info
//! [`similar_albums`]: GaanaClient::similar_albums
//! [`search_artists`]: GaanaClient::search_artists
//! [`artist_info`]: GaanaClient::artist_info
//! [`artist_tracks`]: GaanaClient::artist_tracks
//! [`similar_artists`]: GaanaClient::similar_artists
//! [`trending`]: GaanaClient::trending
//! [`new_releases`]: GaanaClient::new_releases
//! [`charts`]: GaanaClient::charts
//! [`playlist_info`]: GaanaClient::playlist_info
//! [`health_check`]: GaanaClient::health_check

use std::{
    sync::{
        Mutex,
        atomic::{AtomicI64, AtomicU32, Ordering},
    },
    time::{Duration, Instant},
};

use chrono::{DateTime, TimeZone, Utc};
use rand::Rng;
use serde::{Serialize, de::DeserializeOwned};
use serde_json::Value;
use url::Url;
use utoipa::ToSchema;

use crate::{
    config::GaanaConfig,
    error::AppError,
    models::gaana::{
        GaanaAlbum, GaanaArtist, GaanaArtistTracks, GaanaChart, GaanaNewReleases, GaanaSong, json_kind, parse_items,
    },
};

/// Consecutive failures after which requests fail fast for [`CIRCUIT_COOLDOWN`].
const CIRCUIT_THRESHOLD: u32 = 5;
const CIRCUIT_COOLDOWN: Duration = Duration::from_secs(15);
pub const MAX_PROVIDER_LIMIT: u32 = 100;

#[derive(Debug, thiserror::Error)]
pub enum GaanaError {
    #[error("{0}")]
    NotFound(String),
    #[error("provider rejected the request: {0}")]
    InvalidRequest(String),
    #[error("provider returned HTTP {status}: {message}")]
    Upstream { status: u16, message: String },
    #[error("catalogue provider is unavailable: {0}")]
    Unavailable(String),
    #[error("unexpected provider response: {0}")]
    Decode(String),
}

impl From<GaanaError> for AppError {
    fn from(error: GaanaError) -> Self {
        match error {
            GaanaError::NotFound(message) => AppError::NotFound(message),
            GaanaError::InvalidRequest(message) => AppError::validation(message),
            GaanaError::Unavailable(_) => {
                AppError::ProviderUnavailable("The music catalogue is temporarily unavailable".into())
            }
            GaanaError::Upstream { .. } | GaanaError::Decode(_) => {
                AppError::ProviderError("The music catalogue returned an invalid response".into())
            }
        }
    }
}

/// Tracks provider availability for health reporting and circuit breaking.
#[derive(Debug, Default)]
pub struct ProviderHealth {
    consecutive_failures: AtomicU32,
    last_success_ms: AtomicI64,
    last_failure_ms: AtomicI64,
    last_error: Mutex<Option<String>>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct ProviderStatus {
    /// `up`, `degraded`, `down` or `unknown`.
    pub status: &'static str,
    pub consecutive_failures: u32,
    pub last_success_at: Option<DateTime<Utc>>,
    pub last_failure_at: Option<DateTime<Utc>>,
    pub last_error: Option<String>,
}

impl ProviderHealth {
    fn now_ms() -> i64 {
        Utc::now().timestamp_millis()
    }

    pub fn record_success(&self) {
        self.consecutive_failures.store(0, Ordering::Relaxed);
        self.last_success_ms.store(Self::now_ms(), Ordering::Relaxed);
    }

    pub fn record_failure(&self, error: &str) {
        let failures = self.consecutive_failures.fetch_add(1, Ordering::Relaxed) + 1;
        self.last_failure_ms.store(Self::now_ms(), Ordering::Relaxed);
        if let Ok(mut last) = self.last_error.lock() {
            *last = Some(error.chars().take(300).collect());
        }
        if failures == CIRCUIT_THRESHOLD {
            tracing::error!(failures, error, "GaanaPy circuit opened");
        }
    }

    pub fn circuit_open(&self) -> bool {
        let failures = self.consecutive_failures.load(Ordering::Relaxed);
        if failures < CIRCUIT_THRESHOLD {
            return false;
        }
        let since = Self::now_ms() - self.last_failure_ms.load(Ordering::Relaxed);
        since < CIRCUIT_COOLDOWN.as_millis() as i64
    }

    pub fn snapshot(&self) -> ProviderStatus {
        let failures = self.consecutive_failures.load(Ordering::Relaxed);
        let to_time = |ms: i64| (ms > 0).then(|| Utc.timestamp_millis_opt(ms).single()).flatten();
        let last_success_at = to_time(self.last_success_ms.load(Ordering::Relaxed));
        let status = match (failures, last_success_at) {
            (0, Some(_)) => "up",
            (0, None) => "unknown",
            (f, _) if f >= CIRCUIT_THRESHOLD => "down",
            _ => "degraded",
        };
        ProviderStatus {
            status,
            consecutive_failures: failures,
            last_success_at,
            last_failure_at: to_time(self.last_failure_ms.load(Ordering::Relaxed)),
            last_error: self.last_error.lock().ok().and_then(|e| e.clone()),
        }
    }
}

pub struct GaanaClient {
    http: reqwest::Client,
    base_url: Url,
    max_retries: u32,
    health: ProviderHealth,
}

impl GaanaClient {
    pub fn new(config: &GaanaConfig) -> anyhow::Result<Self> {
        let http = reqwest::Client::builder()
            .timeout(config.timeout)
            .connect_timeout(config.connect_timeout)
            .pool_max_idle_per_host(32)
            .pool_idle_timeout(Duration::from_secs(90))
            .tcp_keepalive(Duration::from_secs(60))
            .user_agent(concat!("resonance-api/", env!("CARGO_PKG_VERSION")))
            .build()?;
        Ok(Self {
            http,
            base_url: config.base_url.clone(),
            max_retries: config.max_retries,
            health: ProviderHealth::default(),
        })
    }

    pub fn health(&self) -> &ProviderHealth {
        &self.health
    }

    fn url(&self, path: &str) -> Result<Url, GaanaError> {
        self.base_url.join(path).map_err(|e| GaanaError::Decode(format!("invalid provider path {path}: {e}")))
    }

    /// Performs a GET request with retries for transient failures (connect
    /// errors, timeouts, 502/503/504). All GaanaPy routes are idempotent GETs.
    async fn get(&self, path: &'static str, query: &[(&str, String)]) -> Result<Value, GaanaError> {
        if self.health.circuit_open() {
            return Err(GaanaError::Unavailable("circuit open after repeated failures".into()));
        }
        let url = self.url(path)?;
        let mut attempt: u32 = 0;
        loop {
            let started = Instant::now();
            let outcome = self.http.get(url.clone()).query(query).send().await;
            let elapsed_ms = started.elapsed().as_millis() as u64;
            match outcome {
                Ok(response) => {
                    let status = response.status();
                    if status.is_success() {
                        let body = response.json::<Value>().await.map_err(|e| {
                            self.health.record_failure(&e.to_string());
                            GaanaError::Decode(e.to_string())
                        })?;
                        self.health.record_success();
                        tracing::debug!(path, status = status.as_u16(), elapsed_ms, attempt, "GaanaPy request");
                        return Ok(body);
                    }
                    let code = status.as_u16();
                    let detail = extract_detail(&response.text().await.unwrap_or_default());
                    match code {
                        404 => {
                            // The provider is healthy; it simply has no data.
                            self.health.record_success();
                            tracing::debug!(path, elapsed_ms, detail, "GaanaPy returned no results");
                            return Err(GaanaError::NotFound(not_found_message(&detail)));
                        }
                        400 | 422 => {
                            self.health.record_success();
                            tracing::warn!(path, code, detail, "GaanaPy rejected request");
                            return Err(GaanaError::InvalidRequest(detail));
                        }
                        502..=504 if attempt < self.max_retries => {
                            tracing::warn!(path, code, attempt, detail, "transient GaanaPy failure; retrying");
                        }
                        _ => {
                            let message = format!("HTTP {code}: {detail}");
                            self.health.record_failure(&message);
                            tracing::error!(path, code, elapsed_ms, detail, "GaanaPy request failed");
                            return Err(GaanaError::Upstream { status: code, message: detail });
                        }
                    }
                }
                Err(error) => {
                    let transient = error.is_timeout() || error.is_connect() || error.is_request();
                    if !(transient && attempt < self.max_retries) {
                        let message = error.to_string();
                        self.health.record_failure(&message);
                        tracing::error!(path, elapsed_ms, attempt, error = %message, "GaanaPy unreachable");
                        return Err(GaanaError::Unavailable(message));
                    }
                    tracing::warn!(path, attempt, error = %error, "GaanaPy request error; retrying");
                }
            }
            attempt += 1;
            tokio::time::sleep(backoff(attempt)).await;
        }
    }

    async fn get_list<T: DeserializeOwned>(
        &self,
        path: &'static str,
        query: &[(&str, String)],
    ) -> Result<Vec<T>, GaanaError> {
        let value = self.get(path, query).await?;
        if !value.is_array() {
            return Err(GaanaError::Decode(format!("{path} returned {} instead of a list", json_kind(&value))));
        }
        Ok(parse_items(value, path))
    }

    async fn get_object<T: DeserializeOwned>(
        &self,
        path: &'static str,
        query: &[(&str, String)],
    ) -> Result<T, GaanaError> {
        let value = self.get(path, query).await?;
        serde_json::from_value(value).map_err(|e| GaanaError::Decode(format!("{path}: {e}")))
    }

    pub async fn search_songs(&self, query: &str, limit: u32) -> Result<Vec<GaanaSong>, GaanaError> {
        self.get_list("songs/search/", &[("query", query.to_owned()), ("limit", clamp(limit))]).await
    }

    pub async fn song_info(&self, seokey: &str) -> Result<GaanaSong, GaanaError> {
        first(self.get_list("songs/info/", &[("seokey", seokey.to_owned())]).await?, "Song")
    }

    pub async fn search_albums(&self, query: &str, limit: u32) -> Result<Vec<GaanaAlbum>, GaanaError> {
        self.get_list("albums/search/", &[("query", query.to_owned()), ("limit", clamp(limit))]).await
    }

    pub async fn album_info(&self, seokey: &str) -> Result<GaanaAlbum, GaanaError> {
        first(self.get_list("albums/info/", &[("seokey", seokey.to_owned())]).await?, "Album")
    }

    pub async fn similar_albums(&self, album_id: &str, limit: u32) -> Result<Vec<GaanaAlbum>, GaanaError> {
        self.get_list("albums/similar/", &[("album_id", album_id.to_owned()), ("limit", clamp(limit))]).await
    }

    pub async fn search_artists(&self, query: &str, limit: u32) -> Result<Vec<GaanaArtist>, GaanaError> {
        self.get_list("artists/search/", &[("query", query.to_owned()), ("limit", clamp(limit))]).await
    }

    pub async fn artist_info(&self, seokey: &str, limit: u32, page: u32) -> Result<GaanaArtist, GaanaError> {
        let query = [("seokey", seokey.to_owned()), ("limit", clamp(limit)), ("page", page.clamp(1, 1000).to_string())];
        first(self.get_list("artists/info/", &query).await?, "Artist")
    }

    pub async fn artist_tracks(&self, artist_id: &str, limit: u32, page: u32) -> Result<GaanaArtistTracks, GaanaError> {
        let query =
            [("artist_id", artist_id.to_owned()), ("limit", clamp(limit)), ("page", page.clamp(1, 1000).to_string())];
        self.get_object("artists/tracks/", &query).await
    }

    pub async fn similar_artists(&self, artist_id: &str, limit: u32) -> Result<Vec<GaanaArtist>, GaanaError> {
        self.get_list("artists/similar/", &[("artist_id", artist_id.to_owned()), ("limit", clamp(limit))]).await
    }

    pub async fn trending(&self, language: &str, limit: u32) -> Result<Vec<GaanaSong>, GaanaError> {
        self.get_list("trending", &[("language", language.to_owned()), ("limit", clamp(limit))]).await
    }

    pub async fn new_releases(&self, language: &str, limit: u32) -> Result<GaanaNewReleases, GaanaError> {
        self.get_object("newreleases", &[("language", language.to_owned()), ("limit", clamp(limit))]).await
    }

    pub async fn charts(&self, limit: u32) -> Result<Vec<GaanaChart>, GaanaError> {
        self.get_list("charts", &[("limit", clamp(limit))]).await
    }

    pub async fn playlist_info(&self, seokey: &str) -> Result<Vec<GaanaSong>, GaanaError> {
        self.get_list("playlists/info/", &[("seokey", seokey.to_owned())]).await
    }

    /// Calls GaanaPy's `/health` and records the outcome.
    pub async fn health_check(&self) -> bool {
        let url = match self.url("health") {
            Ok(url) => url,
            Err(_) => return false,
        };
        match self.http.get(url).timeout(Duration::from_secs(5)).send().await {
            Ok(response) if response.status().is_success() => {
                self.health.record_success();
                true
            }
            Ok(response) => {
                self.health.record_failure(&format!("health check HTTP {}", response.status().as_u16()));
                false
            }
            Err(error) => {
                self.health.record_failure(&error.to_string());
                false
            }
        }
    }
}

/// Periodically probes GaanaPy so `/health/ready` reflects provider state even
/// without traffic.
pub fn spawn_health_monitor(client: std::sync::Arc<GaanaClient>, interval: Duration) -> tokio::task::JoinHandle<()> {
    tokio::spawn(async move {
        let mut ticker = tokio::time::interval(interval);
        ticker.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Delay);
        let mut was_up = None;
        loop {
            ticker.tick().await;
            let up = client.health_check().await;
            if was_up != Some(up) {
                if up {
                    tracing::info!("GaanaPy is reachable");
                } else {
                    tracing::warn!("GaanaPy health check failed");
                }
                was_up = Some(up);
            }
        }
    })
}

fn clamp(limit: u32) -> String {
    limit.clamp(1, MAX_PROVIDER_LIMIT).to_string()
}

fn first<T>(items: Vec<T>, what: &str) -> Result<T, GaanaError> {
    items.into_iter().next().ok_or_else(|| GaanaError::NotFound(format!("{what} not found")))
}

fn backoff(attempt: u32) -> Duration {
    let base = 200u64 * 2u64.pow(attempt.saturating_sub(1).min(4));
    let jitter = rand::thread_rng().gen_range(0..=base / 2);
    Duration::from_millis(base + jitter)
}

/// Extracts a human readable message from GaanaPy error bodies
/// (`{"detail": "..."}`, `{"detail": [{"msg": ...}]}` or `{"error": "..."}`).
fn extract_detail(body: &str) -> String {
    let Ok(value) = serde_json::from_str::<Value>(body) else {
        return body.chars().take(200).collect();
    };
    if let Some(detail) = value.get("detail") {
        if let Some(text) = detail.as_str() {
            return text.to_owned();
        }
        if let Some(items) = detail.as_array() {
            let messages: Vec<&str> = items.iter().filter_map(|i| i.get("msg").and_then(Value::as_str)).collect();
            if !messages.is_empty() {
                return messages.join("; ");
            }
        }
    }
    if let Some(text) = value.get("error").and_then(Value::as_str) {
        return text.to_owned();
    }
    body.chars().take(200).collect()
}

fn not_found_message(detail: &str) -> String {
    match detail {
        "" | "Unable to find any results!" | "Invalid Seokey!" => "No results found in the music catalogue".into(),
        // GaanaPy's /playlists/info/ currently surfaces gaana.com's status text
        // (e.g. "SUCCESS") as the 404 detail.
        other => format!("No results found in the music catalogue (provider said: {other})"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn extracts_fastapi_details() {
        assert_eq!(extract_detail(r#"{"detail":"Unable to find any results!"}"#), "Unable to find any results!");
        assert_eq!(
            extract_detail(r#"{"detail":[{"msg":"String should match pattern"}]}"#),
            "String should match pattern"
        );
        assert_eq!(
            extract_detail(r#"{"error":"Upstream data source error: KeyError"}"#),
            "Upstream data source error: KeyError"
        );
        assert_eq!(extract_detail("plain"), "plain");
    }

    #[test]
    fn circuit_opens_after_threshold() {
        let health = ProviderHealth::default();
        assert_eq!(health.snapshot().status, "unknown");
        for _ in 0..CIRCUIT_THRESHOLD {
            health.record_failure("boom");
        }
        assert!(health.circuit_open());
        assert_eq!(health.snapshot().status, "down");
        health.record_success();
        assert!(!health.circuit_open());
        assert_eq!(health.snapshot().status, "up");
    }

    #[test]
    fn backoff_grows() {
        assert!(backoff(1) >= Duration::from_millis(200));
        assert!(backoff(3) >= Duration::from_millis(800));
    }

    #[test]
    fn limits_are_clamped() {
        assert_eq!(clamp(0), "1");
        assert_eq!(clamp(500), "100");
    }
}
