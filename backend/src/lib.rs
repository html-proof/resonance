//! Resonance API: a music streaming backend built on Axum.
//!
//! Catalogue metadata is read from a GaanaPy instance (see `services::gaana`);
//! user data lives in PostgreSQL and hot data in Redis (or an in-memory cache).

pub mod auth;
pub mod cache;
pub mod config;
pub mod error;
pub mod middleware;
pub mod models;
pub mod openapi;
pub mod repositories;
pub mod routes;
pub mod services;
pub mod state;
pub mod utils;

pub use config::Config;
pub use error::{AppError, AppResult};
pub use routes::build_router;
pub use state::AppState;

/// Embedded SQL migrations (`backend/migrations`).
pub static MIGRATOR: sqlx::migrate::Migrator = sqlx::migrate!("./migrations");
