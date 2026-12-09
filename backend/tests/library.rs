mod common;

use axum::http::StatusCode;
use common::{PASSWORD, TestApp, fixture, session_from};
use serde_json::json;
use sqlx::PgPool;

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn favourites_lifecycle(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_songs().await;
    let user = app.register("fan").await;

    let added = app.post("/api/v1/library/favorites", &user.access, json!({"song_seokey": "tyler-herro"})).await;
    assert_eq!(added.status, StatusCode::CREATED, "{}", added.text);
    assert_eq!(added.data()["created"], true);
    let again = app.post("/api/v1/library/favorites", &user.access, json!({"song_seokey": "tyler-herro"})).await;
    assert_eq!(again.status, StatusCode::OK, "adding twice is idempotent");
    assert_eq!(again.data()["created"], false);
    app.post("/api/v1/library/favorites", &user.access, json!({"song_seokey": "sapphire-358"})).await;

    let unknown = app.post("/api/v1/library/favorites", &user.access, json!({"song_seokey": "made-up-song"})).await;
    assert_eq!(unknown.status, StatusCode::NOT_FOUND, "only catalogue songs can be favourited");
    let invalid = app.post("/api/v1/library/favorites", &user.access, json!({"song_seokey": "../etc/passwd"})).await;
    assert_eq!(invalid.status, StatusCode::BAD_REQUEST);

    let list = app.get("/api/v1/library/favorites", &user.access).await;
    assert_eq!(list.status, StatusCode::OK);
    let items = list.data().as_array().unwrap();
    assert_eq!(items.len(), 2);
    assert_eq!(items[0]["song_seokey"], "sapphire-358", "newest first");
    assert_eq!(items[0]["song"]["title"], "Sapphire");
    assert_eq!(list.body["meta"]["total"], 2);
    assert!(!list.text.contains("m3u8"));

    let status = app.get("/api/v1/library/favorites/status?seokeys=tyler-herro,industry-baby", &user.access).await;
    assert_eq!(status.status, StatusCode::OK, "{}", status.text);
    assert_eq!(status.data(), &json!({"tyler-herro": true, "industry-baby": false}));
    let bad_status = app.get("/api/v1/library/favorites/status?seokeys=", &user.access).await;
    assert_eq!(bad_status.status, StatusCode::BAD_REQUEST);

    // Favourites are per user.
    let other = app.register("other").await;
    assert_eq!(app.get("/api/v1/library/favorites", &other.access).await.data().as_array().unwrap().len(), 0);
    assert_eq!(app.delete("/api/v1/library/favorites/tyler-herro", &other.access).await.status, StatusCode::NOT_FOUND);

    assert_eq!(app.delete("/api/v1/library/favorites/tyler-herro", &user.access).await.status, StatusCode::NO_CONTENT);
    assert_eq!(app.delete("/api/v1/library/favorites/tyler-herro", &user.access).await.status, StatusCode::NOT_FOUND);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn following_artists(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_json("/artists/info/", fixture("artist_info")).await;
    let user = app.register("follower").await;

    let follow = app.post("/api/v1/library/artists", &user.access, json!({"artist_seokey": "jack-harlow"})).await;
    assert_eq!(follow.status, StatusCode::CREATED, "{}", follow.text);
    let again = app.post("/api/v1/library/artists", &user.access, json!({"artist_seokey": "jack-harlow"})).await;
    assert_eq!(again.status, StatusCode::OK);

    let list = app.get("/api/v1/library/artists", &user.access).await;
    assert_eq!(list.status, StatusCode::OK, "{}", list.text);
    assert_eq!(list.data()[0]["artist_seokey"], "jack-harlow");
    assert_eq!(list.data()[0]["artist"]["name"], "Jack Harlow");

    assert_eq!(app.delete("/api/v1/library/artists/jack-harlow", &user.access).await.status, StatusCode::NO_CONTENT);
    assert_eq!(app.delete("/api/v1/library/artists/jack-harlow", &user.access).await.status, StatusCode::NOT_FOUND);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn profile_and_settings(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let user = app.register("profiled").await;
    app.register("someone").await;

    let me = app.get("/api/v1/users/me", &user.access).await;
    assert_eq!(me.status, StatusCode::OK);
    assert_eq!(me.data()["display_name"], "profiled", "the display name defaults to the username");

    let updated = app
        .patch(
            "/api/v1/users/me",
            &user.access,
            json!({"display_name": "Night Owl", "bio": "Late night listener", "country": "AU"}),
        )
        .await;
    assert_eq!(updated.status, StatusCode::OK, "{}", updated.text);
    assert_eq!(updated.data()["display_name"], "Night Owl");
    assert_eq!(updated.data()["country"], "AU");

    let taken = app.patch("/api/v1/users/me", &user.access, json!({"username": "Someone"})).await;
    assert_eq!(taken.status, StatusCode::CONFLICT);
    let bad_country = app.patch("/api/v1/users/me", &user.access, json!({"country": "Australia"})).await;
    assert_eq!(bad_country.status, StatusCode::BAD_REQUEST);
    let bad_avatar = app.patch("/api/v1/users/me", &user.access, json!({"avatar_url": "javascript:alert(1)"})).await;
    assert_eq!(bad_avatar.status, StatusCode::BAD_REQUEST);

    let settings = app.get("/api/v1/users/me/settings", &user.access).await;
    assert_eq!(settings.status, StatusCode::OK);
    assert_eq!(
        settings.data(),
        &json!({
            "audio_quality": "auto",
            "preferred_language": "English",
            "explicit_content": true,
            "autoplay": true,
            "crossfade_seconds": 0
        })
    );

    let new_settings = json!({
        "audio_quality": "medium",
        "preferred_language": "Hindi",
        "explicit_content": false,
        "autoplay": false,
        "crossfade_seconds": 6
    });
    let saved = app.put("/api/v1/users/me/settings", &user.access, new_settings.clone()).await;
    assert_eq!(saved.status, StatusCode::OK, "{}", saved.text);
    // Reads after a write see the new values (the cached copy is invalidated).
    assert_eq!(app.get("/api/v1/users/me/settings", &user.access).await.data(), &new_settings);

    let invalid = app
        .put(
            "/api/v1/users/me/settings",
            &user.access,
            json!({"audio_quality": "lossless", "preferred_language": "English", "explicit_content": true, "autoplay": true, "crossfade_seconds": 0}),
        )
        .await;
    assert_eq!(invalid.status, StatusCode::BAD_REQUEST);
    let crossfade = app
        .put(
            "/api/v1/users/me/settings",
            &user.access,
            json!({"audio_quality": "high", "preferred_language": "English", "explicit_content": true, "autoplay": true, "crossfade_seconds": 30}),
        )
        .await;
    assert_eq!(crossfade.status, StatusCode::BAD_REQUEST);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn devices_can_be_listed_and_signed_out(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let phone = app.register("multi").await;
    let tablet = session_from(&app.login("multi", PASSWORD).await);

    let devices = app.get("/api/v1/users/me/devices", &phone.access).await;
    assert_eq!(devices.status, StatusCode::OK, "{}", devices.text);
    let list = devices.data().as_array().unwrap();
    assert_eq!(list.len(), 2);
    let current: Vec<bool> = list.iter().map(|d| d["current"].as_bool().unwrap()).collect();
    assert_eq!(current.iter().filter(|c| **c).count(), 1);

    let removed = app.delete(&format!("/api/v1/users/me/devices/{}", tablet.device_id), &phone.access).await;
    assert_eq!(removed.status, StatusCode::NO_CONTENT);
    assert_eq!(app.get("/api/v1/users/me", &tablet.access).await.status, StatusCode::UNAUTHORIZED);
    assert_eq!(app.get("/api/v1/users/me", &phone.access).await.status, StatusCode::OK);

    // Another user's device id is not found.
    let stranger = app.register("stranger").await;
    let foreign = app.delete(&format!("/api/v1/users/me/devices/{}", phone.device_id), &stranger.access).await;
    assert_eq!(foreign.status, StatusCode::NOT_FOUND);
}
