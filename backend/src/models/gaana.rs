//! Raw response models of the GaanaPy service.
//!
//! These mirror the dictionaries built by GaanaPy's formatters
//! (`api/songs/songs.py::format_json_songs`, `api/albums/albums.py::format_json_albums`,
//! `api/artists/artists.py::format_json_artists`, `api/charts/charts.py::format_json_charts`)
//! as verified against live responses. GaanaPy is inconsistent about scalar
//! types (e.g. `favorite_count` is a string for albums but an integer for songs),
//! so scalars are deserialised leniently.
//!
//! **`stream_urls` is intentionally not modelled.** GaanaPy derives those URLs by
//! decrypting Gaana's protected stream links and rewriting the bitrate, which
//! circumvents the provider's access controls. Resonance therefore discards the
//! field at deserialisation time so it can never reach a client or a cache.

use serde::{Deserialize, Deserializer, de::DeserializeOwned};
use serde_json::Value;

/// Accepts strings, numbers, booleans or null and returns a trimmed string.
pub fn lenient_string<'de, D: Deserializer<'de>>(deserializer: D) -> Result<String, D::Error> {
    Ok(match Value::deserialize(deserializer)? {
        Value::String(s) => s.trim().to_owned(),
        Value::Number(n) => n.to_string(),
        Value::Bool(b) => b.to_string(),
        _ => String::new(),
    })
}

/// Provider seokeys, lower-cased. Gaana resolves seokeys case-insensitively
/// but some (e.g. `too-soon-feat-babyface-LKYkArJ7Wp`) contain capitals that
/// GaanaPy's own `^[a-z0-9\-]+$` validator rejects, so they are normalised
/// once here and every seokey Resonance hands out can be looked up again.
pub fn seokey_string<'de, D: Deserializer<'de>>(deserializer: D) -> Result<String, D::Error> {
    Ok(String::deserialize(deserializer)?.trim().to_ascii_lowercase())
}

/// Lenient variant of [`seokey_string`] for optional or comma separated fields.
pub fn lenient_seokey<'de, D: Deserializer<'de>>(deserializer: D) -> Result<String, D::Error> {
    Ok(lenient_string(deserializer)?.to_ascii_lowercase())
}

/// Accepts booleans, 0/1 numbers or "true"/"1" strings.
pub fn lenient_bool<'de, D: Deserializer<'de>>(deserializer: D) -> Result<bool, D::Error> {
    Ok(match Value::deserialize(deserializer)? {
        Value::Bool(b) => b,
        Value::Number(n) => n.as_i64() == Some(1),
        Value::String(s) => matches!(s.trim(), "1" | "true" | "True"),
        _ => false,
    })
}

/// Deserialises a list leniently: GaanaPy embeds `{"error": "..."}` objects
/// both in place of a list (e.g. `new_releases.tracks`) and inside lists
/// (when a single item fails to format). Such entries are skipped.
pub fn lenient_list<'de, D, T>(deserializer: D) -> Result<Vec<T>, D::Error>
where
    D: Deserializer<'de>,
    T: DeserializeOwned,
{
    Ok(parse_items(Value::deserialize(deserializer)?, "nested list"))
}

/// Converts a JSON value into a list of `T`, skipping error objects and items
/// that fail to deserialise (each skip is logged).
pub fn parse_items<T: DeserializeOwned>(value: Value, context: &str) -> Vec<T> {
    let items = match value {
        Value::Array(items) => items,
        Value::Object(map) if map.contains_key("error") => return Vec::new(),
        Value::Null => return Vec::new(),
        other => {
            tracing::warn!(context, kind = %json_kind(&other), "expected a list from GaanaPy");
            return Vec::new();
        }
    };
    items
        .into_iter()
        .filter_map(|item| {
            if item.get("error").is_some() {
                tracing::debug!(context, "skipping GaanaPy error item");
                return None;
            }
            match serde_json::from_value::<T>(item) {
                Ok(parsed) => Some(parsed),
                Err(error) => {
                    tracing::warn!(context, %error, "skipping malformed GaanaPy item");
                    None
                }
            }
        })
        .collect()
}

