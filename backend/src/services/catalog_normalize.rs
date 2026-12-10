//! Normalisation of provider metadata into catalogue records.
//!
//! Provider metadata is inconsistent: language names vary in case, genres come
//! as free text (`"Rap/Hip Hop"`, `"Indian Pop"`), popularity is a display
//! bucket (`"9M+"`) and release dates may be missing. Everything the catalogue
//! stores goes through these functions so ids are stable across syncs.

use chrono::NaiveDate;

use crate::utils::validation::validate_language;

pub const MAX_GENRE_LEN: usize = 60;

/// Provider "languages" that are not languages and must not become catalogue
/// entries.
const PLACEHOLDER_LANGUAGES: &[&str] = &["unknown", "others", "other", "various", "na", "n a", "none", "misc"];

/// Lower-case ASCII slug (`"Old Hindi"` -> `"old-hindi"`). `None` when nothing
/// usable remains or the result exceeds `max_len`.
pub fn slugify(value: &str, max_len: usize) -> Option<String> {
    let mut slug = String::with_capacity(value.len());
    let mut dash = false;
    for c in value.chars() {
        if c.is_ascii_alphanumeric() {
            slug.push(c.to_ascii_lowercase());
            dash = false;
        } else if !slug.is_empty() && !dash {
            slug.push('-');
            dash = true;
        }
    }
    while slug.ends_with('-') {
        slug.pop();
    }
    (!slug.is_empty() && slug.len() <= max_len).then_some(slug)
}

fn collapse_whitespace(value: &str) -> String {
    value.split_whitespace().collect::<Vec<_>>().join(" ")
}

fn title_case_word(word: &str) -> String {
    let mut chars = word.chars();
    match chars.next() {
        Some(first) => first.to_ascii_uppercase().to_string() + &chars.as_str().to_ascii_lowercase(),
        None => String::new(),
    }
}

/// A normalised provider language.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LanguageKey {
    /// Stable slug, e.g. `malayalam`.
    pub id: String,
    /// Display name, e.g. `Malayalam`.
    pub name: String,
    /// Spelling as received from the provider (its filters are case-sensitive).
    pub provider_name: String,
}

/// Normalises a provider language. Returns `None` for blanks, placeholders and
/// names the provider could not accept back as a filter.
pub fn normalize_language(raw: &str) -> Option<LanguageKey> {
    let provider_name = collapse_whitespace(raw);
    if validate_language(&provider_name).is_err() {
        return None;
    }
    let lower = provider_name.to_ascii_lowercase();
    if PLACEHOLDER_LANGUAGES.contains(&lower.as_str()) {
        return None;
    }
    let name = provider_name.split(' ').map(title_case_word).collect::<Vec<_>>().join(" ");
    let id = slugify(&provider_name, 50)?;
    Some(LanguageKey { id, name, provider_name })
}

/// A normalised genre.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct GenreKey {
    pub id: String,
    pub name: String,
}

/// Splits provider genre strings into distinct genres. `"Rap/Hip Hop"` yields
/// `Rap` and `Hip Hop`; the original capitalisation of the first occurrence is
/// kept for display (`EDM`, `R&B`).
pub fn normalize_genres<S: AsRef<str>>(raw: &[S]) -> Vec<GenreKey> {
    let mut out: Vec<GenreKey> = Vec::new();
    for value in raw {
        for part in value.as_ref().split([',', '/', '|', ';']) {
            let name = collapse_whitespace(part);
            if name.is_empty() || name.chars().count() > MAX_GENRE_LEN || !name.chars().any(char::is_alphabetic) {
                continue;
            }
            let Some(id) = genre_slug(&name) else { continue };
            if !out.iter().any(|g| g.id == id) {
                out.push(GenreKey { id, name });
            }
        }
    }
    out
}

/// Genre slug. An ampersand between letters reads as "n" (`R&B` -> `rnb`,
/// `Drum&Bass` -> `drumnbass`); a spaced one as "and".
pub fn genre_slug(name: &str) -> Option<String> {
    let chars: Vec<char> = name.chars().collect();
    let mut spelled = String::with_capacity(name.len());
    for (i, &c) in chars.iter().enumerate() {
        if c == '&' {
            let tight =
                i > 0 && chars[i - 1].is_alphanumeric() && chars.get(i + 1).is_some_and(|next| next.is_alphanumeric());
            spelled.push_str(if tight { "n" } else { " and " });
        } else {
            spelled.push(c);
        }
    }
    slugify(&spelled, MAX_GENRE_LEN)
}

/// Estimates plays from the provider's display bucket: `"9M+"` -> 9,000,000,
/// `"<100K"` -> 50,000, `"1.2M"` -> 1,200,000, `"5300"` -> 5,300.
pub fn play_count_estimate(bucket: &str) -> Option<f64> {
    let trimmed = bucket.trim();
    let below = trimmed.starts_with('<');
    let core = trimmed.trim_start_matches('<').trim_end_matches('+').trim().replace(',', "");
    if core.is_empty() {
        return None;
    }
    let (number, multiplier) = match core.chars().last()?.to_ascii_uppercase() {
        'K' => (&core[..core.len() - 1], 1e3),
        'M' => (&core[..core.len() - 1], 1e6),
        'B' => (&core[..core.len() - 1], 1e9),
        _ => (core.as_str(), 1.0),
    };
    let value = number.trim().parse::<f64>().ok()? * multiplier;
    if !value.is_finite() || value < 0.0 {
        return None;
    }
    Some(if below { value / 2.0 } else { value })
}

