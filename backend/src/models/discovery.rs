//! Server-driven discovery: languages, artists, genres and trending tracks
//! served from the server-owned catalogue (`catalog_*` tables).
//!
//! Clients render whatever these endpoints return. Nothing here is a fixed
//! list: a language, artist or genre added to the catalogue (by the sync job or
//! an operator) appears in every client without an app release.

use serde::{Deserialize, Serialize};
use utoipa::{IntoParams, ToSchema};

use super::music::{Artwork, Song};
use crate::{
    error::{AppError, AppResult},
    services::catalog_normalize::slugify,
    utils::validation::{MAX_QUERY_LEN, Validate, sanitize_search_query},
};

/// Most ids accepted in one comma separated filter.
pub const MAX_FILTER_IDS: usize = 20;

/// A catalogue language with music available.
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct DiscoveryLanguage {
    /// Language id: the provider's spelling, which is also the value stored in
    /// music preferences and accepted by the `language` parameter of the
    /// `/music/*` endpoints. Filters accept it or the slug.
    #[schema(example = "Malayalam")]
    pub id: String,
    /// URL-safe form of the id.
    #[schema(example = "malayalam")]
    pub slug: String,
    #[schema(example = "Malayalam")]
    pub name: String,
    /// Name in the language's own script, when an operator has set one.
    pub native_name: Option<String>,
    /// Operator artwork, or the artwork of the language's most popular track.
    pub image_url: Option<String>,
    /// Tracks currently available in the catalogue.
    #[schema(example = 12000)]
    pub available_tracks: u32,
    #[schema(example = 340)]
    pub available_artists: u32,
}

/// Id and display name of a language or genre attached to an artist. Language
/// ids are provider spellings, genre ids are slugs, as in the list endpoints.
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
pub struct LabelRef {
    pub id: String,
    pub name: String,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct DiscoveryArtist {
    /// Artist seokey; also the id for `/music/artists/{seokey}`.
    #[schema(example = "jack-harlow")]
    pub id: String,
    #[schema(example = "Jack Harlow")]
    pub name: String,
    /// Empty when the provider has no artwork; clients show a placeholder.
    pub artwork: Artwork,
    /// Languages the artist has tracks in, most tracks first.
    pub languages: Vec<LabelRef>,
    pub genres: Vec<LabelRef>,
    /// Relative popularity (log scale, higher is more popular).
    pub popularity: f64,
    /// Songs available from this artist (the provider's count when known).
    pub available_songs: u32,
    /// The artist has tracks in a current trending list.
    pub is_trending: bool,
    pub provider_url: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct DiscoveryGenre {
    #[schema(example = "hip-hop")]
    pub id: String,
    #[schema(example = "Hip Hop")]
    pub name: String,
    /// Tracks in this genre (within the requested languages, if any).
    pub available_tracks: u32,
    /// Artwork of the genre's most popular track.
    pub image_url: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct DiscoverySearchResults {
    /// The normalised query.
    pub query: String,
    pub artists: Vec<DiscoveryArtist>,
    pub tracks: Vec<Song>,
}

/// Parses a comma separated id filter (`malayalam,tamil`). Provider spellings
/// (`Malayalam`, `Old Hindi`) are accepted and mapped to their slug.
pub fn parse_id_list(field: &str, raw: Option<&str>) -> AppResult<Vec<String>> {
    let Some(raw) = raw else { return Ok(Vec::new()) };
    let mut ids: Vec<String> = Vec::new();
    for part in raw.split(',').map(str::trim).filter(|p| !p.is_empty()) {
        let id = slugify(part, 60).ok_or_else(|| AppError::field(field, format!("'{part}' is not a valid id")))?;
        if !ids.contains(&id) {
            ids.push(id);
        }
    }
    if ids.len() > MAX_FILTER_IDS {
        return Err(AppError::field(field, format!("at most {MAX_FILTER_IDS} ids are allowed")));
    }
    Ok(ids)
}

fn optional_query(raw: Option<String>) -> AppResult<Option<String>> {
    match raw.map(|q| q.trim().to_owned()).filter(|q| !q.is_empty()) {
        None => Ok(None),
        Some(q) if q.chars().count() > MAX_QUERY_LEN => {
            Err(AppError::field("q", format!("must be at most {MAX_QUERY_LEN} characters")))
        }
        Some(q) => Ok(Some(q)),
    }
}

#[derive(Debug, Clone, Default, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct ArtistsQuery {
    /// Comma separated language ids, e.g. `malayalam,tamil`. Artists with tracks in any of them.
    pub languages: Option<String>,
    /// Comma separated genre ids, e.g. `pop,hip-hop`.
    pub genres: Option<String>,
    /// Filter by name.
    pub q: Option<String>,
    /// Only artists with currently trending tracks.
    pub trending: Option<bool>,
    /// Comma separated artist ids to leave out (e.g. ones already shown).
    pub exclude: Option<String>,
    /// 1-based page number (default 1).
    pub page: Option<u32>,
    /// Artists per page (1-100, default 30).
    pub per_page: Option<u32>,
}

/// Validated artist filter.
#[derive(Debug, Clone, Default, PartialEq, Eq, Hash)]
pub struct ArtistFilter {
    pub languages: Vec<String>,
    pub genres: Vec<String>,
    pub query: Option<String>,
    pub trending_only: bool,
    pub exclude: Vec<String>,
}

impl ArtistsQuery {
    pub fn into_filter(self) -> AppResult<(ArtistFilter, crate::utils::PageRequest)> {
        let page =
            crate::utils::Pagination { page: self.page, per_page: Some(self.per_page.unwrap_or(30)) }.resolve()?;
        let mut exclude = Vec::new();
        for key in self.exclude.as_deref().unwrap_or_default().split(',').map(str::trim).filter(|k| !k.is_empty()) {
            crate::utils::validation::seokey("exclude", key)?;
            exclude.push(key.to_owned());
        }
        if exclude.len() > 200 {
            return Err(AppError::field("exclude", "at most 200 ids are allowed"));
        }
        let filter = ArtistFilter {
            languages: parse_id_list("languages", self.languages.as_deref())?,
            genres: parse_id_list("genres", self.genres.as_deref())?,
            query: optional_query(self.q)?,
            trending_only: self.trending.unwrap_or(false),
            exclude,
        };
        Ok((filter, page))
    }
}

impl Validate for ArtistsQuery {
    fn validate(&mut self) -> AppResult<()> {
        // The checks live in `into_filter`; run them here so bad input is a
        // 400 before the handler starts.
        self.clone().into_filter().map(|_| ())
    }
}

#[derive(Debug, Default, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct LanguagesFilterQuery {
    /// Comma separated language ids; omit for every language.
    pub languages: Option<String>,
    /// Maximum items (1-100, default 50).
    pub limit: Option<u32>,
}

impl Validate for LanguagesFilterQuery {
    fn validate(&mut self) -> AppResult<()> {
        let limit = self.limit.unwrap_or(50);
        if !(1..=100).contains(&limit) {
            return Err(AppError::field("limit", "must be between 1 and 100"));
        }
        self.limit = Some(limit);
        parse_id_list("languages", self.languages.as_deref())?;
        Ok(())
    }
}

#[derive(Debug, Clone, Copy, Default, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "lowercase")]
pub enum DiscoverySearchType {
    #[default]
    All,
    Artists,
    Tracks,
}

#[derive(Debug, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct DiscoverySearchQuery {
    /// Search text (accents are folded).
    pub q: String,
    /// `all` (default), `artists` or `tracks`.
    #[serde(rename = "type", default)]
    #[param(inline)]
    pub kind: DiscoverySearchType,
    /// Comma separated language ids to search within.
    pub languages: Option<String>,
    /// Results per type (1-50, default 20).
    pub limit: Option<u32>,
}

