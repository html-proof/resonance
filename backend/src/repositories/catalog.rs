//! Server-owned catalogue (`catalog_*` tables): writes used by the sync job and
//! reads used by discovery.

use chrono::{DateTime, NaiveDate, Utc};
use sqlx::{FromRow, PgConnection, PgPool, types::Json};

use crate::{
    models::{
        discovery::{ArtistFilter, LabelRef},
        music::{Album, Artist, Song, humanize_seokey},
    },
    services::catalog_normalize::{GenreKey, LanguageKey, is_combined_credit, like_pattern},
    utils::{PageRequest, validation::validate_seokey},
};

const MAX_NAME_CHARS: usize = 200;

/// Where a language entry came from. Higher wins when the same language is
/// reported again (an operator's `manual` entry is never downgraded).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LanguageSource {
    Discovered,
    Chart,
    Seed,
    Manual,
}

impl LanguageSource {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Discovered => "discovered",
            Self::Chart => "chart",
            Self::Seed => "seed",
            Self::Manual => "manual",
        }
    }
}

fn valid_key(seokey: &str) -> bool {
    validate_seokey(seokey).is_ok()
}

fn provider_id(raw: Option<&str>) -> Option<&str> {
    raw.filter(|id| !id.is_empty() && id.len() <= 20 && id.chars().all(|c| c.is_ascii_digit()))
}

fn clip(value: &str) -> String {
    value.chars().take(MAX_NAME_CHARS).collect()
}

fn https(url: Option<&str>) -> Option<&str> {
    url.filter(|u| u.starts_with("https://") && u.len() <= 2048)
}

// ---------------------------------------------------------------------------
// Writes
// ---------------------------------------------------------------------------

/// Adds a language, or raises the priority of its source. Names an operator
/// edited are left alone.
pub async fn upsert_language(db: &mut PgConnection, key: &LanguageKey, source: LanguageSource) -> sqlx::Result<()> {
    sqlx::query(
        "INSERT INTO catalog_languages (id, name, provider_name, source) VALUES ($1, $2, $3, $4) \
         ON CONFLICT (id) DO UPDATE SET source = CASE \
            WHEN array_position(ARRAY['discovered','chart','seed','manual'], EXCLUDED.source) \
               > array_position(ARRAY['discovered','chart','seed','manual'], catalog_languages.source) \
            THEN EXCLUDED.source ELSE catalog_languages.source END",
    )
    .bind(&key.id)
    .bind(&key.name)
    .bind(&key.provider_name)
    .bind(source.as_str())
    .execute(db)
    .await?;
    Ok(())
}

/// Inserts an artist seen on a track, or refreshes `last_seen_at`. Names and
/// images from track listings only fill gaps; artist details overwrite them.
async fn touch_artist(
    db: &mut PgConnection,
    seokey: &str,
    id: Option<&str>,
    name: &str,
    image: Option<&str>,
) -> sqlx::Result<()> {
    let name = if name.trim().is_empty() { humanize_seokey(seokey) } else { clip(name.trim()) };
    sqlx::query(
        "INSERT INTO catalog_artists (seokey, provider_id, name, image_medium) VALUES ($1, $2, $3, $4) \
         ON CONFLICT (seokey) DO UPDATE SET \
            provider_id = COALESCE(catalog_artists.provider_id, EXCLUDED.provider_id), \
            name = CASE WHEN catalog_artists.details_synced_at IS NULL THEN EXCLUDED.name ELSE catalog_artists.name END, \
            image_medium = COALESCE(catalog_artists.image_medium, EXCLUDED.image_medium), \
            is_available = TRUE, last_seen_at = now()",
    )
    .bind(seokey)
    .bind(provider_id(id))
    .bind(name)
    .bind(https(image))
    .execute(db)
    .await?;
    Ok(())
}

/// A track ready to store: the normalised song plus its catalogue keys.
pub struct TrackWrite<'a> {
    pub song: &'a Song,
    pub language: Option<&'a LanguageKey>,
    pub genres: &'a [GenreKey],
    pub popularity: f64,
    pub release_date: Option<NaiveDate>,
}

