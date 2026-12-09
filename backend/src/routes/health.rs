use axum::{Json, extract::State, http::StatusCode};
use serde::Serialize;
use utoipa::ToSchema;

use crate::{services::gaana::ProviderStatus, state::AppState};

#[derive(Debug, Serialize, ToSchema)]
pub struct LiveResponse {
    #[schema(example = "ok")]
    pub status: &'static str,
    pub version: &'static str,
}

#[derive(Debug, Serialize, ToSchema)]
pub struct DependencyStatus {
    pub status: &'static str,
    pub backend: Option<&'static str>,
}

#[derive(Debug, Serialize, ToSchema)]
pub struct ReadyResponse {
    /// `ok`, `degraded` (cache or provider down) or `unavailable` (database down).
    pub status: &'static str,
    pub version: &'static str,
    pub database: DependencyStatus,
    pub cache: DependencyStatus,
    pub provider: ProviderStatus,
    pub playback_mode: &'static str,
}

#[utoipa::path(
    get, path = "/health", tag = "health",
    responses((status = 200, description = "Process is alive", body = LiveResponse))
)]
pub async fn live() -> Json<LiveResponse> {
    Json(LiveResponse { status: "ok", version: env!("CARGO_PKG_VERSION") })
}

#[utoipa::path(
    get, path = "/health/ready", tag = "health",
    responses(
        (status = 200, description = "Ready (possibly degraded)", body = ReadyResponse),
        (status = 503, description = "Database unavailable", body = ReadyResponse),
    )
)]
pub async fn ready(State(state): State<AppState>) -> (StatusCode, Json<ReadyResponse>) {
    let database_ok = match sqlx::query_scalar::<_, i32>("SELECT 1").fetch_one(&state.db).await {
        Ok(_) => true,
        Err(error) => {
            tracing::error!(%error, "readiness: database check failed");
            false
        }
    };
    let cache_ok = state.cache.ping().await;
    let provider = state.gaana.health().snapshot();
    let status = if !database_ok {
        "unavailable"
    } else if !cache_ok || matches!(provider.status, "down" | "degraded") {
        "degraded"
    } else {
        "ok"
    };
    let code = if database_ok { StatusCode::OK } else { StatusCode::SERVICE_UNAVAILABLE };
    let body = ReadyResponse {
        status,
        version: env!("CARGO_PKG_VERSION"),
        database: DependencyStatus { status: if database_ok { "up" } else { "down" }, backend: Some("postgres") },
        cache: DependencyStatus {
            status: if cache_ok { "up" } else { "down" },
            backend: Some(state.cache.backend_name()),
        },
        provider,
        playback_mode: state.playback.name(),
    };
    (code, Json(body))
}
