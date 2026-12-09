//! Fixed-window rate limiting backed by the cache (Redis or memory).
//!
//! If the cache backend fails the request is allowed and the failure logged
//! (fail-open), so a Redis outage degrades protection rather than availability.

use std::time::Duration;

use axum::{
    extract::{Request, State},
    middleware::Next,
    response::Response,
};

use super::client_ip::ClientIp;
use crate::{
    cache::keys,
    error::{AppError, AppResult},
    state::AppState,
    utils::unix_now,
};

#[derive(Debug, Clone, Copy)]
pub struct Rule {
    pub name: &'static str,
    pub limit: u32,
    pub window: Duration,
}

impl Rule {
    pub const fn new(name: &'static str, limit: u32, window: Duration) -> Self {
        Self { name, limit, window }
    }
}

/// Counts one hit for `identity` and rejects with 429 once `rule.limit` is exceeded.
pub async fn check(state: &AppState, rule: Rule, identity: &str) -> AppResult<()> {
    let now = unix_now();
    let key = keys::rate_limit(rule.name, identity, rule.window, now);
    match state.cache.increment_window(&key, rule.window).await {
        Ok(count) if count > u64::from(rule.limit) => {
            let window = rule.window.as_secs().max(1) as i64;
            let retry_after = (window - now.rem_euclid(window)).max(1) as u64;
            tracing::warn!(rule = rule.name, count, "rate limit exceeded");
            Err(AppError::RateLimited { retry_after_secs: retry_after })
        }
        Ok(_) => Ok(()),
        Err(error) => {
            tracing::error!(rule = rule.name, %error, "rate limiter backend failed; allowing request");
            Ok(())
        }
    }
}

/// Global per-IP limit applied to every `/api/v1` request.
pub async fn api_rate_limit(
    State(state): State<AppState>,
    ClientIp(ip): ClientIp,
    request: Request,
    next: Next,
) -> Result<Response, AppError> {
    let rule = Rule::new("api", state.config.rate_limit.api_requests_per_minute, Duration::from_secs(60));
    check(&state, rule, &ip).await?;
    Ok(next.run(request).await)
}
