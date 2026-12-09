use chrono::{DateTime, Utc};
use sqlx::{FromRow, PgExecutor, Postgres, Transaction};
use uuid::Uuid;

/// Maximum sessions kept per user; older ones are pruned on create.
pub const MAX_SESSIONS_PER_USER: i64 = 20;

#[derive(Debug, Clone, FromRow)]
pub struct SessionRecord {
    pub id: Uuid,
    pub user_id: Uuid,
    pub device_id: Option<Uuid>,
    pub song_seokey: String,
    pub playback_state: String,
    pub progress_seconds: i32,
    pub duration_seconds: Option<i32>,
    pub quality: String,
    pub queue: Vec<String>,
    pub queue_position: i32,
    pub shuffle: bool,
    pub shuffle_order: Vec<i32>,
    pub repeat_mode: String,
    pub context_type: Option<String>,
    pub context_id: Option<String>,
    pub started_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

/// Values written by insert/update.
#[derive(Debug, Clone)]
pub struct SessionWrite {
    pub song_seokey: String,
    pub playback_state: &'static str,
    pub progress_seconds: i32,
    pub duration_seconds: Option<i32>,
    pub quality: &'static str,
    pub queue: Vec<String>,
    pub queue_position: i32,
    pub shuffle: bool,
    pub shuffle_order: Vec<i32>,
    pub repeat_mode: &'static str,
    pub context_type: Option<&'static str>,
    pub context_id: Option<String>,
}

const COLUMNS: &str = "id, user_id, device_id, song_seokey, playback_state, progress_seconds, duration_seconds, \
     quality, queue, queue_position, shuffle, shuffle_order, repeat_mode, context_type, context_id, started_at, updated_at";

pub async fn insert(
    tx: &mut Transaction<'_, Postgres>,
    user_id: Uuid,
    device_id: Option<Uuid>,
    w: &SessionWrite,
) -> sqlx::Result<SessionRecord> {
    sqlx::query_as::<_, SessionRecord>(&format!(
        "INSERT INTO playback_sessions (user_id, device_id, song_seokey, playback_state, progress_seconds, \
            duration_seconds, quality, queue, queue_position, shuffle, shuffle_order, repeat_mode, context_type, context_id) \
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14) RETURNING {COLUMNS}"
    ))
    .bind(user_id)
    .bind(device_id)
    .bind(&w.song_seokey)
    .bind(w.playback_state)
    .bind(w.progress_seconds)
    .bind(w.duration_seconds)
    .bind(w.quality)
    .bind(&w.queue)
    .bind(w.queue_position)
    .bind(w.shuffle)
    .bind(&w.shuffle_order)
    .bind(w.repeat_mode)
    .bind(w.context_type)
    .bind(&w.context_id)
    .fetch_one(&mut **tx)
    .await
}

pub async fn find<'e>(db: impl PgExecutor<'e>, id: Uuid, user_id: Uuid) -> sqlx::Result<Option<SessionRecord>> {
    sqlx::query_as::<_, SessionRecord>(&format!(
        "SELECT {COLUMNS} FROM playback_sessions WHERE id = $1 AND user_id = $2"
    ))
    .bind(id)
    .bind(user_id)
    .fetch_optional(db)
    .await
}

pub async fn find_for_update(
    tx: &mut Transaction<'_, Postgres>,
    id: Uuid,
    user_id: Uuid,
) -> sqlx::Result<Option<SessionRecord>> {
    sqlx::query_as::<_, SessionRecord>(&format!(
        "SELECT {COLUMNS} FROM playback_sessions WHERE id = $1 AND user_id = $2 FOR UPDATE"
    ))
    .bind(id)
    .bind(user_id)
    .fetch_optional(&mut **tx)
    .await
}

pub async fn latest<'e>(db: impl PgExecutor<'e>, user_id: Uuid) -> sqlx::Result<Option<SessionRecord>> {
    sqlx::query_as::<_, SessionRecord>(&format!(
        "SELECT {COLUMNS} FROM playback_sessions WHERE user_id = $1 ORDER BY updated_at DESC LIMIT 1"
    ))
    .bind(user_id)
    .fetch_optional(db)
    .await
}

pub async fn update(tx: &mut Transaction<'_, Postgres>, id: Uuid, w: &SessionWrite) -> sqlx::Result<SessionRecord> {
    sqlx::query_as::<_, SessionRecord>(&format!(
        "UPDATE playback_sessions SET song_seokey = $2, playback_state = $3, progress_seconds = $4, \
            duration_seconds = $5, quality = $6, queue = $7, queue_position = $8, shuffle = $9, \
            shuffle_order = $10, repeat_mode = $11, context_type = $12, context_id = $13 \
         WHERE id = $1 RETURNING {COLUMNS}"
    ))
    .bind(id)
    .bind(&w.song_seokey)
    .bind(w.playback_state)
    .bind(w.progress_seconds)
    .bind(w.duration_seconds)
    .bind(w.quality)
    .bind(&w.queue)
    .bind(w.queue_position)
    .bind(w.shuffle)
    .bind(&w.shuffle_order)
    .bind(w.repeat_mode)
    .bind(w.context_type)
    .bind(&w.context_id)
    .fetch_one(&mut **tx)
    .await
}

/// Lightweight progress update; returns `(progress, state, updated_at)`.
pub async fn update_progress<'e>(
    db: impl PgExecutor<'e>,
    id: Uuid,
    user_id: Uuid,
    progress: i32,
    duration: Option<i32>,
    state: Option<&str>,
) -> sqlx::Result<Option<(i32, String, DateTime<Utc>)>> {
    sqlx::query_as(
        "UPDATE playback_sessions SET progress_seconds = $3, \
            duration_seconds = COALESCE($4, duration_seconds), \
            playback_state = COALESCE($5, playback_state) \
         WHERE id = $1 AND user_id = $2 \
         RETURNING progress_seconds, playback_state, updated_at",
    )
    .bind(id)
    .bind(user_id)
    .bind(progress)
    .bind(duration)
    .bind(state)
    .fetch_optional(db)
    .await
}

pub async fn delete<'e>(db: impl PgExecutor<'e>, id: Uuid, user_id: Uuid) -> sqlx::Result<bool> {
    let result = sqlx::query("DELETE FROM playback_sessions WHERE id = $1 AND user_id = $2")
        .bind(id)
        .bind(user_id)
        .execute(db)
        .await?;
    Ok(result.rows_affected() > 0)
}

/// One session per device: removes the device's previous sessions.
pub async fn delete_for_device(tx: &mut Transaction<'_, Postgres>, user_id: Uuid, device_id: Uuid) -> sqlx::Result<()> {
    sqlx::query("DELETE FROM playback_sessions WHERE user_id = $1 AND device_id = $2")
        .bind(user_id)
        .bind(device_id)
        .execute(&mut **tx)
        .await?;
    Ok(())
}

pub async fn prune(tx: &mut Transaction<'_, Postgres>, user_id: Uuid) -> sqlx::Result<()> {
    sqlx::query(
        "DELETE FROM playback_sessions WHERE user_id = $1 AND id NOT IN ( \
            SELECT id FROM playback_sessions WHERE user_id = $1 ORDER BY updated_at DESC LIMIT $2)",
    )
    .bind(user_id)
    .bind(MAX_SESSIONS_PER_USER)
    .execute(&mut **tx)
    .await?;
    Ok(())
}
