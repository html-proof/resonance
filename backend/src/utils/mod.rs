pub mod pagination;
pub mod response;
pub mod validation;

pub use pagination::{PageRequest, Pagination};
pub use response::{ApiResponse, MessageResponse, PageMeta};
pub use validation::{ApiPath, Validate, ValidatedJson, ValidatedQuery};

/// Current UNIX time in seconds.
pub fn unix_now() -> i64 {
    chrono::Utc::now().timestamp()
}
