pub mod auth;
pub mod discovery;
pub mod health;
pub mod library;
pub mod music;
pub mod onboarding;
pub mod playback;
pub mod playlists;
pub mod recommendations;
pub mod users;

use std::time::Duration;

use axum::{
    Router,
    extract::DefaultBodyLimit,
    http::{
        HeaderName, HeaderValue, Method, StatusCode,
        header::{
            AUTHORIZATION, CACHE_CONTROL, CONTENT_SECURITY_POLICY, CONTENT_TYPE, COOKIE, REFERRER_POLICY, RETRY_AFTER,
            SET_COOKIE, X_CONTENT_TYPE_OPTIONS, X_FRAME_OPTIONS,
        },
    },
    middleware,
    routing::get,
};
use tower::ServiceBuilder;
use tower_http::{
    compression::CompressionLayer,
    cors::{AllowOrigin, CorsLayer},
    propagate_header::PropagateHeaderLayer,
    request_id::{MakeRequestUuid, SetRequestIdLayer},
    sensitive_headers::{SetSensitiveRequestHeadersLayer, SetSensitiveResponseHeadersLayer},
    set_header::SetResponseHeaderLayer,
    timeout::TimeoutLayer,
    trace::{DefaultOnFailure, DefaultOnResponse, TraceLayer},
};
use tracing::Level;
use utoipa::OpenApi;
use utoipa_swagger_ui::SwaggerUi;

use crate::{
    auth::cookies::CSRF_HEADER,
    error::AppError,
    middleware::{REQUEST_ID_HEADER, RequestSpan, rate_limit::api_rate_limit},
    openapi::ApiDoc,
    state::AppState,
};

/// Maximum accepted request body (JSON payloads are small).
pub const MAX_BODY_BYTES: usize = 1024 * 1024;

pub fn build_router(state: AppState) -> Router {
    let config = state.config.clone();

    let api = Router::new()
        .nest("/auth", auth::router())
        .nest("/music", music::router())
        .nest("/discovery", discovery::router())
        .nest("/playback", playback::router())
        .nest("/playlists", playlists::router())
        .nest("/library", library::router())
        .nest("/users", users::router())
        .nest("/onboarding", onboarding::router())
        .nest("/recommendations", recommendations::router())
        .route("/health", get(health::ready))
        .fallback(api_not_found)
        .method_not_allowed_fallback(method_not_allowed)
        .layer(middleware::from_fn_with_state(state.clone(), api_rate_limit))
        // API responses are per-user and must never be stored by shared caches.
        .layer(SetResponseHeaderLayer::overriding(CACHE_CONTROL, HeaderValue::from_static("no-store")))
        .layer(SetResponseHeaderLayer::overriding(
            CONTENT_SECURITY_POLICY,
            HeaderValue::from_static("default-src 'none'; frame-ancestors 'none'"),
        ));

    let mut app = Router::new()
        .route("/health", get(health::live))
        .route("/health/ready", get(health::ready))
        .nest("/api/v1", api);

    if config.enable_swagger {
        app = app.merge(SwaggerUi::new("/docs").url("/api-docs/openapi.json", ApiDoc::openapi()));
    }

    let cors = cors_layer(&config.cors_allowed_origins);
    let request_id = REQUEST_ID_HEADER;

    app.fallback(api_not_found).with_state(state).layer(
        ServiceBuilder::new()
            .layer(SetSensitiveRequestHeadersLayer::new([AUTHORIZATION, COOKIE, HeaderName::from_static(CSRF_HEADER)]))
            .layer(SetRequestIdLayer::new(request_id.clone(), MakeRequestUuid))
            .layer(
                TraceLayer::new_for_http()
                    .make_span_with(RequestSpan)
                    .on_response(DefaultOnResponse::new().level(Level::INFO))
                    .on_failure(DefaultOnFailure::new().level(Level::ERROR)),
            )
            .layer(PropagateHeaderLayer::new(request_id))
            .layer(SetSensitiveResponseHeadersLayer::new([SET_COOKIE]))
            .layer(cors)
            .layer(SetResponseHeaderLayer::if_not_present(X_CONTENT_TYPE_OPTIONS, HeaderValue::from_static("nosniff")))
            .layer(SetResponseHeaderLayer::if_not_present(X_FRAME_OPTIONS, HeaderValue::from_static("DENY")))
            .layer(SetResponseHeaderLayer::if_not_present(REFERRER_POLICY, HeaderValue::from_static("no-referrer")))
            .layer(CompressionLayer::new())
            .layer(TimeoutLayer::with_status_code(StatusCode::SERVICE_UNAVAILABLE, config.request_timeout))
            .layer(DefaultBodyLimit::max(MAX_BODY_BYTES)),
    )
}

/// CORS restricted to the configured origins. Credentials are allowed so the
/// web client can send the HttpOnly refresh cookie to `/api/v1/auth/*`.
fn cors_layer(origins: &[String]) -> CorsLayer {
    let origins: Vec<HeaderValue> = origins
        .iter()
        .filter_map(|origin| match HeaderValue::from_str(origin) {
            Ok(value) => Some(value),
            Err(error) => {
                tracing::error!(%origin, %error, "ignoring invalid CORS origin");
                None
            }
        })
        .collect();
    CorsLayer::new()
        .allow_origin(AllowOrigin::list(origins))
        .allow_credentials(true)
        .allow_methods([Method::GET, Method::POST, Method::PUT, Method::PATCH, Method::DELETE, Method::OPTIONS])
        .allow_headers([AUTHORIZATION, CONTENT_TYPE, HeaderName::from_static(CSRF_HEADER), REQUEST_ID_HEADER])
        .expose_headers([REQUEST_ID_HEADER, RETRY_AFTER])
        .max_age(Duration::from_secs(600))
}

async fn api_not_found() -> AppError {
    AppError::NotFound("Route not found".into())
}

async fn method_not_allowed() -> (StatusCode, axum::Json<crate::error::ErrorResponse>) {
    (
        StatusCode::METHOD_NOT_ALLOWED,
        axum::Json(crate::error::ErrorResponse::new("method_not_allowed", "Method not allowed for this route")),
    )
}