/// Upserts a track with its artists, genres and language. Returns `false`
/// when the track's seokey is unusable and nothing was written.
pub async fn upsert_track(db: &mut PgConnection, track: TrackWrite<'_>) -> sqlx::Result<bool> {
    let song = track.song;
    if !valid_key(&song.seokey) {
        return Ok(false);
    }
    if let Some(language) = track.language {
        upsert_language(db, language, LanguageSource::Discovered).await?;
    }

    let mut artist_keys: Vec<String> = Vec::new();
    for (position, artist) in song.artists.iter().enumerate() {
        if !valid_key(&artist.seokey) || artist_keys.contains(&artist.seokey) {
            continue;
        }
        let image = if position == 0 { song.artist_image.as_deref() } else { None };
        touch_artist(db, &artist.seokey, artist.id.as_deref(), &artist.name, image).await?;
        artist_keys.push(artist.seokey.clone());
    }

    // Clients see the catalogue's spelling of language and genres.
    let mut stored = song.clone();
    if let Some(language) = track.language {
        stored.language = Some(language.name.clone());
    }
    if !track.genres.is_empty() {
        stored.genres = track.genres.iter().map(|g| g.name.clone()).collect();
    }

    sqlx::query(
        "INSERT INTO catalog_tracks \
            (seokey, provider_id, title, language_id, album_seokey, duration_seconds, release_date, is_explicit, popularity, song) \
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10) \
         ON CONFLICT (seokey) DO UPDATE SET \
            provider_id = EXCLUDED.provider_id, title = EXCLUDED.title, \
            language_id = COALESCE(EXCLUDED.language_id, catalog_tracks.language_id), \
            album_seokey = EXCLUDED.album_seokey, duration_seconds = EXCLUDED.duration_seconds, \
            release_date = COALESCE(EXCLUDED.release_date, catalog_tracks.release_date), \
            is_explicit = EXCLUDED.is_explicit, popularity = EXCLUDED.popularity, song = EXCLUDED.song, \
            is_available = TRUE, missing_checks = 0, last_seen_at = now(), checked_at = now()",
    )
    .bind(&song.seokey)
    .bind(&song.track_id)
    .bind(clip(&song.title))
    .bind(track.language.map(|l| l.id.as_str()))
    .bind(song.album.as_ref().map(|a| a.seokey.as_str()).filter(|k| valid_key(k)))
    .bind(song.duration_seconds.and_then(|d| i32::try_from(d).ok()))
    .bind(track.release_date)
    .bind(song.is_explicit)
    .bind(track.popularity)
    .bind(Json(&stored))
    .execute(&mut *db)
    .await?;

    let positions: Vec<i32> = (0..artist_keys.len() as i32).collect();
    sqlx::query("DELETE FROM catalog_track_artists WHERE track_seokey = $1")
        .bind(&song.seokey)
        .execute(&mut *db)
        .await?;
    sqlx::query(
        "INSERT INTO catalog_track_artists (track_seokey, artist_seokey, position) \
         SELECT $1, a, p::smallint FROM UNNEST($2::text[], $3::int[]) AS u(a, p) ON CONFLICT DO NOTHING",
    )
    .bind(&song.seokey)
    .bind(&artist_keys)
    .bind(&positions)
    .execute(&mut *db)
    .await?;

    let genre_ids: Vec<&str> = track.genres.iter().map(|g| g.id.as_str()).collect();
    let genre_names: Vec<&str> = track.genres.iter().map(|g| g.name.as_str()).collect();
    sqlx::query(
        "INSERT INTO catalog_genres (id, name) SELECT * FROM UNNEST($1::text[], $2::text[]) ON CONFLICT (id) DO NOTHING",
    )
    .bind(&genre_ids)
    .bind(&genre_names)
    .execute(&mut *db)
    .await?;
    sqlx::query("DELETE FROM catalog_track_genres WHERE track_seokey = $1")
        .bind(&song.seokey)
        .execute(&mut *db)
        .await?;
    sqlx::query(
        "INSERT INTO catalog_track_genres (track_seokey, genre_id) \
         SELECT $1, g FROM UNNEST($2::text[]) AS g ON CONFLICT DO NOTHING",
    )
    .bind(&song.seokey)
    .bind(&genre_ids)
    .execute(&mut *db)
    .await?;
    Ok(true)
}

/// Upserts an album summary (new releases). The lead artist is linked when its
/// seokey is usable.
pub async fn upsert_album(
    db: &mut PgConnection,
    album: &Album,
    language: Option<&LanguageKey>,
    popularity: f64,
    release_date: Option<NaiveDate>,
) -> sqlx::Result<bool> {
    if !valid_key(&album.seokey) {
        return Ok(false);
    }
    if let Some(language) = language {
        upsert_language(db, language, LanguageSource::Discovered).await?;
    }
    let lead = album.artists.first().filter(|a| valid_key(&a.seokey));
    if let Some(artist) = lead {
        touch_artist(db, &artist.seokey, artist.id.as_deref(), &artist.name, None).await?;
    }
    let mut stored = album.summary();
    if let Some(language) = language {
        stored.language = Some(language.name.clone());
    }
    sqlx::query(
        "INSERT INTO catalog_albums (seokey, provider_id, title, language_id, artist_seokey, release_date, popularity, album) \
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8) \
         ON CONFLICT (seokey) DO UPDATE SET \
            provider_id = EXCLUDED.provider_id, title = EXCLUDED.title, \
            language_id = COALESCE(EXCLUDED.language_id, catalog_albums.language_id), \
            artist_seokey = COALESCE(EXCLUDED.artist_seokey, catalog_albums.artist_seokey), \
            release_date = COALESCE(EXCLUDED.release_date, catalog_albums.release_date), \
            popularity = EXCLUDED.popularity, album = EXCLUDED.album, is_available = TRUE, last_seen_at = now()",
    )
    .bind(&album.seokey)
    .bind(&album.album_id)
    .bind(clip(&album.title))
    .bind(language.map(|l| l.id.as_str()))
    .bind(lead.map(|a| a.seokey.as_str()))
    .bind(release_date)
    .bind(popularity)
    .bind(Json(&stored))
    .execute(db)
    .await?;
    Ok(true)
}

