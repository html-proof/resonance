//! Authentication flows: registration, login, refresh-token rotation with reuse
//! detection, logout and password changes.
//!
//! A *session* is a refresh-token family created at sign-in. Access tokens carry
//! the session id (`sid`); revoking the family invalidates the session within
//! one request because the active flag cached by [`ensure_session_active`] is
//! deleted on revocation.

use std::time::Duration;

use chrono::Utc;
use uuid::Uuid;

use crate::{
    auth::{
        AuthUser,
        jwt::IssuedToken,
        password::{hash_password, verify_password},
        tokens::{generate_token, hash_token, looks_like_token},
    },
    cache::keys::{self, ttl},
    error::{AppError, AppResult},
    middleware::rate_limit::{self, Rule},
    models::{
        auth::{ChangePasswordRequest, LoginRequest, RegisterRequest},
        user::{Platform, UserDto},
    },
    repositories::{devices, refresh_tokens, users},
    state::AppState,
};

#[derive(Debug, Clone)]
pub struct ClientInfo {
    pub ip: String,
    pub user_agent: Option<String>,
}

pub struct IssuedSession {
    pub access: IssuedToken,
    pub refresh_token: String,
    pub refresh_expires_in: u64,
    pub session_id: Uuid,
    pub device_id: Option<Uuid>,
}

fn default_device_name(platform: Platform) -> &'static str {
    match platform {
        Platform::Web => "Web browser",
        Platform::Android => "Android device",
        Platform::Ios => "iOS device",
        Platform::Other => "Unknown device",
    }
}

fn map_unique_violation(error: sqlx::Error) -> AppError {
    if let sqlx::Error::Database(db) = &error
        && db.code().as_deref() == Some("23505")
    {
        let constraint = db.constraint().unwrap_or_default();
        if constraint.contains("email") {
            return AppError::Conflict("An account with this email already exists".into());
        }
        if constraint.contains("username") {
            return AppError::Conflict("This username is already taken".into());
        }
    }
    error.into()
}

async fn load_user(state: &AppState, user_id: Uuid) -> AppResult<UserDto> {
    users::profile(&state.db, user_id)
        .await?
        .map(UserDto::from)
        .ok_or_else(|| AppError::Internal(anyhow::anyhow!("user {user_id} disappeared after sign-in")))
}

/// Creates a refresh-token family for a device inside `tx` and signs an access token.
async fn start_session(
    state: &AppState,
    tx: &mut sqlx::Transaction<'_, sqlx::Postgres>,
    user_id: Uuid,
    device_id: Uuid,
) -> AppResult<IssuedSession> {
    let refresh_ttl = state.config.auth.refresh_token_ttl;
    let refresh_token = generate_token();
    let session_id = Uuid::new_v4();
    let expires_at = Utc::now() + chrono::Duration::seconds(refresh_ttl.as_secs() as i64);
    refresh_tokens::insert(&mut **tx, user_id, session_id, Some(device_id), &hash_token(&refresh_token), expires_at)
        .await?;
    let access = state.jwt.issue(user_id, session_id, Some(device_id))?;
    Ok(IssuedSession {
        access,
        refresh_token,
        refresh_expires_in: refresh_ttl.as_secs(),
        session_id,
        device_id: Some(device_id),
    })
}

pub async fn register(
    state: &AppState,
    req: RegisterRequest,
    client: &ClientInfo,
) -> AppResult<(UserDto, IssuedSession)> {
    let limits = state.config.rate_limit;
    rate_limit::check(
        state,
        Rule::new("register", limits.registrations_per_hour, Duration::from_secs(3600)),
        &client.ip,
    )
    .await?;

    let (email_taken, username_taken) = users::identifiers_taken(&state.db, &req.email, &req.username).await?;
    if email_taken {
        return Err(AppError::Conflict("An account with this email already exists".into()));
    }
    if username_taken {
        return Err(AppError::Conflict("This username is already taken".into()));
    }

    let password_hash = hash_password(req.password).await?;
    let device_name = req.device_name.as_deref().unwrap_or(default_device_name(req.platform));

    let mut tx = state.db.begin().await?;
    let user_id =
        users::create(&mut tx, &req.email, &req.username, &password_hash).await.map_err(map_unique_violation)?;
    let device_id = devices::create(&mut *tx, user_id, device_name, req.platform, client.user_agent.as_deref()).await?;
    let session = start_session(state, &mut tx, user_id, device_id).await?;
    tx.commit().await?;

    tracing::info!(%user_id, platform = req.platform.as_str(), "user registered");
    Ok((load_user(state, user_id).await?, session))
}

