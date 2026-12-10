use axum::{
    Json, Router,
    body::Bytes,
    extract::State,
    http::{HeaderMap, header::USER_AGENT},
    response::{IntoResponse, Response},
    routing::{get, post},
};
use axum_extra::extract::cookie::CookieJar;

use crate::{
    auth::{
        AuthUser, MaybeAuthUser,
        cookies::{clear_session_cookies, refresh_cookie, set_session_cookies, verify_csrf},
        tokens::generate_token,
    },
    error::{AppError, AppResult, ErrorResponse},
    middleware::ClientIp,
    models::{
        auth::{AuthResponse, GoogleSignInRequest, RefreshRequest, TokenResponse},
        user::{Platform, UserDto},
    },
    services::{
        auth::{self as auth_service, ClientInfo, SignIn},
        users as user_service,
    },
    state::AppState,
    utils::{ApiResponse, MessageResponse, ValidatedJson},
};

/// Google (through Firebase) is the only sign-in method: there is no password
/// registration, password login or password change.
pub fn router() -> Router<AppState> {
    Router::new()
        .route("/google", post(google))
        .route("/refresh", post(refresh))
        .route("/logout", post(logout))
        .route("/me", get(me))
}

fn client_info(ip: String, headers: &HeaderMap) -> ClientInfo {
    ClientInfo { ip, user_agent: headers.get(USER_AGENT).and_then(|v| v.to_str().ok()).map(str::to_owned) }
}

/// Browsers receive the refresh token as an HttpOnly cookie (plus a CSRF
/// token); other clients receive it in the body.
fn deliver(state: &AppState, jar: CookieJar, platform: Platform, sign_in: SignIn) -> (CookieJar, AuthResponse) {
    let SignIn { user, session, is_new_user } = sign_in;
    let (jar, refresh_token, csrf_token) = if platform == Platform::Web {
        let csrf = generate_token();
        (set_session_cookies(jar, session.refresh_token, csrf.clone(), &state.config.auth), None, Some(csrf))
    } else {
        (jar, Some(session.refresh_token), None)
    };
    let response = AuthResponse {
        user,
        is_new_user,
        access_token: session.access.token,
        token_type: "Bearer".into(),
        expires_in: session.access.expires_in,
        refresh_token,
        refresh_expires_in: session.refresh_expires_in,
        csrf_token,
        device_id: session.device_id.unwrap_or_default(),
    };
    (jar, response)
}

#[utoipa::path(
    post, path = "/api/v1/auth/google", tag = "auth",
    request_body = GoogleSignInRequest,
    responses(
        (status = 200, description = "Signed in. `is_new_user` is true when this call created the account; `user.onboarding_completed` says whether to show onboarding.", body = ApiResponse<AuthResponse>),
        (status = 400, description = "Missing or malformed ID token", body = ErrorResponse),
        (status = 401, description = "ID token invalid, expired, for another project or not from Google sign-in", body = ErrorResponse),
        (status = 403, description = "Account disabled", body = ErrorResponse),
        (status = 429, description = "Too many sign-ins from this address", body = ErrorResponse),
        (status = 503, description = "Google sign-in not configured, or Google's keys unreachable", body = ErrorResponse),
    )
)]
pub async fn google(
    State(state): State<AppState>,
    ClientIp(ip): ClientIp,
    headers: HeaderMap,
    jar: CookieJar,
    ValidatedJson(req): ValidatedJson<GoogleSignInRequest>,
) -> AppResult<(CookieJar, Json<ApiResponse<AuthResponse>>)> {
    let platform = req.platform;
    let sign_in = auth_service::google_sign_in(&state, req, &client_info(ip, &headers)).await?;
    let (jar, body) = deliver(&state, jar, platform, sign_in);
    Ok((jar, ApiResponse::ok(body)))
}

fn parse_refresh_body(body: &Bytes) -> AppResult<RefreshRequest> {
    if body.iter().all(u8::is_ascii_whitespace) {
        return Ok(RefreshRequest::default());
    }
    serde_json::from_slice(body).map_err(|e| AppError::validation(format!("Invalid JSON body: {e}")))
}

