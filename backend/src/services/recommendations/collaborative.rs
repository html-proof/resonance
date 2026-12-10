//! Item-to-item collaborative filtering and data retention, as a periodic job.
//!
//! "Listeners who enjoyed X also enjoyed Y" is computed from positive plays
//! (completed or at least half heard, not skipped) and favourites over the
//! last 90 days. Each listener contributes at most their 200 most recent
//! songs, a pair is kept only when at least `cf_min_listeners` distinct
//! listeners share it, and the result table (`song_neighbors`) holds no user
//! ids, so no individual's listening can be read back from it.
//!
//! The same job deletes listening history older than the retention period,
//! stale recommendation records and taste rows that have decayed to nothing.
//! A transaction-scoped advisory lock keeps several replicas from running it
//! at once.

use std::time::Duration;

use sqlx::PgPool;

use crate::state::AppState;

/// Advisory lock key ("RSNCF").
const LOCK_KEY: i64 = 0x0052_534e_4346;
const NEIGHBORS_PER_SONG: i64 = 50;
const SONGS_PER_LISTENER: i64 = 200;
const WINDOW_DAYS: i32 = 90;

#[derive(Debug, Default, Clone, Copy, PartialEq, Eq)]
pub struct RunSummary {
    pub ran: bool,
    pub neighbor_pairs: u64,
    pub history_deleted: u64,
    pub recommendations_deleted: u64,
    pub taste_rows_deleted: u64,
}

/// Recomputes neighbours and applies retention. Returns `ran: false` when
/// another instance holds the lock.
/// `retention_days: None` keeps listening history forever.
pub async fn run_once(db: &PgPool, min_listeners: i64, retention_days: Option<i32>) -> sqlx::Result<RunSummary> {
    let mut tx = db.begin().await?;
    let locked: bool =
        sqlx::query_scalar("SELECT pg_try_advisory_xact_lock($1)").bind(LOCK_KEY).fetch_one(&mut *tx).await?;
    if !locked {
        return Ok(RunSummary::default());
    }

    sqlx::query("DELETE FROM song_neighbors").execute(&mut *tx).await?;
    let neighbor_pairs = sqlx::query(
        "WITH positive AS ( \
            SELECT user_id, song_seokey, max(at) AS at FROM ( \
                SELECT user_id, song_seokey, played_at AS at FROM listening_history \
                 WHERE played_at > now() - make_interval(days => $3) AND NOT skipped \
                   AND (completed OR (duration_seconds > 0 AND progress_seconds * 2 >= duration_seconds)) \
                UNION ALL \
                SELECT user_id, song_seokey, created_at FROM favorites \
                 WHERE created_at > now() - make_interval(days => $3) \
            ) s GROUP BY user_id, song_seokey \
         ), \
         capped AS ( \
            SELECT user_id, song_seokey FROM ( \
                SELECT user_id, song_seokey, \
                       row_number() OVER (PARTITION BY user_id ORDER BY at DESC, song_seokey) AS rn \
                FROM positive \
            ) r WHERE rn <= $4 \
         ), \
         counts AS (SELECT song_seokey, count(*) AS listeners FROM capped GROUP BY song_seokey HAVING count(*) >= $1), \
         pairs AS ( \
            SELECT a.song_seokey AS song, b.song_seokey AS neighbor, count(*) AS listeners \
            FROM capped a \
            JOIN capped b ON a.user_id = b.user_id AND a.song_seokey <> b.song_seokey \
            WHERE a.song_seokey IN (SELECT song_seokey FROM counts) \
              AND b.song_seokey IN (SELECT song_seokey FROM counts) \
            GROUP BY 1, 2 HAVING count(*) >= $1 \
         ), \
         ranked AS ( \
            SELECT p.song, p.neighbor, p.listeners, \
                   p.listeners / sqrt(ca.listeners::float8 * cb.listeners::float8) AS score, \
                   row_number() OVER (PARTITION BY p.song ORDER BY p.listeners DESC, p.neighbor) AS rn \
            FROM pairs p \
            JOIN counts ca ON ca.song_seokey = p.song \
            JOIN counts cb ON cb.song_seokey = p.neighbor \
         ) \
         INSERT INTO song_neighbors (song_seokey, neighbor_seokey, listeners, score) \
         SELECT song, neighbor, listeners, score FROM ranked WHERE rn <= $2",
    )
    .bind(min_listeners)
    .bind(NEIGHBORS_PER_SONG)
    .bind(WINDOW_DAYS)
    .bind(SONGS_PER_LISTENER)
    .execute(&mut *tx)
    .await?
    .rows_affected();

    let history_deleted = match retention_days {
        Some(days) => sqlx::query("DELETE FROM listening_history WHERE played_at < now() - make_interval(days => $1)")
            .bind(days)
            .execute(&mut *tx)
            .await?
            .rows_affected(),
        None => 0,
    };
    let recommendations_deleted =
        sqlx::query("DELETE FROM recommendations WHERE generated_at < now() - interval '90 days'")
            .execute(&mut *tx)
            .await?
            .rows_affected();
    // A score of 0.01 after decay is noise; a year-old row has decayed ~4000x.
    let taste_rows_deleted = sqlx::query(
        "DELETE FROM user_taste WHERE updated_at < now() - interval '180 days' \
            OR abs(score * power(0.5, extract(epoch FROM now() - updated_at) / 2592000.0)) < 0.01",
    )
    .execute(&mut *tx)
    .await?
    .rows_affected();
    tx.commit().await?;

    Ok(RunSummary { ran: true, neighbor_pairs, history_deleted, recommendations_deleted, taste_rows_deleted })
}

/// Runs [`run_once`] every `recommendations.cf_interval`, starting shortly
/// after boot.
pub fn spawn(state: AppState) -> tokio::task::JoinHandle<()> {
    tokio::spawn(async move {
        let config = state.config.recommendations;
        tokio::time::sleep(Duration::from_secs(30)).await;
        let mut ticker = tokio::time::interval(config.cf_interval);
        loop {
            ticker.tick().await;
            let started = std::time::Instant::now();
            let retention =
                (config.history_retention_days > 0).then(|| config.history_retention_days.min(36_500) as i32);
            match run_once(&state.db, i64::from(config.cf_min_listeners), retention).await {
                Ok(summary) if summary.ran => tracing::info!(
                    pairs = summary.neighbor_pairs,
                    history_deleted = summary.history_deleted,
                    recommendations_deleted = summary.recommendations_deleted,
                    taste_rows_deleted = summary.taste_rows_deleted,
                    elapsed_ms = started.elapsed().as_millis() as u64,
                    "recommendation maintenance finished"
                ),
                Ok(_) => tracing::debug!("recommendation maintenance running elsewhere"),
                Err(error) => tracing::error!(%error, "recommendation maintenance failed"),
            }
        }
    })
}
