//! Learned taste (`user_taste`), "not interested" feedback and recommendation
//! records. Every query is scoped by `user_id`.

use std::collections::HashMap;

use chrono::{DateTime, Utc};
use sqlx::{FromRow, PgExecutor, PgPool};
use uuid::Uuid;

/// Half-life of a taste signal, in seconds (30 days).
pub const HALF_LIFE_SECS: f64 = 30.0 * 86_400.0;

/// Score of a row decayed to now.
const DECAYED: &str = "score * power(0.5, GREATEST(extract(epoch FROM now() - updated_at), 0) / 2592000.0)";

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Dimension {
    Artist,
    Genre,
    Language,
    Daypart,
    Song,
}

impl Dimension {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Artist => "artist",
            Self::Genre => "genre",
            Self::Language => "language",
            Self::Daypart => "daypart",
            Self::Song => "song",
        }
    }
}

/// One change to one affinity.
#[derive(Debug, Clone, PartialEq)]
pub struct TasteDelta {
    pub dimension: Dimension,
    pub key: String,
    pub label: Option<String>,
    pub delta: f64,
}

impl TasteDelta {
    pub fn new(dimension: Dimension, key: impl Into<String>, label: Option<String>, delta: f64) -> Self {
        Self { dimension, key: key.into(), label, delta }
    }
}

/// Sums deltas that touch the same row (an upsert cannot touch a row twice).
pub fn combine(deltas: Vec<TasteDelta>) -> Vec<TasteDelta> {
    let mut out: Vec<TasteDelta> = Vec::new();
    let mut index: HashMap<(Dimension, String), usize> = HashMap::new();
    for delta in deltas.into_iter().filter(|d| !d.key.is_empty() && d.key.len() <= 200 && d.delta.is_finite()) {
        match index.get(&(delta.dimension, delta.key.clone())) {
            Some(&i) => {
                out[i].delta += delta.delta;
                if out[i].label.is_none() {
                    out[i].label = delta.label;
                }
            }
            None => {
                index.insert((delta.dimension, delta.key.clone()), out.len());
                out.push(delta);
            }
        }
    }
    out.retain(|d| d.delta != 0.0);
    out
}

/// Applies deltas in one statement: each row's stored score is decayed to now
/// before the delta is added, and clamped to ±50.
pub async fn apply<'e>(db: impl PgExecutor<'e>, user_id: Uuid, deltas: Vec<TasteDelta>) -> sqlx::Result<()> {
    let deltas = combine(deltas);
    if deltas.is_empty() {
        return Ok(());
    }
    let dimensions: Vec<&str> = deltas.iter().map(|d| d.dimension.as_str()).collect();
    let keys: Vec<&str> = deltas.iter().map(|d| d.key.as_str()).collect();
    let labels: Vec<Option<String>> =
        deltas.iter().map(|d| d.label.as_ref().map(|l| l.chars().take(200).collect())).collect();
    let scores: Vec<f64> = deltas.iter().map(|d| d.delta).collect();
    sqlx::query(
        "INSERT INTO user_taste AS t (user_id, dimension, key, label, score, positive, negative, updated_at) \
         SELECT $1, d, k, l, LEAST(GREATEST(s, -50), 50), (s > 0)::int, (s < 0)::int, now() \
         FROM UNNEST($2::text[], $3::text[], $4::text[], $5::float8[]) AS u(d, k, l, s) \
         ON CONFLICT (user_id, dimension, key) DO UPDATE SET \
            score = LEAST(GREATEST(t.score * power(0.5, GREATEST(extract(epoch FROM now() - t.updated_at), 0) / 2592000.0) \
                    + EXCLUDED.score, -50), 50), \
            positive = t.positive + EXCLUDED.positive, \
            negative = t.negative + EXCLUDED.negative, \
            label = COALESCE(EXCLUDED.label, t.label), \
            updated_at = now()",
    )
    .bind(user_id)
    .bind(&dimensions)
    .bind(&keys)
    .bind(&labels)
    .bind(&scores)
    .execute(db)
    .await?;
    Ok(())
}