#[utoipa::path(
    post, path = "/api/v1/auth/refresh", tag = "auth",
    request_body(content = RefreshRequest, description = "Mobile clients send the refresh token; browsers send an empty body with the cookie and X-CSRF-Token header"),
    params(("X-CSRF-Token" = Option<String>, Header, description = "Required when using the refresh cookie")),
    responses(
        (status = 200, description = "New access token (and rotated refresh token)", body = ApiResponse<TokenResponse>),
        (status = 401, description = "Refresh token invalid, expired or reused", body = ErrorResponse),
        (status = 403, description = "CSRF token missing or invalid", body = ErrorResponse),
    )
)]
pub async fn refresh(
    State(state): State<AppState>,
    ClientIp(ip): ClientIp,
    headers: HeaderMap,
    jar: CookieJar,
    body: Bytes,
) -> Response {
    let client = client_info(ip, &headers);
    let body = match parse_refresh_body(&body) {
        Ok(body) => body,
        Err(error) => return error.into_response(),
    };

    // Mobile / API clients: token in the body.
    if let Some(token) = body.refresh_token.filter(|t| !t.is_empty()) {
        return match auth_service::refresh(&state, &token, &client).await {
            Ok(session) => ApiResponse::ok(TokenResponse {
                access_token: session.access.token,
                token_type: "Bearer".into(),
                expires_in: session.access.expires_in,
                refresh_token: Some(session.refresh_token),
                refresh_expires_in: session.refresh_expires_in,
                csrf_token: None,
            })
            .into_response(),
            Err(error) => error.into_response(),
        };
    }

    // Browsers: HttpOnly cookie + double-submit CSRF header. Without a
    // cookie there is no session (401); with one, CSRF must match (403).
    let Some(token) = refresh_cookie(&jar) else {
        return AppError::Unauthorized("Missing refresh token".into()).into_response();
    };
    if let Err(error) = verify_csrf(&jar, &headers) {
        return error.into_response();
    }
    match auth_service::refresh(&state, &token, &client).await {
        Ok(session) => {
            let csrf = generate_token();
            let jar = set_session_cookies(jar, session.refresh_token, csrf.clone(), &state.config.auth);
            let body = TokenResponse {
                access_token: session.access.token,
                token_type: "Bearer".into(),
                expires_in: session.access.expires_in,
                refresh_token: None,
                refresh_expires_in: session.refresh_expires_in,
                csrf_token: Some(csrf),
            };
            (jar, ApiResponse::ok(body)).into_response()
        }
        // A dead cookie is removed so the browser stops presenting it.
        Err(error @ AppError::Unauthorized(_)) => {
            (clear_session_cookies(jar, &state.config.auth), error).into_response()
        }
        Err(error) => error.into_response(),
    }
}

#[utoipa::path(
    post, path = "/api/v1/auth/logout", tag = "auth",
    request_body(content = RefreshRequest, description = "Optional refresh token (mobile clients)"),
    params(("X-CSRF-Token" = Option<String>, Header, description = "Required when signing out with the refresh cookie")),
    responses(
        (status = 200, description = "Session revoked", body = ApiResponse<MessageResponse>),
        (status = 403, description = "CSRF token missing or invalid", body = ErrorResponse),
    ),
    security((), ("bearer_auth" = []))
)]
pub async fn logout(
    State(state): State<AppState>,
    MaybeAuthUser(user): MaybeAuthUser,
    headers: HeaderMap,
    jar: CookieJar,
    body: Bytes,
) -> Response {
    let result: AppResult<()> = async {
        let body = parse_refresh_body(&body)?;
        if let Some(user) = user {
            auth_service::logout_session(&state, user.session_id).await?;
        }
        if let Some(token) = body.refresh_token.filter(|t| !t.is_empty()) {
            auth_service::logout_with_refresh_token(&state, &token).await?;
        } else if let Some(token) = refresh_cookie(&jar) {
            verify_csrf(&jar, &headers)?;
            auth_service::logout_with_refresh_token(&state, &token).await?;
        }
        Ok(())
    }
    .await;
    match result {
        Ok(()) => (clear_session_cookies(jar, &state.config.auth), ApiResponse::ok(MessageResponse::new("Signed out")))
            .into_response(),
        Err(error) => error.into_response(),
    }
}

#[utoipa::path(
    get, path = "/api/v1/auth/me", tag = "auth",
    responses(
        (status = 200, description = "The signed-in user", body = ApiResponse<UserDto>),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn me(State(state): State<AppState>, user: AuthUser) -> AppResult<Json<ApiResponse<UserDto>>> {
    Ok(ApiResponse::ok(user_service::me(&state, user.user_id).await?))
}
