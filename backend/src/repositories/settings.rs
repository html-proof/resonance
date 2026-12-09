use sqlx::PgExecutor;
use uuid::Uuid;

use crate::models::user::{UserSettings, UserSettingsRecord};

pub async fn get<'e>(db: impl PgExecutor<'e>, user_id: Uuid) -> sqlx::Result<Option<UserSettings>> {
    let row = sqlx::query_as::<_, UserSettingsRecord>(
        "SELECT audio_quality, preferred_language, explicit_content, autoplay, crossfade_seconds \
         FROM user_settings WHERE user_id = $1",
    )
    .bind(user_id)
    .fetch_optional(db)
    .await?;
    Ok(row.map(UserSettings::from))
}

pub async fn upsert<'e>(db: impl PgExecutor<'e>, user_id: Uuid, settings: &UserSettings) -> sqlx::Result<()> {
    sqlx::query(
        "INSERT INTO user_settings (user_id, audio_quality, preferred_language, explicit_content, autoplay, crossfade_seconds) \
         VALUES ($1, $2, $3, $4, $5, $6) \
         ON CONFLICT (user_id) DO UPDATE SET \
            audio_quality = EXCLUDED.audio_quality, \
            preferred_language = EXCLUDED.preferred_language, \
            explicit_content = EXCLUDED.explicit_content, \
            autoplay = EXCLUDED.autoplay, \
            crossfade_seconds = EXCLUDED.crossfade_seconds",
    )
    .bind(user_id)
    .bind(settings.audio_quality.as_str())
    .bind(&settings.preferred_language)
    .bind(settings.explicit_content)
    .bind(settings.autoplay)
    .bind(settings.crossfade_seconds)
    .execute(db)
    .await?;
    Ok(())
}