/// Stores artist metadata from the provider. `details` marks a full
/// `/artists/info/` fetch (so the artist is not fetched again soon, and a
/// hidden artist becomes visible again); search and similar-artist listings
/// carry the same fields but no top tracks.
pub async fn upsert_artist(db: &mut PgConnection, artist: &Artist, details: bool) -> sqlx::Result<bool> {
    // Songwriter groups the provider lists as artists are not stored.
    if !valid_key(&artist.seokey) || is_combined_credit(&artist.name) {
        return Ok(false);
    }
    let name = if artist.name.trim().is_empty() { humanize_seokey(&artist.seokey) } else { clip(artist.name.trim()) };
    let count = |v: Option<u32>| v.and_then(|n| i32::try_from(n).ok());
    sqlx::query(
        "INSERT INTO catalog_artists \
            (seokey, provider_id, name, image_small, image_medium, image_large, provider_song_count, \
             provider_album_count, favorite_count, provider_url, details_synced_at, is_available) \
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, CASE WHEN $11 THEN now() END, TRUE) \
         ON CONFLICT (seokey) DO UPDATE SET \
            provider_id = COALESCE(EXCLUDED.provider_id, catalog_artists.provider_id), \
            name = EXCLUDED.name, \
            image_small = COALESCE(EXCLUDED.image_small, catalog_artists.image_small), \
            image_medium = COALESCE(EXCLUDED.image_medium, catalog_artists.image_medium), \
            image_large = COALESCE(EXCLUDED.image_large, catalog_artists.image_large), \
            provider_song_count = COALESCE(EXCLUDED.provider_song_count, catalog_artists.provider_song_count), \
            provider_album_count = COALESCE(EXCLUDED.provider_album_count, catalog_artists.provider_album_count), \
            favorite_count = COALESCE(EXCLUDED.favorite_count, catalog_artists.favorite_count), \
            provider_url = COALESCE(EXCLUDED.provider_url, catalog_artists.provider_url), \
            details_synced_at = CASE WHEN $11 THEN now() ELSE catalog_artists.details_synced_at END, \
            is_available = catalog_artists.is_available OR $11, last_seen_at = now()",
    )
    .bind(&artist.seokey)
    .bind(provider_id(artist.artist_id.as_deref()))
    .bind(name)
    .bind(https(artist.artwork.small.as_deref()))
    .bind(https(artist.artwork.medium.as_deref()))
    .bind(https(artist.artwork.large.as_deref()))
    .bind(count(artist.song_count))
    .bind(count(artist.album_count))
    .bind(artist.favorite_count.and_then(|n| i64::try_from(n).ok()))
    .bind(&artist.provider_url)
    .bind(details)
    .execute(db)
    .await?;
    Ok(true)
}

/// The provider has no artist page for `seokey`. The artist is hidden only
/// when no available track or album credits it any more (a missing page alone
/// is not proof the artist is gone). Returns whether it was hidden.
pub async fn artist_not_found(db: &PgPool, seokey: &str) -> sqlx::Result<bool> {
    let hidden: Option<bool> = sqlx::query_scalar(
        "UPDATE catalog_artists a SET details_synced_at = now(), is_available = ( \
            EXISTS (SELECT 1 FROM catalog_track_artists ta JOIN catalog_tracks t ON t.seokey = ta.track_seokey \
                    WHERE ta.artist_seokey = a.seokey AND t.is_available) \
            OR EXISTS (SELECT 1 FROM catalog_albums al WHERE al.artist_seokey = a.seokey AND al.is_available)) \
         WHERE a.seokey = $1 RETURNING NOT a.is_available",
    )
    .bind(seokey)
    .fetch_optional(db)
    .await?;
    Ok(hidden.unwrap_or(false))
}

/// Replaces a language's trending list (ordered seokeys, rank 1 first).
pub async fn replace_trending(db: &mut PgConnection, language_id: &str, seokeys: &[String]) -> sqlx::Result<()> {
    sqlx::query("DELETE FROM catalog_trending WHERE language_id = $1").bind(language_id).execute(&mut *db).await?;
    let ranks: Vec<i32> = (1..=seokeys.len() as i32).collect();
    sqlx::query(
        "INSERT INTO catalog_trending (language_id, track_seokey, rank) \
         SELECT $1, k, r FROM UNNEST($2::text[], $3::int[]) AS u(k, r) \
         WHERE EXISTS (SELECT 1 FROM catalog_tracks t WHERE t.seokey = k) \
         ON CONFLICT (language_id, track_seokey) DO NOTHING",
    )
    .bind(language_id)
    .bind(seokeys)
    .bind(&ranks)
    .execute(&mut *db)
    .await?;
    Ok(())
}

