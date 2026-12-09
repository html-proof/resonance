use sqlx::PgExecutor;
use uuid::Uuid;

use crate::models::user::{DeviceDto, Platform};

pub async fn create<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    device_name: &str,
    platform: Platform,
    user_agent: Option<&str>,
) -> sqlx::Result<Uuid> {
    sqlx::query_scalar(
        "INSERT INTO user_devices (user_id, device_name, platform, user_agent) VALUES ($1, $2, $3, $4) RETURNING id",
    )
    .bind(user_id)
    .bind(device_name)
    .bind(platform.as_str())
    .bind(user_agent.map(|ua| ua.chars().take(512).collect::<String>()))
    .fetch_one(db)
    .await
}

pub async fn touch<'e>(db: impl PgExecutor<'e>, device_id: Uuid) -> sqlx::Result<()> {
    sqlx::query("UPDATE user_devices SET last_seen_at = now() WHERE id = $1").bind(device_id).execute(db).await?;
    Ok(())
}

pub async fn list<'e>(db: impl PgExecutor<'e>, user_id: Uuid, current: Option<Uuid>) -> sqlx::Result<Vec<DeviceDto>> {
    sqlx::query_as::<_, DeviceDto>(
        "SELECT id, device_name, platform, created_at, last_seen_at, (id = $2) IS TRUE AS current \
         FROM user_devices WHERE user_id = $1 ORDER BY last_seen_at DESC",
    )
    .bind(user_id)
    .bind(current)
    .fetch_all(db)
    .await
}

/// Deletes a device owned by `user_id`. Its refresh tokens cascade.
pub async fn delete<'e>(db: impl PgExecutor<'e>, user_id: Uuid, device_id: Uuid) -> sqlx::Result<bool> {
    let result = sqlx::query("DELETE FROM user_devices WHERE id = $1 AND user_id = $2")
        .bind(device_id)
        .bind(user_id)
        .execute(db)
        .await?;
    Ok(result.rows_affected() > 0)
}
