//! Business logic. Handlers stay thin and call into these modules.

pub mod auth;
pub mod catalog;
pub mod catalog_fallback;
pub mod catalog_normalize;
pub mod catalog_sync;
pub mod discovery;
pub mod gaana;
pub mod library;
pub mod playback;
pub mod playback_source;
pub mod playlists;
pub mod preferences;
pub mod queue;
pub mod recommendations;
pub mod users;