#[derive(Debug, Clone, FromRow)]
pub struct TasteRow {
    pub dimension: String,
    pub key: String,
    pub label: Option<String>,
    pub score: f64,
}

/// The strongest (by absolute decayed score) artist, genre, language and
/// daypart affinities.
pub async fn profile<'e>(db: impl PgExecutor<'e>, user_id: Uuid, limit: i64) -> sqlx::Result<Vec<TasteRow>> {
    sqlx::query_as::<_, TasteRow>(&format!(
        "SELECT dimension, key, label, {DECAYED} AS score FROM user_taste \
         WHERE user_id = $1 AND dimension <> 'song' \
         ORDER BY abs({DECAYED}) DESC, key LIMIT $2"
    ))
    .bind(user_id)
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Decayed song affinities for the given songs.
pub async fn song_scores<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    seokeys: &[String],
) -> sqlx::Result<Vec<(String, f64)>> {
    sqlx::query_as::<_, (String, f64)>(&format!(
        "SELECT key, {DECAYED} FROM user_taste WHERE user_id = $1 AND dimension = 'song' AND key = ANY($2)"
    ))
    .bind(user_id)
    .bind(seokeys)
    .fetch_all(db)
    .await
}

/// Forgets everything learned (the preferences picked at onboarding stay).
pub async fn reset<'e>(db: impl PgExecutor<'e> + Copy, user_id: Uuid) -> sqlx::Result<()> {
    sqlx::query("DELETE FROM user_taste WHERE user_id = $1").bind(user_id).execute(db).await?;
    sqlx::query("DELETE FROM recommendations WHERE user_id = $1").bind(user_id).execute(db).await?;
    sqlx::query("DELETE FROM recommendation_feedback WHERE user_id = $1").bind(user_id).execute(db).await?;
    Ok(())
}

/// Completed, unskipped plays of a song in the last `days` days.
pub async fn recent_completions<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    seokey: &str,
    days: i32,
) -> sqlx::Result<i64> {
    sqlx::query_scalar(
        "SELECT COUNT(*) FROM listening_history \
         WHERE user_id = $1 AND song_seokey = $2 AND completed AND NOT skipped \
           AND played_at > now() - make_interval(days => $3)",
    )
    .bind(user_id)
    .bind(seokey)
    .bind(days)
    .fetch_one(db)
    .await
}

// --- feedback ------------------------------------------------------------------

pub async fn add_dislike<'e>(db: impl PgExecutor<'e>, user_id: Uuid, seokey: &str) -> sqlx::Result<bool> {
    let result = sqlx::query(
        "INSERT INTO recommendation_feedback (user_id, song_seokey, feedback) VALUES ($1, $2, 'dislike') \
         ON CONFLICT DO NOTHING",
    )
    .bind(user_id)
    .bind(seokey)
    .execute(db)
    .await?;
    Ok(result.rows_affected() > 0)
}

pub async fn remove_dislike<'e>(db: impl PgExecutor<'e>, user_id: Uuid, seokey: &str) -> sqlx::Result<bool> {
    let result = sqlx::query("DELETE FROM recommendation_feedback WHERE user_id = $1 AND song_seokey = $2")
        .bind(user_id)
        .bind(seokey)
        .execute(db)
        .await?;
    Ok(result.rows_affected() > 0)
}

pub async fn disliked<'e>(db: impl PgExecutor<'e>, user_id: Uuid) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar("SELECT song_seokey FROM recommendation_feedback WHERE user_id = $1 AND feedback = 'dislike'")
        .bind(user_id)
        .fetch_all(db)
        .await
}

// --- recommendation records ---------------------------------------------------

#[derive(Debug, Clone)]
pub struct RecommendationWrite {
    pub song_seokey: String,
    pub section: String,
    pub reason: String,
    pub score: f64,
}

