use std::collections::HashMap;

use axum::{
    Json, Router,
    extract::State,
    http::StatusCode,
    routing::{delete, get},
};

use crate::{
    auth::AuthUser,
    error::{AppResult, ErrorResponse},
    models::library::{
        AddFavoriteRequest, AddFavoriteResponse, FavoriteDto, FavoriteStatusQuery, FollowArtistRequest,
        FollowedArtistDto, HistoryEntryDto, RecentlyPlayedDto, RecentlyPlayedQuery,
    },
    services::library as library_service,
    state::AppState,
    utils::{ApiPath, ApiResponse, MessageResponse, Pagination, ValidatedJson, ValidatedQuery, validation::seokey},
};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/favorites", get(list_favorites).post(add_favorite))
        // A song whose seokey is literally "status" can still be removed.
        .route("/favorites/status", get(favorite_status).delete(remove_status_favorite))
        .route("/favorites/{seokey}", delete(remove_favorite))
        .route("/history", get(list_history).delete(clear_history))
        .route("/recently-played", get(recently_played))
        .route("/artists", get(followed_artists).post(follow_artist))
        .route("/artists/{seokey}", delete(unfollow_artist))
}

#[utoipa::path(
    get, path = "/api/v1/library/favorites", tag = "library", params(Pagination),
    responses(
        (status = 200, description = "Favourite songs, newest first", body = ApiResponse<Vec<FavoriteDto>>),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn list_favorites(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(page): ValidatedQuery<Pagination>,
) -> AppResult<Json<ApiResponse<Vec<FavoriteDto>>>> {
    let (items, meta) = library_service::favorites(&state, user.user_id, page.resolve()?).await?;
    Ok(ApiResponse::paginated(items, meta))
}

#[utoipa::path(
    post, path = "/api/v1/library/favorites", tag = "library",
    request_body = AddFavoriteRequest,
    responses(
        (status = 201, description = "Added to favourites", body = ApiResponse<AddFavoriteResponse>),
        (status = 200, description = "Already a favourite", body = ApiResponse<AddFavoriteResponse>),
        (status = 404, description = "Song not found", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn add_favorite(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<AddFavoriteRequest>,
) -> AppResult<(StatusCode, Json<ApiResponse<AddFavoriteResponse>>)> {
    let result = library_service::add_favorite(&state, user.user_id, req.song_seokey).await?;
    let status = if result.created { StatusCode::CREATED } else { StatusCode::OK };
    Ok((status, ApiResponse::ok(result)))
}

#[utoipa::path(
    get, path = "/api/v1/library/favorites/status", tag = "library", params(FavoriteStatusQuery),
    responses(
        (status = 200, description = "Map of seokey to favourite flag", body = ApiResponse<HashMap<String, bool>>),
        (status = 400, description = "Invalid seokeys", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn favorite_status(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<FavoriteStatusQuery>,
) -> AppResult<Json<ApiResponse<HashMap<String, bool>>>> {
    Ok(ApiResponse::ok(library_service::favorite_status(&state, user.user_id, query.keys()?).await?))
}

#[utoipa::path(
    delete, path = "/api/v1/library/favorites/{seokey}", tag = "library",
    params(("seokey" = String, Path, description = "Song seokey")),
    responses(
        (status = 204, description = "Removed from favourites"),
        (status = 404, description = "Not a favourite", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn remove_favorite(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(key): ApiPath<String>,
) -> AppResult<StatusCode> {
    seokey("seokey", &key)?;
    library_service::remove_favorite(&state, user.user_id, &key).await?;
    Ok(StatusCode::NO_CONTENT)
}

async fn remove_status_favorite(State(state): State<AppState>, user: AuthUser) -> AppResult<StatusCode> {
    library_service::remove_favorite(&state, user.user_id, "status").await?;
    Ok(StatusCode::NO_CONTENT)
}

#[utoipa::path(
    get, path = "/api/v1/library/history", tag = "library", params(Pagination),
    responses(
        (status = 200, description = "Listening history, newest first", body = ApiResponse<Vec<HistoryEntryDto>>),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn list_history(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(page): ValidatedQuery<Pagination>,
) -> AppResult<Json<ApiResponse<Vec<HistoryEntryDto>>>> {
    let (items, meta) = library_service::history(&state, user.user_id, page.resolve()?).await?;
    Ok(ApiResponse::paginated(items, meta))
}

#[utoipa::path(
    delete, path = "/api/v1/library/history", tag = "library",
    responses((status = 200, description = "History cleared", body = ApiResponse<MessageResponse>)),
    security(("bearer_auth" = []))
)]
pub async fn clear_history(
    State(state): State<AppState>,
    user: AuthUser,
) -> AppResult<Json<ApiResponse<MessageResponse>>> {
    let removed = library_service::clear_history(&state, user.user_id).await?;
    Ok(ApiResponse::ok(MessageResponse::new(format!("Removed {removed} history entries"))))
}

#[utoipa::path(
    get, path = "/api/v1/library/recently-played", tag = "library", params(RecentlyPlayedQuery),
    responses(
        (status = 200, description = "Recently played songs, albums, artists, playlists and charts", body = ApiResponse<Vec<RecentlyPlayedDto>>),
        (status = 400, description = "Invalid query", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn recently_played(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<RecentlyPlayedQuery>,
) -> AppResult<Json<ApiResponse<Vec<RecentlyPlayedDto>>>> {
    let items =
        library_service::recently_played(&state, user.user_id, query.entity_type.as_deref(), query.limit.unwrap_or(20))
            .await?;
    Ok(ApiResponse::ok(items))
}

#[utoipa::path(
    get, path = "/api/v1/library/artists", tag = "library", params(Pagination),
    responses((status = 200, description = "Followed artists", body = ApiResponse<Vec<FollowedArtistDto>>)),
    security(("bearer_auth" = []))
)]
pub async fn followed_artists(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(page): ValidatedQuery<Pagination>,
) -> AppResult<Json<ApiResponse<Vec<FollowedArtistDto>>>> {
    let (items, meta) = library_service::followed_artists(&state, user.user_id, page.resolve()?).await?;
    Ok(ApiResponse::paginated(items, meta))
}

#[utoipa::path(
    post, path = "/api/v1/library/artists", tag = "library",
    request_body = FollowArtistRequest,
    responses(
        (status = 201, description = "Now following", body = ApiResponse<MessageResponse>),
        (status = 200, description = "Already following", body = ApiResponse<MessageResponse>),
        (status = 404, description = "Artist not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn follow_artist(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<FollowArtistRequest>,
) -> AppResult<(StatusCode, Json<ApiResponse<MessageResponse>>)> {
    let created = library_service::follow(&state, user.user_id, &req.artist_seokey).await?;
    let status = if created { StatusCode::CREATED } else { StatusCode::OK };
    Ok((status, ApiResponse::ok(MessageResponse::new("Following artist"))))
}

#[utoipa::path(
    delete, path = "/api/v1/library/artists/{seokey}", tag = "library",
    params(("seokey" = String, Path, description = "Artist seokey")),
    responses(
        (status = 204, description = "Unfollowed"),
        (status = 404, description = "Not following", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn unfollow_artist(
    State(state): State<AppState>,
    user: AuthUser,
    ApiPath(key): ApiPath<String>,
) -> AppResult<StatusCode> {
    seokey("seokey", &key)?;
    library_service::unfollow(&state, user.user_id, &key).await?;
    Ok(StatusCode::NO_CONTENT)
}
