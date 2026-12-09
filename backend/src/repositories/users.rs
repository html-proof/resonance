use sqlx::{PgExecutor, Postgres, Transaction};
use uuid::Uuid;

use crate::models::user::{ProfileChanges, UserProfileRecord, UserRecord};

const PROFILE_SELECT: &str = "SELECT u.id, u.email, u.username, u.is_active, u.created_at, \
     p.display_name, p.bio, p.avatar_url, p.country \
     FROM users u LEFT JOIN user_profiles p ON p.user_id = u.id";

pub async fn find_by_email<'e>(db: impl PgExecutor<'e>, email: &str) -> sqlx::Result<Option<UserRecord>> {
    sqlx::query_as::<_, UserRecord>(
        "SELECT id, email, username, password_hash, is_active, created_at, updated_at \
         FROM users WHERE lower(email) = lower($1)",
    )
    .bind(email)
    .fetch_optional(db)
    .await
}

pub async fn find_by_id<'e>(db: impl PgExecutor<'e>, id: Uuid) -> sqlx::Result<Option<UserRecord>> {
    sqlx::query_as::<_, UserRecord>(
        "SELECT id, email, username, password_hash, is_active, created_at, updated_at FROM users WHERE id = $1",
    )
    .bind(id)
    .fetch_optional(db)
    .await
}

/// Returns `(email_taken, username_taken)`.
pub async fn identifiers_taken<'e>(db: impl PgExecutor<'e>, email: &str, username: &str) -> sqlx::Result<(bool, bool)> {
    sqlx::query_as::<_, (bool, bool)>(
        "SELECT EXISTS(SELECT 1 FROM users WHERE lower(email) = lower($1)), \
                EXISTS(SELECT 1 FROM users WHERE lower(username) = lower($2))",
    )
    .bind(email)
    .bind(username)
    .fetch_one(db)
    .await
}

pub async fn username_taken_by_other<'e>(db: impl PgExecutor<'e>, username: &str, user_id: Uuid) -> sqlx::Result<bool> {
    sqlx::query_scalar::<_, bool>("SELECT EXISTS(SELECT 1 FROM users WHERE lower(username) = lower($1) AND id <> $2)")
        .bind(username)
        .bind(user_id)
        .fetch_one(db)
        .await
}

/// Creates the user, its profile and default settings in one transaction.
pub async fn create(
    tx: &mut Transaction<'_, Postgres>,
    email: &str,
    username: &str,
    password_hash: &str,
) -> sqlx::Result<Uuid> {
    let id: Uuid =
        sqlx::query_scalar("INSERT INTO users (email, username, password_hash) VALUES ($1, $2, $3) RETURNING id")
            .bind(email)
            .bind(username)
            .bind(password_hash)
            .fetch_one(&mut **tx)
            .await?;
    sqlx::query("INSERT INTO user_profiles (user_id, display_name) VALUES ($1, $2)")
        .bind(id)
        .bind(username)
        .execute(&mut **tx)
        .await?;
    sqlx::query("INSERT INTO user_settings (user_id) VALUES ($1)").bind(id).execute(&mut **tx).await?;
    Ok(id)
}

pub async fn profile<'e>(db: impl PgExecutor<'e>, id: Uuid) -> sqlx::Result<Option<UserProfileRecord>> {
    sqlx::query_as::<_, UserProfileRecord>(&format!("{PROFILE_SELECT} WHERE u.id = $1"))
        .bind(id)
        .fetch_optional(db)
        .await
}

pub async fn update_profile(
    tx: &mut Transaction<'_, Postgres>,
    id: Uuid,
    changes: &ProfileChanges,
) -> sqlx::Result<()> {
    if let Some(username) = &changes.username {
        sqlx::query("UPDATE users SET username = $2 WHERE id = $1").bind(id).bind(username).execute(&mut **tx).await?;
    }
    // COALESCE keeps columns that were not provided; the boolean flags allow
    // explicitly clearing a column to NULL.
    sqlx::query("INSERT INTO user_profiles (user_id) VALUES ($1) ON CONFLICT (user_id) DO NOTHING")
        .bind(id)
        .execute(&mut **tx)
        .await?;
    sqlx::query(
        "UPDATE user_profiles SET \
            display_name = CASE WHEN $2 THEN $3 ELSE display_name END, \
            bio          = CASE WHEN $4 THEN $5 ELSE bio END, \
            avatar_url   = CASE WHEN $6 THEN $7 ELSE avatar_url END, \
            country      = CASE WHEN $8 THEN $9 ELSE country END \
         WHERE user_id = $1",
    )
    .bind(id)
    .bind(changes.display_name.is_some())
    .bind(changes.display_name.clone().flatten())
    .bind(changes.bio.is_some())
    .bind(changes.bio.clone().flatten())
    .bind(changes.avatar_url.is_some())
    .bind(changes.avatar_url.clone().flatten())
    .bind(changes.country.is_some())
    .bind(changes.country.clone().flatten())
    .execute(&mut **tx)
    .await?;
    Ok(())
}

pub async fn update_password<'e>(db: impl PgExecutor<'e>, id: Uuid, password_hash: &str) -> sqlx::Result<()> {
    sqlx::query("UPDATE users SET password_hash = $2 WHERE id = $1").bind(id).bind(password_hash).execute(db).await?;
    Ok(())
}