/// Records what was recommended. A song recommended again keeps its
/// interaction status, gains an impression and takes the new reason.
pub async fn record_recommendations<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    items: &[RecommendationWrite],
) -> sqlx::Result<()> {
    if items.is_empty() {
        return Ok(());
    }
    let keys: Vec<&str> = items.iter().map(|i| i.song_seokey.as_str()).collect();
    let sections: Vec<&str> = items.iter().map(|i| i.section.as_str()).collect();
    let reasons: Vec<String> = items.iter().map(|i| i.reason.chars().take(200).collect()).collect();
    let scores: Vec<f64> = items.iter().map(|i| i.score).collect();
    sqlx::query(
        "INSERT INTO recommendations AS r (user_id, song_seokey, section, reason, score) \
         SELECT $1, k, s, re, sc FROM UNNEST($2::text[], $3::text[], $4::text[], $5::float8[]) AS u(k, s, re, sc) \
         ON CONFLICT (user_id, song_seokey) DO UPDATE SET \
            section = EXCLUDED.section, reason = EXCLUDED.reason, score = EXCLUDED.score, \
            impressions = r.impressions + 1, generated_at = now()",
    )
    .bind(user_id)
    .bind(&keys)
    .bind(&sections)
    .bind(&reasons)
    .bind(&scores)
    .execute(db)
    .await?;
    Ok(())
}

/// Moves a recommendation to a stronger status. The order is
/// shown < played < skipped < completed < liked < dismissed, so a later
/// weaker event never hides a stronger one.
pub async fn mark_recommendation<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    seokey: &str,
    status: &str,
) -> sqlx::Result<()> {
    sqlx::query(
        "UPDATE recommendations SET status = $3, interacted_at = now() \
         WHERE user_id = $1 AND song_seokey = $2 \
           AND array_position(ARRAY['shown','played','skipped','completed','liked','dismissed'], $3) \
             > array_position(ARRAY['shown','played','skipped','completed','liked','dismissed'], status)",
    )
    .bind(user_id)
    .bind(seokey)
    .bind(status)
    .execute(db)
    .await?;
    Ok(())
}

/// Songs recommended at least `min` times and never played.
pub async fn ignored_impressions<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    min: i32,
) -> sqlx::Result<Vec<(String, i32)>> {
    sqlx::query_as(
        "SELECT song_seokey, impressions FROM recommendations \
         WHERE user_id = $1 AND status = 'shown' AND impressions >= $2",
    )
    .bind(user_id)
    .bind(min)
    .fetch_all(db)
    .await
}

#[derive(Debug, Clone, FromRow)]
pub struct RecommendationRecord {
    pub song_seokey: String,
    pub section: String,
    pub reason: String,
    pub score: f64,
    pub impressions: i32,
    pub status: String,
    pub generated_at: DateTime<Utc>,
    pub interacted_at: Option<DateTime<Utc>>,
}

pub async fn list_recommendations(
    db: &PgPool,
    user_id: Uuid,
    limit: i64,
    offset: i64,
) -> sqlx::Result<(Vec<RecommendationRecord>, i64)> {
    let items = sqlx::query_as::<_, RecommendationRecord>(
        "SELECT song_seokey, section, reason, score, impressions, status, generated_at, interacted_at \
         FROM recommendations WHERE user_id = $1 ORDER BY generated_at DESC, score DESC, song_seokey LIMIT $2 OFFSET $3",
    )
    .bind(user_id)
    .bind(limit)
    .bind(offset)
    .fetch_all(db)
    .await?;
    let total = sqlx::query_scalar("SELECT COUNT(*) FROM recommendations WHERE user_id = $1")
        .bind(user_id)
        .fetch_one(db)
        .await?;
    Ok((items, total))
}

// --- listening facts used by the recommender ------------------------------------

