use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::ToSchema;
use uuid::Uuid;

use super::music::{Artwork, Song};
use crate::{
    error::{AppError, AppResult},
    utils::validation::{Validate, optional_image_url, optional_text, seokey},
};

pub const MAX_PLAYLIST_TRACKS: i64 = 1_000;
pub const MAX_TRACKS_PER_REQUEST: usize = 50;

#[derive(Debug, Clone, FromRow)]
pub struct PlaylistRecord {
    pub id: Uuid,
    pub user_id: Uuid,
    pub name: String,
    pub description: Option<String>,
    pub cover_image: Option<String>,
    pub is_public: bool,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub track_count: i64,
    pub owner_username: String,
}

#[derive(Debug, Clone, FromRow)]
pub struct PlaylistTrackRecord {
    pub song_seokey: String,
    pub position: i32,
    pub added_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PlaylistOwner {
    pub id: Uuid,
    pub username: String,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PlaylistDto {
    pub id: Uuid,
    pub name: String,
    pub description: Option<String>,
    pub cover_image: Option<String>,
    pub is_public: bool,
    pub track_count: i64,
    pub owner: PlaylistOwner,
    /// True when the authenticated user owns the playlist.
    pub is_owner: bool,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

impl PlaylistDto {
    pub fn from_record(r: PlaylistRecord, viewer: Uuid) -> Self {
        Self {
            is_owner: r.user_id == viewer,
            owner: PlaylistOwner { id: r.user_id, username: r.owner_username },
            id: r.id,
            name: r.name,
            description: r.description,
            cover_image: r.cover_image,
            is_public: r.is_public,
            track_count: r.track_count,
            created_at: r.created_at,
            updated_at: r.updated_at,
        }
    }
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PlaylistTrackDto {
    pub position: i32,
    pub song_seokey: String,
    pub added_at: DateTime<Utc>,
    /// `null` when the provider no longer returns this song.
    pub song: Option<Song>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PlaylistDetailDto {
    #[serde(flatten)]
    pub playlist: PlaylistDto,
    /// Artwork of the first available track when no cover image is set.
    pub artwork: Artwork,
    pub tracks: Vec<PlaylistTrackDto>,
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct CreatePlaylistRequest {
    #[schema(example = "Late night drive")]
    pub name: String,
    pub description: Option<String>,
    pub cover_image: Option<String>,
    #[serde(default)]
    pub is_public: bool,
}

impl Validate for CreatePlaylistRequest {
    fn validate(&mut self) -> AppResult<()> {
        self.name = validate_name(&self.name)?;
        self.description = optional_text("description", self.description.take(), 300)?;
        self.cover_image = optional_image_url("cover_image", self.cover_image.take())?;
        Ok(())
    }
}

#[derive(Debug, Clone, Default, Deserialize, ToSchema)]
pub struct UpdatePlaylistRequest {
    pub name: Option<String>,
    /// Empty string clears the description.
    pub description: Option<String>,
    /// Empty string clears the cover image.
    pub cover_image: Option<String>,
    pub is_public: Option<bool>,
}

#[derive(Debug, Clone, Default)]
pub struct PlaylistChanges {
    pub name: Option<String>,
    pub description: Option<Option<String>>,
    pub cover_image: Option<Option<String>>,
    pub is_public: Option<bool>,
}

impl UpdatePlaylistRequest {
    pub fn into_changes(self) -> AppResult<PlaylistChanges> {
        let changes = PlaylistChanges {
            name: self.name.map(|n| validate_name(&n)).transpose()?,
            description: self.description.map(|d| optional_text("description", Some(d), 300)).transpose()?,
            cover_image: self.cover_image.map(|c| optional_image_url("cover_image", Some(c))).transpose()?,
            is_public: self.is_public,
        };
        if changes.name.is_none()
            && changes.description.is_none()
            && changes.cover_image.is_none()
            && changes.is_public.is_none()
        {
            return Err(AppError::validation("at least one field must be provided"));
        }
        Ok(changes)
    }
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct AddTracksRequest {
    /// 1-50 song seokeys to add.
    #[schema(example = json!(["tyler-herro"]))]
    pub song_seokeys: Vec<String>,
    /// Insert position (0-based). Defaults to the end of the playlist.
    pub position: Option<u32>,
}

impl Validate for AddTracksRequest {
    fn validate(&mut self) -> AppResult<()> {
        if self.song_seokeys.is_empty() || self.song_seokeys.len() > MAX_TRACKS_PER_REQUEST {
            return Err(AppError::field(
                "song_seokeys",
                format!("must contain between 1 and {MAX_TRACKS_PER_REQUEST} items"),
            ));
        }
        let mut seen = std::collections::HashSet::new();
        for key in &self.song_seokeys {
            seokey("song_seokeys", key)?;
            if !seen.insert(key) {
                return Err(AppError::field("song_seokeys", format!("contains '{key}' more than once")));
            }
        }
        Ok(())
    }
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct AddTracksResponse {
    pub added: Vec<String>,
    /// Songs that were already in the playlist.
    pub skipped_duplicates: Vec<String>,
    pub track_count: i64,
}

/// Either a complete new order or a single move.
#[derive(Debug, Clone, Default, Deserialize, ToSchema)]
pub struct ReorderTracksRequest {
    /// Every seokey of the playlist in the desired order.
    pub song_seokeys: Option<Vec<String>>,
    pub from_position: Option<u32>,
    pub to_position: Option<u32>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ReorderOperation {
    Full(Vec<String>),
    Move { from: usize, to: usize },
}

impl ReorderTracksRequest {
    pub fn into_operation(self) -> AppResult<ReorderOperation> {
        match (self.song_seokeys, self.from_position, self.to_position) {
            (Some(order), None, None) => {
                if order.len() as i64 > MAX_PLAYLIST_TRACKS {
                    return Err(AppError::field("song_seokeys", "too many items"));
                }
                for key in &order {
                    seokey("song_seokeys", key)?;
                }
                Ok(ReorderOperation::Full(order))
            }
            (None, Some(from), Some(to)) => Ok(ReorderOperation::Move { from: from as usize, to: to as usize }),
            _ => Err(AppError::validation("provide either song_seokeys or both from_position and to_position")),
        }
    }
}

fn validate_name(raw: &str) -> AppResult<String> {
    let name = raw.trim();
    if name.is_empty() || name.chars().count() > 100 {
        return Err(AppError::field("name", "must be between 1 and 100 characters"));
    }
    Ok(name.to_owned())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn add_tracks_rejects_duplicates_and_bad_keys() {
        let mut req = AddTracksRequest { song_seokeys: vec!["a-song".into(), "a-song".into()], position: None };
        assert!(req.validate().is_err());
        let mut req = AddTracksRequest { song_seokeys: vec!["Bad Key".into()], position: None };
        assert!(req.validate().is_err());
        let mut req = AddTracksRequest { song_seokeys: vec![], position: None };
        assert!(req.validate().is_err());
    }

    #[test]
    fn reorder_operation_parsing() {
        let op = ReorderTracksRequest { from_position: Some(2), to_position: Some(0), ..Default::default() }
            .into_operation()
            .unwrap();
        assert_eq!(op, ReorderOperation::Move { from: 2, to: 0 });
        assert!(ReorderTracksRequest { from_position: Some(1), ..Default::default() }.into_operation().is_err());
        assert!(ReorderTracksRequest::default().into_operation().is_err());
    }

    #[test]
    fn create_playlist_trims() {
        let mut req = CreatePlaylistRequest {
            name: "  Chill  ".into(),
            description: Some("".into()),
            cover_image: None,
            is_public: false,
        };
        req.validate().unwrap();
        assert_eq!(req.name, "Chill");
        assert_eq!(req.description, None);
        let mut bad =
            CreatePlaylistRequest { name: "   ".into(), description: None, cover_image: None, is_public: false };
        assert!(bad.validate().is_err());
    }
}
