use std::{fmt, str::FromStr};

use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use utoipa::ToSchema;
use uuid::Uuid;

use super::music::Song;
use crate::{
    error::{AppError, AppResult},
    utils::validation::{Validate, seokey},
};

pub const MAX_QUEUE_LEN: usize = 500;

#[derive(Debug, Clone, Copy, Default, Serialize, Deserialize, ToSchema, PartialEq, Eq, Hash, PartialOrd, Ord)]
#[serde(rename_all = "snake_case")]
pub enum Quality {
    #[default]
    Auto,
    Low,
    Medium,
    High,
    VeryHigh,
}

impl Quality {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Auto => "auto",
            Self::Low => "low",
            Self::Medium => "medium",
            Self::High => "high",
            Self::VeryHigh => "very_high",
        }
    }
}

impl fmt::Display for Quality {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(self.as_str())
    }
}

impl FromStr for Quality {
    type Err = String;

    fn from_str(value: &str) -> Result<Self, Self::Err> {
        match value {
            "auto" => Ok(Self::Auto),
            "low" => Ok(Self::Low),
            "medium" => Ok(Self::Medium),
            "high" => Ok(Self::High),
            "very_high" => Ok(Self::VeryHigh),
            other => Err(format!("unknown quality '{other}'")),
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum StreamFormat {
    /// HTTP Live Streaming playlist (`application/vnd.apple.mpegurl`).
    Hls,
    /// A single progressive audio file.
    Progressive,
}

impl StreamFormat {
    pub fn mime_type(self, url_path: &str) -> &'static str {
        match self {
            Self::Hls => "application/vnd.apple.mpegurl",
            Self::Progressive => {
                if url_path.ends_with(".m4a") || url_path.ends_with(".mp4") || url_path.ends_with(".aac") {
                    "audio/mp4"
                } else if url_path.ends_with(".ogg") || url_path.ends_with(".opus") {
                    "audio/ogg"
                } else if url_path.ends_with(".flac") {
                    "audio/flac"
                } else {
                    "audio/mpeg"
                }
            }
        }
    }
}

#[derive(Debug, Clone, Copy, Default, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum PlaybackState {
    Playing,
    #[default]
    Paused,
    Stopped,
    Completed,
    Error,
}

impl PlaybackState {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Playing => "playing",
            Self::Paused => "paused",
            Self::Stopped => "stopped",
            Self::Completed => "completed",
            Self::Error => "error",
        }
    }

    pub fn parse(value: &str) -> Self {
        match value {
            "playing" => Self::Playing,
            "stopped" => Self::Stopped,
            "completed" => Self::Completed,
            "error" => Self::Error,
            _ => Self::Paused,
        }
    }
}

#[derive(Debug, Clone, Copy, Default, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum RepeatMode {
    #[default]
    Off,
    One,
    All,
}

impl RepeatMode {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Off => "off",
            Self::One => "one",
            Self::All => "all",
        }
    }

    pub fn parse(value: &str) -> Self {
        match value {
            "one" => Self::One,
            "all" => Self::All,
            _ => Self::Off,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum ContextType {
    Album,
    Artist,
    Playlist,
    Chart,
    Search,
    Library,
    /// A personalised home shelf; `id` is the section id (`made-for-you`, `daily-mix-1`).
    Recommendation,
}

impl ContextType {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Album => "album",
            Self::Artist => "artist",
            Self::Playlist => "playlist",
            Self::Chart => "chart",
            Self::Search => "search",
            Self::Library => "library",
            Self::Recommendation => "recommendation",
        }
    }

    pub fn parse(value: &str) -> Option<Self> {
        match value {
            "album" => Some(Self::Album),
            "artist" => Some(Self::Artist),
            "playlist" => Some(Self::Playlist),
            "chart" => Some(Self::Chart),
            "search" => Some(Self::Search),
            "library" => Some(Self::Library),
            "recommendation" => Some(Self::Recommendation),
            _ => None,
        }
    }

    /// Entity type recorded in `recently_played` for this context, if any.
    pub fn recently_played_type(self) -> Option<&'static str> {
        match self {
            Self::Album => Some("album"),
            Self::Artist => Some("artist"),
            Self::Playlist => Some("playlist"),
            Self::Chart => Some("chart"),
            Self::Search | Self::Library | Self::Recommendation => None,
        }
    }
}

