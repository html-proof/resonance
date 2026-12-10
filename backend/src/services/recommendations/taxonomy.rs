//! Languages and genres offered at onboarding, and the mapping from the
//! provider's free-text genres to them.
//!
//! Languages are the ones the catalogue provider serves (its `language`
//! parameter is case-sensitive). Genres are a fixed taxonomy: provider genre
//! strings such as "Bollywood" or "Hip Hop" are folded into it so that taste
//! learned from plays lines up with the genres people pick.

use serde::{Deserialize, Serialize};
use utoipa::ToSchema;

#[derive(Debug, Clone, Copy, Serialize, ToSchema, PartialEq, Eq)]
pub struct LanguageOption {
    /// Provider language name (send this back).
    #[schema(example = "Malayalam")]
    pub name: &'static str,
    /// Name in the language's own script.
    #[schema(example = "മലയാളം")]
    pub native_name: &'static str,
    /// A representative letter, for language cards.
    #[schema(example = "മ")]
    pub glyph: &'static str,
    /// Card accent colour (`#RRGGBB`).
    #[schema(example = "#2EC4B6")]
    pub color: &'static str,
}

const fn lang(
    name: &'static str,
    native_name: &'static str,
    glyph: &'static str,
    color: &'static str,
) -> LanguageOption {
    LanguageOption { name, native_name, glyph, color }
}

pub const LANGUAGES: &[LanguageOption] = &[
    lang("Hindi", "हिन्दी", "अ", "#FF6B6B"),
    lang("English", "English", "A", "#4D96FF"),
    lang("Malayalam", "മലയാളം", "മ", "#2EC4B6"),
    lang("Tamil", "தமிழ்", "த", "#FF9F1C"),
    lang("Telugu", "తెలుగు", "త", "#E056FD"),
    lang("Kannada", "ಕನ್ನಡ", "ಕ", "#F9C80E"),
    lang("Punjabi", "ਪੰਜਾਬੀ", "ਪ", "#43AA8B"),
    lang("Bengali", "বাংলা", "ব", "#F3722C"),
    lang("Marathi", "मराठी", "म", "#90BE6D"),
    lang("Gujarati", "ગુજરાતી", "ગ", "#577590"),
    lang("Bhojpuri", "भोजपुरी", "भ", "#F94144"),
    lang("Haryanvi", "हरियाणवी", "ह", "#9B5DE5"),
    lang("Rajasthani", "राजस्थानी", "र", "#F15BB5"),
    lang("Odia", "ଓଡ଼ିଆ", "ଓ", "#00BBF9"),
    lang("Assamese", "অসমীয়া", "অ", "#00F5D4"),
];

/// Canonical provider spelling of a language, matched case-insensitively.
pub fn canonical_language(raw: &str) -> Option<&'static str> {
    let raw = raw.trim();
    LANGUAGES.iter().find(|l| l.name.eq_ignore_ascii_case(raw)).map(|l| l.name)
}

#[derive(Debug, Clone, Copy, Serialize, ToSchema, PartialEq, Eq)]
pub struct GenreOption {
    #[schema(example = "romantic")]
    pub id: &'static str,
    #[schema(example = "Romantic")]
    pub label: &'static str,
    #[schema(example = "Love songs and ballads")]
    pub description: &'static str,
    /// Card accent colour (`#RRGGBB`).
    pub color: &'static str,
    /// Query sent to catalogue search, followed by a language.
    #[serde(skip)]
    pub search_term: &'static str,
    /// Words in provider genre strings that map to this genre.
    #[serde(skip)]
    pub keywords: &'static [&'static str],
}

const fn genre(
    id: &'static str,
    label: &'static str,
    description: &'static str,
    color: &'static str,
    search_term: &'static str,
    keywords: &'static [&'static str],
) -> GenreOption {
    GenreOption { id, label, description, color, search_term, keywords }
}

