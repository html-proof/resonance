//! Preferences, onboarding and personalised-home models.

use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use utoipa::{IntoParams, ToSchema};

use super::music::{Album, Artwork, Song};
use crate::{
    error::{AppError, AppResult},
    services::recommendations::taxonomy::{Daypart, canonical_language, genre_by_id},
    utils::validation::{Validate, seokey},
};

pub const MAX_LANGUAGES: usize = 10;
pub const MAX_GENRES: usize = 19;
pub const MAX_ONBOARDING_ARTISTS: usize = 50;

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct PreferencesDto {
    /// Provider language names, most important first.
    #[schema(example = json!(["Malayalam", "Tamil"]))]
    pub languages: Vec<String>,
    /// Genre ids from `GET /onboarding/genres`.
    #[schema(example = json!(["romantic", "melodic"]))]
    pub genres: Vec<String>,
    /// Followed artists (seokeys), newest first; at most 100.
    pub favorite_artists: Vec<String>,
    pub onboarding_completed: bool,
    pub onboarding_completed_at: Option<DateTime<Utc>>,
    pub updated_at: Option<DateTime<Utc>>,
}

/// `PUT /users/me/preferences`. Omitted fields keep their value. Artists are
/// followed (added to "Your favourite artists"); unfollowing is done from the
/// library.
#[derive(Debug, Clone, Default, Deserialize, ToSchema)]
pub struct UpdatePreferencesRequest {
    pub languages: Option<Vec<String>>,
    pub genres: Option<Vec<String>>,
    /// Artist seokeys to follow.
    #[serde(default)]
    pub artist_seokeys: Vec<String>,
    /// Finish (or skip) onboarding. Never un-completes it.
    #[serde(default)]
    pub complete_onboarding: bool,
}

fn dedup(items: Vec<String>) -> Vec<String> {
    let mut out: Vec<String> = Vec::with_capacity(items.len());
    for item in items {
        if !out.contains(&item) {
            out.push(item);
        }
    }
    out
}

/// A language a client sent: the built-in spelling when known, else the
/// trimmed input when it looks like a language name. The service then checks
/// such names against the catalogue's active languages (languages the
/// catalogue sync or an operator added), so new languages need no release.
fn language_name(field: &'static str, raw: &str) -> AppResult<String> {
    let raw = raw.trim();
    if let Some(known) = canonical_language(raw) {
        return Ok(known.to_owned());
    }
    let plausible =
        !raw.is_empty() && raw.chars().count() <= 40 && raw.chars().all(|c| c.is_alphabetic() || c == ' ' || c == '-');
    if plausible {
        Ok(raw.to_owned())
    } else {
        Err(AppError::field(field, format!("'{raw}' is not an available language")))
    }
}

/// A language card at onboarding (`GET /onboarding/languages`).
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
pub struct OnboardingLanguage {
    /// Provider language name (send this back).
    #[schema(example = "Malayalam")]
    pub name: String,
    /// Name in the language's own script.
    #[schema(example = "മലയാളം")]
    pub native_name: String,
    /// A representative letter, for language cards.
    #[schema(example = "മ")]
    pub glyph: String,
    /// Card accent colour (`#RRGGBB`).
    #[schema(example = "#2EC4B6")]
    pub color: String,
}

impl From<&crate::services::recommendations::taxonomy::LanguageOption> for OnboardingLanguage {
    fn from(l: &crate::services::recommendations::taxonomy::LanguageOption) -> Self {
        Self {
            name: l.name.to_owned(),
            native_name: l.native_name.to_owned(),
            glyph: l.glyph.to_owned(),
            color: l.color.to_owned(),
        }
    }
}

impl Validate for UpdatePreferencesRequest {
    fn validate(&mut self) -> AppResult<()> {
        if let Some(languages) = self.languages.take() {
            if languages.len() > MAX_LANGUAGES {
                return Err(AppError::field("languages", format!("choose at most {MAX_LANGUAGES}")));
            }
            let names = languages.iter().map(|l| language_name("languages", l)).collect::<AppResult<Vec<_>>>()?;
            self.languages = Some(dedup(names));
        }
        if let Some(genres) = self.genres.take() {
            if genres.len() > MAX_GENRES {
                return Err(AppError::field("genres", format!("choose at most {MAX_GENRES}")));
            }
            let ids = genres
                .iter()
                .map(|g| {
                    let id = g.trim().to_ascii_lowercase();
                    genre_by_id(&id)
                        .map(|genre| genre.id.to_owned())
                        .ok_or_else(|| AppError::field("genres", format!("'{}' is not an available genre", g.trim())))
                })
                .collect::<AppResult<Vec<_>>>()?;
            self.genres = Some(dedup(ids));
        }
        if self.artist_seokeys.len() > MAX_ONBOARDING_ARTISTS {
            return Err(AppError::field("artist_seokeys", format!("choose at most {MAX_ONBOARDING_ARTISTS}")));
        }
        let artists = std::mem::take(&mut self.artist_seokeys)
            .into_iter()
            .map(|a| a.trim().to_ascii_lowercase())
            .collect::<Vec<_>>();
        for artist in &artists {
            seokey("artist_seokeys", artist)?;
        }
        self.artist_seokeys = dedup(artists);
        Ok(())
    }
}

