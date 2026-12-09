use uuid::Uuid;

use crate::{
    auth::AuthUser,
    cache::keys::{self, ttl},
    error::{AppError, AppResult},
    models::user::{DeviceDto, UpdateProfileRequest, UserDto, UserSettings},
    repositories::{devices, refresh_tokens, settings, users},
    services::auth::invalidate_sessions,
    state::AppState,
};

pub async fn me(state: &AppState, user_id: Uuid) -> AppResult<UserDto> {
    users::profile(&state.db, user_id)
        .await?
        .filter(|u| u.is_active)
        .map(UserDto::from)
        .ok_or_else(|| AppError::Unauthorized("Account no longer exists".into()))
}

pub async fn update_me(state: &AppState, user_id: Uuid, req: UpdateProfileRequest) -> AppResult<UserDto> {
    let changes = req.into_changes()?;
    if let Some(username) = &changes.username
        && users::username_taken_by_other(&state.db, username, user_id).await?
    {
        return Err(AppError::Conflict("This username is already taken".into()));
    }
    let mut tx = state.db.begin().await?;
    users::update_profile(&mut tx, user_id, &changes).await?;
    tx.commit().await?;
    me(state, user_id).await
}

/// Settings are cached per user and invalidated on update.
pub async fn settings(state: &AppState, user_id: Uuid) -> AppResult<UserSettings> {
    let key = keys::user_settings(user_id);
    if let Some(cached) = state.cache.get_json::<UserSettings>(&key).await {
        return Ok(cached);
    }
    let value = settings::get(&state.db, user_id).await?.unwrap_or_default();
    state.cache.set_json(&key, &value, ttl::USER_SETTINGS).await;
    Ok(value)
}

pub async fn update_settings(state: &AppState, user_id: Uuid, value: UserSettings) -> AppResult<UserSettings> {
    settings::upsert(&state.db, user_id, &value).await?;
    state.cache.delete(&keys::user_settings(user_id)).await;
    Ok(value)
}

pub async fn devices(state: &AppState, user: AuthUser) -> AppResult<Vec<DeviceDto>> {
    Ok(devices::list(&state.db, user.user_id, user.device_id).await?)
}

/// Signs a device out (its refresh tokens are deleted with it).
pub async fn delete_device(state: &AppState, user: AuthUser, device_id: Uuid) -> AppResult<()> {
    let families = refresh_tokens::families_for_device(&state.db, user.user_id, device_id).await?;
    if !devices::delete(&state.db, user.user_id, device_id).await? {
        return Err(AppError::not_found("Device"));
    }
    invalidate_sessions(state, &families).await;
    Ok(())
}