/// Where the queue was started from (album, playlist ...).
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
pub struct PlaybackContext {
    #[serde(rename = "type")]
    pub kind: ContextType,
    /// Seokey of an album/artist/chart, or a Resonance playlist UUID.
    pub id: Option<String>,
}

impl PlaybackContext {
    pub fn validate(&self) -> AppResult<()> {
        match (self.kind, &self.id) {
            (ContextType::Playlist, Some(id)) => {
                Uuid::parse_str(id).map_err(|_| AppError::field("context.id", "must be a playlist UUID"))?;
            }
            (ContextType::Album | ContextType::Artist | ContextType::Chart, Some(id)) => seokey("context.id", id)?,
            (ContextType::Album | ContextType::Artist | ContextType::Chart | ContextType::Playlist, None) => {
                return Err(AppError::field("context.id", "is required for this context type"));
            }
            (ContextType::Search | ContextType::Library | ContextType::Recommendation, Some(id)) if id.len() > 200 => {
                return Err(AppError::field("context.id", "must be at most 200 characters"));
            }
            _ => {}
        }
        Ok(())
    }
}

/// Whether a song can be played through an authorized source.
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
pub struct PlaybackAvailability {
    pub available: bool,
    /// `playback_disabled`, `not_licensed`, `media_origin_unavailable`.
    pub reason: Option<String>,
    pub message: Option<String>,
    pub qualities: Vec<Quality>,
}

impl PlaybackAvailability {
    pub fn unavailable(reason: &str, message: &str) -> Self {
        Self { available: false, reason: Some(reason.into()), message: Some(message.into()), qualities: vec![] }
    }
}