/// Popularity of a track on a log scale (roughly 0-10): plays dominate,
/// favourites add a smaller share.
pub fn track_popularity(play_bucket: Option<&str>, favorite_count: Option<u64>) -> f64 {
    let plays = play_bucket.and_then(play_count_estimate).unwrap_or(0.0);
    let favorites = favorite_count.unwrap_or(0) as f64;
    (plays + 1.0).log10() + 0.5 * (favorites + 1.0).log10()
}

/// Parses `YYYY-MM-DD`, `YYYY-MM` or `YYYY` release dates.
pub fn parse_release_date(raw: &str) -> Option<NaiveDate> {
    let raw = raw.trim();
    if let Ok(date) = NaiveDate::parse_from_str(raw, "%Y-%m-%d") {
        return Some(date);
    }
    if let Ok(date) = NaiveDate::parse_from_str(&format!("{raw}-01"), "%Y-%m-%d") {
        return Some(date);
    }
    if raw.len() == 4
        && let Ok(year) = raw.parse::<i32>()
    {
        return NaiveDate::from_ymd_opt(year, 1, 1);
    }
    None
}

/// Whether a provider "artist" is really several people credited together.
/// The provider keeps songwriter groups as their own artist records, named
/// with bare commas ("liz rose,taylor swift"). Real names put a space after
/// a comma ("Tyler, The Creator", "Earth, Wind & Fire").
pub fn is_combined_credit(name: &str) -> bool {
    let name = name.trim();
    name.char_indices().any(|(i, c)| c == ',' && name[i + 1..].chars().next().is_some_and(|n| !n.is_whitespace()))
}

/// Escapes `%`, `_` and `\` for a SQL `LIKE` pattern and lower-cases it.
pub fn like_pattern(query: &str) -> String {
    let mut escaped = String::with_capacity(query.len() + 2);
    escaped.push('%');
    for c in query.trim().to_lowercase().chars() {
        if matches!(c, '%' | '_' | '\\') {
            escaped.push('\\');
        }
        escaped.push(c);
    }
    escaped.push('%');
    escaped
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn slugs() {
        assert_eq!(slugify("Old Hindi", 50).as_deref(), Some("old-hindi"));
        assert_eq!(slugify("  Rap / Hip-Hop!! ", 50).as_deref(), Some("rap-hip-hop"));
        assert_eq!(slugify("R&B", 50).as_deref(), Some("r-b"));
        assert_eq!(slugify("---", 50), None);
        assert_eq!(slugify("abcdef", 3), None);
    }

    #[test]
    fn languages_are_normalised() {
        let key = normalize_language("  malayalam ").unwrap();
        assert_eq!(
            key,
            LanguageKey { id: "malayalam".into(), name: "Malayalam".into(), provider_name: "malayalam".into() }
        );
        assert_eq!(normalize_language("Old  Hindi").unwrap().name, "Old Hindi");
        assert_eq!(normalize_language("ENGLISH").unwrap().id, "english");
        assert!(normalize_language("Unknown").is_none());
        assert!(normalize_language("Others").is_none());
        assert!(normalize_language("").is_none());
        assert!(normalize_language("Hindi2").is_none());
    }

    #[test]
    fn genres_are_split_and_deduplicated() {
        let genres = normalize_genres(&["Rap/Hip Hop", "Hip Hop", "EDM, Indian Pop", " ", "123"]);
        let ids: Vec<&str> = genres.iter().map(|g| g.id.as_str()).collect();
        assert_eq!(ids, vec!["rap", "hip-hop", "edm", "indian-pop"]);
        assert_eq!(genres[2].name, "EDM");
        assert_eq!(genre_slug("R&B").as_deref(), Some("rnb"));
        assert_eq!(genre_slug("Rock & Roll").as_deref(), Some("rock-and-roll"));
        assert_eq!(genre_slug("Ghazal/Sufi"), slugify("ghazal sufi", 60));
    }

    #[test]
    fn play_buckets() {
        assert_eq!(play_count_estimate("9M+"), Some(9e6));
        assert_eq!(play_count_estimate("<100K"), Some(5e4));
        assert_eq!(play_count_estimate("1.2m"), Some(1.2e6));
        assert_eq!(play_count_estimate("5,300"), Some(5300.0));
        assert_eq!(play_count_estimate(""), None);
        assert_eq!(play_count_estimate("lots"), None);
    }

    #[test]
    fn popularity_orders_buckets() {
        let big = track_popularity(Some("9M+"), Some(10_000));
        let small = track_popularity(Some("<100K"), Some(5));
        assert!(big > small);
        assert_eq!(track_popularity(None, None), 0.0);
    }

    #[test]
    fn release_dates() {
        assert_eq!(parse_release_date("2025-05-27"), NaiveDate::from_ymd_opt(2025, 5, 27));
        assert_eq!(parse_release_date("2025-05"), NaiveDate::from_ymd_opt(2025, 5, 1));
        assert_eq!(parse_release_date("2025"), NaiveDate::from_ymd_opt(2025, 1, 1));
        assert_eq!(parse_release_date("soon"), None);
    }

    #[test]
    fn combined_credits() {
        assert!(is_combined_credit("liz rose,taylor swift"));
        assert!(is_combined_credit("angelo,robert ellis orrall,taylor swift"));
        assert!(!is_combined_credit("Tyler, The Creator"));
        assert!(!is_combined_credit("Earth, Wind & Fire"));
        assert!(!is_combined_credit("Taylor Swift"));
        assert!(!is_combined_credit("Trailing,"));
    }

    #[test]
    fn like_patterns_escape_wildcards() {
        assert_eq!(like_pattern(" A.R. Rahman "), "%a.r. rahman%");
        assert_eq!(like_pattern("100%_x"), "%100\\%\\_x%");
    }
}
