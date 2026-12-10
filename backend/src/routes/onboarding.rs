//! Onboarding choices: languages, genres and artists from the catalogue.

use axum::{Json, Router, extract::State, routing::get};

use crate::{
    auth::AuthUser,
    error::{AppResult, ErrorResponse},
    models::personalization::{OnboardingArtistPage, OnboardingArtistsQuery, OnboardingLanguage},
    services::{
        preferences as preference_service,
        recommendations::taxonomy::{GENRES, GenreOption},
    },
    state::AppState,
    utils::{ApiResponse, ValidatedQuery},
};

pub fn router() -> Router<AppState> {
    Router::new().route("/languages", get(languages)).route("/genres", get(genres)).route("/artists", get(artists))
}

#[utoipa::path(
    get, path = "/api/v1/onboarding/languages", tag = "onboarding",
    responses((status = 200, description = "Languages to choose from: the built-in list, then other languages the catalogue has tracks in", body = ApiResponse<Vec<OnboardingLanguage>>))
)]
pub async fn languages(State(state): State<AppState>) -> Json<ApiResponse<Vec<OnboardingLanguage>>> {
    ApiResponse::ok(preference_service::onboarding_languages(&state).await)
}

#[utoipa::path(
    get, path = "/api/v1/onboarding/genres", tag = "onboarding",
    responses((status = 200, description = "Genres to choose from", body = ApiResponse<Vec<GenreOption>>))
)]
pub async fn genres() -> Json<ApiResponse<&'static [GenreOption]>> {
    ApiResponse::ok(GENRES)
}

#[utoipa::path(
    get, path = "/api/v1/onboarding/artists", tag = "onboarding", params(OnboardingArtistsQuery),
    responses(
        (status = 200, description = "Artists popular in the languages, or matching `q`", body = ApiResponse<OnboardingArtistPage>),
        (status = 400, description = "Invalid query", body = ErrorResponse),
        (status = 401, description = "Not signed in", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn artists(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<OnboardingArtistsQuery>,
) -> AppResult<Json<ApiResponse<OnboardingArtistPage>>> {
    Ok(ApiResponse::ok(preference_service::onboarding_artists(&state, user.user_id, query).await?))
}
