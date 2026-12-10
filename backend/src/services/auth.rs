//! Authentication: Google sign-in through Firebase, refresh-token rotation
//! with reuse detection, and logout.
//!
//! Google is the only way to sign in. The client signs in with the Firebase
//! SDK and exchanges the Firebase ID token for a Resonance session at
//! `POST /auth/google`. The Firebase UID is the account's permanent identity:
//! the same UID always reaches the same account on every device.
//!
//! A *session* is a refresh-token family created at sign-in. Access tokens carry
//! the session id (`sid`); revoking the family invalidates the session within
//! one request because the active flag cached by [`ensure_session_active`] is
//! deleted on revocation.

use std::time::Duration;

use chrono::Utc;
use rand::Rng;
use uuid::Uuid;

use crate::{
    auth::{
        firebase::FirebaseIdentity,
        jwt::IssuedToken,
        tokens::{generate_token, hash_token, looks_like_token},
    },
    cache::keys::{self, ttl},
    error::{AppError, AppResult},
    middleware::rate_limit::{self, Rule},
    models::{
        auth::GoogleSignInRequest,
        user::{Platform, UserDto, UserRecord},
    },
    repositories::{
        devices, refresh_tokens,
        users::{self, NewGoogleUser},
    },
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

pub struct SignIn {
    pub user: UserDto,
    pub session: IssuedSession,
    pub is_new_user: bool,
}

fn default_device_name(platform: Platform) -> &'static str {
    match platform {
        Platform::Web => "Web browser",
        Platform::Android => "Android device",
        Platform::Ios => "iOS device",
        Platform::Other => "Unknown device",
    }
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

/// A username derived from the Google profile: lowercase letters, digits,
/// `_` and `.`, 3-24 characters. Usernames are display handles only.
pub fn username_base(email: Option<&str>, name: Option<&str>) -> String {
    let source = email.and_then(|e| e.split('@').next()).filter(|s| !s.is_empty()).or(name).unwrap_or("listener");
    let mut base: String = source
        .chars()
        .filter_map(|c| {
            let c = c.to_ascii_lowercase();
            if c.is_ascii_alphanumeric() || c == '_' {
                Some(c)
            } else if c == '.' || c == '-' || c == ' ' || c == '+' {
                Some('_')
            } else {
                None
            }
        })
        .collect();
    while base.contains("__") {
        base = base.replace("__", "_");
    }
    let mut base = base.trim_matches('_').chars().take(24).collect::<String>();
    if base.chars().count() < 3 {
        base = format!("listener{base}");
    }
    base.trim_end_matches('_').to_owned()
}

async fn unique_username(state: &AppState, identity: &FirebaseIdentity) -> AppResult<String> {
    let base = username_base(identity.email.as_deref(), identity.name.as_deref());
    if !users::username_taken(&state.db, &base).await? {
        return Ok(base);
    }
    for _ in 0..8 {
        let candidate = format!("{base}_{:04}", rand::thread_rng().gen_range(0..10_000));
        if !users::username_taken(&state.db, &candidate).await? {
            return Ok(candidate);
        }
    }
    Ok(format!("{base}_{}", &Uuid::new_v4().simple().to_string()[..8]))
}

fn is_unique_violation(error: &sqlx::Error) -> bool {
    matches!(error, sqlx::Error::Database(db) if db.code().as_deref() == Some("23505"))
}

/// Signs in with a verified Firebase identity, creating the account on first
/// use. Returns the account, a new session and whether the account is new.
pub async fn google_sign_in(state: &AppState, req: GoogleSignInRequest, client: &ClientInfo) -> AppResult<SignIn> {
    let rule = Rule::new("sign-in", state.config.rate_limit.sign_ins_per_15_minutes, Duration::from_secs(15 * 60));
    rate_limit::check(state, rule, &client.ip).await?;

    let identity = state.firebase.verify(&req.id_token).await.inspect_err(|error| {
        tracing::info!(ip = %client.ip, %error, "rejected Google sign-in token");
    })?;
    let device_name = req.device_name.as_deref().unwrap_or(default_device_name(req.platform));

    // A concurrent first sign-in with the same UID loses the unique-index
    // race; retrying finds the account the other request created.
    for attempt in 0..2 {
        let username = unique_username(state, &identity).await?;
        match sign_in_once(state, &identity, &username, device_name, req.platform, client).await {
            Err(AppError::Internal(error))
                if attempt == 0 && error.downcast_ref::<sqlx::Error>().is_some_and(is_unique_violation) =>
            {
                tracing::debug!("concurrent first sign-in; retrying");
            }
            other => return other,
        }
    }
    Err(AppError::Conflict("Sign-in conflicted with another request; please try again".into()))
}

async fn sign_in_once(
    state: &AppState,
    identity: &FirebaseIdentity,
    username: &str,
    device_name: &str,
    platform: Platform,
    client: &ClientInfo,
) -> AppResult<SignIn> {
    let mut tx = state.db.begin().await?;
    let (user_id, is_new_user) = match users::find_by_firebase_uid(&mut tx, &identity.uid).await? {
        Some(user) => (active(user)?, false),
        None => match link_legacy_account(&mut tx, identity).await? {
            Some(user) => (active(user)?, false),
            None => {
                let email = identity.email.as_deref().unwrap_or_default();
                let new_user = NewGoogleUser {
                    firebase_uid: &identity.uid,
                    email: if email.is_empty() { "unknown@users.noreply" } else { email },
                    username,
                    display_name: identity.name.as_deref().map(|n| truncate(n, 64)),
                    avatar_url: identity.picture.as_deref().filter(|p| p.len() <= 2048),
                    default_language: &state.config.default_language,
                };
                let id = users::create_google_user(&mut tx, &new_user).await.map_err(db_error)?;
                (id, true)
            }
        },
    };
    if !is_new_user {
        users::record_sign_in(
            &mut tx,
            user_id,
            identity.email.as_deref(),
            identity.picture.as_deref().filter(|p| p.len() <= 2048),
        )
        .await?;
    }
    let device_id = devices::create(&mut *tx, user_id, device_name, platform, client.user_agent.as_deref()).await?;
    let session = start_session(state, &mut tx, user_id, device_id).await?;
    tx.commit().await.map_err(db_error)?;

    tracing::info!(%user_id, is_new_user, platform = platform.as_str(), "Google sign-in");
    Ok(SignIn { user: load_user(state, user_id).await?, session, is_new_user })
}

fn db_error(error: sqlx::Error) -> AppError {
    AppError::Internal(anyhow::Error::new(error))
}

fn truncate(value: &str, max_chars: usize) -> &str {
    match value.char_indices().nth(max_chars) {
        Some((index, _)) => &value[..index],
        None => value,
    }
}

fn active(user: UserRecord) -> AppResult<Uuid> {
    if !user.is_active {
        return Err(AppError::Forbidden("This account has been disabled".into()));
    }
    Ok(user.id)
}

/// Links an account created before Google sign-in (email and password) the
/// first time its owner signs in with Google, so their playlists, favourites
/// and history carry over. Only a Google-verified address that matches exactly
/// one unlinked account is linked; afterwards the UID alone identifies it.
async fn link_legacy_account(
    tx: &mut sqlx::Transaction<'_, sqlx::Postgres>,
    identity: &FirebaseIdentity,
) -> AppResult<Option<UserRecord>> {
    let Some(email) = identity.email.as_deref().filter(|_| identity.email_verified) else {
        return Ok(None);
    };
    let mut candidates = users::find_unlinked_by_email(tx, email).await?;
    if candidates.len() != 1 {
        if candidates.len() > 1 {
            tracing::warn!(matches = candidates.len(), "several legacy accounts share an email; not linking");
        }
        return Ok(None);
    }
    let user = candidates.remove(0);
    users::link_firebase_uid(tx, user.id, &identity.uid).await?;
    tracing::info!(user_id = %user.id, "linked legacy account to Google sign-in");
    Ok(Some(user))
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

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn usernames_come_from_the_email_local_part() {
        assert_eq!(username_base(Some("jane.doe+music@gmail.com"), None), "jane_doe_music");
        assert_eq!(username_base(Some("ab@x.com"), Some("Anita B")), "listenerab");
        assert_eq!(username_base(None, Some("Anita Bose")), "anita_bose");
        assert_eq!(username_base(None, Some("അനിത")), "listener");
        assert_eq!(username_base(Some("x".repeat(40).as_str()), None).len(), 24);
        for name in ["_a_", "a__b_c", "..."] {
            let u = username_base(Some(name), None);
            assert!(crate::utils::validation::validate_username(&u).is_ok(), "{u}");
        }
    }

    #[test]
    fn truncation_respects_characters() {
        assert_eq!(truncate("മലയാളം", 3), "മലയ");
        assert_eq!(truncate("abc", 10), "abc");
    }
}
