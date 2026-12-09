pub mod client_ip;
pub mod rate_limit;

use axum::http::{HeaderName, Request};
use tower_http::{request_id::RequestId, trace::MakeSpan};
use tracing::Span;

pub use client_ip::ClientIp;

pub const REQUEST_ID_HEADER: HeaderName = HeaderName::from_static("x-request-id");

/// Span for each HTTP request. Logs the path but never the query string or
/// headers (which may contain tokens or search terms).
#[derive(Clone, Copy, Default)]
pub struct RequestSpan;

impl<B> MakeSpan<B> for RequestSpan {
    fn make_span(&mut self, request: &Request<B>) -> Span {
        let request_id =
            request.extensions().get::<RequestId>().and_then(|id| id.header_value().to_str().ok()).unwrap_or("-");
        tracing::info_span!(
            "http_request",
            method = %request.method(),
            path = %request.uri().path(),
            request_id = %request_id,
        )
    }
}
