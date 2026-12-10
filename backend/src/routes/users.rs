use axum::{
    Json, Router,
    extract::State,
    http::StatusCode,
    routing::{delete, get},
};
use uuid::Uuid;

use crate::{
    auth::AuthUser,
    error::{AppResult, ErrorResponse},
    models::{
        auth::DeleteAccountRequest,
        personalization::{PreferencesDto, UpdatePreferencesRequest},
        user::{DeviceDto, UpdateProfileRequest, UserDto, UserSettings},
    },
    services::{preferences as preference_service, users as user_service},
    state::AppState,
    utils::{ApiPath, ApiResponse, ValidatedJson},
};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/me", get(get_me).patch(update_me).delete(delete_me))
        .route("/me/settings", get(get_settings).put(put_settings))
        .route("/me/preferences", get(get_preferences).put(put_preferences))
        .route("/me/devices", get(list_devices))
        .route("/me/devices/{id}", delete(delete_device))
}

#[utoipa::path(
    get, path = "/api/v1/users/me", tag = "users",
    responses(
        (status = 200, description = "Your profile", body = ApiResponse<UserDto>),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn get_me(State(state): State<AppState>, user: AuthUser) -> AppResult<Json<ApiResponse<UserDto>>> {
    Ok(ApiResponse::ok(user_service::me(&state, user.user_id).await?))
}

#[utoipa::path(
    patch, path = "/api/v1/users/me", tag = "users",
    request_body = UpdateProfileRequest,
    responses(
        (status = 200, description = "Profile updated", body = ApiResponse<UserDto>),
        (status = 400, description = "Invalid input", body = ErrorResponse),
        (status = 409, description = "Username taken", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn update_me(
    State(state): State<AppState>,
    user: AuthUser,
    Json(req): Json<UpdateProfileRequest>,
) -> AppResult<Json<ApiResponse<UserDto>>> {
    Ok(ApiResponse::ok(user_service::update_me(&state, user.user_id, req).await?))
}

#[utoipa::path(
    get, path = "/api/v1/users/me/settings", tag = "users",
    responses((status = 200, description = "Your settings", body = ApiResponse<UserSettings>)),
    security(("bearer_auth" = []))
)]
pub async fn get_settings(State(state): State<AppState>, user: AuthUser) -> AppResult<Json<ApiResponse<UserSettings>>> {
    Ok(ApiResponse::ok(user_service::settings(&state, user.user_id).await?))
}

#[utoipa::path(
    put, path = "/api/v1/users/me/settings", tag = "users",
    request_body = UserSettings,
    responses(
        (status = 200, description = "Settings replaced", body = ApiResponse<UserSettings>),
        (status = 400, description = "Invalid settings", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn put_settings(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(settings): ValidatedJson<UserSettings>,
) -> AppResult<Json<ApiResponse<UserSettings>>> {
    Ok(ApiResponse::ok(user_service::update_settings(&state, user.user_id, settings).await?))
}

#[utoipa::path(
    get, path = "/api/v1/users/me/devices", tag = "users",
    responses((status = 200, description = "Signed-in devices", body = ApiResponse<Vec<DeviceDto>>)),
    security(("bearer_auth" = []))
)]
pub async fn list_devices(
    State(state): State<AppState>,
    user: AuthUser,
) -> AppResult<Json<ApiResponse<Vec<DeviceDto>>>> {
    Ok(ApiResponse::ok(user_service::devices(&state, user).await?))
}

#[utoipa::path(
    delete, path = "/api/v1/users/me/devices/{id}", tag = "users",
    params(("id" = Uuid, Path, description = "Device id")),
    responses(
        (status = 204, description = "Device signed out"),
        (status = 404, description = "Device not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn delete_device(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
) -> AppResult<StatusCode> {
    user_service::delete_device(&state, user, id).await?;
    Ok(StatusCode::NO_CONTENT)
}

#[utoipa::path(
    delete, path = "/api/v1/users/me", tag = "users",
    request_body = DeleteAccountRequest,
    responses(
        (status = 204, description = "Account and all of its data deleted"),
        (status = 401, description = "Not signed in, or the Google token is invalid", body = ErrorResponse),
        (status = 403, description = "Token belongs to another Google account, or the sign-in is not recent", body = ErrorResponse),
        (status = 429, description = "Too many attempts", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn delete_me(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<DeleteAccountRequest>,
) -> AppResult<StatusCode> {
    user_service::delete_account(&state, user, req).await?;
    Ok(StatusCode::NO_CONTENT)
}

#[utoipa::path(
    get, path = "/api/v1/users/me/preferences", tag = "users",
    responses((status = 200, description = "Languages, genres and favourite artists", body = ApiResponse<PreferencesDto>)),
    security(("bearer_auth" = []))
)]
pub async fn get_preferences(
    State(state): State<AppState>,
    user: AuthUser,
) -> AppResult<Json<ApiResponse<PreferencesDto>>> {
    Ok(ApiResponse::ok(preference_service::get(&state, user.user_id).await?))
}

#[utoipa::path(
    put, path = "/api/v1/users/me/preferences", tag = "users",
    request_body = UpdatePreferencesRequest,
    responses(
        (status = 200, description = "Preferences saved", body = ApiResponse<PreferencesDto>),
        (status = 400, description = "Unknown language, genre or artist", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn put_preferences(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<UpdatePreferencesRequest>,
) -> AppResult<Json<ApiResponse<PreferencesDto>>> {
    Ok(ApiResponse::ok(preference_service::update(&state, user.user_id, req).await?))
}