impl Validate for DiscoverySearchQuery {
    fn validate(&mut self) -> AppResult<()> {
        self.q = sanitize_search_query(&self.q)?;
        let limit = self.limit.unwrap_or(20);
        if !(1..=50).contains(&limit) {
            return Err(AppError::field("limit", "must be between 1 and 50"));
        }
        self.limit = Some(limit);
        parse_id_list("languages", self.languages.as_deref())?;
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn id_lists_accept_slugs_and_provider_names() {
        assert_eq!(
            parse_id_list("languages", Some("malayalam, Tamil ,Old Hindi,tamil")).unwrap(),
            vec!["malayalam", "tamil", "old-hindi"]
        );
        assert!(parse_id_list("languages", None).unwrap().is_empty());
        assert!(parse_id_list("languages", Some("!!!")).is_err());
        let many = (0..21).map(|i| format!("l{i}")).collect::<Vec<_>>().join(",");
        assert!(parse_id_list("languages", Some(&many)).is_err());
    }

    #[test]
    fn artist_query_validates() {
        let (filter, page) = ArtistsQuery {
            languages: Some("ml,ta".into()),
            q: Some("  rahman ".into()),
            exclude: Some("a-r-rahman".into()),
            ..Default::default()
        }
        .into_filter()
        .unwrap();
        assert_eq!(filter.languages, vec!["ml", "ta"]);
        assert_eq!(filter.query.as_deref(), Some("rahman"));
        assert_eq!(page.per_page, 30);
        assert!(ArtistsQuery { exclude: Some("Not A Key".into()), ..Default::default() }.into_filter().is_err());
        assert!(ArtistsQuery { per_page: Some(500), ..Default::default() }.into_filter().is_err());
    }
}