pub fn json_kind(value: &Value) -> &'static str {
    match value {
        Value::Null => "null",
        Value::Bool(_) => "bool",
        Value::Number(_) => "number",
        Value::String(_) => "string",
        Value::Array(_) => "array",
        Value::Object(_) => "object",
    }
}

#[derive(Debug, Clone, Default, Deserialize)]
pub struct GaanaImageUrls {
    #[serde(default, deserialize_with = "lenient_string")]
    pub large_artwork: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub medium_artwork: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub small_artwork: String,
}

#[derive(Debug, Clone, Default, Deserialize)]
pub struct GaanaImages {
    #[serde(default)]
    pub urls: GaanaImageUrls,
}

/// Output of `format_json_songs` (`/songs/search/`, `/songs/info/`, `/trending`,
/// album tracks, artist tracks, playlist tracks).
#[derive(Debug, Clone, Deserialize)]
pub struct GaanaSong {
    #[serde(deserialize_with = "seokey_string")]
    pub seokey: String,
    #[serde(default, deserialize_with = "lenient_seokey")]
    pub album_seokey: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub track_id: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub title: String,
    /// Comma separated display names.
    #[serde(default, deserialize_with = "lenient_string")]
    pub artists: String,
    /// Comma separated seokeys.
    #[serde(default, deserialize_with = "lenient_seokey")]
    pub artist_seokeys: String,
    /// Comma separated numeric ids.
    #[serde(default, deserialize_with = "lenient_string")]
    pub artist_ids: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub artist_image: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub album: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub album_id: String,
    /// Seconds, as a string.
    #[serde(default, deserialize_with = "lenient_string")]
    pub duration: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub genres: String,
    #[serde(default, deserialize_with = "lenient_bool")]
    pub is_explicit: bool,
    #[serde(default, deserialize_with = "lenient_string")]
    pub language: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub label: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub release_date: String,
    /// Display bucket such as `"<100K"` or `"9M+"`.
    #[serde(default, deserialize_with = "lenient_string")]
    pub play_count: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub favorite_count: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub song_url: String,
    #[serde(default)]
    pub images: GaanaImages,
}

/// Output of `format_json_albums` (`/albums/search/`, `/albums/info/`,
/// `/albums/similar/`, `newreleases.albums`).
#[derive(Debug, Clone, Deserialize)]
pub struct GaanaAlbum {
    #[serde(deserialize_with = "seokey_string")]
    pub seokey: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub album_id: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub title: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub artists: String,
    #[serde(default, deserialize_with = "lenient_seokey")]
    pub artist_seokeys: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub artist_ids: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub duration: String,
    #[serde(default, deserialize_with = "lenient_bool")]
    pub is_explicit: bool,
    #[serde(default, deserialize_with = "lenient_string")]
    pub language: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub label: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub track_count: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub release_date: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub play_count: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub favorite_count: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub album_url: String,
    #[serde(default)]
    pub images: GaanaImages,
    /// Present only for `/albums/info/`; may be an error object upstream.
    #[serde(default, deserialize_with = "lenient_list")]
    pub tracks: Vec<GaanaSong>,
}

/// Output of `format_json_artists` / `format_json_similar_artists`.
#[derive(Debug, Clone, Deserialize)]
pub struct GaanaArtist {
    #[serde(deserialize_with = "seokey_string")]
    pub seokey: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub artist_id: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub name: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub song_count: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub album_count: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub favorite_count: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub artist_url: String,
    #[serde(default)]
    pub images: GaanaImages,
    /// Present only for `/artists/info/`.
    #[serde(default, deserialize_with = "lenient_list")]
    pub top_tracks: Vec<GaanaSong>,
    #[serde(default, deserialize_with = "lenient_string")]
    pub total_tracks: String,
}