pub async fn login(state: &AppState, req: LoginRequest, client: &ClientInfo) -> AppResult<(UserDto, IssuedSession)> {
    let limit = state.config.rate_limit.login_attempts_per_15_minutes;
    let window = Duration::from_secs(15 * 60);
    // Per IP (covers credential stuffing across many accounts) and per IP+account.
    rate_limit::check(state, Rule::new("login-ip", limit.saturating_mul(3), window), &client.ip).await?;
    rate_limit::check(state, Rule::new("login", limit, window), &format!("{}:{}", client.ip, req.email)).await?;

    let user = users::find_by_email(&state.db, &req.email).await?;
    let verified = verify_password(req.password, user.as_ref().map(|u| u.password_hash.clone())).await?;
    let Some(user) = user.filter(|_| verified) else {
        tracing::info!(ip = %client.ip, "failed login attempt");
        return Err(AppError::Unauthorized("Invalid email or password".into()));
    };
    if !user.is_active {
        return Err(AppError::Forbidden("This account has been disabled".into()));
    }

    let device_name = req.device_name.as_deref().unwrap_or(default_device_name(req.platform));
    let mut tx = state.db.begin().await?;
    let device_id = devices::create(&mut *tx, user.id, device_name, req.platform, client.user_agent.as_deref()).await?;
    let session = start_session(state, &mut tx, user.id, device_id).await?;
    tx.commit().await?;

    tracing::info!(user_id = %user.id, platform = req.platform.as_str(), "user signed in");
    Ok((load_user(state, user.id).await?, session))
}

/// Rotates a refresh token. Presenting an already-rotated token revokes the
/// whole family (the token was likely stolen).
pub async fn refresh(state: &AppState, token: &str, client: &ClientInfo) -> AppResult<IssuedSession> {
    let rule = Rule::new("refresh", state.config.rate_limit.refreshes_per_minute, Duration::from_secs(60));
    rate_limit::check(state, rule, &client.ip).await?;
    if !looks_like_token(token) {
        return Err(AppError::Unauthorized("Invalid refresh token".into()));
    }

    let mut tx = state.db.begin().await?;
    let record = refresh_tokens::find_for_update(&mut tx, &hash_token(token))
        .await?
        .ok_or_else(|| AppError::Unauthorized("Invalid refresh token".into()))?;

    if record.revoked_at.is_some() {
        refresh_tokens::revoke_family(&mut *tx, record.family_id).await?;
        tx.commit().await?;
        invalidate_sessions(state, &[record.family_id]).await;
        tracing::warn!(user_id = %record.user_id, family_id = %record.family_id, "refresh token reuse detected; session revoked");
        return Err(AppError::Unauthorized("Refresh token has been revoked".into()));
    }
    if record.expires_at <= Utc::now() {
        return Err(AppError::Unauthorized("Refresh token has expired".into()));
    }
    if !record.user_active {
        refresh_tokens::revoke_family(&mut *tx, record.family_id).await?;
        tx.commit().await?;
        invalidate_sessions(state, &[record.family_id]).await;
        return Err(AppError::Unauthorized("This account has been disabled".into()));
    }

    let refresh_ttl = state.config.auth.refresh_token_ttl;
    let new_token = generate_token();
    let expires_at = Utc::now() + chrono::Duration::seconds(refresh_ttl.as_secs() as i64);
    let new_id = refresh_tokens::insert(
        &mut *tx,
        record.user_id,
        record.family_id,
        record.device_id,
        &hash_token(&new_token),
        expires_at,
    )
    .await?;
    refresh_tokens::mark_rotated(&mut *tx, record.id, new_id).await?;
    if let Some(device_id) = record.device_id {
        devices::touch(&mut *tx, device_id).await?;
    }
    tx.commit().await?;

    let access = state.jwt.issue(record.user_id, record.family_id, record.device_id)?;
    Ok(IssuedSession {
        access,
        refresh_token: new_token,
        refresh_expires_in: refresh_ttl.as_secs(),
        session_id: record.family_id,
        device_id: record.device_id,
    })
}