/// Replaces an artist's similar-artist edges (artists must already exist).
pub async fn replace_similar(db: &mut PgConnection, seokey: &str, similar: &[String]) -> sqlx::Result<()> {
    sqlx::query("DELETE FROM catalog_artist_similar WHERE artist_seokey = $1").bind(seokey).execute(&mut *db).await?;
    let ranks: Vec<i32> = (1..=similar.len() as i32).collect();
    sqlx::query(
        "INSERT INTO catalog_artist_similar (artist_seokey, similar_seokey, rank) \
         SELECT $1, s, r FROM UNNEST($2::text[], $3::int[]) AS u(s, r) \
         WHERE s <> $1 AND EXISTS (SELECT 1 FROM catalog_artists a WHERE a.seokey = s) \
         ON CONFLICT DO NOTHING",
    )
    .bind(seokey)
    .bind(similar)
    .bind(&ranks)
    .execute(&mut *db)
    .await?;
    sqlx::query("UPDATE catalog_artists SET similar_synced_at = now() WHERE seokey = $1")
        .bind(seokey)
        .execute(&mut *db)
        .await?;
    Ok(())
}

/// Marks an artist's similar list as checked without changing it.
pub async fn touch_similar(db: &PgPool, seokey: &str) -> sqlx::Result<()> {
    sqlx::query("UPDATE catalog_artists SET similar_synced_at = now() WHERE seokey = $1")
        .bind(seokey)
        .execute(db)
        .await?;
    Ok(())
}

pub async fn mark_language_synced(db: &PgPool, id: &str) -> sqlx::Result<()> {
    sqlx::query("UPDATE catalog_languages SET last_synced_at = now() WHERE id = $1").bind(id).execute(db).await?;
    Ok(())
}

/// Number of consecutive "not found" checks after which a track is hidden.
pub const MISSING_CHECKS_TO_HIDE: i16 = 2;

/// Records that the provider did not find a track. Returns whether this miss
/// hid it.
pub async fn record_track_missing(db: &PgPool, seokey: &str) -> sqlx::Result<bool> {
    let hidden: Option<bool> = sqlx::query_scalar(
        "UPDATE catalog_tracks SET missing_checks = missing_checks + 1, checked_at = now(), \
            is_available = missing_checks + 1 < $2 \
         WHERE seokey = $1 AND is_available RETURNING NOT is_available",
    )
    .bind(seokey)
    .bind(MISSING_CHECKS_TO_HIDE)
    .fetch_optional(db)
    .await?;
    Ok(hidden.unwrap_or(false))
}

/// Recomputes per-artist, per-language and per-genre aggregates from tracks.
pub async fn refresh_aggregates(db: &PgPool) -> sqlx::Result<()> {
    let mut tx = db.begin().await?;
    for statement in [
        "DELETE FROM catalog_artist_languages",
        "INSERT INTO catalog_artist_languages (artist_seokey, language_id, track_count) \
         SELECT ta.artist_seokey, t.language_id, count(*)::int \
         FROM catalog_track_artists ta JOIN catalog_tracks t ON t.seokey = ta.track_seokey \
         WHERE t.is_available AND t.language_id IS NOT NULL \
         GROUP BY ta.artist_seokey, t.language_id",
        "DELETE FROM catalog_artist_genres",
        "INSERT INTO catalog_artist_genres (artist_seokey, genre_id, track_count) \
         SELECT ta.artist_seokey, tg.genre_id, count(*)::int \
         FROM catalog_track_artists ta \
         JOIN catalog_track_genres tg ON tg.track_seokey = ta.track_seokey \
         JOIN catalog_tracks t ON t.seokey = ta.track_seokey \
         WHERE t.is_available \
         GROUP BY ta.artist_seokey, tg.genre_id",
        // Popularity: provider favourites, the artist's most popular track and
        // catalogue depth, all on log scales. Trending: sum of 1/rank.
        "UPDATE catalog_artists a SET \
            track_count = s.tracks::int, \
            popularity = 0.5 * log((COALESCE(a.favorite_count, 0) + 1)::float8) \
                       + 0.5 * COALESCE(s.max_popularity, 0) \
                       + 0.25 * log((s.tracks + 1)::float8), \
            trending_score = COALESCE(s.trend, 0)::float8 \
         FROM ( \
            SELECT ar.seokey, count(t.seokey) AS tracks, max(t.popularity) AS max_popularity, \
                   sum(CASE WHEN tr.rank IS NULL THEN 0 ELSE 1.0 / tr.rank END) AS trend \
            FROM catalog_artists ar \
            LEFT JOIN catalog_track_artists ta ON ta.artist_seokey = ar.seokey \
            LEFT JOIN catalog_tracks t ON t.seokey = ta.track_seokey AND t.is_available \
            LEFT JOIN (SELECT track_seokey, min(rank) AS rank FROM catalog_trending GROUP BY track_seokey) tr \
                   ON tr.track_seokey = t.seokey \
            GROUP BY ar.seokey \
         ) s \
         WHERE s.seokey = a.seokey",
        "UPDATE catalog_languages l SET \
            track_count = COALESCE((SELECT count(*) FROM catalog_tracks t WHERE t.language_id = l.id AND t.is_available), 0), \
            artist_count = COALESCE((SELECT count(*) FROM catalog_artist_languages al \
                                     JOIN catalog_artists a ON a.seokey = al.artist_seokey \
                                     WHERE al.language_id = l.id AND a.is_available), 0)",
        "UPDATE catalog_genres g SET \
            track_count = COALESCE((SELECT count(*) FROM catalog_track_genres tg \
                                    JOIN catalog_tracks t ON t.seokey = tg.track_seokey \
                                    WHERE tg.genre_id = g.id AND t.is_available), 0)",
    ] {
        sqlx::query(statement).execute(&mut *tx).await?;
    }
    tx.commit().await
}

