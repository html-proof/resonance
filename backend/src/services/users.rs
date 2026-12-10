use std::time::Duration;

use uuid::Uuid;

use crate::{
    auth::AuthUser,
    cache::keys::{self, ttl},
    error::{AppError, AppResult},
    middleware::rate_limit::{self, Rule},
    models::{
        auth::DeleteAccountRequest,
        user::{DeviceDto, UpdateProfileRequest, UserDto, UserSettings},
    },
    repositories::{devices, refresh_tokens, settings, users},
    services::{auth::invalidate_sessions, recommendations},
    state::AppState,
    utils::unix_now,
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

/// Deletes the account and everything stored for it (playlists, favourites,
/// follows, history, preferences, taste, recommendations, sessions, devices:
/// all cascade from `users`).
///
/// Requires a Firebase ID token for the same Google account, issued by a
/// sign-in within `ACCOUNT_DELETION_MAX_AUTH_AGE_SECS`, so a leaked access
/// token alone cannot delete an account. The client deletes the Firebase
/// user afterwards.
pub async fn delete_account(state: &AppState, user: AuthUser, req: DeleteAccountRequest) -> AppResult<()> {
    let rule = Rule::new("delete-account", 5, Duration::from_secs(3600));
    rate_limit::check(state, rule, &user.user_id.to_string()).await?;

    let identity = state.firebase.verify(&req.id_token).await?;
    let record = users::find_by_id(&state.db, user.user_id)
        .await?
        .ok_or_else(|| AppError::Unauthorized("Account no longer exists".into()))?;
    if record.firebase_uid.as_deref() != Some(identity.uid.as_str()) {
        tracing::warn!(user = %user.user_id, "account deletion with another Google account's token");
        return Err(AppError::Forbidden("Sign in with the Google account that owns this profile".into()));
    }
    let auth_age = unix_now() - identity.auth_time;
    if auth_age > state.config.firebase.recent_sign_in.as_secs() as i64 {
        return Err(AppError::Forbidden("Please sign in with Google again to confirm deleting your account".into()));
    }

    let families = refresh_tokens::families_for_user(&state.db, user.user_id).await?;
    if !users::delete(&state.db, user.user_id).await? {
        return Err(AppError::Unauthorized("Account no longer exists".into()));
    }
    invalidate_sessions(state, &families).await;
    state.cache.delete(&keys::user_settings(user.user_id)).await;
    recommendations::forget(state, user.user_id).await;
    tracing::info!(user = %user.user_id, sessions = families.len(), "account deleted");
    Ok(())
}
