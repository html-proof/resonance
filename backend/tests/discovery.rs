//! Server-driven discovery: the catalogue sync fills `catalog_*` from the
//! (mocked) provider and `/api/v1/discovery/*` serves it.

mod common;

use axum::http::{Method, StatusCode};
use common::{TestApp, fixture};
use resonance_api::services::catalog_sync::{CatalogSyncConfig, SyncOutcome, SyncStats, run_once};
use serde_json::{Value, json};
use sqlx::PgPool;
use wiremock::{
    Mock, ResponseTemplate,
    matchers::{method, path, query_param},
};

/// A song shaped like GaanaPy's, built from the first trending fixture.
fn provider_song(seokey: &str, title: &str, artists: &[(&str, &str, &str)], language: &str, genres: &str) -> Value {
    let mut song = fixture("trending")[0].clone();
    let join = |field: usize| artists.iter().map(|a| [a.0, a.1, a.2][field]).collect::<Vec<_>>().join(", ");
    song["seokey"] = json!(seokey);
    song["title"] = json!(title);
    song["artists"] = json!(join(1));
    song["artist_seokeys"] = json!(join(0));
    song["artist_ids"] = json!(join(2));
    song["language"] = json!(language);
    song["genres"] = json!(genres);
    song["album_seokey"] = json!(format!("{seokey}-single"));
    song["album"] = json!(format!("{title} (Single)"));
    song
}

/// The Hindi chart. It carries a Punjabi song (filed under Punjabi by its own
/// metadata) and a song with no language (filed under the chart's language).
fn hindi_chart() -> Vec<Value> {
    vec![
        provider_song(
            "kesariya-hindi",
            "Kesariya",
            &[("arijit-singh", "Arijit Singh", "1001")],
            "Hindi",
            "Romantic, Film",
        ),
        provider_song(
            "brown-munde-pb",
            "Brown Munde",
            &[("ap-dhillon", "AP Dhillon", "1002"), ("gurinder-gill", "Gurinder Gill", "1003")],
            "Punjabi",
            "Hip Hop/Rap",
        ),
        provider_song(
            "chaleya-hindi",
            "Chaleya",
            &[("arijit-singh", "Arijit Singh", "1001"), ("shilpa-rao", "Shilpa Rao", "1004")],
            "Hindi",
            "Pop",
        ),
        provider_song("untagged-hindi", "Untagged Song", &[("shilpa-rao", "Shilpa Rao", "1004")], "", ""),
    ]
}

/// Artists the provider has pages for. Everyone else gets a 404.
const KNOWN_ARTISTS: [(&str, &str, &str); 5] = [
    ("arijit-singh", "Arijit Singh", "1001"),
    ("ap-dhillon", "AP Dhillon", "1002"),
    ("shilpa-rao", "Shilpa Rao", "1004"),
    ("ed-sheeran", "Ed Sheeran", "125895"),
    ("taylor-swift", "Taylor Swift", "29034"),
];

async fn mount_trending(app: &TestApp, language: &str, songs: Value) {
    Mock::given(method("GET"))
        .and(path("/trending"))
        .and(query_param("language", language))
        .respond_with(ResponseTemplate::new(200).set_body_json(songs))
        .mount(&app.gaana)
        .await;
}

async fn mount_provider(app: &TestApp, hindi: Vec<Value>) {
    app.mount_json("/charts", fixture("charts")).await;
    mount_trending(app, "English", fixture("trending")).await;
    mount_trending(app, "Hindi", Value::Array(hindi)).await;
    // GaanaPy answers "no results" with a 404.
    Mock::given(method("GET"))
        .and(path("/trending"))
        .respond_with(ResponseTemplate::new(404).set_body_json(fixture("err_404")))
        .with_priority(10)
        .mount(&app.gaana)
        .await;
    app.mount_json("/newreleases", fixture("newreleases")).await;
    for (seokey, name, id) in KNOWN_ARTISTS {
        let mut info = fixture("artist_info")[0].clone();
        info["seokey"] = json!(seokey);
        info["name"] = json!(name);
        info["artist_id"] = json!(id);
        info["artist_url"] = json!(format!("https://gaana.com/artist/{seokey}"));
        info["top_tracks"] = json!([]);
        Mock::given(method("GET"))
            .and(path("/artists/info/"))
            .and(query_param("seokey", seokey))
            .respond_with(ResponseTemplate::new(200).set_body_json(json!([info])))
            .mount(&app.gaana)
            .await;
    }
    Mock::given(method("GET"))
        .and(path("/artists/info/"))
        .respond_with(ResponseTemplate::new(404).set_body_json(fixture("err_404")))
        .with_priority(10)
        .mount(&app.gaana)
        .await;
    app.mount_json("/artists/similar/", fixture("artist_similar")).await;
    app.mount_json("/artists/search/", fixture("artist_search")).await;
    app.mount_songs().await;
}