// ---------------------------------------------------------------------------
// Sync planning
// ---------------------------------------------------------------------------

#[derive(Debug, Clone, FromRow)]
pub struct SyncLanguage {
    pub id: String,
    pub name: String,
    pub provider_name: String,
}

/// Languages to sync, most important first: operator and seed entries, then
/// languages listeners follow, then the largest. Capped at `limit`.
pub async fn languages_to_sync(db: &PgPool, limit: i64) -> sqlx::Result<Vec<SyncLanguage>> {
    sqlx::query_as::<_, SyncLanguage>(
        "SELECT id, name, provider_name FROM catalog_languages \
         WHERE is_active AND sync_enabled \
         ORDER BY array_position(ARRAY['manual','seed','chart','discovered'], source), \
                  sort_order, track_count DESC, id \
         LIMIT $1",
    )
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Artists whose details are missing or older than `older_than`. Artists
/// listeners follow go first, then the most popular.
pub async fn artists_needing_details(db: &PgPool, older_than: DateTime<Utc>, limit: i64) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "SELECT a.seokey FROM catalog_artists a \
         LEFT JOIN (SELECT artist_seokey, count(*) AS n FROM follows GROUP BY artist_seokey) f \
                ON f.artist_seokey = a.seokey \
         WHERE a.is_available AND (a.details_synced_at IS NULL OR a.details_synced_at < $1) \
         ORDER BY COALESCE(f.n, 0) DESC, a.details_synced_at NULLS FIRST, a.popularity DESC, a.seokey \
         LIMIT $2",
    )
    .bind(older_than)
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Artists whose similar-artist edges are missing or stale. Followed and
/// popular artists go first.
pub async fn artists_needing_similar(db: &PgPool, older_than: DateTime<Utc>, limit: i64) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "SELECT a.seokey FROM catalog_artists a \
         LEFT JOIN (SELECT artist_seokey, count(*) AS n FROM follows GROUP BY artist_seokey) f \
                ON f.artist_seokey = a.seokey \
         WHERE a.is_available AND a.provider_id IS NOT NULL \
           AND (a.similar_synced_at IS NULL OR a.similar_synced_at < $1) \
         ORDER BY COALESCE(f.n, 0) DESC, a.popularity DESC, a.seokey \
         LIMIT $2",
    )
    .bind(older_than)
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Available tracks to confirm with the provider: ones the last check missed
/// (re-checked on the next run), then ones not confirmed since `older_than`.
pub async fn tracks_to_recheck(db: &PgPool, older_than: DateTime<Utc>, limit: i64) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "SELECT seokey FROM catalog_tracks \
         WHERE is_available AND (missing_checks > 0 OR checked_at < $1) \
         ORDER BY missing_checks DESC, checked_at, seokey LIMIT $2",
    )
    .bind(older_than)
    .bind(limit)
    .fetch_all(db)
    .await
}

pub async fn start_run(db: &PgPool) -> sqlx::Result<i64> {
    sqlx::query_scalar("INSERT INTO catalog_sync_runs DEFAULT VALUES RETURNING id").fetch_one(db).await
}

pub async fn finish_run(
    db: &PgPool,
    id: i64,
    status: &str,
    stats: &serde_json::Value,
    errors: &[String],
) -> sqlx::Result<()> {
    sqlx::query("UPDATE catalog_sync_runs SET finished_at = now(), status = $2, stats = $3, errors = $4 WHERE id = $1")
        .bind(id)
        .bind(status)
        .bind(Json(stats))
        .bind(Json(errors))
        .execute(db)
        .await?;
    Ok(())
}

