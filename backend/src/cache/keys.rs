//! Cache key builders and TTL policy.
//!
//! Catalogue keys carry a schema version (`v1`) so a model change can be rolled
//! out by bumping it instead of flushing Redis. Raw tokens, passwords and
//! temporary media URLs are never cached.

use std::time::Duration;

use uuid::Uuid;

pub const CATALOG_VERSION: &str = "v1";

pub mod ttl {
    use std::time::Duration;

    pub const SEARCH: Duration = Duration::from_secs(10 * 60);
    pub const SONG: Duration = Duration::from_secs(24 * 3600);
    pub const ALBUM: Duration = Duration::from_secs(12 * 3600);
    pub const ARTIST: Duration = Duration::from_secs(12 * 3600);
    pub const ARTIST_TRACKS: Duration = Duration::from_secs(6 * 3600);
    pub const SIMILAR: Duration = Duration::from_secs(12 * 3600);
    pub const TRENDING: Duration = Duration::from_secs(30 * 60);
    pub const RELEASES: Duration = Duration::from_secs(60 * 60);
    pub const CHARTS: Duration = Duration::from_secs(60 * 60);
    pub const PROVIDER_PLAYLIST: Duration = Duration::from_secs(30 * 60);
    /// Remember "not found" answers briefly to avoid hammering the provider.
    pub const NEGATIVE: Duration = Duration::from_secs(5 * 60);
    /// Positive "session is active" flag; deleted on revocation.
    pub const AUTH_SESSION: Duration = Duration::from_secs(60);
    pub const USER_SETTINGS: Duration = Duration::from_secs(10 * 60);
    /// Whether a licensed media file exists (never the URL itself).
    pub const MEDIA_AVAILABILITY: Duration = Duration::from_secs(10 * 60);
}

fn catalog(kind: &str, rest: &str) -> String {
    format!("music:{CATALOG_VERSION}:{kind}:{rest}")
}

pub fn search(kind: &str, query: &str, limit: u32) -> String {
    catalog("search", &format!("{kind}:{limit}:{}", query.to_lowercase()))
}

pub fn song(seokey: &str) -> String {
    catalog("song", seokey)
}

pub fn album(seokey: &str) -> String {
    catalog("album", seokey)
}

pub fn artist(seokey: &str, limit: u32, page: u32) -> String {
    catalog("artist", &format!("{seokey}:{limit}:{page}"))
}

pub fn artist_tracks(artist_id: &str, limit: u32, page: u32) -> String {
    catalog("artist-tracks", &format!("{artist_id}:{limit}:{page}"))
}

pub fn similar_artists(artist_id: &str, limit: u32) -> String {
    catalog("similar-artists", &format!("{artist_id}:{limit}"))
}

pub fn similar_albums(album_id: &str, limit: u32) -> String {
    catalog("similar-albums", &format!("{album_id}:{limit}"))
}

pub fn trending(language: &str, limit: u32) -> String {
    catalog("trending", &format!("{language}:{limit}"))
}

pub fn releases(language: &str, limit: u32) -> String {
    catalog("releases", &format!("{language}:{limit}"))
}

pub fn charts(limit: u32) -> String {
    catalog("charts", &limit.to_string())
}

pub fn provider_playlist(seokey: &str) -> String {
    catalog("playlist", seokey)
}

pub fn auth_session(session_id: Uuid) -> String {
    format!("auth:session:{session_id}")
}

pub fn user_settings(user_id: Uuid) -> String {
    format!("user:{user_id}:settings")
}

pub fn media_availability(seokey: &str, quality: &str) -> String {
    format!("playback:avail:{seokey}:{quality}")
}

/// Fixed-window rate-limit counter key.
pub fn rate_limit(rule: &str, identity: &str, window: Duration, now_unix: i64) -> String {
    let bucket = now_unix / window.as_secs().max(1) as i64;
    format!("rl:{rule}:{identity}:{bucket}")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn search_keys_are_case_insensitive() {
        assert_eq!(search("songs", "Tyler Herro", 10), search("songs", "tyler herro", 10));
        assert_ne!(search("songs", "x", 10), search("albums", "x", 10));
    }

    #[test]
    fn rate_limit_buckets() {
        let window = Duration::from_secs(60);
        assert_eq!(rate_limit("login", "1.2.3.4", window, 120), rate_limit("login", "1.2.3.4", window, 179));
        assert_ne!(rate_limit("login", "1.2.3.4", window, 179), rate_limit("login", "1.2.3.4", window, 180));
    }
}
