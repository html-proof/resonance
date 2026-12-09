mod common;

use axum::http::{Method, StatusCode};
use common::{TestApp, fixture};
use serde_json::json;
use sqlx::PgPool;
use wiremock::{
    Mock, ResponseTemplate,
    matchers::{any, method, path, query_param},
};

/// Provider stream links must never reach clients, whatever the endpoint.
fn assert_no_provider_streams(text: &str) {
    for needle in ["stream_urls", "m3u8", "example.invalid", "very_high_quality", "akamaized"] {
        assert!(!text.contains(needle), "response leaked provider stream data ({needle}): {text}");
    }
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn search_returns_typed_results_without_stream_urls(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_json("/songs/search/", fixture("trending")).await;
    app.mount_json("/albums/search/", fixture("album_search")).await;
    app.mount_json("/artists/search/", fixture("artist_search")).await;
    let user = app.register("searcher").await;

    let response = app.get("/api/v1/music/search?q=tyler%20herro&limit=5", &user.access).await;
    assert_eq!(response.status, StatusCode::OK, "{}", response.text);
    let data = response.data();
    assert_eq!(data["query"], "tyler herro");
    assert_eq!(data["songs"].as_array().unwrap().len(), 3);
    assert_eq!(data["albums"].as_array().unwrap().len(), 2);
    assert_eq!(data["artists"].as_array().unwrap().len(), 2);

    let song = &data["songs"][0];
    assert_eq!(song["seokey"], "sapphire-358");
    assert_eq!(song["title"], "Sapphire");
    assert_eq!(song["duration_seconds"], 179, "string durations are parsed");
    assert_eq!(song["artists"][0]["seokey"], "ed-sheeran");
    assert_eq!(song["artists"][0]["name"], "Ed Sheeran");
    assert!(song["artwork"]["large"].as_str().unwrap().starts_with("https://"));
    assert_no_provider_streams(&response.text);

    let requests = app.gaana.received_requests().await.unwrap();
    let song_search = requests.iter().find(|r| r.url.path() == "/songs/search/").unwrap();
    assert!(song_search.url.query().unwrap().contains("limit=5"));
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn search_tolerates_partial_provider_failures(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_json("/songs/search/", fixture("trending")).await;
    app.mount_json("/albums/search/", fixture("album_search")).await;
    Mock::given(method("GET"))
        .and(path("/artists/search/"))
        .respond_with(ResponseTemplate::new(500).set_body_string("boom"))
        .mount(&app.gaana)
        .await;
    let user = app.register("partial").await;

    let all = app.get("/api/v1/music/search?q=sapphire", &user.access).await;
    assert_eq!(all.status, StatusCode::OK, "{}", all.text);
    assert_eq!(all.data()["songs"].as_array().unwrap().len(), 3);
    assert_eq!(all.data()["artists"].as_array().unwrap().len(), 0);

    let only_artists = app.get("/api/v1/music/search?q=sapphire&type=artists", &user.access).await;
    assert_eq!(only_artists.status, StatusCode::BAD_GATEWAY);
    assert_eq!(only_artists.error_code(), "provider_error");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn search_validates_input_before_calling_the_provider(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let user = app.register("validator").await;
    Mock::given(any()).respond_with(ResponseTemplate::new(500)).expect(0).mount(&app.gaana).await;

    for uri in [
        "/api/v1/music/search",
        "/api/v1/music/search?q=",
        "/api/v1/music/search?q=%3C%3E%7B%7D",
        "/api/v1/music/search?q=ok&limit=0",
        "/api/v1/music/search?q=ok&limit=500",
        "/api/v1/music/search?q=ok&type=podcasts",
        "/api/v1/music/songs/Not_A_Seokey",
        "/api/v1/music/songs/12345",
        "/api/v1/music/trending?language=Engl1sh",
    ] {
        let response = app.get(uri, &user.access).await;
        assert_eq!(response.status, StatusCode::BAD_REQUEST, "{uri}: {}", response.text);
        assert_eq!(response.error_code(), "validation_error", "{uri}");
    }
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn song_details_report_playback_availability(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_songs().await;
    let user = app.register("details").await;

    let response = app.get("/api/v1/music/songs/industry-baby", &user.access).await;
    assert_eq!(response.status, StatusCode::OK, "{}", response.text);
    let data = response.data();
    assert_eq!(data["title"], "INDUSTRY BABY");
    assert_eq!(data["is_explicit"], true);
    assert_eq!(data["artists"].as_array().unwrap().len(), 2);
    assert_eq!(data["album"]["seokey"], "industry-baby");
    assert_eq!(data["playback"]["available"], false);
    assert_eq!(data["playback"]["reason"], "playback_disabled");
    assert_no_provider_streams(&response.text);

    // Mixed-case provider seokeys are normalised so they can be looked up again.
    let mixed = app.get("/api/v1/music/songs/too-soon-feat-babyface-lkykarj7wp", &user.access).await;
    assert_eq!(mixed.status, StatusCode::OK, "{}", mixed.text);
    assert_eq!(mixed.data()["seokey"], "too-soon-feat-babyface-lkykarj7wp");
    assert_eq!(mixed.data()["album"]["seokey"], "sweet-action-ii-rb4azvvvkl");

    let missing = app.get("/api/v1/music/songs/no-such-song", &user.access).await;
    assert_eq!(missing.status, StatusCode::NOT_FOUND);
    assert_eq!(missing.error_code(), "not_found");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn catalogue_responses_are_cached(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let song = fixture("songs")[0].clone();
    Mock::given(method("GET"))
        .and(path("/songs/info/"))
        .and(query_param("seokey", "sapphire-358"))
        .respond_with(ResponseTemplate::new(200).set_body_json(json!([song])))
        .expect(1)
        .mount(&app.gaana)
        .await;
    Mock::given(method("GET"))
        .and(path("/songs/info/"))
        .and(query_param("seokey", "gone-song"))
        .respond_with(ResponseTemplate::new(404).set_body_json(fixture("err_404")))
        .expect(1)
        .mount(&app.gaana)
        .await;
    let user = app.register("cacher").await;

    for _ in 0..3 {
        assert_eq!(app.get("/api/v1/music/songs/sapphire-358", &user.access).await.status, StatusCode::OK);
        // Misses are cached too (negative caching), so unknown keys cannot hammer GaanaPy.
        assert_eq!(app.get("/api/v1/music/songs/gone-song", &user.access).await.status, StatusCode::NOT_FOUND);
    }
    app.gaana.verify().await;

    // The cache never stores provider stream links.
    let cached = app.state.cache.get_raw("music:v1:song:sapphire-358").await.expect("song cached");
    assert_no_provider_streams(&cached);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn albums_artists_and_feeds(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_json("/albums/info/", fixture("album_info")).await;
    app.mount_json("/albums/similar/", fixture("album_similar")).await;
    app.mount_json("/artists/info/", fixture("artist_info")).await;
    app.mount_json("/artists/similar/", fixture("artist_similar")).await;
    Mock::given(method("GET"))
        .and(path("/artists/tracks/"))
        .and(query_param("artist_id", "817522"))
        .respond_with(ResponseTemplate::new(200).set_body_json(fixture("artist_tracks")))
        .mount(&app.gaana)
        .await;
    app.mount_json("/trending", fixture("trending")).await;
    app.mount_json("/newreleases", fixture("newreleases")).await;
    app.mount_json("/charts", fixture("charts")).await;
    let user = app.register("browser").await;

    let album = app.get("/api/v1/music/albums/tyler-herro", &user.access).await;
    assert_eq!(album.status, StatusCode::OK, "{}", album.text);
    assert_eq!(album.data()["seokey"], "tyler-herro");
    assert_eq!(album.data()["tracks"][0]["seokey"], "tyler-herro");
    assert_no_provider_streams(&album.text);

    let similar = app.get("/api/v1/music/albums/tyler-herro/similar", &user.access).await;
    assert_eq!(similar.status, StatusCode::OK, "{}", similar.text);
    assert_eq!(similar.data().as_array().unwrap().len(), 3);

    let artist = app.get("/api/v1/music/artists/jack-harlow", &user.access).await;
    assert_eq!(artist.status, StatusCode::OK, "{}", artist.text);
    assert_eq!(artist.data()["name"], "Jack Harlow");
    assert!(!artist.data()["top_tracks"].as_array().unwrap().is_empty());
    assert_no_provider_streams(&artist.text);

    let tracks = app.get("/api/v1/music/artists/jack-harlow/tracks?limit=10&page=1", &user.access).await;
    assert_eq!(tracks.status, StatusCode::OK, "{}", tracks.text);
    assert!(!tracks.data()["tracks"].as_array().unwrap().is_empty());
    assert_no_provider_streams(&tracks.text);

    let similar_artists = app.get("/api/v1/music/artists/jack-harlow/similar", &user.access).await;
    assert_eq!(similar_artists.status, StatusCode::OK, "{}", similar_artists.text);

    let trending = app.get("/api/v1/music/trending?language=English", &user.access).await;
    assert_eq!(trending.status, StatusCode::OK);
    assert_eq!(trending.data().as_array().unwrap().len(), 3);
    let trending_request = app.gaana.received_requests().await.unwrap();
    assert!(
        trending_request
            .iter()
            .any(|r| r.url.path() == "/trending" && r.url.query().unwrap_or_default().contains("language=English"))
    );

    let releases = app.get("/api/v1/music/releases", &user.access).await;
    assert_eq!(releases.status, StatusCode::OK, "{}", releases.text);
    assert!(releases.data()["albums"].is_array());
    assert_no_provider_streams(&releases.text);

    let charts = app.get("/api/v1/music/charts", &user.access).await;
    assert_eq!(charts.status, StatusCode::OK);
    assert_eq!(charts.data()[0]["seokey"], "gaana-dj-hindi-top-50-1");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn home_feed_degrades_per_section(pool: PgPool) {
    let app = TestApp::new(pool).await;
    Mock::given(method("GET"))
        .and(path("/trending"))
        .respond_with(
            ResponseTemplate::new(502).set_body_json(json!({"error": "Upstream data source error: KeyError"})),
        )
        .mount(&app.gaana)
        .await;
    app.mount_json("/newreleases", fixture("newreleases")).await;
    app.mount_json("/charts", fixture("charts")).await;
    let user = app.register("homebody").await;

    let home = app.get("/api/v1/music/home", &user.access).await;
    assert_eq!(home.status, StatusCode::OK, "{}", home.text);
    assert_eq!(home.data()["language"], "English", "falls back to the user's preferred language");
    assert_eq!(home.data()["unavailable_sections"], json!(["trending"]));
    assert!(!home.data()["charts"].as_array().unwrap().is_empty());
    assert_no_provider_streams(&home.text);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn provider_errors_map_to_gateway_errors(pool: PgPool) {
    let app = TestApp::new(pool).await;
    Mock::given(method("GET"))
        .and(path("/songs/info/"))
        .respond_with(
            ResponseTemplate::new(502).set_body_json(json!({"error": "Upstream data source error: TimeoutError"})),
        )
        .expect(2) // first attempt + one retry (GAANAPY_MAX_RETRIES=1 in tests)
        .mount(&app.gaana)
        .await;
    Mock::given(method("GET"))
        .and(path("/albums/info/"))
        .respond_with(ResponseTemplate::new(200).set_body_string("<html>not json</html>"))
        .mount(&app.gaana)
        .await;
    let user = app.register("unlucky").await;

    let song = app.get("/api/v1/music/songs/some-song", &user.access).await;
    assert_eq!(song.status, StatusCode::BAD_GATEWAY, "{}", song.text);
    assert_eq!(song.error_code(), "provider_error");
    assert!(!song.text.contains("TimeoutError") || !song.text.contains("Traceback"));

    let album = app.get("/api/v1/music/albums/some-album", &user.access).await;
    assert_eq!(album.status, StatusCode::BAD_GATEWAY, "{}", album.text);
    app.gaana.verify().await;
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn unreachable_provider_is_reported_as_unavailable(pool: PgPool) {
    // Port 9 (discard) is closed on test hosts, so connections are refused.
    let app = TestApp::with_config(pool, |c| {
        c.gaana.base_url = "http://127.0.0.1:9/".parse().unwrap();
    })
    .await;
    let user = app.register("offline").await;
    let response = app.get("/api/v1/music/songs/some-song", &user.access).await;
    assert_eq!(response.status, StatusCode::SERVICE_UNAVAILABLE, "{}", response.text);
    assert_eq!(response.error_code(), "provider_unavailable");

    let ready = app.request(Method::GET, "/health/ready", None, None).await;
    assert_eq!(ready.status, StatusCode::OK);
    assert_eq!(ready.body["database"]["status"], "up");
    assert_ne!(ready.body["provider"]["status"], "up");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn health_endpoints(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let live = app.request(Method::GET, "/health", None, None).await;
    assert_eq!(live.status, StatusCode::OK);
    assert_eq!(live.body["status"], "ok");

    let ready = app.request(Method::GET, "/api/v1/health", None, None).await;
    assert_eq!(ready.status, StatusCode::OK, "{}", ready.text);
    assert_eq!(ready.body["database"]["status"], "up");
    assert_eq!(ready.body["cache"]["backend"], "memory");
    assert_eq!(ready.body["playback_mode"], "disabled");
}
