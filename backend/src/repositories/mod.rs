//! Database access. Repositories only contain SQL; business rules (ownership,
//! validation, transactions spanning several repositories) live in `services`.
//! All queries use bound parameters.

pub mod catalog;
pub mod devices;
pub mod library;
pub mod playback_sessions;
pub mod playlists;
pub mod preferences;
pub mod refresh_tokens;
pub mod settings;
pub mod taste;
pub mod users;
