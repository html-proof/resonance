//! Standard success envelope: `{"success": true, "data": ..., "meta": ...}`.

use axum::{Json, http::StatusCode};
use serde::Serialize;
use utoipa::ToSchema;

/// Pagination metadata returned with list responses.
#[derive(Debug, Clone, Copy, Serialize, ToSchema, PartialEq, Eq)]
pub struct PageMeta {
    #[schema(example = 1)]
    pub page: u32,
    #[schema(example = 20)]
    pub per_page: u32,
    #[schema(example = 57)]
    pub total: u64,
    #[schema(example = 3)]
    pub total_pages: u32,
}

impl PageMeta {
    pub fn new(page: u32, per_page: u32, total: u64) -> Self {
        let total_pages = if per_page == 0 { 0 } else { total.div_ceil(u64::from(per_page)) as u32 };
        Self { page, per_page, total, total_pages }
    }
}

/// Success envelope used by every JSON endpoint.
#[derive(Debug, Serialize, ToSchema)]
pub struct ApiResponse<T> {
    #[schema(example = true)]
    pub success: bool,
    pub data: T,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub meta: Option<PageMeta>,
}

impl<T: Serialize> ApiResponse<T> {
    pub fn ok(data: T) -> Json<Self> {
        Json(Self { success: true, data, meta: None })
    }

    pub fn paginated(data: T, meta: PageMeta) -> Json<Self> {
        Json(Self { success: true, data, meta: Some(meta) })
    }

    pub fn created(data: T) -> (StatusCode, Json<Self>) {
        (StatusCode::CREATED, Json(Self { success: true, data, meta: None }))
    }
}

/// Body of simple acknowledgement responses.
#[derive(Debug, Serialize, ToSchema)]
pub struct MessageResponse {
    pub message: String,
}

impl MessageResponse {
    pub fn new(message: impl Into<String>) -> Self {
        Self { message: message.into() }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn page_meta_rounds_up() {
        assert_eq!(PageMeta::new(1, 20, 57).total_pages, 3);
        assert_eq!(PageMeta::new(1, 20, 0).total_pages, 0);
        assert_eq!(PageMeta::new(1, 20, 20).total_pages, 1);
    }
}