pub const GENRES: &[GenreOption] = &[
    genre(
        "romantic",
        "Romantic",
        "Love songs and ballads",
        "#FF4D6D",
        "romantic songs",
        &["romantic", "romance", "love"],
    ),
    genre(
        "melodic",
        "Melodic",
        "Soft, tuneful melodies",
        "#C77DFF",
        "melody songs",
        &["melody", "melodic", "melodious", "soft"],
    ),
    genre("pop", "Pop", "Catchy chart sounds", "#4CC9F0", "pop songs", &["pop", "indipop"]),
    genre(
        "film",
        "Film & regional",
        "Soundtracks from regional cinema",
        "#F8961E",
        "film songs",
        &["film", "bollywood", "kollywood", "tollywood", "mollywood", "sandalwood", "soundtrack", "regional", "filmi"],
    ),
    genre(
        "hip-hop",
        "Hip-Hop",
        "Beats, flow and bars",
        "#F72585",
        "hip hop",
        &["hip hop", "hip-hop", "hiphop", "trap"],
    ),
    genre("rap", "Rap", "Verses that hit hard", "#B5179E", "rap songs", &["rap"]),
    genre(
        "rock",
        "Rock",
        "Guitars up front",
        "#E63946",
        "rock songs",
        &["rock", "metal", "alternative", "grunge", "punk"],
    ),
    genre("indie", "Indie", "Independent artists", "#2A9D8F", "indie songs", &["indie", "independent"]),
    genre(
        "edm",
        "EDM",
        "Dance, house and electronic",
        "#3A86FF",
        "edm dance songs",
        &["edm", "electronic", "electronica", "dance", "house", "techno", "trance", "dubstep"],
    ),
    genre(
        "lofi",
        "Lo-fi",
        "Chilled beats to unwind",
        "#8E9AAF",
        "lofi songs",
        &["lo-fi", "lofi", "lo fi", "chill", "chillout"],
    ),
    genre(
        "acoustic",
        "Acoustic",
        "Unplugged and stripped back",
        "#BC6C25",
        "acoustic unplugged songs",
        &["acoustic", "unplugged"],
    ),
    genre(
        "instrumental",
        "Instrumental",
        "No words, just music",
        "#06D6A0",
        "instrumental music",
        &["instrumental", "background"],
    ),
    genre(
        "classical",
        "Classical",
        "Carnatic, Hindustani and Western",
        "#9C6644",
        "classical music",
        &["classical", "carnatic", "hindustani", "raga", "symphony"],
    ),
    genre(
        "devotional",
        "Devotional",
        "Bhajans, hymns and spiritual songs",
        "#FFB703",
        "devotional songs",
        &["devotional", "bhakti", "bhajan", "spiritual", "religious", "gospel", "kirtan", "aarti"],
    ),
    genre("folk", "Folk", "Traditional and roots music", "#6A994E", "folk songs", &["folk", "traditional", "lok geet"]),
    genre(
        "ghazal-sufi",
        "Ghazal & Sufi",
        "Poetry set to music",
        "#7209B7",
        "ghazal sufi songs",
        &["ghazal", "sufi", "qawwali"],
    ),
    genre("bhangra", "Bhangra", "High-energy Punjabi beats", "#FB8500", "bhangra songs", &["bhangra"]),
    genre(
        "rnb",
        "R&B & Soul",
        "Smooth grooves",
        "#5E60CE",
        "rnb soul songs",
        &["r&b", "rnb", "soul", "rhythm and blues"],
    ),
    genre("jazz", "Jazz", "Swing, blues and improvisation", "#264653", "jazz", &["jazz", "blues", "swing"]),
];

pub fn genre_by_id(id: &str) -> Option<&'static GenreOption> {
    GENRES.iter().find(|g| g.id == id)
}

/// Lowercase words separated by single spaces (`"Hip-Hop/Rap"` → `"hip hop rap"`).
fn words(raw: &str) -> String {
    raw.to_lowercase()
        .split(|c: char| !(c.is_alphanumeric() || c == '&'))
        .filter(|w| !w.is_empty())
        .collect::<Vec<_>>()
        .join(" ")
}

/// Maps a provider genre string onto the taxonomy. Unknown genres keep a slug
/// of their own so they still contribute to taste (`"Bhavageethe"` →
/// `("bhavageethe", "Bhavageethe")`).
pub fn canonical_genre(raw: &str) -> Option<(String, String)> {
    let normalised = words(raw);
    if normalised.is_empty() {
        return None;
    }
    let padded = format!(" {normalised} ");
    for genre in GENRES {
        if genre.keywords.iter().any(|keyword| padded.contains(&format!(" {} ", words(keyword)))) {
            return Some((genre.id.to_owned(), genre.label.to_owned()));
        }
    }
    let slug: String = normalised.replace(' ', "-").chars().take(64).collect();
    let label: String = raw.trim().chars().take(64).collect();
    Some((slug, label))
}