/// Songs played (any outcome) in the last `hours` hours.
pub async fn recently_played<'e>(db: impl PgExecutor<'e>, user_id: Uuid, hours: i32) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "SELECT DISTINCT song_seokey FROM listening_history \
         WHERE user_id = $1 AND played_at > now() - make_interval(hours => $2)",
    )
    .bind(user_id)
    .bind(hours)
    .fetch_all(db)
    .await
}

/// Seeds for "based on your listening": recent completed plays and favourites,
/// newest first, without duplicates.
pub async fn positive_seeds<'e>(db: impl PgExecutor<'e>, user_id: Uuid, limit: i64) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "SELECT song_seokey FROM ( \
            SELECT song_seokey, max(at) AS at FROM ( \
                SELECT song_seokey, played_at AS at FROM listening_history \
                 WHERE user_id = $1 AND NOT skipped \
                   AND (completed OR (duration_seconds > 0 AND progress_seconds * 2 >= duration_seconds)) \
                UNION ALL \
                SELECT song_seokey, created_at FROM favorites WHERE user_id = $1 \
            ) s GROUP BY song_seokey \
         ) t ORDER BY at DESC, song_seokey LIMIT $2",
    )
    .bind(user_id)
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Songs whose latest play in the last `days` days stopped part way (not
/// skipped, at least 30 s heard, more than 20 s left), newest first.
pub async fn unfinished<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    days: i32,
    limit: i64,
) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "SELECT song_seokey FROM (             SELECT DISTINCT ON (song_seokey) song_seokey, played_at, progress_seconds, duration_seconds, completed, skipped             FROM listening_history             WHERE user_id = $1 AND played_at > now() - make_interval(days => $2)             ORDER BY song_seokey, played_at DESC          ) last          WHERE NOT completed AND NOT skipped AND progress_seconds >= 30            AND (duration_seconds IS NULL OR duration_seconds - progress_seconds > 20)          ORDER BY played_at DESC, song_seokey LIMIT $3",
    )
    .bind(user_id)
    .bind(days)
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Distinct songs from the listening history, most recently played first.
pub async fn recent_songs<'e>(db: impl PgExecutor<'e>, user_id: Uuid, limit: i64) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "SELECT song_seokey FROM listening_history WHERE user_id = $1          GROUP BY song_seokey ORDER BY max(played_at) DESC, song_seokey LIMIT $2",
    )
    .bind(user_id)
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Collaborative neighbours of the seed songs, strongest first.
pub async fn neighbors<'e>(
    db: impl PgExecutor<'e>,
    seeds: &[String],
    limit: i64,
) -> sqlx::Result<Vec<(String, String, f64)>> {
    sqlx::query_as(
        "SELECT song_seokey, neighbor_seokey, score FROM song_neighbors \
         WHERE song_seokey = ANY($1) AND NOT (neighbor_seokey = ANY($1)) \
         ORDER BY score DESC, neighbor_seokey LIMIT $2",
    )
    .bind(seeds)
    .bind(limit)
    .fetch_all(db)
    .await
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn deltas_for_the_same_row_are_summed() {
        let combined = combine(vec![
            TasteDelta::new(Dimension::Artist, "a", None, 1.0),
            TasteDelta::new(Dimension::Artist, "a", Some("A".into()), 0.5),
            TasteDelta::new(Dimension::Genre, "a", None, 2.0),
            TasteDelta::new(Dimension::Song, "s", None, 1.0),
            TasteDelta::new(Dimension::Song, "s", None, -1.0),
            TasteDelta::new(Dimension::Song, "", None, 1.0),
            TasteDelta::new(Dimension::Song, "nan", None, f64::NAN),
        ]);
        assert_eq!(combined.len(), 2);
        assert_eq!(combined[0], TasteDelta::new(Dimension::Artist, "a", Some("A".into()), 1.5));
        assert_eq!(combined[1].dimension, Dimension::Genre);
    }

    #[test]
    fn half_life_constant_matches_sql() {
        assert!(DECAYED.contains(&format!("{HALF_LIFE_SECS:.1}")));
    }
}
