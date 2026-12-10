//! The personalised home, "not interested" feedback and what was learned.

use axum::{
    Json, Router,
    extract::State,
    http::StatusCode,
    routing::{get, post},
};

use crate::{
    auth::AuthUser,
    error::{AppResult, ErrorResponse},
    models::personalization::{FeedbackRequest, HomeQuery, PersonalHome, RecommendationHistoryEntry, TasteProfileDto},
    services::recommendations as recommendation_service,
    state::AppState,
    utils::{ApiResponse, Pagination, ValidatedJson, ValidatedQuery},
};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/home", get(home))
        .route("/feedback", post(feedback))
        .route("/history", get(history))
        .route("/profile", get(profile).delete(reset_profile))
}

#[utoipa::path(
    get, path = "/api/v1/recommendations/home", tag = "recommendations", params(HomeQuery),
    responses(
        (status = 200, description = "Your personalised home. Empty sections are left out.", body = ApiResponse<PersonalHome>),
        (status = 401, description = "Not signed in", body = ErrorResponse),
        (status = 429, description = "Too many refreshes", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn home(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<HomeQuery>,
) -> AppResult<Json<ApiResponse<PersonalHome>>> {
    Ok(ApiResponse::ok(recommendation_service::home(&state, user.user_id, query).await?))
}

#[utoipa::path(
    post, path = "/api/v1/recommendations/feedback", tag = "recommendations",
    request_body = FeedbackRequest,
    responses(
        (status = 204, description = "Feedback recorded"),
        (status = 400, description = "Invalid input", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn feedback(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedJson(req): ValidatedJson<FeedbackRequest>,
) -> AppResult<StatusCode> {
    recommendation_service::feedback(&state, user.user_id, req).await?;
    Ok(StatusCode::NO_CONTENT)
}

#[utoipa::path(
    get, path = "/api/v1/recommendations/history", tag = "recommendations", params(Pagination),
    responses(
        (status = 200, description = "Songs recommended to you and what you did with them", body = ApiResponse<Vec<RecommendationHistoryEntry>>),
    ),
    security(("bearer_auth" = []))
)]
pub async fn history(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(page): ValidatedQuery<Pagination>,
) -> AppResult<Json<ApiResponse<Vec<RecommendationHistoryEntry>>>> {
    let (items, meta) = recommendation_service::history(&state, user.user_id, page.resolve()?).await?;
    Ok(ApiResponse::paginated(items, meta))
}

#[utoipa::path(
    get, path = "/api/v1/recommendations/profile", tag = "recommendations",
    responses((status = 200, description = "What the recommender has learned about you", body = ApiResponse<TasteProfileDto>)),
    security(("bearer_auth" = []))
)]
pub async fn profile(State(state): State<AppState>, user: AuthUser) -> AppResult<Json<ApiResponse<TasteProfileDto>>> {
    Ok(ApiResponse::ok(recommendation_service::taste_profile(&state, user.user_id).await?))
}

#[utoipa::path(
    delete, path = "/api/v1/recommendations/profile", tag = "recommendations",
    responses((status = 204, description = "Learned taste, feedback and recommendation history deleted")),
    security(("bearer_auth" = []))
)]
pub async fn reset_profile(State(state): State<AppState>, user: AuthUser) -> AppResult<StatusCode> {
    recommendation_service::reset(&state, user.user_id).await?;
    Ok(StatusCode::NO_CONTENT)
}
