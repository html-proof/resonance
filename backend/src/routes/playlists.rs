use axum::{
    Json, Router,
    extract::State,
    http::StatusCode,
    routing::{delete, post, put},
};
use uuid::Uuid;

use crate::{
    auth::AuthUser,
    error::{AppResult, ErrorResponse},
    models::playlist::{
        AddTracksRequest, AddTracksResponse, CreatePlaylistRequest, PlaylistDetailDto, PlaylistDto,
        ReorderTracksRequest, UpdatePlaylistRequest,
    },
    services::playlists as playlist_service,
    state::AppState,
    utils::{ApiPath, ApiResponse, Pagination, ValidatedJson, ValidatedQuery, validation::seokey},
};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/", post(create_playlist).get(list_playlists))
        .route("/{id}", axum::routing::get(get_playlist).patch(update_playlist).delete(delete_playlist))
        .route("/{id}/tracks", post(add_tracks))
        // A song whose seokey is literally "reorder" can still be removed.
        .route("/{id}/tracks/reorder", put(reorder_tracks).delete(remove_reorder_track))
        .route("/{id}/tracks/{seokey}", delete(remove_track))
}

#[utoipa::path(
    post, path = "/api/v1/playlists", tag = "playlists",
    request_body = CreatePlaylistRequest,
    responses(
        (status = 201, description = "Playlist created", body = ApiResponse<PlaylistDto>),
        (status = 400, description = "Invalid input", body = ErrorResponse),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn create_playlist(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<CreatePlaylistRequest>,
) -> AppResult<(StatusCode, Json<ApiResponse<PlaylistDto>>)> {
    Ok(ApiResponse::created(playlist_service::create(&state, user.user_id, req).await?))
}

#[utoipa::path(
    get, path = "/api/v1/playlists", tag = "playlists", params(Pagination),
    responses(
        (status = 200, description = "Your playlists, most recently updated first", body = ApiResponse<Vec<PlaylistDto>>),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn list_playlists(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(page): ValidatedQuery<Pagination>,
) -> AppResult<Json<ApiResponse<Vec<PlaylistDto>>>> {
    let (items, meta) = playlist_service::list(&state, user.user_id, page.resolve()?).await?;
    Ok(ApiResponse::paginated(items, meta))
}

#[utoipa::path(
    get, path = "/api/v1/playlists/{id}", tag = "playlists",
    params(("id" = Uuid, Path, description = "Playlist id"), Pagination),
    responses(
        (status = 200, description = "Playlist with a page of tracks (default 100 per page). Private playlists of other users return 404.", body = ApiResponse<PlaylistDetailDto>),
        (status = 404, description = "Playlist not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn get_playlist(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
    ValidatedQuery(page): ValidatedQuery<Pagination>,
) -> AppResult<Json<ApiResponse<PlaylistDetailDto>>> {
    let page = Pagination { per_page: page.per_page.or(Some(100)), ..page }.resolve()?;
    let (detail, meta) = playlist_service::detail(&state, id, user.user_id, page).await?;
    Ok(ApiResponse::paginated(detail, meta))
}

#[utoipa::path(
    patch, path = "/api/v1/playlists/{id}", tag = "playlists",
    params(("id" = Uuid, Path, description = "Playlist id")),
    request_body = UpdatePlaylistRequest,
    responses(
        (status = 200, description = "Playlist updated", body = ApiResponse<PlaylistDto>),
        (status = 400, description = "Invalid input", body = ErrorResponse),
        (status = 403, description = "Not your playlist", body = ErrorResponse),
        (status = 404, description = "Playlist not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn update_playlist(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
    Json(req): Json<UpdatePlaylistRequest>,
) -> AppResult<Json<ApiResponse<PlaylistDto>>> {
    Ok(ApiResponse::ok(playlist_service::update(&state, id, user.user_id, req).await?))
}

#[utoipa::path(
    delete, path = "/api/v1/playlists/{id}", tag = "playlists",
    params(("id" = Uuid, Path, description = "Playlist id")),
    responses(
        (status = 204, description = "Playlist deleted"),
        (status = 403, description = "Not your playlist", body = ErrorResponse),
        (status = 404, description = "Playlist not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn delete_playlist(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
) -> AppResult<StatusCode> {
    playlist_service::delete(&state, id, user.user_id).await?;
    Ok(StatusCode::NO_CONTENT)
}

#[utoipa::path(
    post, path = "/api/v1/playlists/{id}/tracks", tag = "playlists",
    params(("id" = Uuid, Path, description = "Playlist id")),
    request_body = AddTracksRequest,
    responses(
        (status = 200, description = "Tracks added (existing ones are skipped)", body = ApiResponse<AddTracksResponse>),
        (status = 400, description = "Invalid input or playlist full", body = ErrorResponse),
        (status = 403, description = "Not your playlist", body = ErrorResponse),
        (status = 404, description = "Playlist or song not found", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn add_tracks(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
    ValidatedJson(req): ValidatedJson<AddTracksRequest>,
) -> AppResult<Json<ApiResponse<AddTracksResponse>>> {
    Ok(ApiResponse::ok(playlist_service::add_tracks(&state, id, user.user_id, req).await?))
}

#[utoipa::path(
    delete, path = "/api/v1/playlists/{id}/tracks/{seokey}", tag = "playlists",
    params(("id" = Uuid, Path, description = "Playlist id"), ("seokey" = String, Path, description = "Song seokey")),
    responses(
        (status = 204, description = "Track removed; later tracks move up"),
        (status = 403, description = "Not your playlist", body = ErrorResponse),
        (status = 404, description = "Playlist or track not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn remove_track(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath((id, key)): ApiPath<(Uuid, String)>,
) -> AppResult<StatusCode> {
    seokey("seokey", &key)?;
    playlist_service::remove_track(&state, id, user.user_id, &key).await?;
    Ok(StatusCode::NO_CONTENT)
}

async fn remove_reorder_track(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
) -> AppResult<StatusCode> {
    playlist_service::remove_track(&state, id, user.user_id, "reorder").await?;
    Ok(StatusCode::NO_CONTENT)
}

#[utoipa::path(
    put, path = "/api/v1/playlists/{id}/tracks/reorder", tag = "playlists",
    params(("id" = Uuid, Path, description = "Playlist id")),
    request_body(content = ReorderTracksRequest, description = "Either the complete new order (`song_seokeys`) or a single move (`from_position` + `to_position`)"),
    responses(
        (status = 200, description = "New track order", body = ApiResponse<Vec<String>>),
        (status = 400, description = "Invalid order", body = ErrorResponse),
        (status = 403, description = "Not your playlist", body = ErrorResponse),
        (status = 404, description = "Playlist not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn reorder_tracks(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(id): ApiPath<Uuid>,
    Json(req): Json<ReorderTracksRequest>,
) -> AppResult<Json<ApiResponse<Vec<String>>>> {
    Ok(ApiResponse::ok(playlist_service::reorder(&state, id, user.user_id, req).await?))
}
