//! Onboarding preferences (`user_preferences`).

use chrono::{DateTime, Utc};
use sqlx::{FromRow, PgExecutor};
use uuid::Uuid;

#[derive(Debug, Clone, Default, FromRow)]
pub struct PreferencesRecord {
    pub languages: Vec<String>,
    pub genres: Vec<String>,
    pub onboarding_completed_at: Option<DateTime<Utc>>,
    pub utc_offset_minutes: Option<i16>,
    pub taste_version: i32,
    pub updated_at: Option<DateTime<Utc>>,
}

pub async fn get<'e>(db: impl PgExecutor<'e>, user_id: Uuid) -> sqlx::Result<Option<PreferencesRecord>> {
    sqlx::query_as::<_, PreferencesRecord>(
        "SELECT languages, genres, onboarding_completed_at, utc_offset_minutes, taste_version, updated_at \
         FROM user_preferences WHERE user_id = $1",
    )
    .bind(user_id)
    .fetch_optional(db)
    .await
}

/// Saves the chosen languages and genres (`None` keeps the stored value) and
/// marks onboarding complete when asked. Bumps the taste version.
pub async fn save<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    languages: Option<&[String]>,
    genres: Option<&[String]>,
    complete_onboarding: bool,
) -> sqlx::Result<PreferencesRecord> {
    sqlx::query_as::<_, PreferencesRecord>(
        "INSERT INTO user_preferences (user_id, languages, genres, onboarding_completed_at, taste_version) \
         VALUES ($1, COALESCE($2, '{}'), COALESCE($3, '{}'), CASE WHEN $4 THEN now() END, 1) \
         ON CONFLICT (user_id) DO UPDATE SET \
            languages = COALESCE($2, user_preferences.languages), \
            genres = COALESCE($3, user_preferences.genres), \
            onboarding_completed_at = COALESCE(user_preferences.onboarding_completed_at, \
                                               CASE WHEN $4 THEN now() END), \
            taste_version = user_preferences.taste_version + 1 \
         RETURNING languages, genres, onboarding_completed_at, utc_offset_minutes, taste_version, updated_at",
    )
    .bind(user_id)
    .bind(languages)
    .bind(genres)
    .bind(complete_onboarding)
    .fetch_one(db)
    .await
}

pub async fn set_utc_offset<'e>(db: impl PgExecutor<'e>, user_id: Uuid, minutes: i16) -> sqlx::Result<()> {
    sqlx::query(
        "UPDATE user_preferences SET utc_offset_minutes = $2 \
         WHERE user_id = $1 AND utc_offset_minutes IS DISTINCT FROM $2",
    )
    .bind(user_id)
    .bind(minutes)
    .execute(db)
    .await?;
    Ok(())
}

pub async fn utc_offset<'e>(db: impl PgExecutor<'e>, user_id: Uuid) -> sqlx::Result<Option<i16>> {
    Ok(sqlx::query_scalar::<_, Option<i16>>("SELECT utc_offset_minutes FROM user_preferences WHERE user_id = $1")
        .bind(user_id)
        .fetch_optional(db)
        .await?
        .flatten())
}

/// A signal that should change recommendations right away.
pub async fn bump_taste_version<'e>(db: impl PgExecutor<'e>, user_id: Uuid) -> sqlx::Result<()> {
    sqlx::query("UPDATE user_preferences SET taste_version = taste_version + 1, pending_plays = 0 WHERE user_id = $1")
        .bind(user_id)
        .execute(db)
        .await?;
    Ok(())
}

/// Plays change recommendations gradually: every `every`-th play bumps the
/// taste version, so the personalised home is rebuilt at most that often.
pub async fn count_play<'e>(db: impl PgExecutor<'e>, user_id: Uuid, every: i32) -> sqlx::Result<()> {
    sqlx::query(
        "UPDATE user_preferences SET \
            taste_version = taste_version + CASE WHEN pending_plays + 1 >= $2 THEN 1 ELSE 0 END, \
            pending_plays = CASE WHEN pending_plays + 1 >= $2 THEN 0 ELSE pending_plays + 1 END \
         WHERE user_id = $1",
    )
    .bind(user_id)
    .bind(every)
    .execute(db)
    .await?;
    Ok(())
}

/// Followed artist seokeys, newest first.
pub async fn followed_artists<'e>(db: impl PgExecutor<'e>, user_id: Uuid, limit: i64) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "SELECT artist_seokey FROM follows WHERE user_id = $1 ORDER BY created_at DESC, artist_seokey LIMIT $2",
    )
    .bind(user_id)
    .bind(limit)
    .fetch_all(db)
    .await
}

/// Follows several artists; returns the ones that were not followed yet.
pub async fn follow_many<'e>(db: impl PgExecutor<'e>, user_id: Uuid, seokeys: &[String]) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar(
        "INSERT INTO follows (user_id, artist_seokey) SELECT $1, k FROM UNNEST($2::text[]) AS k \
         ON CONFLICT DO NOTHING RETURNING artist_seokey",
    )
    .bind(user_id)
    .bind(seokeys)
    .fetch_all(db)
    .await
}

/// Keeps the account's single preferred language (used by the language
/// browsing features) in step with the first onboarding language.
pub async fn set_preferred_language<'e>(db: impl PgExecutor<'e>, user_id: Uuid, language: &str) -> sqlx::Result<()> {
    sqlx::query(
        "INSERT INTO user_settings (user_id, preferred_language) VALUES ($1, $2) \
         ON CONFLICT (user_id) DO UPDATE SET preferred_language = EXCLUDED.preferred_language",
    )
    .bind(user_id)
    .bind(language)
    .execute(db)
    .await?;
    Ok(())
}
