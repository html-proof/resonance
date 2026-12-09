use axum::{
    Json, Router,
    body::Bytes,
    extract::State,
    http::{HeaderMap, StatusCode, header::USER_AGENT},
    response::{IntoResponse, Response},
    routing::{get, post, put},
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
        auth::{AuthResponse, ChangePasswordRequest, LoginRequest, RefreshRequest, RegisterRequest, TokenResponse},
        user::{Platform, UserDto},
    },
    services::{
        auth::{self as auth_service, ClientInfo, IssuedSession},
        users as user_service,
    },
    state::AppState,
    utils::{ApiResponse, MessageResponse, ValidatedJson},
};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/register", post(register))
        .route("/login", post(login))
        .route("/refresh", post(refresh))
        .route("/logout", post(logout))
        .route("/me", get(me))
        .route("/password", put(change_password))
}

fn client_info(ip: String, headers: &HeaderMap) -> ClientInfo {
    ClientInfo { ip, user_agent: headers.get(USER_AGENT).and_then(|v| v.to_str().ok()).map(str::to_owned) }
}

/// Browsers receive the refresh token as an HttpOnly cookie (plus a CSRF
/// token); other clients receive it in the body.
fn deliver(
    state: &AppState,
    jar: CookieJar,
    platform: Platform,
    user: UserDto,
    session: IssuedSession,
) -> (CookieJar, AuthResponse) {
    let (jar, refresh_token, csrf_token) = if platform == Platform::Web {
        let csrf = generate_token();
        (set_session_cookies(jar, session.refresh_token, csrf.clone(), &state.config.auth), None, Some(csrf))
    } else {
        (jar, Some(session.refresh_token), None)
    };
    let response = AuthResponse {
        user,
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
    post, path = "/api/v1/auth/register", tag = "auth",
    request_body = RegisterRequest,
    responses(
        (status = 201, description = "Account created and signed in", body = ApiResponse<AuthResponse>),
        (status = 400, description = "Invalid input", body = ErrorResponse),
        (status = 409, description = "Email or username already in use", body = ErrorResponse),
        (status = 429, description = "Too many registrations from this address", body = ErrorResponse),
    )
)]
pub async fn register(
    State(state): State<AppState>,
    ClientIp(ip): ClientIp,
    headers: HeaderMap,
    jar: CookieJar,
    ValidatedJson(req): ValidatedJson<RegisterRequest>,
) -> AppResult<(StatusCode, CookieJar, Json<ApiResponse<AuthResponse>>)> {
    let platform = req.platform;
    let (user, session) = auth_service::register(&state, req, &client_info(ip, &headers)).await?;
    let (jar, body) = deliver(&state, jar, platform, user, session);
    let (status, json) = ApiResponse::created(body);
    Ok((status, jar, json))
}

#[utoipa::path(
    post, path = "/api/v1/auth/login", tag = "auth",
    request_body = LoginRequest,
    responses(
        (status = 200, description = "Signed in", body = ApiResponse<AuthResponse>),
        (status = 400, description = "Invalid input", body = ErrorResponse),
        (status = 401, description = "Invalid email or password", body = ErrorResponse),
        (status = 403, description = "Account disabled", body = ErrorResponse),
        (status = 429, description = "Too many attempts", body = ErrorResponse),
    )
)]
pub async fn login(
    State(state): State<AppState>,
    ClientIp(ip): ClientIp,
    headers: HeaderMap,
    jar: CookieJar,
    ValidatedJson(req): ValidatedJson<LoginRequest>,
) -> AppResult<(CookieJar, Json<ApiResponse<AuthResponse>>)> {
    let platform = req.platform;
    let (user, session) = auth_service::login(&state, req, &client_info(ip, &headers)).await?;
    let (jar, body) = deliver(&state, jar, platform, user, session);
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

#[utoipa::path(
    put, path = "/api/v1/auth/password", tag = "auth",
    request_body = ChangePasswordRequest,
    responses(
        (status = 200, description = "Password changed; other sessions were signed out", body = ApiResponse<MessageResponse>),
        (status = 400, description = "Current password incorrect or new password invalid", body = ErrorResponse),
        (status = 401, description = "Not signed in", body = ErrorResponse),
        (status = 429, description = "Too many attempts", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn change_password(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<ChangePasswordRequest>,
) -> AppResult<Json<ApiResponse<MessageResponse>>> {
    auth_service::change_password(&state, user, req).await?;
    Ok(ApiResponse::ok(MessageResponse::new("Password changed. Other sessions have been signed out.")))
}
