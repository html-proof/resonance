use sqlx::{PgExecutor, Postgres, Transaction};
use uuid::Uuid;

use crate::models::user::{ProfileChanges, UserProfileRecord, UserRecord};

const PROFILE_SELECT: &str = "SELECT u.id, u.email, u.username, u.is_active, u.created_at, u.last_login_at, \
     p.display_name, p.bio, p.avatar_url, p.country, \
     (pr.onboarding_completed_at IS NOT NULL) AS onboarding_completed \
     FROM users u LEFT JOIN user_profiles p ON p.user_id = u.id \
     LEFT JOIN user_preferences pr ON pr.user_id = u.id";

const USER_COLUMNS: &str = "id, email, username, firebase_uid, is_active, created_at";

pub async fn find_by_id<'e>(db: impl PgExecutor<'e>, id: Uuid) -> sqlx::Result<Option<UserRecord>> {
    sqlx::query_as::<_, UserRecord>(&format!("SELECT {USER_COLUMNS} FROM users WHERE id = $1"))
        .bind(id)
        .fetch_optional(db)
        .await
}

/// The account bound to a Firebase UID, locked for the sign-in transaction.
pub async fn find_by_firebase_uid(
    tx: &mut Transaction<'_, Postgres>,
    firebase_uid: &str,
) -> sqlx::Result<Option<UserRecord>> {
    sqlx::query_as::<_, UserRecord>(&format!("SELECT {USER_COLUMNS} FROM users WHERE firebase_uid = $1 FOR UPDATE"))
        .bind(firebase_uid)
        .fetch_optional(&mut **tx)
        .await
}

/// Accounts created with a password before Google sign-in existed and not yet
/// linked to a Firebase UID, matching a (verified) email address.
pub async fn find_unlinked_by_email(tx: &mut Transaction<'_, Postgres>, email: &str) -> sqlx::Result<Vec<UserRecord>> {
    sqlx::query_as::<_, UserRecord>(&format!(
        "SELECT {USER_COLUMNS} FROM users WHERE firebase_uid IS NULL AND lower(email) = lower($1) FOR UPDATE"
    ))
    .bind(email)
    .fetch_all(&mut **tx)
    .await
}

/// Binds a legacy account to its Firebase UID. Its password can no longer be
/// used, so the hash is removed.
pub async fn link_firebase_uid(tx: &mut Transaction<'_, Postgres>, id: Uuid, firebase_uid: &str) -> sqlx::Result<()> {
    sqlx::query("UPDATE users SET firebase_uid = $2, password_hash = NULL WHERE id = $1 AND firebase_uid IS NULL")
        .bind(id)
        .bind(firebase_uid)
        .execute(&mut **tx)
        .await?;
    Ok(())
}

pub async fn username_taken<'e>(db: impl PgExecutor<'e>, username: &str) -> sqlx::Result<bool> {
    sqlx::query_scalar::<_, bool>("SELECT EXISTS(SELECT 1 FROM users WHERE lower(username) = lower($1))")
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

pub struct NewGoogleUser<'a> {
    pub firebase_uid: &'a str,
    pub email: &'a str,
    pub username: &'a str,
    pub display_name: Option<&'a str>,
    pub avatar_url: Option<&'a str>,
    pub default_language: &'a str,
}

/// Creates a Google account with its profile, default settings and empty
/// preferences (onboarding not completed) inside `tx`.
pub async fn create_google_user(tx: &mut Transaction<'_, Postgres>, user: &NewGoogleUser<'_>) -> sqlx::Result<Uuid> {
    let id: Uuid = sqlx::query_scalar(
        "INSERT INTO users (email, username, firebase_uid, last_login_at) VALUES ($1, $2, $3, now()) RETURNING id",
    )
    .bind(user.email)
    .bind(user.username)
    .bind(user.firebase_uid)
    .fetch_one(&mut **tx)
    .await?;
    sqlx::query("INSERT INTO user_profiles (user_id, display_name, avatar_url) VALUES ($1, $2, $3)")
        .bind(id)
        .bind(user.display_name.unwrap_or(user.username))
        .bind(user.avatar_url)
        .execute(&mut **tx)
        .await?;
    sqlx::query("INSERT INTO user_settings (user_id, preferred_language) VALUES ($1, $2)")
        .bind(id)
        .bind(user.default_language)
        .execute(&mut **tx)
        .await?;
    sqlx::query("INSERT INTO user_preferences (user_id) VALUES ($1)").bind(id).execute(&mut **tx).await?;
    Ok(id)
}

/// Records a sign-in. The Google email is kept current (it is profile data,
/// not the identity) and a missing avatar is filled from the Google photo.
pub async fn record_sign_in(
    tx: &mut Transaction<'_, Postgres>,
    id: Uuid,
    email: Option<&str>,
    avatar_url: Option<&str>,
) -> sqlx::Result<()> {
    sqlx::query("UPDATE users SET last_login_at = now(), email = COALESCE($2, email) WHERE id = $1")
        .bind(id)
        .bind(email)
        .execute(&mut **tx)
        .await?;
    sqlx::query("INSERT INTO user_profiles (user_id, avatar_url) VALUES ($1, $2) ON CONFLICT (user_id) DO NOTHING")
        .bind(id)
        .bind(avatar_url)
        .execute(&mut **tx)
        .await?;
    sqlx::query("UPDATE user_profiles SET avatar_url = COALESCE(avatar_url, $2) WHERE user_id = $1")
        .bind(id)
        .bind(avatar_url)
        .execute(&mut **tx)
        .await?;
    sqlx::query(
        "INSERT INTO user_preferences (user_id, onboarding_completed_at) VALUES ($1, now()) ON CONFLICT DO NOTHING",
    )
    .bind(id)
    .execute(&mut **tx)
    .await?;
    Ok(())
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

/// Deletes the account. Every private table references `users` with
/// `ON DELETE CASCADE`, so this removes all of the user's data.
pub async fn delete<'e>(db: impl PgExecutor<'e>, id: Uuid) -> sqlx::Result<bool> {
    let result = sqlx::query("DELETE FROM users WHERE id = $1").bind(id).execute(db).await?;
    Ok(result.rows_affected() > 0)
}