/// Finish time of the latest successful or partial sync.
pub async fn last_successful_sync(db: &PgPool) -> sqlx::Result<Option<DateTime<Utc>>> {
    sqlx::query_scalar("SELECT max(finished_at) FROM catalog_sync_runs WHERE status IN ('succeeded', 'partial')")
        .fetch_one(db)
        .await
}

// ---------------------------------------------------------------------------
// Discovery reads
// ---------------------------------------------------------------------------

#[derive(Debug, Clone, FromRow)]
pub struct LanguageRow {
    pub id: String,
    pub name: String,
    pub provider_name: String,
    pub native_name: Option<String>,
    pub image_url: Option<String>,
    pub track_count: i32,
    pub artist_count: i32,
}

/// The provider spelling (e.g. `Malayalam`) of an active catalogue language,
/// matched case-insensitively by provider name, display name or id. Lets
/// preference validation accept languages an operator or the sync added.
pub async fn active_language(db: &PgPool, raw: &str) -> sqlx::Result<Option<String>> {
    let raw = raw.trim();
    if raw.is_empty() || raw.len() > 100 {
        return Ok(None);
    }
    sqlx::query_scalar(
        "SELECT provider_name FROM catalog_languages \
         WHERE is_active AND (lower(provider_name) = lower($1) OR lower(name) = lower($1) OR id = lower($1)) \
         ORDER BY (lower(provider_name) = lower($1)) DESC LIMIT 1",
    )
    .bind(raw)
    .fetch_optional(db)
    .await
}

/// Active languages with available tracks.
pub async fn list_languages(db: &PgPool) -> sqlx::Result<Vec<LanguageRow>> {
    sqlx::query_as::<_, LanguageRow>(
        "SELECT l.id, l.name, l.provider_name, l.native_name, COALESCE(l.image_url, img.url) AS image_url, \
                l.track_count, l.artist_count \
         FROM catalog_languages l \
         LEFT JOIN LATERAL ( \
            SELECT t.song->'artwork'->>'medium' AS url FROM catalog_tracks t \
            WHERE t.language_id = l.id AND t.is_available AND t.song->'artwork'->>'medium' IS NOT NULL \
            ORDER BY t.popularity DESC, t.seokey LIMIT 1 \
         ) img ON TRUE \
         WHERE l.is_active AND l.track_count > 0 \
         ORDER BY l.sort_order, l.track_count DESC, l.name",
    )
    .fetch_all(db)
    .await
}

#[derive(Debug, Clone, FromRow)]
pub struct ArtistRow {
    pub seokey: String,
    pub name: String,
    pub image_small: Option<String>,
    pub image_medium: Option<String>,
    pub image_large: Option<String>,
    pub popularity: f64,
    pub trending_score: f64,
    pub track_count: i32,
    pub provider_song_count: Option<i32>,
    pub provider_url: Option<String>,
    pub languages: Json<Vec<LabelRef>>,
    pub genres: Json<Vec<LabelRef>>,
}

const ARTIST_COLUMNS: &str = "a.seokey, a.name, a.image_small, a.image_medium, a.image_large, a.popularity, \
    a.trending_score, a.track_count, a.provider_song_count, a.provider_url, \
    COALESCE((SELECT json_agg(json_build_object('id', l.provider_name, 'name', l.name) \
                              ORDER BY al.track_count DESC, l.name) \
              FROM catalog_artist_languages al JOIN catalog_languages l ON l.id = al.language_id \
              WHERE al.artist_seokey = a.seokey AND l.is_active), '[]'::json) AS languages, \
    COALESCE((SELECT json_agg(json_build_object('id', g.id, 'name', g.name) ORDER BY ag.track_count DESC, g.name) \
              FROM catalog_artist_genres ag JOIN catalog_genres g ON g.id = ag.genre_id \
              WHERE ag.artist_seokey = a.seokey AND g.is_active), '[]'::json) AS genres";

const ARTIST_FILTER: &str = "a.is_available \
    AND (cardinality($1::text[]) = 0 OR EXISTS (SELECT 1 FROM catalog_artist_languages al \
         WHERE al.artist_seokey = a.seokey AND al.language_id = ANY($1))) \
    AND (cardinality($2::text[]) = 0 OR EXISTS (SELECT 1 FROM catalog_artist_genres ag \
         WHERE ag.artist_seokey = a.seokey AND ag.genre_id = ANY($2))) \
    AND ($3::text IS NULL OR lower(a.name) LIKE $3 OR a.seokey LIKE $3) \
    AND (NOT $4 OR a.trending_score > 0) \
    AND NOT (a.seokey = ANY($5))";

