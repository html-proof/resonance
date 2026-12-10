use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::ToSchema;
use uuid::Uuid;

use super::playback::Quality;
use crate::{
    error::{AppError, AppResult},
    utils::validation::{Validate, optional_image_url, optional_text, validate_language, validate_username},
};

/// Row of `users`. Never serialised directly.
#[derive(Debug, Clone, FromRow)]
pub struct UserRecord {
    pub id: Uuid,
    pub email: String,
    pub username: String,
    /// Permanent Firebase identity; `None` only for accounts created before
    /// Google sign-in that have not signed in since.
    pub firebase_uid: Option<String>,
    pub is_active: bool,
    pub created_at: DateTime<Utc>,
}

/// Joined `users` + `user_profiles` + `user_preferences` row.
#[derive(Debug, Clone, FromRow)]
pub struct UserProfileRecord {
    pub id: Uuid,
    pub email: String,
    pub username: String,
    pub is_active: bool,
    pub created_at: DateTime<Utc>,
    pub last_login_at: Option<DateTime<Utc>>,
    pub display_name: Option<String>,
    pub bio: Option<String>,
    pub avatar_url: Option<String>,
    pub country: Option<String>,
    pub onboarding_completed: bool,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct UserDto {
    /// Resonance account id. Stable: it is bound to the Firebase UID.
    pub id: Uuid,
    #[schema(example = "listener@example.com")]
    pub email: String,
    #[schema(example = "listener")]
    pub username: String,
    pub display_name: Option<String>,
    pub bio: Option<String>,
    pub avatar_url: Option<String>,
    /// ISO 3166-1 alpha-2 country code.
    pub country: Option<String>,
    /// False until the first-run onboarding is finished or skipped.
    pub onboarding_completed: bool,
    pub created_at: DateTime<Utc>,
    pub last_login_at: Option<DateTime<Utc>>,
}

impl From<UserProfileRecord> for UserDto {
    fn from(r: UserProfileRecord) -> Self {
        Self {
            id: r.id,
            email: r.email,
            username: r.username,
            display_name: r.display_name,
            bio: r.bio,
            avatar_url: r.avatar_url,
            country: r.country,
            onboarding_completed: r.onboarding_completed,
            created_at: r.created_at,
            last_login_at: r.last_login_at,
        }
    }
}

#[derive(Debug, Clone, Default, Deserialize, ToSchema)]
pub struct UpdateProfileRequest {
    pub username: Option<String>,
    /// Empty string clears the value.
    pub display_name: Option<String>,
    pub bio: Option<String>,
    pub avatar_url: Option<String>,
    pub country: Option<String>,
}

/// Validated profile changes. `Some(None)` clears a nullable column.
#[derive(Debug, Clone, Default)]
pub struct ProfileChanges {
    pub username: Option<String>,
    pub display_name: Option<Option<String>>,
    pub bio: Option<Option<String>>,
    pub avatar_url: Option<Option<String>>,
    pub country: Option<Option<String>>,
}

impl UpdateProfileRequest {
    pub fn into_changes(self) -> AppResult<ProfileChanges> {
        let username =
            self.username.map(|u| validate_username(&u).map_err(|e| AppError::field("username", e))).transpose()?;
        let display_name = self.display_name.map(|v| optional_text("display_name", Some(v), 64)).transpose()?;
        let bio = self.bio.map(|v| optional_text("bio", Some(v), 300)).transpose()?;
        let avatar_url = self.avatar_url.map(|v| optional_image_url("avatar_url", Some(v))).transpose()?;
        let country = self
            .country
            .map(|v| {
                let v = v.trim().to_ascii_uppercase();
                if v.is_empty() {
                    Ok(None)
                } else if v.len() == 2 && v.chars().all(|c| c.is_ascii_uppercase()) {
                    Ok(Some(v))
                } else {
                    Err(AppError::field("country", "must be an ISO 3166-1 alpha-2 code"))
                }
            })
            .transpose()?;
        let changes = ProfileChanges { username, display_name, bio, avatar_url, country };
        if changes.username.is_none()
            && changes.display_name.is_none()
            && changes.bio.is_none()
            && changes.avatar_url.is_none()
            && changes.country.is_none()
        {
            return Err(AppError::validation("at least one field must be provided"));
        }
        Ok(changes)
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
pub struct UserSettings {
    pub audio_quality: Quality,
    #[schema(example = "English")]
    pub preferred_language: String,
    pub explicit_content: bool,
    pub autoplay: bool,
    #[schema(minimum = 0, maximum = 12)]
    pub crossfade_seconds: i32,
}

/// Raw `user_settings` row.
#[derive(Debug, Clone, FromRow)]
pub struct UserSettingsRecord {
    pub audio_quality: String,
    pub preferred_language: String,
    pub explicit_content: bool,
    pub autoplay: bool,
    pub crossfade_seconds: i32,
}

impl From<UserSettingsRecord> for UserSettings {
    fn from(r: UserSettingsRecord) -> Self {
        Self {
            audio_quality: r.audio_quality.parse().unwrap_or_default(),
            preferred_language: r.preferred_language,
            explicit_content: r.explicit_content,
            autoplay: r.autoplay,
            crossfade_seconds: r.crossfade_seconds,
        }
    }
}

impl Default for UserSettings {
    fn default() -> Self {
        Self {
            audio_quality: Quality::Auto,
            preferred_language: "English".into(),
            explicit_content: true,
            autoplay: true,
            crossfade_seconds: 0,
        }
    }
}

impl Validate for UserSettings {
    fn validate(&mut self) -> AppResult<()> {
        self.preferred_language = self.preferred_language.trim().to_owned();
        validate_language(&self.preferred_language).map_err(|e| AppError::field("preferred_language", e))?;
        if !(0..=12).contains(&self.crossfade_seconds) {
            return Err(AppError::field("crossfade_seconds", "must be between 0 and 12"));
        }
        Ok(())
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, ToSchema, PartialEq, Eq, Default)]
#[serde(rename_all = "lowercase")]
pub enum Platform {
    Web,
    Android,
    Ios,
    #[default]
    Other,
}

impl Platform {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Web => "web",
            Self::Android => "android",
            Self::Ios => "ios",
            Self::Other => "other",
        }
    }
}

#[derive(Debug, Clone, Serialize, ToSchema, FromRow)]
pub struct DeviceDto {
    pub id: Uuid,
    pub device_name: String,
    pub platform: String,
    pub created_at: DateTime<Utc>,
    pub last_seen_at: DateTime<Utc>,
    /// True for the device that made this request.
    #[sqlx(default)]
    pub current: bool,
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn profile_changes_validate_fields() {
        let req =
            UpdateProfileRequest { country: Some("au".into()), display_name: Some("".into()), ..Default::default() };
        let changes = req.into_changes().unwrap();
        assert_eq!(changes.country, Some(Some("AU".into())));
        assert_eq!(changes.display_name, Some(None));

        let bad = UpdateProfileRequest { country: Some("Australia".into()), ..Default::default() };
        assert!(bad.into_changes().is_err());
        assert!(UpdateProfileRequest::default().into_changes().is_err());
    }

    #[test]
    fn settings_validation() {
        let mut s = UserSettings { crossfade_seconds: 13, ..Default::default() };
        assert!(s.validate().is_err());
        let mut s = UserSettings { preferred_language: " Hindi ".into(), ..Default::default() };
        s.validate().unwrap();
        assert_eq!(s.preferred_language, "Hindi");
    }
}
