use chrono::{DateTime, Utc};
use sqlx::{FromRow, PgExecutor, Postgres, Transaction};
use uuid::Uuid;

#[derive(Debug, Clone, FromRow)]
pub struct RefreshTokenRecord {
    pub id: Uuid,
    pub user_id: Uuid,
    pub family_id: Uuid,
    pub device_id: Option<Uuid>,
    pub expires_at: DateTime<Utc>,
    pub revoked_at: Option<DateTime<Utc>>,
    pub user_active: bool,
}

pub async fn insert<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    family_id: Uuid,
    device_id: Option<Uuid>,
    token_hash: &str,
    expires_at: DateTime<Utc>,
) -> sqlx::Result<Uuid> {
    sqlx::query_scalar(
        "INSERT INTO refresh_tokens (user_id, family_id, device_id, token_hash, expires_at) \
         VALUES ($1, $2, $3, $4, $5) RETURNING id",
    )
    .bind(user_id)
    .bind(family_id)
    .bind(device_id)
    .bind(token_hash)
    .bind(expires_at)
    .fetch_one(db)
    .await
}

/// Loads a token by hash and locks it for rotation.
pub async fn find_for_update(
    tx: &mut Transaction<'_, Postgres>,
    token_hash: &str,
) -> sqlx::Result<Option<RefreshTokenRecord>> {
    sqlx::query_as::<_, RefreshTokenRecord>(
        "SELECT t.id, t.user_id, t.family_id, t.device_id, t.expires_at, t.revoked_at, u.is_active AS user_active \
         FROM refresh_tokens t JOIN users u ON u.id = t.user_id \
         WHERE t.token_hash = $1 FOR UPDATE OF t",
    )
    .bind(token_hash)
    .fetch_optional(&mut **tx)
    .await
}

pub async fn find<'e>(db: impl PgExecutor<'e>, token_hash: &str) -> sqlx::Result<Option<RefreshTokenRecord>> {
    sqlx::query_as::<_, RefreshTokenRecord>(
        "SELECT t.id, t.user_id, t.family_id, t.device_id, t.expires_at, t.revoked_at, u.is_active AS user_active \
         FROM refresh_tokens t JOIN users u ON u.id = t.user_id WHERE t.token_hash = $1",
    )
    .bind(token_hash)
    .fetch_optional(db)
    .await
}

pub async fn mark_rotated<'e>(db: impl PgExecutor<'e>, id: Uuid, replaced_by: Uuid) -> sqlx::Result<()> {
    sqlx::query("UPDATE refresh_tokens SET revoked_at = now(), replaced_by = $2 WHERE id = $1")
        .bind(id)
        .bind(replaced_by)
        .execute(db)
        .await?;
    Ok(())
}

pub async fn revoke_family<'e>(db: impl PgExecutor<'e>, family_id: Uuid) -> sqlx::Result<u64> {
    let result =
        sqlx::query("UPDATE refresh_tokens SET revoked_at = now() WHERE family_id = $1 AND revoked_at IS NULL")
            .bind(family_id)
            .execute(db)
            .await?;
    Ok(result.rows_affected())
}

/// Revokes every active session of a user except `keep`; returns the revoked families.
pub async fn revoke_all_except<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    keep: Option<Uuid>,
) -> sqlx::Result<Vec<Uuid>> {
    sqlx::query_scalar(
        "WITH revoked AS ( \
            UPDATE refresh_tokens SET revoked_at = now() \
            WHERE user_id = $1 AND revoked_at IS NULL AND ($2::uuid IS NULL OR family_id <> $2) \
            RETURNING family_id) \
         SELECT DISTINCT family_id FROM revoked",
    )
    .bind(user_id)
    .bind(keep)
    .fetch_all(db)
    .await
}

/// Families belonging to a device (used before deleting it).
pub async fn families_for_device<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    device_id: Uuid,
) -> sqlx::Result<Vec<Uuid>> {
    sqlx::query_scalar("SELECT DISTINCT family_id FROM refresh_tokens WHERE user_id = $1 AND device_id = $2")
        .bind(user_id)
        .bind(device_id)
        .fetch_all(db)
        .await
}

/// Every session family of a user (used before deleting the account).
pub async fn families_for_user<'e>(db: impl PgExecutor<'e>, user_id: Uuid) -> sqlx::Result<Vec<Uuid>> {
    sqlx::query_scalar("SELECT DISTINCT family_id FROM refresh_tokens WHERE user_id = $1")
        .bind(user_id)
        .fetch_all(db)
        .await
}

/// True when the sign-in session still has a usable refresh token and the user is active.
pub async fn session_active<'e>(db: impl PgExecutor<'e>, family_id: Uuid, user_id: Uuid) -> sqlx::Result<bool> {
    sqlx::query_scalar(
        "SELECT EXISTS( \
            SELECT 1 FROM refresh_tokens t JOIN users u ON u.id = t.user_id \
            WHERE t.family_id = $1 AND t.user_id = $2 AND t.revoked_at IS NULL \
              AND t.expires_at > now() AND u.is_active)",
    )
    .bind(family_id)
    .bind(user_id)
    .fetch_one(db)
    .await
}

/// Removes tokens that expired or were revoked more than a week ago.
pub async fn purge_stale<'e>(db: impl PgExecutor<'e>) -> sqlx::Result<u64> {
    let result = sqlx::query(
        "DELETE FROM refresh_tokens WHERE expires_at < now() - interval '7 days' \
            OR (revoked_at IS NOT NULL AND revoked_at < now() - interval '7 days')",
    )
    .execute(db)
    .await?;
    Ok(result.rows_affected())
}
