use serde::Deserialize;
use utoipa::IntoParams;

use crate::{
    error::{AppError, AppResult},
    utils::{response::PageMeta, validation::Validate},
};

pub const DEFAULT_PER_PAGE: u32 = 20;
pub const MAX_PER_PAGE: u32 = 100;
pub const MAX_PAGE: u32 = 10_000;

/// `?page=1&per_page=20` query parameters.
#[derive(Debug, Clone, Copy, Default, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct Pagination {
    /// 1-based page number.
    #[param(minimum = 1, maximum = 10000, default = 1)]
    pub page: Option<u32>,
    /// Items per page.
    #[param(minimum = 1, maximum = 100, default = 20)]
    pub per_page: Option<u32>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct PageRequest {
    pub page: u32,
    pub per_page: u32,
}

impl Pagination {
    pub fn resolve(self) -> AppResult<PageRequest> {
        let page = self.page.unwrap_or(1);
        let per_page = self.per_page.unwrap_or(DEFAULT_PER_PAGE);
        if !(1..=MAX_PAGE).contains(&page) {
            return Err(AppError::field("page", format!("must be between 1 and {MAX_PAGE}")));
        }
        if !(1..=MAX_PER_PAGE).contains(&per_page) {
            return Err(AppError::field("per_page", format!("must be between 1 and {MAX_PER_PAGE}")));
        }
        Ok(PageRequest { page, per_page })
    }
}

impl Validate for Pagination {
    fn validate(&mut self) -> AppResult<()> {
        self.resolve().map(|_| ())
    }
}

impl PageRequest {
    pub fn offset(&self) -> i64 {
        i64::from(self.page - 1) * i64::from(self.per_page)
    }

    pub fn limit(&self) -> i64 {
        i64::from(self.per_page)
    }

    pub fn meta(&self, total: i64) -> PageMeta {
        PageMeta::new(self.page, self.per_page, total.max(0) as u64)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn defaults() {
        let page = Pagination::default().resolve().unwrap();
        assert_eq!(page, PageRequest { page: 1, per_page: 20 });
        assert_eq!(page.offset(), 0);
    }

    #[test]
    fn offset_is_computed() {
        let page = Pagination { page: Some(3), per_page: Some(10) }.resolve().unwrap();
        assert_eq!(page.offset(), 20);
        assert_eq!(page.limit(), 10);
    }

    #[test]
    fn rejects_out_of_range() {
        assert!(Pagination { page: Some(0), per_page: None }.resolve().is_err());
        assert!(Pagination { page: None, per_page: Some(101) }.resolve().is_err());
        assert!(Pagination { page: None, per_page: Some(0) }.resolve().is_err());
    }
}
