//! Favourites, listening history, recently played and followed artists.
//! Every query is scoped by `user_id`.

use sqlx::{PgExecutor, PgPool};
use uuid::Uuid;

use crate::{
    models::library::{FavoriteRecord, FollowRecord, HistoryRecord, RecentlyPlayedRecord},
    utils::PageRequest,
};

pub async fn list_favorites(db: &PgPool, user_id: Uuid, page: PageRequest) -> sqlx::Result<(Vec<FavoriteRecord>, i64)> {
    let items = sqlx::query_as::<_, FavoriteRecord>(
        "SELECT song_seokey, created_at FROM favorites WHERE user_id = $1 \
         ORDER BY created_at DESC, song_seokey LIMIT $2 OFFSET $3",
    )
    .bind(user_id)
    .bind(page.limit())
    .bind(page.offset())
    .fetch_all(db)
    .await?;
    let total =
        sqlx::query_scalar("SELECT COUNT(*) FROM favorites WHERE user_id = $1").bind(user_id).fetch_one(db).await?;
    Ok((items, total))
}

/// Returns true if a new row was inserted.
pub async fn add_favorite<'e>(db: impl PgExecutor<'e>, user_id: Uuid, seokey: &str) -> sqlx::Result<bool> {
    let result = sqlx::query("INSERT INTO favorites (user_id, song_seokey) VALUES ($1, $2) ON CONFLICT DO NOTHING")
        .bind(user_id)
        .bind(seokey)
        .execute(db)
        .await?;
    Ok(result.rows_affected() > 0)
}

pub async fn remove_favorite<'e>(db: impl PgExecutor<'e>, user_id: Uuid, seokey: &str) -> sqlx::Result<bool> {
    let result = sqlx::query("DELETE FROM favorites WHERE user_id = $1 AND song_seokey = $2")
        .bind(user_id)
        .bind(seokey)
        .execute(db)
        .await?;
    Ok(result.rows_affected() > 0)
}

pub async fn favorite_subset<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    seokeys: &[String],
) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar("SELECT song_seokey FROM favorites WHERE user_id = $1 AND song_seokey = ANY($2)")
        .bind(user_id)
        .bind(seokeys)
        .fetch_all(db)
        .await
}

/// One finished or abandoned play, as stored in `listening_history`.
pub struct HistoryEntry<'a> {
    pub user_id: Uuid,
    pub seokey: &'a str,
    pub session_id: Option<Uuid>,
    pub progress_seconds: i32,
    pub duration_seconds: Option<i32>,
    pub completed: bool,
    pub skipped: bool,
    /// What the play came from (`album`, `recommendation`, ...).
    pub source: Option<&'a str>,
}

pub async fn insert_history<'e>(db: impl PgExecutor<'e>, entry: HistoryEntry<'_>) -> sqlx::Result<()> {
    let HistoryEntry { user_id, seokey, session_id, progress_seconds, duration_seconds, completed, skipped, source } =
        entry;
    sqlx::query(
        "INSERT INTO listening_history \
            (user_id, song_seokey, session_id, progress_seconds, duration_seconds, completed, skipped, source) \
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)",
    )
    .bind(user_id)
    .bind(seokey)
    .bind(session_id)
    .bind(progress_seconds.max(0))
    .bind(duration_seconds)
    .bind(completed)
    .bind(skipped)
    .bind(source)
    .execute(db)
    .await?;
    Ok(())
}

pub async fn list_history(db: &PgPool, user_id: Uuid, page: PageRequest) -> sqlx::Result<(Vec<HistoryRecord>, i64)> {
    let items = sqlx::query_as::<_, HistoryRecord>(
        "SELECT id, song_seokey, played_at, progress_seconds, duration_seconds, completed \
         FROM listening_history WHERE user_id = $1 ORDER BY played_at DESC, id LIMIT $2 OFFSET $3",
    )
    .bind(user_id)
    .bind(page.limit())
    .bind(page.offset())
    .fetch_all(db)
    .await?;
    let total = sqlx::query_scalar("SELECT COUNT(*) FROM listening_history WHERE user_id = $1")
        .bind(user_id)
        .fetch_one(db)
        .await?;
    Ok((items, total))
}

pub async fn clear_history<'e>(db: impl PgExecutor<'e>, user_id: Uuid) -> sqlx::Result<u64> {
    let result = sqlx::query("DELETE FROM listening_history WHERE user_id = $1").bind(user_id).execute(db).await?;
    Ok(result.rows_affected())
}

pub async fn recent_song_keys<'e>(db: impl PgExecutor<'e>, user_id: Uuid, limit: i64) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "SELECT entity_id FROM recently_played WHERE user_id = $1 AND entity_type = 'song' \
         ORDER BY last_played_at DESC LIMIT $2",
    )
    .bind(user_id)
    .bind(limit)
    .fetch_all(db)
    .await
}

pub async fn touch_recently_played<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    entity_type: &str,
    entity_id: &str,
) -> sqlx::Result<()> {
    sqlx::query(
        "INSERT INTO recently_played (user_id, entity_type, entity_id) VALUES ($1, $2, $3) \
         ON CONFLICT (user_id, entity_type, entity_id) \
         DO UPDATE SET play_count = recently_played.play_count + 1, last_played_at = now()",
    )
    .bind(user_id)
    .bind(entity_type)
    .bind(entity_id)
    .execute(db)
    .await?;
    Ok(())
}

pub async fn list_recently_played<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    entity_type: Option<&str>,
    limit: i64,
) -> sqlx::Result<Vec<RecentlyPlayedRecord>> {
    sqlx::query_as::<_, RecentlyPlayedRecord>(
        "SELECT entity_type, entity_id, play_count, last_played_at FROM recently_played \
         WHERE user_id = $1 AND ($2::text IS NULL OR entity_type = $2) \
         ORDER BY last_played_at DESC LIMIT $3",
    )
    .bind(user_id)
    .bind(entity_type)
    .bind(limit)
    .fetch_all(db)
    .await
}

pub async fn list_follows(db: &PgPool, user_id: Uuid, page: PageRequest) -> sqlx::Result<(Vec<FollowRecord>, i64)> {
    let items = sqlx::query_as::<_, FollowRecord>(
        "SELECT artist_seokey, created_at FROM follows WHERE user_id = $1 \
         ORDER BY created_at DESC, artist_seokey LIMIT $2 OFFSET $3",
    )
    .bind(user_id)
    .bind(page.limit())
    .bind(page.offset())
    .fetch_all(db)
    .await?;
    let total =
        sqlx::query_scalar("SELECT COUNT(*) FROM follows WHERE user_id = $1").bind(user_id).fetch_one(db).await?;
    Ok((items, total))
}

pub async fn follow<'e>(db: impl PgExecutor<'e>, user_id: Uuid, seokey: &str) -> sqlx::Result<bool> {
    let result = sqlx::query("INSERT INTO follows (user_id, artist_seokey) VALUES ($1, $2) ON CONFLICT DO NOTHING")
        .bind(user_id)
        .bind(seokey)
        .execute(db)
        .await?;
    Ok(result.rows_affected() > 0)
}

pub async fn unfollow<'e>(db: impl PgExecutor<'e>, user_id: Uuid, seokey: &str) -> sqlx::Result<bool> {
    let result = sqlx::query("DELETE FROM follows WHERE user_id = $1 AND artist_seokey = $2")
        .bind(user_id)
        .bind(seokey)
        .execute(db)
        .await?;
    Ok(result.rows_affected() > 0)
}