/// Output of `/artists/tracks/`: `{"tracks": [...], "total": n}`.
#[derive(Debug, Clone, Deserialize)]
pub struct GaanaArtistTracks {
    #[serde(default, deserialize_with = "lenient_list")]
    pub tracks: Vec<GaanaSong>,
    #[serde(default, deserialize_with = "lenient_string")]
    pub total: String,
}

/// Output of `format_json_charts` (`/charts`). Charts are provider playlists.
#[derive(Debug, Clone, Deserialize)]
pub struct GaanaChart {
    #[serde(deserialize_with = "seokey_string")]
    pub seokey: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub playlist_id: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub title: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub language: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub favorite_count: String,
    #[serde(default, deserialize_with = "lenient_bool")]
    pub is_explicit: bool,
    #[serde(default, deserialize_with = "lenient_string")]
    pub play_count: String,
    #[serde(default, deserialize_with = "lenient_string")]
    pub playlist_url: String,
    #[serde(default)]
    pub images: GaanaImages,
}

/// Output of `/newreleases`: `{"tracks": [...] | {"error"}, "albums": [...] | {"error"}}`.
#[derive(Debug, Clone, Deserialize)]
pub struct GaanaNewReleases {
    #[serde(default, deserialize_with = "lenient_list")]
    pub tracks: Vec<GaanaSong>,
    #[serde(default, deserialize_with = "lenient_list")]
    pub albums: Vec<GaanaAlbum>,
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn song_ignores_stream_urls_and_coerces_types() {
        let raw = json!({
            "seokey": "tyler-herro",
            "track_id": 32408795,
            "title": "Tyler Herro",
            "duration": "156",
            "favorite_count": 254,
            "is_explicit": 1,
            "stream_urls": {"urls": {"high_quality": "https://example.invalid/128.mp4.master.m3u8"}}
        });
        let song: GaanaSong = serde_json::from_value(raw).unwrap();
        assert_eq!(song.track_id, "32408795");
        assert_eq!(song.favorite_count, "254");
        assert!(song.is_explicit);
        let debug = format!("{song:?}");
        assert!(!debug.contains("m3u8"), "stream URLs must not be retained");
    }

    #[test]
    fn seokeys_are_lowercased() {
        let song: GaanaSong = serde_json::from_value(json!({
            "seokey": "too-soon-feat-babyface-LKYkArJ7Wp",
            "album_seokey": "sweet-action-ii-rb4AzVVVKL",
            "artist_seokeys": "jack-harlow, babyface"
        }))
        .unwrap();
        assert_eq!(song.seokey, "too-soon-feat-babyface-lkykarj7wp");
        assert_eq!(song.album_seokey, "sweet-action-ii-rb4azvvvkl");
    }

    #[test]
    fn lists_skip_error_items() {
        let value = json!([
            {"seokey": "a-song", "title": "A"},
            {"error": "Invalid Seokey!"},
            {"title": "missing seokey"}
        ]);
        let songs: Vec<GaanaSong> = parse_items(value, "test");
        assert_eq!(songs.len(), 1);
        assert_eq!(songs[0].seokey, "a-song");
    }

    #[test]
    fn new_releases_tolerates_error_objects() {
        let raw = json!({
            "tracks": {"error": "Unable to find any results!"},
            "albums": [{"seokey": "an-album", "title": "An Album", "track_count": "12"}]
        });
        let releases: GaanaNewReleases = serde_json::from_value(raw).unwrap();
        assert!(releases.tracks.is_empty());
        assert_eq!(releases.albums.len(), 1);
    }

    #[test]
    fn album_tracks_error_object_becomes_empty() {
        let raw = json!({"seokey": "x-album", "tracks": {"error": "Unable to find any results!"}});
        let album: GaanaAlbum = serde_json::from_value(raw).unwrap();
        assert!(album.tracks.is_empty());
    }
}
