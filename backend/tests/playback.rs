mod common;

use axum::http::StatusCode;
use common::TestApp;
use resonance_api::{config::PlaybackMode, services::playback_source::SecureLinkProvider};
use serde_json::{Value, json};
use sqlx::PgPool;
use wiremock::{
    Mock, MockServer, ResponseTemplate,
    matchers::{method, path_regex},
};

const QUEUE: [&str; 3] = ["sapphire-358", "industry-baby", "tyler-herro"];

async fn start(app: &TestApp, token: &str, body: Value) -> Value {
    let response = app.post("/api/v1/playback/sessions", token, body).await;
    assert_eq!(response.status, StatusCode::CREATED, "{}", response.text);
    response.data().clone()
}

fn session_url(view: &Value) -> String {
    format!("/api/v1/playback/sessions/{}", view["session"]["id"].as_str().unwrap())
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn sessions_without_an_authorized_source_expose_no_url(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_songs().await;
    let user = app.register("player").await;

    let view = start(&app, &user.access, json!({"song_seokey": "sapphire-358", "queue": QUEUE})).await;
    assert_eq!(view["session"]["song_seokey"], "sapphire-358");
    assert_eq!(view["session"]["state"], "playing");
    assert_eq!(view["session"]["queue_index"], 0);
    assert_eq!(view["session"]["up_next"], json!(["industry-baby", "tyler-herro"]));
    assert_eq!(view["session"]["up_next_total"], 2);
    assert_eq!(view["current_song"]["title"], "Sapphire");
    assert_eq!(view["playback"]["availability"]["available"], false);
    assert_eq!(view["playback"]["availability"]["reason"], "playback_disabled");
    assert!(view["playback"]["source"].is_null());
    assert!(!view.to_string().contains("m3u8"), "provider stream URLs are never exposed");

    let missing = app.post("/api/v1/playback/sessions", &user.access, json!({"song_seokey": "no-such-song"})).await;
    assert_eq!(missing.status, StatusCode::NOT_FOUND);
    let invalid = app
        .post(
            "/api/v1/playback/sessions",
            &user.access,
            json!({"song_seokey": "sapphire-358", "queue": ["tyler-herro"]}),
        )
        .await;
    assert_eq!(invalid.status, StatusCode::BAD_REQUEST, "the song must be part of its queue: {}", invalid.text);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn queue_navigation_shuffle_and_repeat(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_songs().await;
    let user = app.register("navigator").await;
    let view = start(&app, &user.access, json!({"song_seokey": "sapphire-358", "queue": QUEUE})).await;
    let url = session_url(&view);

    // Listening 42 seconds then skipping records the partial play in history.
    let next = app.patch(&url, &user.access, json!({"action": "next", "progress_seconds": 42})).await;
    assert_eq!(next.status, StatusCode::OK, "{}", next.text);
    assert_eq!(next.data()["session"]["song_seokey"], "industry-baby");
    assert_eq!(next.data()["session"]["progress_seconds"], 0);
    assert_eq!(next.data()["current_song"]["title"], "INDUSTRY BABY");

    // Previous within the first seconds goes back; later it restarts the song.
    let restart = app.patch(&url, &user.access, json!({"action": "previous", "progress_seconds": 30})).await;
    assert_eq!(restart.data()["session"]["song_seokey"], "industry-baby");
    let back = app.patch(&url, &user.access, json!({"action": "previous", "progress_seconds": 1})).await;
    assert_eq!(back.data()["session"]["song_seokey"], "sapphire-358");

    let jump = app.patch(&url, &user.access, json!({"queue_index": 2})).await;
    assert_eq!(jump.data()["session"]["song_seokey"], "tyler-herro");
    let end = app.patch(&url, &user.access, json!({"action": "next"})).await;
    assert_eq!(end.data()["queue_ended"], true, "repeat off: the queue ends");
    assert_eq!(end.data()["session"]["state"], "stopped");

    let repeat_all = app.patch(&url, &user.access, json!({"repeat_mode": "all", "action": "next"})).await;
    assert_eq!(repeat_all.data()["session"]["song_seokey"], "sapphire-358", "repeat all wraps around");
    assert_eq!(repeat_all.data()["queue_ended"], false);

    let shuffled = app.patch(&url, &user.access, json!({"shuffle": true})).await;
    assert_eq!(shuffled.status, StatusCode::OK);
    let session = &shuffled.data()["session"];
    assert_eq!(session["shuffle"], true);
    assert_eq!(session["song_seokey"], "sapphire-358", "shuffling keeps the current song");
    assert_eq!(session["queue"], json!(QUEUE), "the original order is preserved");
    let mut upcoming: Vec<String> =
        session["up_next"].as_array().unwrap().iter().map(|v| v.as_str().unwrap().to_owned()).collect();
    upcoming.sort();
    assert_eq!(upcoming, ["industry-baby", "tyler-herro"]);

    let out_of_range = app.patch(&url, &user.access, json!({"queue_index": 9})).await;
    assert_eq!(out_of_range.status, StatusCode::BAD_REQUEST);
    let bad_action = app.patch(&url, &user.access, json!({"action": "teleport"})).await;
    assert_eq!(bad_action.status, StatusCode::BAD_REQUEST);

    let history = app.get("/api/v1/library/history", &user.access).await;
    assert_eq!(history.status, StatusCode::OK);
    let first = history.data().as_array().unwrap().iter().find(|e| e["song_seokey"] == "sapphire-358").unwrap();
    assert_eq!(first["progress_seconds"], 42);
    assert_eq!(first["completed"], false);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn events_progress_history_and_resume(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_songs().await;
    let user = app.register("listener").await;
    let view = start(
        &app,
        &user.access,
        json!({"song_seokey": "sapphire-358", "queue": QUEUE, "context": {"type": "album", "id": "sapphire-english-2025-6"}}),
    )
    .await;
    let id = view["session"]["id"].as_str().unwrap().to_owned();

    let progress = app
        .post(
            "/api/v1/playback/progress",
            &user.access,
            json!({"session_id": id, "position_seconds": 120, "state": "paused"}),
        )
        .await;
    assert_eq!(progress.status, StatusCode::OK, "{}", progress.text);
    assert_eq!(progress.data()["progress_seconds"], 120);
    assert_eq!(progress.data()["state"], "paused");

    // Resume returns the same session with the stored position.
    let latest = app.get("/api/v1/playback/sessions/latest", &user.access).await;
    assert_eq!(latest.status, StatusCode::OK, "{}", latest.text);
    assert_eq!(latest.data()["session"]["id"], id.as_str());
    assert_eq!(latest.data()["session"]["progress_seconds"], 120);

    let complete = app
        .post(
            "/api/v1/playback/events",
            &user.access,
            json!({"session_id": id, "event": "complete", "position_seconds": 179, "duration_seconds": 179}),
        )
        .await;
    assert_eq!(complete.status, StatusCode::OK, "{}", complete.text);
    assert_eq!(complete.data()["session"]["song_seokey"], "industry-baby", "completion advances the queue");

    // Too-short skips are not recorded in history.
    let skip = app
        .post(
            "/api/v1/playback/events",
            &user.access,
            json!({"session_id": id, "event": "skip", "position_seconds": 2}),
        )
        .await;
    assert_eq!(skip.data()["session"]["song_seokey"], "tyler-herro");

    let history = app.get("/api/v1/library/history", &user.access).await;
    let entries = history.data().as_array().unwrap();
    assert_eq!(entries.len(), 1, "{}", history.text);
    assert_eq!(entries[0]["song_seokey"], "sapphire-358");
    assert_eq!(entries[0]["completed"], true);
    assert_eq!(entries[0]["song"]["title"], "Sapphire");

    let recent = app.get("/api/v1/library/recently-played?limit=10", &user.access).await;
    assert_eq!(recent.status, StatusCode::OK, "{}", recent.text);
    let types: Vec<&str> =
        recent.data().as_array().unwrap().iter().map(|e| e["entity_type"].as_str().unwrap()).collect();
    assert!(types.contains(&"song") && types.contains(&"album"), "{types:?}");
    let songs_only = app.get("/api/v1/library/recently-played?type=song", &user.access).await;
    assert!(songs_only.data().as_array().unwrap().iter().all(|e| e["entity_type"] == "song"));

    let bad_event = app
        .post(
            "/api/v1/playback/events",
            &user.access,
            json!({"session_id": id, "event": "rewind", "position_seconds": 0}),
        )
        .await;
    assert_eq!(bad_event.status, StatusCode::BAD_REQUEST);

    let ended = app.delete(&format!("/api/v1/playback/sessions/{id}"), &user.access).await;
    assert_eq!(ended.status, StatusCode::NO_CONTENT);
    assert_eq!(app.get(&format!("/api/v1/playback/sessions/{id}"), &user.access).await.status, StatusCode::NOT_FOUND);

    let cleared = app.delete("/api/v1/library/history", &user.access).await;
    assert_eq!(cleared.status, StatusCode::OK);
    assert_eq!(app.get("/api/v1/library/history", &user.access).await.data().as_array().unwrap().len(), 0);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn sessions_are_private(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_songs().await;
    let owner = app.register("owner").await;
    let other = app.register("snoop").await;
    let view = start(&app, &owner.access, json!({"song_seokey": "tyler-herro"})).await;
    let url = session_url(&view);
    let id = view["session"]["id"].as_str().unwrap();

    assert_eq!(app.get(&url, &other.access).await.status, StatusCode::NOT_FOUND);
    assert_eq!(app.patch(&url, &other.access, json!({"action": "next"})).await.status, StatusCode::NOT_FOUND);
    assert_eq!(app.delete(&url, &other.access).await.status, StatusCode::NOT_FOUND);
    let progress =
        app.post("/api/v1/playback/progress", &other.access, json!({"session_id": id, "position_seconds": 10})).await;
    assert_eq!(progress.status, StatusCode::NOT_FOUND);
    assert_eq!(app.get("/api/v1/playback/sessions/latest", &other.access).await.status, StatusCode::NOT_FOUND);
}

async fn media_origin(available: &[&str]) -> MockServer {
    let server = MockServer::start().await;
    for seokey in available {
        Mock::given(method("HEAD"))
            .and(path_regex(format!(r"^/media/[A-Za-z0-9_-]{{22}}/\d+/{seokey}/(low|medium|high)\.m3u8$")))
            .respond_with(ResponseTemplate::new(200))
            .mount(&server)
            .await;
    }
    Mock::given(method("HEAD")).respond_with(ResponseTemplate::new(404)).with_priority(10).mount(&server).await;
    server
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn secure_link_sources_are_signed_and_short_lived(pool: PgPool) {
    let media = media_origin(&["sapphire-358"]).await;
    let secret = "integration-signing-secret";
    let base = format!("{}/media/", media.uri());
    let app = TestApp::with_config(pool, |c| {
        c.playback.mode = PlaybackMode::SecureLink;
        c.playback.media_base_url = Some(base.parse().unwrap());
        c.playback.signing_secret = Some(secret.into());
    })
    .await;
    app.mount_songs().await;
    let user = app.register("licensed").await;

    let view = start(&app, &user.access, json!({"song_seokey": "sapphire-358", "quality": "medium"})).await;
    let playback = &view["playback"];
    assert_eq!(playback["availability"]["available"], true, "{view}");
    let source = &playback["source"];
    assert_eq!(source["quality"], "medium");
    assert_eq!(source["format"], "hls");
    assert_eq!(source["mime_type"], "application/vnd.apple.mpegurl");
    assert_eq!(source["provider"], "secure_link");

    // URL = {base}{token}/{expires}/{seokey}/{quality}.m3u8 with an nginx secure_link token.
    let url = source["url"].as_str().unwrap();
    let rest = url.strip_prefix(&base).expect("served from the configured media origin");
    let parts: Vec<&str> = rest.split('/').collect();
    assert_eq!(parts.len(), 4, "{url}");
    let expires: i64 = parts[1].parse().unwrap();
    assert_eq!(parts[0], SecureLinkProvider::token(secret, "sapphire-358", expires));
    assert_eq!(parts[2], "sapphire-358");
    assert_eq!(parts[3], "medium.m3u8");
    let ttl = expires - chrono::Utc::now().timestamp();
    assert!((250..=300).contains(&ttl), "URLs expire after PLAYBACK_URL_TTL_SECS (ttl={ttl})");

    // The signed URL is not cached or stored: each response carries a fresh one.
    let stored: String =
        sqlx::query_scalar("SELECT song_seokey FROM playback_sessions").fetch_one(app.db()).await.unwrap();
    assert_eq!(stored, "sapphire-358");
    let row_text: String =
        sqlx::query_scalar("SELECT row_to_json(s)::text FROM playback_sessions s").fetch_one(app.db()).await.unwrap();
    assert!(!row_text.contains(parts[0]), "signed tokens are never persisted");

    // Songs the media origin does not hold are reported as unlicensed.
    let unlicensed = app.get("/api/v1/music/songs/tyler-herro", &user.access).await;
    assert_eq!(unlicensed.data()["playback"]["available"], false);
    assert_eq!(unlicensed.data()["playback"]["reason"], "not_licensed");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn secure_link_reports_an_unreachable_origin(pool: PgPool) {
    let app = TestApp::with_config(pool, |c| {
        c.playback.mode = PlaybackMode::SecureLink;
        c.playback.media_base_url = Some("http://127.0.0.1:9/media/".parse().unwrap());
        c.playback.signing_secret = Some("integration-signing-secret".into());
    })
    .await;
    app.mount_songs().await;
    let user = app.register("offline").await;
    let detail = app.get("/api/v1/music/songs/sapphire-358", &user.access).await;
    assert_eq!(detail.status, StatusCode::OK, "{}", detail.text);
    assert_eq!(detail.data()["playback"]["reason"], "media_origin_unavailable");
}
