use std::collections::HashMap;

use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::{IntoParams, ToSchema};
use uuid::Uuid;

use super::music::{Album, Artist, Chart, Song};
use crate::{
    error::{AppError, AppResult},
    utils::validation::{Validate, seokey},
};

#[derive(Debug, Clone, FromRow)]
pub struct FavoriteRecord {
    pub song_seokey: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct FavoriteDto {
    pub song_seokey: String,
    pub added_at: DateTime<Utc>,
    /// `null` when the provider no longer returns this song.
    pub song: Option<Song>,
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct AddFavoriteRequest {
    #[schema(example = "tyler-herro")]
    pub song_seokey: String,
}

impl Validate for AddFavoriteRequest {
    fn validate(&mut self) -> AppResult<()> {
        seokey("song_seokey", &self.song_seokey)
    }
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct AddFavoriteResponse {
    pub song_seokey: String,
    /// False when the song was already a favourite.
    pub created: bool,
}

#[derive(Debug, Clone, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct FavoriteStatusQuery {
    /// Comma separated seokeys (max 100).
    #[param(example = "tyler-herro,industry-baby")]
    pub seokeys: String,
}

impl FavoriteStatusQuery {
    pub fn keys(&self) -> AppResult<Vec<String>> {
        let keys: Vec<String> =
            self.seokeys.split(',').map(str::trim).filter(|s| !s.is_empty()).map(str::to_owned).collect();
        if keys.is_empty() || keys.len() > 100 {
            return Err(AppError::field("seokeys", "must contain between 1 and 100 seokeys"));
        }
        for key in &keys {
            seokey("seokeys", key)?;
        }
        Ok(keys)
    }
}

impl Validate for FavoriteStatusQuery {
    fn validate(&mut self) -> AppResult<()> {
        self.keys().map(|_| ())
    }
}

pub type FavoriteStatus = HashMap<String, bool>;

#[derive(Debug, Clone, FromRow)]
pub struct HistoryRecord {
    pub id: Uuid,
    pub song_seokey: String,
    pub played_at: DateTime<Utc>,
    pub progress_seconds: i32,
    pub duration_seconds: Option<i32>,
    pub completed: bool,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct HistoryEntryDto {
    pub id: Uuid,
    pub song_seokey: String,
    pub played_at: DateTime<Utc>,
    pub progress_seconds: i32,
    pub duration_seconds: Option<i32>,
    pub completed: bool,
    pub song: Option<Song>,
}

#[derive(Debug, Clone, FromRow)]
pub struct RecentlyPlayedRecord {
    pub entity_type: String,
    pub entity_id: String,
    pub play_count: i32,
    pub last_played_at: DateTime<Utc>,
}

/// Lightweight summary of a Resonance playlist for the recently played list.
#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PlaylistRef {
    pub id: Uuid,
    pub name: String,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct RecentlyPlayedDto {
    /// `song`, `album`, `artist`, `playlist` or `chart`.
    pub entity_type: String,
    /// Seokey, or playlist UUID for `playlist`.
    pub entity_id: String,
    pub play_count: i32,
    pub last_played_at: DateTime<Utc>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub song: Option<Song>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub album: Option<Album>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub artist: Option<Artist>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub playlist: Option<PlaylistRef>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub chart: Option<Chart>,
}

#[derive(Debug, Clone, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct RecentlyPlayedQuery {
    /// Maximum items (1-50, default 20).
    pub limit: Option<u32>,
    /// Filter by entity type.
    #[serde(rename = "type")]
    pub entity_type: Option<String>,
}

impl Validate for RecentlyPlayedQuery {
    fn validate(&mut self) -> AppResult<()> {
        let limit = self.limit.unwrap_or(20);
        if !(1..=50).contains(&limit) {
            return Err(AppError::field("limit", "must be between 1 and 50"));
        }
        self.limit = Some(limit);
        if let Some(t) = &self.entity_type
            && !matches!(t.as_str(), "song" | "album" | "artist" | "playlist" | "chart")
        {
            return Err(AppError::field("type", "must be song, album, artist, playlist or chart"));
        }
        Ok(())
    }
}

#[derive(Debug, Clone, FromRow)]
pub struct FollowRecord {
    pub artist_seokey: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct FollowedArtistDto {
    pub artist_seokey: String,
    pub followed_at: DateTime<Utc>,
    pub artist: Option<Artist>,
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct FollowArtistRequest {
    #[schema(example = "jack-harlow")]
    pub artist_seokey: String,
}

impl Validate for FollowArtistRequest {
    fn validate(&mut self) -> AppResult<()> {
        seokey("artist_seokey", &self.artist_seokey)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn favorite_status_keys() {
        let q = FavoriteStatusQuery { seokeys: "a-song, b-song,,".into() };
        assert_eq!(q.keys().unwrap(), vec!["a-song", "b-song"]);
        assert!(FavoriteStatusQuery { seokeys: " , ".into() }.keys().is_err());
        assert!(FavoriteStatusQuery { seokeys: "BAD".into() }.keys().is_err());
    }

    #[test]
    fn recently_played_query_defaults() {
        let mut q = RecentlyPlayedQuery { limit: None, entity_type: None };
        q.validate().unwrap();
        assert_eq!(q.limit, Some(20));
        let mut q = RecentlyPlayedQuery { limit: Some(51), entity_type: None };
        assert!(q.validate().is_err());
        let mut q = RecentlyPlayedQuery { limit: None, entity_type: Some("podcast".into()) };
        assert!(q.validate().is_err());
    }
}
