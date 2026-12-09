use axum::{
    Json, Router,
    extract::State,
    http::StatusCode,
    routing::{get, post},
};
use uuid::Uuid;

use crate::{
    auth::AuthUser,
    error::{AppResult, ErrorResponse},
    models::playback::{
        CreatePlaybackSessionRequest, PlaybackEventRequest, PlaybackProgressRequest, PlaybackProgressResponse,
        PlaybackSessionView, UpdatePlaybackSessionRequest,
    },
    services::playback as playback_service,
    state::AppState,
    utils::{ApiPath, ApiResponse, ValidatedJson},
};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/sessions", post(create_session))
        .route("/sessions/latest", get(latest_session))
        .route("/sessions/{id}", get(get_session).patch(update_session).delete(delete_session))
        .route("/events", post(playback_event))
        .route("/progress", post(playback_progress))
}

#[utoipa::path(
    post, path = "/api/v1/playback/sessions", tag = "playback",
    request_body = CreatePlaybackSessionRequest,
    responses(
        (status = 201, description = "Session created. `playback.source` is null when no authorized source exists; `playback.availability.reason` explains why.", body = ApiResponse<PlaybackSessionView>),
        (status = 400, description = "Invalid request", body = ErrorResponse),
        (status = 401, description = "Not signed in", body = ErrorResponse),
        (status = 404, description = "Song not found", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn create_session(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<CreatePlaybackSessionRequest>,
) -> AppResult<(StatusCode, Json<ApiResponse<PlaybackSessionView>>)> {
    Ok(ApiResponse::created(playback_service::create(&state, user, req).await?))
}

#[utoipa::path(
    get, path = "/api/v1/playback/sessions/latest", tag = "playback",
    responses(
        (status = 200, description = "Most recent session (resume playback) with a fresh source", body = ApiResponse<PlaybackSessionView>),
        (status = 404, description = "No sessions", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn latest_session(
    State(state): State<AppState>,
    user: AuthUser,
) -> AppResult<Json<ApiResponse<PlaybackSessionView>>> {
    Ok(ApiResponse::ok(playback_service::latest(&state, user).await?))
}

#[utoipa::path(
    get, path = "/api/v1/playback/sessions/{id}", tag = "playback",
    params(("id" = Uuid, Path, description = "Session id")),
    responses(
        (status = 200, description = "Session with a freshly signed source (use after a URL expires)", body = ApiResponse<PlaybackSessionView>),
        (status = 404, description = "Session not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn get_session(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
) -> AppResult<Json<ApiResponse<PlaybackSessionView>>> {
    Ok(ApiResponse::ok(playback_service::get(&state, user, id).await?))
}

#[utoipa::path(
    patch, path = "/api/v1/playback/sessions/{id}", tag = "playback",
    params(("id" = Uuid, Path, description = "Session id")),
    request_body = UpdatePlaybackSessionRequest,
    responses(
        (status = 200, description = "Updated session. `queue_ended` is true when `next` ran past the end with repeat off.", body = ApiResponse<PlaybackSessionView>),
        (status = 400, description = "Invalid request", body = ErrorResponse),
        (status = 404, description = "Session not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn update_session(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
    ValidatedJson(req): ValidatedJson<UpdatePlaybackSessionRequest>,
) -> AppResult<Json<ApiResponse<PlaybackSessionView>>> {
    Ok(ApiResponse::ok(playback_service::update(&state, user, id, req).await?))
}

#[utoipa::path(
    delete, path = "/api/v1/playback/sessions/{id}", tag = "playback",
    params(("id" = Uuid, Path, description = "Session id")),
    responses(
        (status = 204, description = "Session ended"),
        (status = 404, description = "Session not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn delete_session(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
) -> AppResult<StatusCode> {
    playback_service::end(&state, user, id).await?;
    Ok(StatusCode::NO_CONTENT)
}

#[utoipa::path(
    post, path = "/api/v1/playback/events", tag = "playback",
    request_body = PlaybackEventRequest,
    responses(
        (status = 200, description = "Event applied. `complete`/`skip` advance the queue and return the next song's source.", body = ApiResponse<PlaybackSessionView>),
        (status = 400, description = "Invalid event", body = ErrorResponse),
        (status = 404, description = "Session not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn playback_event(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<PlaybackEventRequest>,
) -> AppResult<Json<ApiResponse<PlaybackSessionView>>> {
    Ok(ApiResponse::ok(playback_service::event(&state, user, req).await?))
}

#[utoipa::path(
    post, path = "/api/v1/playback/progress", tag = "playback",
    request_body = PlaybackProgressRequest,
    responses(
        (status = 200, description = "Progress stored", body = ApiResponse<PlaybackProgressResponse>),
        (status = 400, description = "Invalid progress", body = ErrorResponse),
        (status = 404, description = "Session not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn playback_progress(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<PlaybackProgressRequest>,
) -> AppResult<Json<ApiResponse<PlaybackProgressResponse>>> {
    Ok(ApiResponse::ok(playback_service::progress(&state, user, req).await?))
}