/// Artists matching `filter`, ranked by popularity, depth in the requested
/// languages and trending status. Returns the page and the total count.
pub async fn list_artists(
    db: &PgPool,
    filter: &ArtistFilter,
    page: PageRequest,
) -> sqlx::Result<(Vec<ArtistRow>, i64)> {
    let pattern = filter.query.as_deref().map(like_pattern);
    let rows = sqlx::query_as::<_, ArtistRow>(&format!(
        "SELECT {ARTIST_COLUMNS} FROM catalog_artists a \
         LEFT JOIN LATERAL (SELECT COALESCE(sum(al.track_count), 0)::float8 AS n FROM catalog_artist_languages al \
                            WHERE al.artist_seokey = a.seokey AND al.language_id = ANY($1)) depth ON TRUE \
         WHERE {ARTIST_FILTER} \
         ORDER BY (a.popularity + 0.75 * log(depth.n + 1) + 1.5 * a.trending_score) DESC, a.seokey \
         LIMIT $6 OFFSET $7"
    ))
    .bind(&filter.languages)
    .bind(&filter.genres)
    .bind(&pattern)
    .bind(filter.trending_only)
    .bind(&filter.exclude)
    .bind(page.limit())
    .bind(page.offset())
    .fetch_all(db)
    .await?;
    let total: i64 = sqlx::query_scalar(&format!("SELECT count(*) FROM catalog_artists a WHERE {ARTIST_FILTER}"))
        .bind(&filter.languages)
        .bind(&filter.genres)
        .bind(&pattern)
        .bind(filter.trending_only)
        .bind(&filter.exclude)
        .fetch_one(db)
        .await?;
    Ok((rows, total))
}

/// Artists by seokey, in the order given (unknown seokeys are skipped).
pub async fn artists_by_seokeys(db: &PgPool, seokeys: &[String]) -> sqlx::Result<Vec<ArtistRow>> {
    sqlx::query_as::<_, ArtistRow>(&format!(
        "SELECT {ARTIST_COLUMNS} FROM catalog_artists a \
         JOIN UNNEST($1::text[]) WITH ORDINALITY AS k(seokey, ord) ON k.seokey = a.seokey \
         ORDER BY k.ord"
    ))
    .bind(seokeys)
    .fetch_all(db)
    .await
}

#[derive(Debug, Clone, FromRow)]
pub struct GenreRow {
    pub id: String,
    pub name: String,
    pub track_count: i64,
    pub image_url: Option<String>,
}