/// Canonical genres of a song, deduplicated, in provider order.
pub fn song_genres(raw: &[String]) -> Vec<(String, String)> {
    let mut out: Vec<(String, String)> = Vec::new();
    for (id, label) in raw.iter().filter_map(|g| canonical_genre(g)) {
        if !out.iter().any(|(existing, _)| *existing == id) {
            out.push((id, label));
        }
    }
    out
}

/// Part of the listener's local day, for time-of-day recommendations.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize, ToSchema)]
#[serde(rename_all = "lowercase")]
pub enum Daypart {
    Morning,
    Afternoon,
    Evening,
    Night,
}

impl Daypart {
    pub fn from_hour(hour: u32) -> Self {
        match hour {
            5..=11 => Self::Morning,
            12..=16 => Self::Afternoon,
            17..=20 => Self::Evening,
            _ => Self::Night,
        }
    }

    pub fn as_str(self) -> &'static str {
        match self {
            Self::Morning => "morning",
            Self::Afternoon => "afternoon",
            Self::Evening => "evening",
            Self::Night => "night",
        }
    }

    /// Genres that suit this part of the day before anything is learned.
    pub fn default_genres(self) -> &'static [&'static str] {
        match self {
            Self::Morning => &["devotional", "acoustic", "melodic", "classical"],
            Self::Afternoon => &["pop", "indie", "hip-hop", "edm", "bhangra"],
            Self::Evening => &["romantic", "melodic", "film", "ghazal-sufi"],
            Self::Night => &["lofi", "instrumental", "romantic", "acoustic", "melodic"],
        }
    }

    pub fn mood(self) -> &'static str {
        match self {
            Self::Morning => "Calm, bright starts for your morning",
            Self::Afternoon => "Upbeat picks to keep the day moving",
            Self::Evening => "Evening melodies picked for you",
            Self::Night => "Late-night calm",
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn provider_genres_fold_into_the_taxonomy() {
        assert_eq!(canonical_genre("Bollywood").unwrap().0, "film");
        assert_eq!(canonical_genre("Hip Hop").unwrap().0, "hip-hop");
        assert_eq!(canonical_genre("Hip-Hop/Rap").unwrap().0, "hip-hop");
        assert_eq!(canonical_genre("Romantic").unwrap().0, "romantic");
        assert_eq!(canonical_genre("Indipop").unwrap().0, "pop");
        assert_eq!(canonical_genre("R&B").unwrap().0, "rnb");
        assert_eq!(canonical_genre("Lo-Fi").unwrap().0, "lofi");
        // Words, not substrings: "therapy" is not rap, "Pope" is not pop.
        assert_eq!(canonical_genre("Therapy").unwrap().0, "therapy");
        assert_eq!(canonical_genre("Pope Songs").unwrap().0, "pope-songs");
        assert_eq!(canonical_genre("  "), None);
    }

    #[test]
    fn song_genres_are_unique() {
        let genres = song_genres(&["Romantic".into(), "Love".into(), "Bollywood".into()]);
        assert_eq!(genres.iter().map(|g| g.0.as_str()).collect::<Vec<_>>(), vec!["romantic", "film"]);
    }

    #[test]
    fn languages_match_case_insensitively() {
        assert_eq!(canonical_language("malayalam"), Some("Malayalam"));
        assert_eq!(canonical_language(" TAMIL "), Some("Tamil"));
        assert_eq!(canonical_language("Klingon"), None);
        let mut names: Vec<_> = LANGUAGES.iter().map(|l| l.name).collect();
        names.sort();
        names.dedup();
        assert_eq!(names.len(), LANGUAGES.len());
    }

    #[test]
    fn taxonomy_ids_are_unique_and_known_to_dayparts() {
        let mut ids: Vec<_> = GENRES.iter().map(|g| g.id).collect();
        ids.sort();
        ids.dedup();
        assert_eq!(ids.len(), GENRES.len());
        for part in [Daypart::Morning, Daypart::Afternoon, Daypart::Evening, Daypart::Night] {
            for id in part.default_genres() {
                assert!(genre_by_id(id).is_some(), "{id}");
            }
        }
        assert_eq!(Daypart::from_hour(7), Daypart::Morning);
        assert_eq!(Daypart::from_hour(23), Daypart::Night);
        assert_eq!(Daypart::from_hour(2), Daypart::Night);
    }
}