/// Revokes the session identified by an access token's `sid`.
pub async fn logout_session(state: &AppState, session_id: Uuid) -> AppResult<()> {
    refresh_tokens::revoke_family(&state.db, session_id).await?;
    invalidate_sessions(state, &[session_id]).await;
    Ok(())
}

/// Revokes the session a refresh token belongs to. Unknown tokens are ignored
/// so logout is idempotent.
pub async fn logout_with_refresh_token(state: &AppState, token: &str) -> AppResult<()> {
    if !looks_like_token(token) {
        return Ok(());
    }
    if let Some(record) = refresh_tokens::find(&state.db, &hash_token(token)).await? {
        logout_session(state, record.family_id).await?;
    }
    Ok(())
}

pub async fn change_password(state: &AppState, user: AuthUser, req: ChangePasswordRequest) -> AppResult<()> {
    let rule = Rule::new("password-change", 10, Duration::from_secs(15 * 60));
    rate_limit::check(state, rule, &user.user_id.to_string()).await?;

    let record = users::find_by_id(&state.db, user.user_id)
        .await?
        .ok_or_else(|| AppError::Unauthorized("Account no longer exists".into()))?;
    if !verify_password(req.current_password, Some(record.password_hash)).await? {
        return Err(AppError::field("current_password", "is incorrect"));
    }
    let new_hash = hash_password(req.new_password).await?;

    let mut tx = state.db.begin().await?;
    users::update_password(&mut *tx, user.user_id, &new_hash).await?;
    // Sign out every other session; the current one stays signed in.
    let revoked = refresh_tokens::revoke_all_except(&mut *tx, user.user_id, Some(user.session_id)).await?;
    tx.commit().await?;
    invalidate_sessions(state, &revoked).await;
    tracing::info!(user_id = %user.user_id, revoked_sessions = revoked.len(), "password changed");
    Ok(())
}

/// Removes cached "session active" flags so revocation takes effect immediately.
pub async fn invalidate_sessions(state: &AppState, session_ids: &[Uuid]) {
    for sid in session_ids {
        state.cache.delete(&keys::auth_session(*sid)).await;
    }
}

/// Checks that the access token's session has not been revoked and the user is
/// still active. Positive answers are cached for a minute.
pub async fn ensure_session_active(state: &AppState, session_id: Uuid, user_id: Uuid) -> AppResult<()> {
    let key = keys::auth_session(session_id);
    if state.cache.get_raw(&key).await.as_deref() == Some(user_id.to_string().as_str()) {
        return Ok(());
    }
    if !refresh_tokens::session_active(&state.db, session_id, user_id).await? {
        return Err(AppError::Unauthorized("Session has been revoked".into()));
    }
    state.cache.set_raw(&key, &user_id.to_string(), ttl::AUTH_SESSION).await;
    Ok(())
}

/// Background job removing stale refresh tokens once per hour.
pub fn spawn_token_cleanup(state: AppState) -> tokio::task::JoinHandle<()> {
    tokio::spawn(async move {
        let mut ticker = tokio::time::interval(Duration::from_secs(3600));
        loop {
            ticker.tick().await;
            match refresh_tokens::purge_stale(&state.db).await {
                Ok(0) => {}
                Ok(removed) => tracing::info!(removed, "purged stale refresh tokens"),
                Err(error) => tracing::error!(%error, "failed to purge stale refresh tokens"),
            }
        }
    })
}