/// An artist offered at onboarding, from the live catalogue.
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct OnboardingArtist {
    #[schema(example = "arijit-singh")]
    pub seokey: String,
    #[schema(example = "Arijit Singh")]
    pub name: String,
    pub image: Option<String>,
    /// Language the artist was found through.
    pub language: Option<String>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct OnboardingArtistPage {
    pub artists: Vec<OnboardingArtist>,
    pub page: u32,
    pub has_more: bool,
}

#[derive(Debug, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct OnboardingArtistsQuery {
    /// Comma separated languages (defaults to your preferences, then the server default).
    pub languages: Option<String>,
    /// Search artists by name instead of browsing popular ones.
    pub q: Option<String>,
    /// 1-10, default 1. Later pages "discover more" artists.
    pub page: Option<u32>,
    /// 1-60, default 30.
    pub limit: Option<u32>,
}

impl Validate for OnboardingArtistsQuery {
    fn validate(&mut self) -> AppResult<()> {
        if let Some(raw) = self.languages.take() {
            let mut languages = Vec::new();
            for part in raw.split(',').map(str::trim).filter(|p| !p.is_empty()).take(MAX_LANGUAGES) {
                let language = language_name("languages", part)?;
                if !languages.contains(&language) {
                    languages.push(language);
                }
            }
            self.languages = (!languages.is_empty()).then(|| languages.join(","));
        }
        self.q = match self.q.take().map(|q| q.trim().to_owned()).filter(|q| !q.is_empty()) {
            Some(q) => Some(crate::utils::validation::sanitize_search_query(&q)?),
            None => None,
        };
        let page = self.page.unwrap_or(1);
        if !(1..=10).contains(&page) {
            return Err(AppError::field("page", "must be between 1 and 10"));
        }
        self.page = Some(page);
        let limit = self.limit.unwrap_or(30);
        if !(1..=60).contains(&limit) {
            return Err(AppError::field("limit", "must be between 1 and 60"));
        }
        self.limit = Some(limit);
        Ok(())
    }
}

// --- personalised home ------------------------------------------------------------

#[derive(Debug, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct HomeQuery {
    /// The device's offset from UTC in minutes (e.g. 330 for IST), for
    /// time-of-day picks. Remembered for time-of-day learning.
    pub utc_offset_minutes: Option<i16>,
    /// Rebuild now instead of using the cached home (rate limited).
    #[serde(default)]
    pub refresh: bool,
}