/// A short-lived, authorized media URL. Never persisted.
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
pub struct PlaybackSource {
    pub url: String,
    pub format: StreamFormat,
    #[schema(example = "application/vnd.apple.mpegurl")]
    pub mime_type: String,
    pub quality: Quality,
    /// The URL stops working after this instant; request a fresh source via
    /// `GET /playback/sessions/{id}`.
    pub expires_at: DateTime<Utc>,
    pub provider: String,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PlaybackResolution {
    pub availability: PlaybackAvailability,
    pub source: Option<PlaybackSource>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PlaybackSessionDto {
    pub id: Uuid,
    pub song_seokey: String,
    pub state: PlaybackState,
    pub progress_seconds: u32,
    pub duration_seconds: Option<u32>,
    pub quality: Quality,
    /// Queue in its original (unshuffled) order.
    pub queue: Vec<String>,
    /// Index into `queue` of the current song.
    pub queue_index: Option<u32>,
    /// Upcoming seokeys in play order (respects shuffle), at most 20.
    pub up_next: Vec<String>,
    /// How many songs are still to come in play order; `up_next` previews
    /// the first of them.
    pub up_next_total: u32,
    pub shuffle: bool,
    pub repeat_mode: RepeatMode,
    pub context: Option<PlaybackContext>,
    pub device_id: Option<Uuid>,
    pub started_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PlaybackSessionView {
    pub session: PlaybackSessionDto,
    pub current_song: Option<Song>,
    pub playback: PlaybackResolution,
    /// True when the queue finished (repeat off) after this request.
    pub queue_ended: bool,
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct CreatePlaybackSessionRequest {
    #[schema(example = "tyler-herro")]
    pub song_seokey: String,
    /// Full queue; defaults to just `song_seokey`.
    #[serde(default)]
    pub queue: Option<Vec<String>>,
    /// Index of `song_seokey` in `queue` (needed if the song appears twice).
    pub queue_index: Option<u32>,
    pub quality: Option<Quality>,
    #[serde(default)]
    pub shuffle: bool,
    #[serde(default)]
    pub repeat_mode: RepeatMode,
    pub context: Option<PlaybackContext>,
    /// Resume position in seconds.
    #[serde(default)]
    pub progress_seconds: u32,
}

impl Validate for CreatePlaybackSessionRequest {
    fn validate(&mut self) -> AppResult<()> {
        seokey("song_seokey", &self.song_seokey)?;
        if let Some(queue) = &self.queue {
            validate_queue(queue)?;
            let index = match self.queue_index {
                Some(i) => i as usize,
                None => queue
                    .iter()
                    .position(|s| s == &self.song_seokey)
                    .ok_or_else(|| AppError::field("queue", "must contain song_seokey"))?,
            };
            if queue.get(index) != Some(&self.song_seokey) {
                return Err(AppError::field("queue_index", "must point at song_seokey"));
            }
            self.queue_index = Some(index as u32);
        } else if self.queue_index.is_some_and(|i| i != 0) {
            return Err(AppError::field("queue_index", "requires a queue"));
        }
        if let Some(context) = &self.context {
            context.validate()?;
        }
        validate_progress(self.progress_seconds)?;
        Ok(())
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum QueueAction {
    Next,
    Previous,
}

#[derive(Debug, Clone, Default, Deserialize, ToSchema)]
pub struct UpdatePlaybackSessionRequest {
    pub state: Option<PlaybackState>,
    pub progress_seconds: Option<u32>,
    pub duration_seconds: Option<u32>,
    pub quality: Option<Quality>,
    pub shuffle: Option<bool>,
    pub repeat_mode: Option<RepeatMode>,
    /// Replaces the queue. The current song is kept if present, otherwise
    /// `queue_index` (or the first item) becomes current.
    pub queue: Option<Vec<String>>,
    /// Jump to this index of the (unshuffled) queue.
    pub queue_index: Option<u32>,
    pub action: Option<QueueAction>,
}

impl Validate for UpdatePlaybackSessionRequest {
    fn validate(&mut self) -> AppResult<()> {
        if let Some(queue) = &self.queue {
            validate_queue(queue)?;
        }
        if let Some(state) = self.state
            && matches!(state, PlaybackState::Completed | PlaybackState::Error)
        {
            return Err(AppError::field("state", "use POST /playback/events to report completion or errors"));
        }
        if let Some(p) = self.progress_seconds {
            validate_progress(p)?;
        }
        if let Some(d) = self.duration_seconds {
            validate_progress(d)?;
        }
        if self.action.is_some() && self.queue_index.is_some() {
            return Err(AppError::validation("action and queue_index are mutually exclusive"));
        }
        Ok(())
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum PlaybackEventType {
    Play,
    Pause,
    Resume,
    Seek,
    Stop,
    Skip,
    Complete,
    Error,
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct PlaybackEventRequest {
    pub session_id: Uuid,
    pub event: PlaybackEventType,
    pub position_seconds: u32,
    pub duration_seconds: Option<u32>,
    /// Client error code for `error` events, e.g. `media_expired`, `network`, `unsupported_format`.
    pub error_code: Option<String>,
}

impl Validate for PlaybackEventRequest {
    fn validate(&mut self) -> AppResult<()> {
        validate_progress(self.position_seconds)?;
        if let Some(d) = self.duration_seconds {
            validate_progress(d)?;
        }
        if let Some(code) = &self.error_code
            && (code.is_empty() || code.len() > 64 || !code.chars().all(|c| c.is_ascii_lowercase() || c == '_'))
        {
            return Err(AppError::field("error_code", "must be 1-64 characters of [a-z_]"));
        }
        if self.event == PlaybackEventType::Error && self.error_code.is_none() {
            return Err(AppError::field("error_code", "is required for error events"));
        }
        Ok(())
    }
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct PlaybackProgressRequest {
    pub session_id: Uuid,
    pub position_seconds: u32,
    pub duration_seconds: Option<u32>,
    pub state: Option<PlaybackState>,
}

impl Validate for PlaybackProgressRequest {
    fn validate(&mut self) -> AppResult<()> {
        validate_progress(self.position_seconds)?;
        if let Some(d) = self.duration_seconds {
            validate_progress(d)?;
            if self.position_seconds > d.saturating_add(5) {
                return Err(AppError::field("position_seconds", "exceeds duration_seconds"));
            }
        }
        if let Some(state) = self.state
            && !matches!(state, PlaybackState::Playing | PlaybackState::Paused)
        {
            return Err(AppError::field("state", "must be playing or paused"));
        }
        Ok(())
    }
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PlaybackProgressResponse {
    pub session_id: Uuid,
    pub progress_seconds: u32,
    pub state: PlaybackState,
    pub updated_at: DateTime<Utc>,
}

fn validate_queue(queue: &[String]) -> AppResult<()> {
    if queue.is_empty() {
        return Err(AppError::field("queue", "must not be empty"));
    }
    if queue.len() > MAX_QUEUE_LEN {
        return Err(AppError::field("queue", format!("must contain at most {MAX_QUEUE_LEN} songs")));
    }
    for item in queue {
        seokey("queue", item)?;
    }
    Ok(())
}

fn validate_progress(seconds: u32) -> AppResult<()> {
    // 24 hours is far beyond any track; larger values are client bugs.
    if seconds > 86_400 {
        return Err(AppError::field("progress_seconds", "must be at most 86400"));
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn quality_round_trip() {
        for q in [Quality::Auto, Quality::Low, Quality::Medium, Quality::High, Quality::VeryHigh] {
            assert_eq!(q.as_str().parse::<Quality>().unwrap(), q);
        }
        assert!("ultra".parse::<Quality>().is_err());
    }

    #[test]
    fn create_request_infers_queue_index() {
        let mut req = CreatePlaybackSessionRequest {
            song_seokey: "b-song".into(),
            queue: Some(vec!["a-song".into(), "b-song".into()]),
            queue_index: None,
            quality: None,
            shuffle: false,
            repeat_mode: RepeatMode::Off,
            context: None,
            progress_seconds: 0,
        };
        req.validate().unwrap();
        assert_eq!(req.queue_index, Some(1));
    }

    #[test]
    fn create_request_rejects_missing_song() {
        let mut req = CreatePlaybackSessionRequest {
            song_seokey: "c-song".into(),
            queue: Some(vec!["a-song".into()]),
            queue_index: None,
            quality: None,
            shuffle: false,
            repeat_mode: RepeatMode::Off,
            context: None,
            progress_seconds: 0,
        };
        assert!(req.validate().is_err());
    }

    #[test]
    fn context_validation() {
        assert!(PlaybackContext { kind: ContextType::Playlist, id: Some("nope".into()) }.validate().is_err());
        assert!(PlaybackContext { kind: ContextType::Album, id: None }.validate().is_err());
        assert!(PlaybackContext { kind: ContextType::Album, id: Some("tyler-herro".into()) }.validate().is_ok());
        assert!(PlaybackContext { kind: ContextType::Search, id: None }.validate().is_ok());
    }

    #[test]
    fn error_events_need_codes() {
        let mut req = PlaybackEventRequest {
            session_id: Uuid::new_v4(),
            event: PlaybackEventType::Error,
            position_seconds: 3,
            duration_seconds: None,
            error_code: None,
        };
        assert!(req.validate().is_err());
        req.error_code = Some("Media Expired".into());
        assert!(req.validate().is_err());
        req.error_code = Some("media_expired".into());
        assert!(req.validate().is_ok());
    }

    #[test]
    fn mime_types() {
        assert_eq!(StreamFormat::Hls.mime_type("/a/high.m3u8"), "application/vnd.apple.mpegurl");
        assert_eq!(StreamFormat::Progressive.mime_type("/a/high.m4a"), "audio/mp4");
        assert_eq!(StreamFormat::Progressive.mime_type("/a/high.mp3"), "audio/mpeg");
    }
}
