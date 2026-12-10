use utoipa::{
    Modify, OpenApi,
    openapi::security::{HttpAuthScheme, HttpBuilder, SecurityScheme},
};

use crate::routes;

#[derive(OpenApi)]
#[openapi(
    info(
        title = "Resonance API",
        description = "Music streaming API. Catalogue metadata comes from a GaanaPy instance; \
            audio is only exposed through an operator-configured, licensed media origin \
            (`PLAYBACK_MODE=secure_link`). Every response uses the `{success, data, meta?}` \
            or `{success: false, error}` envelope.",
        license(name = "MIT"),
    ),
    paths(
        routes::health::live,
        routes::health::ready,
        routes::auth::google,
        routes::auth::refresh,
        routes::auth::logout,
        routes::auth::me,
        routes::music::search,
        routes::music::home,
        routes::music::recommendations,
        routes::music::song,
        routes::music::album,
        routes::music::similar_albums,
        routes::music::artist,
        routes::music::artist_tracks,
        routes::music::similar_artists,
        routes::music::provider_playlist,
        routes::music::trending,
        routes::music::releases,
        routes::music::charts,
        routes::discovery::languages,
        routes::discovery::artists,
        routes::discovery::genres,
        routes::discovery::trending,
        routes::discovery::search,
        routes::playback::create_session,
        routes::playback::latest_session,
        routes::playback::get_session,
        routes::playback::update_session,
        routes::playback::delete_session,
        routes::playback::playback_event,
        routes::playback::playback_progress,
        routes::playlists::create_playlist,
        routes::playlists::list_playlists,
        routes::playlists::get_playlist,
        routes::playlists::update_playlist,
        routes::playlists::delete_playlist,
        routes::playlists::add_tracks,
        routes::playlists::remove_track,
        routes::playlists::reorder_tracks,
        routes::library::list_favorites,
        routes::library::add_favorite,
        routes::library::favorite_status,
        routes::library::remove_favorite,
        routes::library::list_history,
        routes::library::clear_history,
        routes::library::recently_played,
        routes::library::followed_artists,
        routes::library::follow_artist,
        routes::library::unfollow_artist,
        routes::users::get_me,
        routes::users::update_me,
        routes::users::delete_me,
        routes::users::get_preferences,
        routes::users::put_preferences,
        routes::onboarding::languages,
        routes::onboarding::genres,
        routes::onboarding::artists,
        routes::recommendations::home,
        routes::recommendations::feedback,
        routes::recommendations::history,
        routes::recommendations::profile,
        routes::recommendations::reset_profile,
        routes::users::get_settings,
        routes::users::put_settings,
        routes::users::list_devices,
        routes::users::delete_device,
    ),
    modifiers(&SecurityAddon),
    tags(
        (name = "health", description = "Liveness and readiness"),
        (name = "auth", description = "Google sign-in (Firebase ID token exchange) and token rotation"),
        (name = "music", description = "Catalogue (proxied from GaanaPy and cached)"),
        (name = "discovery", description = "Server-driven languages, artists, genres and trending from the synced catalogue"),
        (name = "playback", description = "Playback sessions, queue and progress"),
        (name = "playlists", description = "User playlists"),
        (name = "library", description = "Favourites, history, recently played and followed artists"),
        (name = "users", description = "Profile, settings, preferences, devices and account deletion"),
        (name = "onboarding", description = "Languages, genres and artists to choose from"),
        (name = "recommendations", description = "Personalised home, feedback and the learned taste profile"),
    )
)]
pub struct ApiDoc;

struct SecurityAddon;

impl Modify for SecurityAddon {
    fn modify(&self, openapi: &mut utoipa::openapi::OpenApi) {
        let components = openapi.components.get_or_insert_with(Default::default);
        components.add_security_scheme(
            "bearer_auth",
            SecurityScheme::Http(
                HttpBuilder::new()
                    .scheme(HttpAuthScheme::Bearer)
                    .bearer_format("JWT")
                    .description(Some("Access token from /api/v1/auth/google or /api/v1/auth/refresh"))
                    .build(),
            ),
        );
    }
}