fn sync_config() -> CatalogSyncConfig {
    CatalogSyncConfig {
        artist_details_per_run: 100,
        similar_artists_per_run: 100,
        // The fixture provider has pages for only a few of its artists, so
        // long runs of "not found" are normal here.
        max_misses_in_a_row: 1000,
        ..CatalogSyncConfig::for_tests()
    }
}

/// Available tracks with no recorded miss, available artists, similar edges
/// and trending rows.
async fn catalogue_counts(db: &PgPool) -> (i64, i64, i64, i64) {
    sqlx::query_as(
        "SELECT (SELECT count(*) FROM catalog_tracks WHERE is_available AND missing_checks = 0),                 (SELECT count(*) FROM catalog_artists WHERE is_available),                 (SELECT count(*) FROM catalog_artist_similar),                 (SELECT count(*) FROM catalog_trending)",
    )
    .fetch_one(db)
    .await
    .unwrap()
}

async fn sync(app: &TestApp) -> (&'static str, SyncStats, Vec<String>) {
    sync_with(app, &sync_config()).await
}

async fn sync_with(app: &TestApp, config: &CatalogSyncConfig) -> (&'static str, SyncStats, Vec<String>) {
    match run_once(&app.state, config).await.expect("sync runs") {
        SyncOutcome::Completed { status, stats, errors, .. } => (status, stats, errors),
        SyncOutcome::Skipped => panic!("sync was skipped"),
    }
}

/// A synced app and a signed-in user's access token.
async fn synced_app(pool: PgPool) -> (TestApp, String) {
    let app = TestApp::new(pool).await;
    mount_provider(&app, hindi_chart()).await;
    let user = app.register("listener").await;
    let (status, _, errors) = sync(&app).await;
    assert_eq!(status, "succeeded", "errors: {errors:?}");
    (app, user.access)
}

fn ids(value: &Value) -> Vec<String> {
    value.as_array().expect("array").iter().map(|item| item["id"].as_str().unwrap().to_owned()).collect()
}