impl Validate for HomeQuery {
    fn validate(&mut self) -> AppResult<()> {
        if let Some(offset) = self.utc_offset_minutes
            && !(-720..=840).contains(&offset)
        {
            return Err(AppError::field("utc_offset_minutes", "must be between -720 and 840"));
        }
        Ok(())
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum SectionKind {
    /// `songs` is filled.
    Songs,
    /// `artists` is filled.
    Artists,
    /// `albums` is filled.
    Albums,
    /// `mixes` is filled.
    Mixes,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct RecommendedSong {
    pub song: Song,
    /// Why it was picked, e.g. "Because you like Arijit Singh".
    pub reason: String,
    pub score: f64,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct RecommendedArtist {
    pub seokey: String,
    pub name: String,
    pub artwork: Artwork,
    pub reason: String,
}

/// A personalised playlist ("Daily Mix").
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct Mix {
    #[schema(example = "daily-mix-1")]
    pub id: String,
    pub title: String,
    pub subtitle: String,
    pub artwork: Artwork,
    pub songs: Vec<Song>,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct HomeSection {
    /// Stable id, also the playback context id (`recommendation`) of plays
    /// started from it, e.g. `made-for-you`, `trending-malayalam`.
    pub id: String,
    pub kind: SectionKind,
    pub title: String,
    pub subtitle: Option<String>,
    #[serde(default)]
    pub songs: Vec<RecommendedSong>,
    #[serde(default)]
    pub artists: Vec<RecommendedArtist>,
    #[serde(default)]
    pub albums: Vec<Album>,
    #[serde(default)]
    pub mixes: Vec<Mix>,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct TasteSummary {
    pub top_artists: Vec<String>,
    pub top_genres: Vec<String>,
    pub top_languages: Vec<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct PersonalHome {
    pub generated_at: DateTime<Utc>,
    pub daypart: Daypart,
    /// Languages the home was built for.
    pub languages: Vec<String>,
    /// True while nothing has been learned yet (popular music fills in).
    pub cold_start: bool,
    pub taste: TasteSummary,
    pub sections: Vec<HomeSection>,
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum FeedbackAction {
    /// "Not interested": never recommend this song again.
    Dislike,
    /// Undo a dislike.
    Undislike,
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct FeedbackRequest {
    pub song_seokey: String,
    pub action: FeedbackAction,
}

impl Validate for FeedbackRequest {
    fn validate(&mut self) -> AppResult<()> {
        self.song_seokey = self.song_seokey.trim().to_ascii_lowercase();
        seokey("song_seokey", &self.song_seokey)
    }
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct RecommendationHistoryEntry {
    pub song_seokey: String,
    pub song: Option<Song>,
    pub section: String,
    pub reason: String,
    pub score: f64,
    pub impressions: i32,
    /// `shown`, `played`, `skipped`, `completed`, `liked` or `dismissed`.
    pub status: String,
    pub generated_at: DateTime<Utc>,
    pub interacted_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct TasteEntry {
    pub key: String,
    pub label: String,
    /// Decayed affinity; negative means "less of this".
    pub score: f64,
}

/// What the recommender has learned, for transparency.
#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct TasteProfileDto {
    pub artists: Vec<TasteEntry>,
    pub genres: Vec<TasteEntry>,
    pub languages: Vec<TasteEntry>,
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn preferences_are_canonicalised() {
        let mut req = UpdatePreferencesRequest {
            languages: Some(vec!["malayalam".into(), " Tamil".into(), "MALAYALAM".into()]),
            genres: Some(vec!["Romantic".into(), "lofi".into()]),
            artist_seokeys: vec!["Arijit-Singh".into(), "arijit-singh".into()],
            complete_onboarding: true,
        };
        req.validate().unwrap();
        assert_eq!(req.languages.unwrap(), vec!["Malayalam", "Tamil"]);
        assert_eq!(req.genres.unwrap(), vec!["romantic", "lofi"]);
        assert_eq!(req.artist_seokeys, vec!["arijit-singh"]);
    }

    #[test]
    fn unknown_values_are_rejected() {
        // A plausible name passes here; the service then checks it against
        // the catalogue (tests/personalization.rs covers "Klingon").
        let mut bad_language =
            UpdatePreferencesRequest { languages: Some(vec!["<script>".into()]), ..Default::default() };
        assert!(bad_language.validate().is_err());
        let mut long_language =
            UpdatePreferencesRequest { languages: Some(vec!["a".repeat(41)]), ..Default::default() };
        assert!(long_language.validate().is_err());
        let mut bad_genre = UpdatePreferencesRequest { genres: Some(vec!["polka-metal".into()]), ..Default::default() };
        assert!(bad_genre.validate().is_err());
        let mut bad_artist = UpdatePreferencesRequest { artist_seokeys: vec!["../etc".into()], ..Default::default() };
        assert!(bad_artist.validate().is_err());
        let mut too_many = UpdatePreferencesRequest {
            artist_seokeys: (0..=MAX_ONBOARDING_ARTISTS).map(|i| format!("a{i}")).collect(),
            ..Default::default()
        };
        assert!(too_many.validate().is_err());
    }

    #[test]
    fn artist_query_validation() {
        let mut q =
            OnboardingArtistsQuery { languages: Some("tamil, ,Hindi,tamil".into()), q: None, page: None, limit: None };
        q.validate().unwrap();
        assert_eq!(q.languages.as_deref(), Some("Tamil,Hindi"));
        assert_eq!((q.page, q.limit), (Some(1), Some(30)));
        let mut bad = OnboardingArtistsQuery { languages: None, q: None, page: Some(11), limit: None };
        assert!(bad.validate().is_err());
    }
}