/// Genres with available tracks in `languages` (all languages when empty).
pub async fn list_genres(db: &PgPool, languages: &[String], limit: i64) -> sqlx::Result<Vec<GenreRow>> {
    sqlx::query_as::<_, GenreRow>(
        "SELECT x.id, x.name, x.track_count, ( \
            SELECT t.song->'artwork'->>'medium' FROM catalog_track_genres tg \
            JOIN catalog_tracks t ON t.seokey = tg.track_seokey \
            WHERE tg.genre_id = x.id AND t.is_available \
              AND (cardinality($1::text[]) = 0 OR t.language_id = ANY($1)) \
              AND t.song->'artwork'->>'medium' IS NOT NULL \
            ORDER BY t.popularity DESC, t.seokey LIMIT 1) AS image_url \
         FROM ( \
            SELECT g.id, g.name, count(*) AS track_count \
            FROM catalog_genres g \
            JOIN catalog_track_genres tg ON tg.genre_id = g.id \
            JOIN catalog_tracks t ON t.seokey = tg.track_seokey \
            WHERE g.is_active AND t.is_available \
              AND (cardinality($1::text[]) = 0 OR t.language_id = ANY($1)) \
            GROUP BY g.id, g.name \
         ) x \
         ORDER BY x.track_count DESC, x.name \
         LIMIT $2",
    )
    .bind(languages)
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Currently trending tracks whose own language is in `languages` (all when
/// empty). A track's language decides, not the list it trends on, so a
/// Punjabi song on the Hindi chart counts as Punjabi. Lists are interleaved by
/// rank, so each language's top tracks come first.
pub async fn trending_tracks(db: &PgPool, languages: &[String], limit: i64) -> sqlx::Result<Vec<Song>> {
    let rows: Vec<Json<Song>> = sqlx::query_scalar(
        "SELECT t.song FROM catalog_tracks t \
         JOIN (SELECT track_seokey, min(rank) AS rank FROM catalog_trending GROUP BY track_seokey) tr \
           ON tr.track_seokey = t.seokey \
         WHERE t.is_available AND (cardinality($1::text[]) = 0 OR t.language_id = ANY($1)) \
         ORDER BY tr.rank, t.popularity DESC, t.seokey \
         LIMIT $2",
    )
    .bind(languages)
    .bind(limit)
    .fetch_all(db)
    .await?;
    Ok(rows.into_iter().map(|Json(song)| song).collect())
}

/// Tracks whose title or artists contain `query`.
pub async fn search_tracks(db: &PgPool, query: &str, languages: &[String], limit: i64) -> sqlx::Result<Vec<Song>> {
    let rows: Vec<Json<Song>> = sqlx::query_scalar(
        "SELECT t.song FROM catalog_tracks t \
         WHERE t.is_available \
           AND (lower(t.title) LIKE $1 OR lower(t.song->>'artist_names') LIKE $1) \
           AND (cardinality($2::text[]) = 0 OR t.language_id = ANY($2)) \
         ORDER BY t.popularity DESC, t.seokey \
         LIMIT $3",
    )
    .bind(like_pattern(query))
    .bind(languages)
    .bind(limit)
    .fetch_all(db)
    .await?;
    Ok(rows.into_iter().map(|Json(song)| song).collect())
}

// ---------------------------------------------------------------------------
// Fallback reads (services::catalog_fallback): what the catalogue knows when
// the provider answers nothing.
// ---------------------------------------------------------------------------

/// Available tracks in `languages` (all when empty), most popular first.
pub async fn popular_tracks(db: &PgPool, languages: &[String], limit: i64) -> sqlx::Result<Vec<Song>> {
    let rows: Vec<Json<Song>> = sqlx::query_scalar(
        "SELECT t.song FROM catalog_tracks t \
         WHERE t.is_available AND (cardinality($1::text[]) = 0 OR t.language_id = ANY($1)) \
         ORDER BY t.popularity DESC, t.seokey \
         LIMIT $2",
    )
    .bind(languages)
    .bind(limit)
    .fetch_all(db)
    .await?;
    Ok(rows.into_iter().map(|Json(song)| song).collect())
}

/// Available tracks in `languages` with a known release date, newest first.
pub async fn newest_tracks(db: &PgPool, languages: &[String], limit: i64) -> sqlx::Result<Vec<Song>> {
    let rows: Vec<Json<Song>> = sqlx::query_scalar(
        "SELECT t.song FROM catalog_tracks t \
         WHERE t.is_available AND t.release_date IS NOT NULL \
           AND (cardinality($1::text[]) = 0 OR t.language_id = ANY($1)) \
         ORDER BY t.release_date DESC, t.popularity DESC, t.seokey \
         LIMIT $2",
    )
    .bind(languages)
    .bind(limit)
    .fetch_all(db)
    .await?;
    Ok(rows.into_iter().map(|Json(song)| song).collect())
}

/// Available albums in `languages`, newest first.
pub async fn newest_albums(db: &PgPool, languages: &[String], limit: i64) -> sqlx::Result<Vec<Album>> {
    let rows: Vec<Json<Album>> = sqlx::query_scalar(
        "SELECT a.album FROM catalog_albums a \
         WHERE a.is_available AND (cardinality($1::text[]) = 0 OR a.language_id = ANY($1)) \
         ORDER BY a.release_date DESC NULLS LAST, a.popularity DESC, a.seokey \
         LIMIT $2",
    )
    .bind(languages)
    .bind(limit)
    .fetch_all(db)
    .await?;
    Ok(rows.into_iter().map(|Json(album)| album).collect())
}

/// An available artist.
pub async fn available_artist(db: &PgPool, seokey: &str) -> sqlx::Result<Option<ArtistRow>> {
    sqlx::query_as::<_, ArtistRow>(&format!(
        "SELECT {ARTIST_COLUMNS} FROM catalog_artists a WHERE a.seokey = $1 AND a.is_available"
    ))
    .bind(seokey)
    .fetch_optional(db)
    .await
}

/// Available tracks crediting `artist`: lead credits first, then by popularity.
pub async fn artist_tracks(db: &PgPool, artist: &str, limit: i64) -> sqlx::Result<Vec<Song>> {
    let rows: Vec<Json<Song>> = sqlx::query_scalar(
        "SELECT t.song FROM catalog_track_artists ta \
         JOIN catalog_tracks t ON t.seokey = ta.track_seokey \
         WHERE ta.artist_seokey = $1 AND t.is_available \
         ORDER BY ta.position, t.popularity DESC, t.seokey \
         LIMIT $2",
    )
    .bind(artist)
    .bind(limit)
    .fetch_all(db)
    .await?;
    Ok(rows.into_iter().map(|Json(song)| song).collect())
}

/// Available artists similar to `artist`, closest first.
pub async fn similar_artists(db: &PgPool, artist: &str, limit: i64) -> sqlx::Result<Vec<ArtistRow>> {
    sqlx::query_as::<_, ArtistRow>(&format!(
        "SELECT {ARTIST_COLUMNS} FROM catalog_artist_similar s \
         JOIN catalog_artists a ON a.seokey = s.similar_seokey \
         WHERE s.artist_seokey = $1 AND a.is_available \
         ORDER BY s.rank, a.seokey \
         LIMIT $2"
    ))
    .bind(artist)
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Available tracks by seokey (unknown or hidden ones are skipped).
pub async fn tracks_by_seokeys(db: &PgPool, seokeys: &[String]) -> sqlx::Result<Vec<Song>> {
    let rows: Vec<Json<Song>> =
        sqlx::query_scalar("SELECT t.song FROM catalog_tracks t WHERE t.seokey = ANY($1) AND t.is_available")
            .bind(seokeys)
            .fetch_all(db)
            .await?;
    Ok(rows.into_iter().map(|Json(song)| song).collect())
}