fn seokeys(value: &Value) -> Vec<String> {
    value.as_array().expect("array").iter().map(|item| item["seokey"].as_str().unwrap().to_owned()).collect()
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn languages_come_from_the_synced_catalogue(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_provider(&app, hindi_chart()).await;
    let user = app.register("listener").await;

    // Nothing is hardcoded: before the first sync there is nothing to offer.
    let before = app.get("/api/v1/discovery/languages", &user.access).await;
    assert_eq!(before.status, StatusCode::OK, "{}", before.text);
    assert_eq!(before.data(), &json!([]));

    let (status, stats, errors) = sync(&app).await;
    assert_eq!(status, "succeeded", "errors: {errors:?}");
    assert_eq!(stats.tracks_upserted, 7);

    // The sync invalidates the cached (empty) answer.
    let after = app.get("/api/v1/discovery/languages", &user.access).await;
    assert_eq!(after.status, StatusCode::OK, "{}", after.text);
    let languages = after.data().as_array().unwrap();
    let mut found = ids(after.data());
    found.sort();
    // Hindi and English from their charts; Punjabi only from a track's own
    // metadata. Languages without tracks (the provider's Punjabi chart is
    // empty here, but the Punjabi track exists) are only listed with music.
    assert_eq!(found, ["English", "Hindi", "Punjabi"]);
    let by_id = |id: &str| languages.iter().find(|l| l["id"] == id).unwrap();
    assert_eq!(by_id("Hindi")["slug"], "hindi");
    assert_eq!(by_id("Hindi")["available_tracks"], 3, "the untagged song falls back to its chart's language");
    assert_eq!(by_id("Punjabi")["available_tracks"], 1);
    assert_eq!(by_id("Punjabi")["available_artists"], 2);
    assert_eq!(by_id("English")["available_tracks"], 3);
    assert!(by_id("English")["image_url"].as_str().unwrap().starts_with("https://"), "artwork from a top track");

    let run: (String, Value) =
        sqlx::query_as("SELECT status, stats FROM catalog_sync_runs").fetch_one(app.db()).await.unwrap();
    assert_eq!(run.0, "succeeded");
    assert_eq!(run.1["languages_synced"], 3);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn a_language_added_on_the_server_reaches_clients_after_the_next_sync(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_provider(&app, hindi_chart()).await;
    mount_trending(
        &app,
        "Malayalam",
        json!([provider_song(
            "malare-ml",
            "Malare",
            &[("vijay-yesudas", "Vijay Yesudas", "2001")],
            "Malayalam",
            "Romantic"
        )]),
    )
    .await;
    let user = app.register("listener").await;
    sqlx::query(
        "INSERT INTO catalog_languages (id, name, provider_name, native_name, source, sort_order) VALUES \
            ('malayalam', 'Malayalam', 'Malayalam', 'മലയാളം', 'manual', -1), \
            ('tulu', 'Tulu', 'Tulu', NULL, 'manual', -1)",
    )
    .execute(app.db())
    .await
    .unwrap();

    let (status, _, errors) = sync(&app).await;
    assert_eq!(status, "succeeded", "errors: {errors:?}");

    let response = app.get("/api/v1/discovery/languages", &user.access).await;
    let languages = response.data().as_array().unwrap();
    assert_eq!(languages[0]["id"], "Malayalam", "operator sort order wins: {}", response.text);
    assert_eq!(languages[0]["native_name"], "മലയാളം");
    assert!(!ids(response.data()).contains(&"Tulu".to_owned()), "a language without music is not offered");

    let artists = app.get("/api/v1/discovery/artists?languages=malayalam", &user.access).await;
    assert_eq!(ids(artists.data()), ["vijay-yesudas"]);

    // Preference validation can accept any active catalogue language.
    use resonance_api::repositories::catalog::active_language;
    assert_eq!(active_language(app.db(), "malayalam").await.unwrap().as_deref(), Some("Malayalam"));
    assert_eq!(active_language(app.db(), " PUNJABI ").await.unwrap().as_deref(), Some("Punjabi"));
    sqlx::query("UPDATE catalog_languages SET is_active = FALSE WHERE id = 'tulu'").execute(app.db()).await.unwrap();
    assert_eq!(active_language(app.db(), "Tulu").await.unwrap(), None);
    assert_eq!(active_language(app.db(), "Klingon").await.unwrap(), None);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn artists_follow_the_selected_languages(pool: PgPool) {
    let (app, token) = synced_app(pool).await;

    let hindi = app.get("/api/v1/discovery/artists?languages=hindi", &token).await;
    assert_eq!(hindi.status, StatusCode::OK, "{}", hindi.text);
    let mut found = ids(hindi.data());
    found.sort();
    assert_eq!(found, ["arijit-singh", "shilpa-rao"]);
    assert_eq!(hindi.body["meta"]["total"], 2);

    // Provider names work as ids too.
    let punjabi = app.get("/api/v1/discovery/artists?languages=Punjabi", &token).await;
    let mut found = ids(punjabi.data());
    found.sort();
    assert_eq!(found, ["ap-dhillon", "gurinder-gill"]);

    let both = ids(app.get("/api/v1/discovery/artists?languages=hindi,english", &token).await.data());
    assert!(both.contains(&"arijit-singh".to_owned()) && both.contains(&"ed-sheeran".to_owned()), "{both:?}");
    assert!(!both.contains(&"ap-dhillon".to_owned()));

    // Arijit has two Hindi tracks, both trending: ranked first.
    let arijit = &hindi.data()[0];
    assert_eq!(arijit["id"], "arijit-singh");
    assert_eq!(arijit["languages"], json!([{"id": "Hindi", "name": "Hindi"}]));
    let mut genres = ids(&arijit["genres"]);
    genres.sort();
    assert_eq!(genres, ["film", "pop", "romantic"]);
    assert_eq!(arijit["is_trending"], true);
    assert_eq!(arijit["available_songs"], 322, "provider song count from the artist page");
    assert!(arijit["artwork"]["large"].as_str().unwrap().starts_with("https://"));

    // Paging, exclusion, name search, genre and trending filters.
    let page2 = app.get("/api/v1/discovery/artists?languages=hindi&per_page=1&page=2", &token).await;
    assert_eq!(ids(page2.data()), ["shilpa-rao"]);
    assert_eq!(page2.body["meta"]["total_pages"], 2);
    let excluded = app.get("/api/v1/discovery/artists?languages=hindi&exclude=arijit-singh", &token).await;
    assert_eq!(ids(excluded.data()), ["shilpa-rao"]);
    let named = app.get("/api/v1/discovery/artists?q=ARIJ", &token).await;
    assert_eq!(ids(named.data()), ["arijit-singh"]);
    let mut hip_hop = ids(app.get("/api/v1/discovery/artists?genres=hip-hop", &token).await.data());
    hip_hop.sort();
    assert_eq!(hip_hop, ["ap-dhillon", "gurinder-gill"]);

    // Similar artists are discoverable without a language filter even though
    // they have no tracks yet.
    let all = ids(app.get("/api/v1/discovery/artists?per_page=100", &token).await.data());
    assert!(all.contains(&"eminem".to_owned()), "{all:?}");
    let trending = ids(app.get("/api/v1/discovery/artists?trending=true&per_page=100", &token).await.data());
    assert!(!trending.contains(&"eminem".to_owned()));
    assert!(trending.contains(&"taylor-swift".to_owned()));
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn genres_and_trending_are_scoped_to_languages(pool: PgPool) {
    let (app, token) = synced_app(pool).await;

    let hindi = app.get("/api/v1/discovery/genres?languages=hindi", &token).await;
    assert_eq!(hindi.status, StatusCode::OK, "{}", hindi.text);
    let mut found = ids(hindi.data());
    found.sort();
    assert_eq!(found, ["film", "pop", "romantic"]);

    let all = ids(app.get("/api/v1/discovery/genres", &token).await.data());
    for genre in ["hip-hop", "rap", "pop", "indian-pop"] {
        assert!(all.contains(&genre.to_owned()), "{genre} missing from {all:?}");
    }

    let english = app.get("/api/v1/discovery/trending?languages=english", &token).await;
    assert_eq!(seokeys(english.data()), ["sapphire-358", "finding-her-english-version", "the-fate-of-ophelia-1"]);
    let hindi = app.get("/api/v1/discovery/trending?languages=hindi", &token).await;
    assert_eq!(seokeys(hindi.data()), ["kesariya-hindi", "chaleya-hindi", "untagged-hindi"]);
    assert_eq!(hindi.data()[2]["language"], "Hindi", "the stored song carries the catalogue's language");
    let punjabi = app.get("/api/v1/discovery/trending?languages=punjabi", &token).await;
    assert_eq!(seokeys(punjabi.data()), ["brown-munde-pb"], "filed by the track's own language");
    assert!(!english.text.contains("stream_urls"));
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn search_adds_artists_the_catalogue_does_not_have_yet(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_provider(&app, hindi_chart()).await;
    let user = app.register("listener").await;

    let response = app.get("/api/v1/discovery/search?q=jack&type=artists", &user.access).await;
    assert_eq!(response.status, StatusCode::OK, "{}", response.text);
    let artists = ids(&response.data()["artists"]);
    assert!(artists.contains(&"jack-harlow".to_owned()), "{}", response.text);
    assert_eq!(response.data()["tracks"], json!([]));

    // Now part of the catalogue, so the artist list finds it too.
    let listed = app.get("/api/v1/discovery/artists?q=jack", &user.access).await;
    assert!(ids(listed.data()).contains(&"jack-harlow".to_owned()), "{}", listed.text);

    // The next sync reads the artist's page; its top tracks are English.
    Mock::given(method("GET"))
        .and(path("/artists/info/"))
        .and(query_param("seokey", "jack-harlow"))
        .respond_with(ResponseTemplate::new(200).set_body_json(fixture("artist_info")))
        .mount(&app.gaana)
        .await;
    let (status, _, errors) = sync(&app).await;
    assert_eq!(status, "succeeded", "errors: {errors:?}");
    let tracks = app.get("/api/v1/discovery/search?q=kesar&type=tracks&languages=hindi", &user.access).await;
    assert_eq!(seokeys(&tracks.data()["tracks"]), ["kesariya-hindi"]);
    let none = app.get("/api/v1/discovery/search?q=kesar&type=tracks&languages=english", &user.access).await;
    assert_eq!(none.data()["tracks"], json!([]));

    // With a language filter, provider results the catalogue knows to be in
    // other languages are left out; ones of unknown language are kept.
    let english = app.get("/api/v1/discovery/search?q=jack&type=artists&languages=english", &user.access).await;
    let found = &english.data()["artists"][0];
    assert_eq!(found["id"], "jack-harlow", "{}", english.text);
    assert_eq!(found["languages"], json!([{"id": "English", "name": "English"}]));
    let hindi = app.get("/api/v1/discovery/search?q=jack&type=artists&languages=hindi", &user.access).await;
    assert_eq!(ids(&hindi.data()["artists"]), ["g-eazy-x-jack-harlow"], "{}", hindi.text);

    // Songwriter groups the provider lists as artists ("liz rose,taylor
    // swift") are not added.
    let provider_artist = |seokey: &str, name: &str, id: &str| {
        let mut artist = fixture("artist_search")[0].clone();
        artist["seokey"] = json!(seokey);
        artist["name"] = json!(name);
        artist["artist_id"] = json!(id);
        artist
    };
    Mock::given(method("GET"))
        .and(path("/artists/search/"))
        .and(query_param("query", "liz"))
        .respond_with(ResponseTemplate::new(200).set_body_json(json!([
            provider_artist("liz-rosetaylor-swift", "liz rose,taylor swift", "68364"),
            provider_artist("liz-rose", "Liz Rose", "68360"),
        ])))
        .with_priority(1)
        .mount(&app.gaana)
        .await;
    let liz = app.get("/api/v1/discovery/search?q=liz&type=artists", &user.access).await;
    assert_eq!(ids(&liz.data()["artists"]), ["liz-rose"], "{}", liz.text);
    let stored: i64 = sqlx::query_scalar("SELECT count(*) FROM catalog_artists WHERE name LIKE '%,%'")
        .fetch_one(app.db())
        .await
        .unwrap();
    assert_eq!(stored, 0);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn tracks_and_artists_the_provider_drops_are_hidden(pool: PgPool) {
    let (first, _) = synced_app(pool.clone()).await;
    sqlx::query("UPDATE catalog_tracks SET checked_at = now() - interval '30 days' WHERE seokey = 'untagged-hindi'")
        .execute(first.db())
        .await
        .unwrap();
    // The artists the provider has no page for: some still have tracks.
    let hidden: Vec<String> =
        sqlx::query_scalar("SELECT seokey FROM catalog_artists WHERE NOT is_available ORDER BY seokey")
            .fetch_all(first.db())
            .await
            .unwrap();
    assert!(!hidden.contains(&"gurinder-gill".to_owned()), "an artist with live tracks stays: {hidden:?}");
    // So does one credited only on a new album.
    let (album_only, album_only_hidden): (i64, i64) = sqlx::query_as(
        "SELECT count(*), count(*) FILTER (WHERE NOT a.is_available) FROM catalog_artists a \
         WHERE EXISTS (SELECT 1 FROM catalog_albums al WHERE al.artist_seokey = a.seokey AND al.is_available) \
           AND NOT EXISTS (SELECT 1 FROM catalog_track_artists ta WHERE ta.artist_seokey = a.seokey)",
    )
    .fetch_one(first.db())
    .await
    .unwrap();
    assert!(album_only > 0, "the fixtures have album-only artists");
    assert_eq!(album_only_hidden, 0, "artists credited on an album stay listed");

    // Later syncs (fresh process, so nothing cached) where the provider no
    // longer has the song. GaanaPy also says "not found" when its CDN blocks
    // it, so the first miss only marks the track for a re-check.
    let later = TestApp::new(pool).await;
    let mut chart = hindi_chart();
    chart.retain(|song| song["seokey"] != "untagged-hindi");
    mount_provider(&later, chart).await;
    let token = later.register("later").await.access;
    let (status, stats, errors) = sync(&later).await;
    assert_eq!(status, "succeeded", "errors: {errors:?}");
    assert_eq!((stats.tracks_rechecked, stats.tracks_unavailable), (1, 0));
    let search = later.get("/api/v1/discovery/search?q=untagged&type=tracks", &token).await;
    assert_eq!(seokeys(&search.data()["tracks"]), ["untagged-hindi"], "still listed after one miss");

    let (status, stats, errors) = sync(&later).await;
    assert_eq!(status, "succeeded", "errors: {errors:?}");
    assert_eq!((stats.tracks_rechecked, stats.tracks_unavailable), (1, 1));

    let trending = later.get("/api/v1/discovery/trending?languages=hindi", &token).await;
    assert_eq!(seokeys(trending.data()), ["kesariya-hindi", "chaleya-hindi"]);
    let search = later.get("/api/v1/discovery/search?q=untagged&type=tracks", &token).await;
    assert_eq!(search.data()["tracks"], json!([]));
    let languages = later.get("/api/v1/discovery/languages", &token).await;
    let hindi = languages.data().as_array().unwrap().iter().find(|l| l["id"] == "Hindi").unwrap().clone();
    assert_eq!(hindi["available_tracks"], 2);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn an_empty_trending_answer_keeps_the_previous_list(pool: PgPool) {
    let (first, _) = synced_app(pool.clone()).await;
    drop(first);

    // The Hindi chart comes back empty, as it does when the provider's CDN
    // blocks GaanaPy.
    let later = TestApp::new(pool).await;
    mount_provider(&later, Vec::new()).await;
    let token = later.register("later").await.access;
    let (status, _, errors) = sync(&later).await;
    assert_eq!(status, "succeeded", "errors: {errors:?}");

    let hindi = later.get("/api/v1/discovery/trending?languages=hindi", &token).await;
    assert_eq!(seokeys(hindi.data()), ["kesariya-hindi", "chaleya-hindi", "untagged-hindi"]);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn only_one_sync_runs_at_a_time(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let mut holder = app.db().acquire().await.unwrap();
    sqlx::query("SELECT pg_advisory_lock($1)").bind(0x5253_4e43_4154_4c47_i64).execute(&mut *holder).await.unwrap();
    let outcome = run_once(&app.state, &sync_config()).await.unwrap();
    assert_eq!(outcome, SyncOutcome::Skipped);
    let runs: i64 = sqlx::query_scalar("SELECT count(*) FROM catalog_sync_runs").fetch_one(app.db()).await.unwrap();
    assert_eq!(runs, 0);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn a_provider_outage_stops_the_run_without_losing_the_catalogue(pool: PgPool) {
    let (first, _) = synced_app(pool.clone()).await;
    drop(first);

    let later = TestApp::new(pool).await;
    let token = later.register("later").await.access;
    // Every provider route fails. Low priority, so mocks the test harness
    // itself mounts on this server keep working.
    Mock::given(method("GET"))
        .respond_with(ResponseTemplate::new(503).set_body_string("down"))
        .with_priority(10)
        .mount(&later.gaana)
        .await;
    let (status, stats, errors) = sync(&later).await;
    assert_eq!(status, "failed");
    assert_eq!(stats.tracks_upserted, 0);
    assert!(!errors.is_empty());

    // What the earlier run stored is still served.
    let languages = later.get("/api/v1/discovery/languages", &token).await;
    assert_eq!(languages.data().as_array().unwrap().len(), 3, "{}", languages.text);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn a_provider_answering_not_found_to_everything_stops_the_run_and_hides_nothing(pool: PgPool) {
    let (first, _) = synced_app(pool.clone()).await;
    // Everything is due for a check.
    sqlx::query("UPDATE catalog_tracks SET checked_at = now() - interval '30 days'").execute(first.db()).await.unwrap();
    sqlx::query("UPDATE catalog_artists SET details_synced_at = NULL, similar_synced_at = NULL")
        .execute(first.db())
        .await
        .unwrap();
    let before = catalogue_counts(first.db()).await;
    drop(first);

    // When the provider refuses GaanaPy's requests, everything but the
    // charts comes back "not found", as on a real run on 2026-12-10.
    let later = TestApp::new(pool).await;
    later.mount_json("/charts", fixture("charts")).await;
    Mock::given(method("GET"))
        .respond_with(ResponseTemplate::new(404).set_body_json(fixture("err_404")))
        .with_priority(10)
        .mount(&later.gaana)
        .await;
    let token = later.register("later").await.access;
    let config = CatalogSyncConfig { max_misses_in_a_row: 5, ..sync_config() };
    let (status, stats, errors) = sync_with(&later, &config).await;
    assert_eq!(status, "failed", "errors: {errors:?}");
    assert!(errors.iter().any(|e| e.contains("5 'not found' or empty answers in a row")), "{errors:?}");
    assert_eq!((stats.artists_unavailable, stats.tracks_unavailable), (0, 0));

    // The run stopped asking after five misses. (The same mock server also
    // serves the sign-in keys and health checks.)
    let asked: Vec<String> = later
        .gaana
        .received_requests()
        .await
        .unwrap()
        .iter()
        .map(|r| r.url.path().to_owned())
        .filter(|p| !["/charts", "/health", "/firebase-jwks"].contains(&p.as_str()))
        .collect();
    assert_eq!(asked.len(), 5, "{asked:?}");

    // Nothing was hidden or cleared.
    assert_eq!(catalogue_counts(later.db()).await, before);
    let hindi = later.get("/api/v1/discovery/trending?languages=hindi", &token).await;
    assert_eq!(seokeys(hindi.data()), ["kesariya-hindi", "chaleya-hindi", "untagged-hindi"]);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn a_blocked_provider_still_gets_new_listeners_onboarded_and_a_home(pool: PgPool) {
    let (first, _) = synced_app(pool.clone()).await;
    drop(first);

    // A fresh process (nothing cached) while the provider refuses everything
    // but the charts, as on a real deployment on 2026-12-10.
    let later = TestApp::new(pool).await;
    later.mount_json("/charts", fixture("charts")).await;
    Mock::given(method("GET"))
        .respond_with(ResponseTemplate::new(404).set_body_json(fixture("err_404")))
        .with_priority(10)
        .mount(&later.gaana)
        .await;
    let user = later.register("blocked").await;

    // Onboarding offers, finds and accepts the catalogue's artists.
    let offered = later.get("/api/v1/onboarding/artists?languages=hindi", &user.access).await;
    assert_eq!(offered.status, StatusCode::OK, "{}", offered.text);
    let offered = seokeys(&offered.data()["artists"]);
    assert!(offered.contains(&"arijit-singh".to_owned()), "{offered:?}");
    let found = later.get("/api/v1/onboarding/artists?q=arijit", &user.access).await;
    assert_eq!(found.status, StatusCode::OK, "{}", found.text);
    assert!(seokeys(&found.data()["artists"]).contains(&"arijit-singh".to_owned()), "{}", found.text);
    let saved = later
        .put(
            "/api/v1/users/me/preferences",
            &user.access,
            json!({
                "languages": ["Hindi"],
                "genres": ["romantic"],
                "artist_seokeys": ["arijit-singh"],
                "complete_onboarding": true
            }),
        )
        .await;
    assert_eq!(saved.status, StatusCode::OK, "{}", saved.text);
    assert_eq!(saved.data()["favorite_artists"], json!(["arijit-singh"]), "{}", saved.text);
    let unknown =
        later.put("/api/v1/users/me/preferences", &user.access, json!({ "artist_seokeys": ["nobody-at-all"] })).await;
    assert_eq!(unknown.status, StatusCode::BAD_REQUEST, "unknown artists are still refused: {}", unknown.text);
    later.settle().await;

    // A song played before the provider was blocked.
    sqlx::query(
        "INSERT INTO listening_history (user_id, song_seokey, completed) VALUES ($1::uuid, 'chaleya-hindi', TRUE)",
    )
    .bind(&user.user_id)
    .execute(later.db())
    .await
    .unwrap();

    let home = later.get("/api/v1/recommendations/home", &user.access).await;
    assert_eq!(home.status, StatusCode::OK, "{}", home.text);
    let sections = home.data()["sections"].as_array().unwrap();
    let section = |id: &str| sections.iter().find(|s| s["id"] == id);
    let made = section("made-for-you").unwrap_or_else(|| panic!("no Made for You: {}", home.text));
    let made: Vec<&str> =
        made["songs"].as_array().unwrap().iter().map(|s| s["song"]["seokey"].as_str().unwrap()).collect();
    assert!(made.contains(&"kesariya-hindi"), "{made:?}");
    let catalogue: Vec<String> =
        sqlx::query_scalar("SELECT seokey FROM catalog_tracks").fetch_all(later.db()).await.unwrap();
    assert!(made.iter().all(|k| catalogue.contains(&(*k).to_owned())), "only catalogue songs: {made:?}");
    let favourites = section("favorite-artists").unwrap_or_else(|| panic!("no favourite artists: {}", home.text));
    assert_eq!(favourites["artists"][0]["seokey"], "arijit-singh");
    let recent = section("recently-played").unwrap_or_else(|| panic!("no Recently Played: {}", home.text));
    assert_eq!(recent["songs"][0]["song"]["title"], "Chaleya", "the catalogue's record stands in");
}

async fn taste_score(app: &TestApp, user_id: &str, dimension: &str, key: &str) -> Option<f64> {
    sqlx::query_scalar("SELECT score FROM user_taste WHERE user_id = $1::uuid AND dimension = $2 AND key = $3")
        .bind(user_id)
        .bind(dimension)
        .bind(key)
        .fetch_optional(app.db())
        .await
        .unwrap()
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn a_blocked_provider_still_plays_saves_and_learns_from_catalogue_songs(pool: PgPool) {
    let (first, _) = synced_app(pool.clone()).await;
    drop(first);

    // A fresh process (nothing cached) while the provider refuses everything
    // but the charts.
    let later = TestApp::new(pool).await;
    later.mount_json("/charts", fixture("charts")).await;
    Mock::given(method("GET"))
        .respond_with(ResponseTemplate::new(404).set_body_json(fixture("err_404")))
        .with_priority(10)
        .mount(&later.gaana)
        .await;
    let user = later.register("blocked").await;

    // The song page and a playback session use the catalogue's record.
    let page = later.get("/api/v1/music/songs/kesariya-hindi", &user.access).await;
    assert_eq!(page.status, StatusCode::OK, "{}", page.text);
    assert_eq!(page.data()["title"], "Kesariya", "{}", page.text);
    let session =
        later.post("/api/v1/playback/sessions", &user.access, json!({ "song_seokey": "kesariya-hindi" })).await;
    assert_eq!(session.status, StatusCode::CREATED, "{}", session.text);
    assert_eq!(session.data()["current_song"]["title"], "Kesariya", "{}", session.text);
    let id = session.data()["session"]["id"].as_str().unwrap().to_owned();
    let unknown =
        later.post("/api/v1/playback/sessions", &user.access, json!({ "song_seokey": "nobody-knows-this" })).await;
    assert_eq!(unknown.status, StatusCode::NOT_FOUND, "songs neither source knows are refused: {}", unknown.text);

    // A completed play teaches the song's artist, not only its seokey.
    let ended = later
        .post(
            "/api/v1/playback/events",
            &user.access,
            json!({ "session_id": id, "event": "complete", "position_seconds": 200, "duration_seconds": 200 }),
        )
        .await;
    assert_eq!(ended.status, StatusCode::OK, "{}", ended.text);
    later.settle().await;
    let arijit = taste_score(&later, &user.user_id, "artist", "arijit-singh").await;
    assert!(arijit.is_some_and(|score| score > 0.0), "artist taste after a completed play: {arijit:?}");
    let history = later.get("/api/v1/library/history", &user.access).await;
    assert_eq!(history.status, StatusCode::OK, "{}", history.text);
    assert_eq!(history.data()[0]["song"]["title"], "Kesariya", "{}", history.text);

    // Music recommendations start from that play and offer the catalogue's
    // artists similar to its lead artist instead of falling back to charts.
    let recommended = later.get("/api/v1/music/recommendations", &user.access).await;
    assert_eq!(recommended.status, StatusCode::OK, "{}", recommended.text);
    assert_eq!(recommended.data()["based_on"]["seokey"], "kesariya-hindi", "{}", recommended.text);
    let similar: Vec<String> = sqlx::query_scalar(
        "SELECT a.seokey FROM catalog_artist_similar s JOIN catalog_artists a ON a.seokey = s.similar_seokey \
         WHERE s.artist_seokey = 'arijit-singh' AND a.is_available ORDER BY s.rank, a.seokey",
    )
    .fetch_all(later.db())
    .await
    .unwrap();
    assert!(!similar.is_empty(), "the sync stored artists similar to Arijit Singh");
    assert_eq!(seokeys(&recommended.data()["artists"]), similar, "{}", recommended.text);

    // Favourites accept and list catalogue songs.
    let liked = later.post("/api/v1/library/favorites", &user.access, json!({ "song_seokey": "chaleya-hindi" })).await;
    assert!(liked.status.is_success(), "{}", liked.text);
    let favourites = later.get("/api/v1/library/favorites", &user.access).await;
    assert_eq!(favourites.status, StatusCode::OK, "{}", favourites.text);
    assert_eq!(favourites.data()[0]["song"]["title"], "Chaleya", "{}", favourites.text);
    let unknown =
        later.post("/api/v1/library/favorites", &user.access, json!({ "song_seokey": "nobody-knows-this" })).await;
    assert_eq!(unknown.status, StatusCode::NOT_FOUND, "{}", unknown.text);

    // So do playlists.
    let playlist = later.post("/api/v1/playlists", &user.access, json!({ "name": "Blocked" })).await;
    assert_eq!(playlist.status, StatusCode::CREATED, "{}", playlist.text);
    let playlist_url = format!("/api/v1/playlists/{}", playlist.data()["id"].as_str().unwrap());
    let added = later
        .post(
            &format!("{playlist_url}/tracks"),
            &user.access,
            json!({ "song_seokeys": ["kesariya-hindi", "chaleya-hindi"] }),
        )
        .await;
    assert!(added.status.is_success(), "{}", added.text);
    assert_eq!(added.data()["added"], json!(["kesariya-hindi", "chaleya-hindi"]));
    let unknown = later
        .post(&format!("{playlist_url}/tracks"), &user.access, json!({ "song_seokeys": ["nobody-knows-this"] }))
        .await;
    assert_eq!(unknown.status, StatusCode::NOT_FOUND, "{}", unknown.text);
    let detail = later.get(&playlist_url, &user.access).await;
    assert_eq!(detail.status, StatusCode::OK, "{}", detail.text);
    let titles: Vec<&str> =
        detail.data()["tracks"].as_array().unwrap().iter().filter_map(|t| t["song"]["title"].as_str()).collect();
    assert_eq!(titles, ["Kesariya", "Chaleya"], "{}", detail.text);

    // Shilpa Rao is only on Chaleya: the like and the playlist add taught her.
    later.settle().await;
    let shilpa = taste_score(&later, &user.user_id, "artist", "shilpa-rao").await;
    assert!(shilpa.is_some_and(|score| score > 0.0), "artist taste after a like and a playlist add: {shilpa:?}");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn discovery_requires_sign_in_and_validates_filters(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let token = app.register("listener").await.access;

    for uri in ["/api/v1/discovery/languages", "/api/v1/discovery/artists", "/api/v1/discovery/search?q=a"] {
        let response = app.request(Method::GET, uri, None, None).await;
        assert_eq!(response.status, StatusCode::UNAUTHORIZED, "{uri}");
    }
    for uri in [
        "/api/v1/discovery/artists?languages=%21%21",
        "/api/v1/discovery/artists?per_page=500",
        "/api/v1/discovery/artists?exclude=Not%20A%20Key",
        "/api/v1/discovery/genres?limit=0",
        "/api/v1/discovery/trending?limit=101",
        "/api/v1/discovery/search",
        "/api/v1/discovery/search?q=a&type=albums",
        "/api/v1/discovery/search?q=a&limit=51",
    ] {
        let response = app.get(uri, &token).await;
        assert_eq!(response.status, StatusCode::BAD_REQUEST, "{uri}: {}", response.text);
    }
}
