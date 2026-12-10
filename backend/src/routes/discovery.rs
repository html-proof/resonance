//! Server-driven discovery: everything a client needs to render onboarding and
//! browsing comes from here, backed by the server-owned catalogue. Requires
//! authentication like the rest of the catalogue routes.

use axum::{Json, Router, extract::State, routing::get};

use crate::{
    auth::AuthUser,
    error::{AppResult, ErrorResponse},
    models::{
        discovery::{
            ArtistsQuery, DiscoveryArtist, DiscoveryGenre, DiscoveryLanguage, DiscoverySearchQuery,
            DiscoverySearchResults, LanguagesFilterQuery, parse_id_list,
        },
        music::Song,
    },
    services::discovery,
    state::AppState,
    utils::{ApiResponse, ValidatedQuery},
};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/languages", get(languages))
        .route("/artists", get(artists))
        .route("/genres", get(genres))
        .route("/trending", get(trending))
        .route("/search", get(search))
}

#[utoipa::path(
    get, path = "/api/v1/discovery/languages", tag = "discovery",
    responses(
        (status = 200, description = "Languages with music in the catalogue, in display order. Empty until the first catalogue sync has run.", body = ApiResponse<Vec<DiscoveryLanguage>>),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn languages(
    State(state): State<AppState>,
    _user: AuthUser,
) -> AppResult<Json<ApiResponse<Vec<DiscoveryLanguage>>>> {
    Ok(ApiResponse::ok(discovery::languages(&state).await?))
}

#[utoipa::path(
    get, path = "/api/v1/discovery/artists", tag = "discovery", params(ArtistsQuery),
    responses(
        (status = 200, description = "A page of artists; `meta` has the total. Ranked by popularity, depth in the requested languages and trending status.", body = ApiResponse<Vec<DiscoveryArtist>>),
        (status = 400, description = "Invalid filter", body = ErrorResponse),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn artists(
    State(state): State<AppState>,
    _user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<ArtistsQuery>,
) -> AppResult<Json<ApiResponse<Vec<DiscoveryArtist>>>> {
    let (filter, page) = query.into_filter()?;
    let (artists, meta) = discovery::artists(&state, &filter, page).await?;
    Ok(ApiResponse::paginated(artists, meta))
}

#[utoipa::path(
    get, path = "/api/v1/discovery/genres", tag = "discovery", params(LanguagesFilterQuery),
    responses(
        (status = 200, description = "Genres with tracks in the requested languages, largest first", body = ApiResponse<Vec<DiscoveryGenre>>),
        (status = 400, description = "Invalid filter", body = ErrorResponse),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn genres(
    State(state): State<AppState>,
    _user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<LanguagesFilterQuery>,
) -> AppResult<Json<ApiResponse<Vec<DiscoveryGenre>>>> {
    let languages = parse_id_list("languages", query.languages.as_deref())?;
    Ok(ApiResponse::ok(discovery::genres(&state, &languages, query.limit.unwrap_or(50)).await?))
}

#[utoipa::path(
    get, path = "/api/v1/discovery/trending", tag = "discovery", params(LanguagesFilterQuery),
    responses(
        (status = 200, description = "Trending tracks in the requested languages, interleaved by rank", body = ApiResponse<Vec<Song>>),
        (status = 400, description = "Invalid filter", body = ErrorResponse),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn trending(
    State(state): State<AppState>,
    _user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<LanguagesFilterQuery>,
) -> AppResult<Json<ApiResponse<Vec<Song>>>> {
    let languages = parse_id_list("languages", query.languages.as_deref())?;
    Ok(ApiResponse::ok(discovery::trending(&state, &languages, query.limit.unwrap_or(50)).await?))
}

#[utoipa::path(
    get, path = "/api/v1/discovery/search", tag = "discovery", params(DiscoverySearchQuery),
    responses(
        (status = 200, description = "Matching artists and tracks. Artists not yet in the catalogue are looked up at the provider and added.", body = ApiResponse<DiscoverySearchResults>),
        (status = 400, description = "Invalid query", body = ErrorResponse),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn search(
    State(state): State<AppState>,
    _user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<DiscoverySearchQuery>,
) -> AppResult<Json<ApiResponse<DiscoverySearchResults>>> {
    let languages = parse_id_list("languages", query.languages.as_deref())?;
    let limit = query.limit.unwrap_or(20);
    Ok(ApiResponse::ok(discovery::search(&state, &query.q, query.kind, &languages, limit).await?))
}
