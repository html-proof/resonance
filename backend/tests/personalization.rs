//! Onboarding, the personalised home and learning from listening, against a
//! small synthetic catalogue served by the GaanaPy mock.

mod common;

use std::{collections::HashSet, time::Duration};

use axum::http::StatusCode;
use common::{TestApp, fixture};
use resonance_api::services::recommendations::collaborative;
use serde_json::{Value, json};
use sqlx::PgPool;
use wiremock::{
    Mock, ResponseTemplate,
    matchers::{method, path, query_param},
};

struct Artist {
    seokey: &'static str,
    name: &'static str,
    id: &'static str,
    language: &'static str,
    genre: &'static str,
}

const ARTISTS: &[Artist] = &[
    Artist { seokey: "arijit-sen", name: "Arijit Sen", id: "101", language: "Hindi", genre: "Romantic" },
    Artist { seokey: "shreya-rao", name: "Shreya Rao", id: "102", language: "Hindi", genre: "Romantic" },
    Artist { seokey: "pritam-das", name: "Pritam Das", id: "103", language: "Hindi", genre: "Bollywood" },
    Artist { seokey: "neha-kapur", name: "Neha Kapur", id: "104", language: "Hindi", genre: "Pop" },
    Artist { seokey: "badshah-raj", name: "Badshah Raj", id: "105", language: "Hindi", genre: "Hip Hop" },
    Artist { seokey: "kk-menon", name: "KK Menon", id: "106", language: "Hindi", genre: "Melody" },
    // Only reachable as "similar artists".
    Artist { seokey: "jubin-n", name: "Jubin N", id: "107", language: "Hindi", genre: "Romantic" },
    Artist { seokey: "darshan-r", name: "Darshan R", id: "108", language: "Hindi", genre: "Romantic" },
    Artist { seokey: "anirudh-r", name: "Anirudh R", id: "201", language: "Tamil", genre: "Melody" },
    Artist { seokey: "sid-t", name: "Sid T", id: "202", language: "Tamil", genre: "Romantic" },
];

fn artist(seokey: &str) -> &'static Artist {
    ARTISTS.iter().find(|a| a.seokey == seokey).unwrap()
}

fn song_key(artist: &str, n: usize) -> String {
    format!("{artist}-song-{n}")
}

fn images(seed: &str) -> Value {
    json!({ "urls": {
        "large_artwork": format!("https://img.example/{seed}/l.jpg"),
        "medium_artwork": format!("https://img.example/{seed}/m.jpg"),
        "small_artwork": format!("https://img.example/{seed}/s.jpg"),
    }})
}

fn raw_song(a: &Artist, n: usize) -> Value {
    let seokey = song_key(a.seokey, n);
    json!({
        "seokey": seokey,
        "album_seokey": format!("{}-album", a.seokey),
        "track_id": format!("{}{n}", a.id),
        "title": format!("{} Song {n}", a.name),
        "artists": a.name,
        "artist_seokeys": a.seokey,
        "artist_ids": a.id,
        "artist_image": format!("https://img.example/artists/{}.jpg", a.seokey),
        "album": format!("{} Album", a.name),
        "album_id": format!("9{}", a.id),
        "duration": "200",
        "genres": a.genre,
        "is_explicit": false,
        "language": a.language,
        "label": "Test Label",
        "release_date": "2026-11-20",
        "play_count": "1M+",
        "favorite_count": 1000,
        "song_url": format!("https://gaana.com/song/{seokey}"),
        "images": images(&seokey),
    })
}

fn raw_artist(a: &Artist, with_tracks: bool) -> Value {
    let mut value = json!({
        "seokey": a.seokey,
        "artist_id": a.id,
        "name": a.name,
        "song_count": "3",
        "album_count": "1",
        "favorite_count": "500",
        "artist_url": format!("https://gaana.com/artist/{}", a.seokey),
        "images": images(a.seokey),
    });
    if with_tracks {
        value["top_tracks"] = json!((1..=3).map(|n| raw_song(a, n)).collect::<Vec<_>>());
        value["total_tracks"] = json!("3");
    }
    value
}

fn raw_album(a: &Artist) -> Value {
    json!({
        "seokey": format!("{}-album", a.seokey),
        "album_id": format!("9{}", a.id),
        "title": format!("{} Album", a.name),
        "artists": a.name,
        "artist_seokeys": a.seokey,
        "artist_ids": a.id,
        "language": a.language,
        "is_explicit": false,
        "release_date": "2026-11-25",
        "track_count": "3",
        "images": images(&format!("{}-album", a.seokey)),
    })
}

/// Every song key the catalogue knows.
fn catalogue_keys() -> HashSet<String> {
    ARTISTS.iter().flat_map(|a| (1..=3).map(move |n| song_key(a.seokey, n))).collect()
}

async fn mount(app: &TestApp, route: &str, param: (&str, &str), body: Value) {
    Mock::given(method("GET"))
        .and(path(route))
        .and(query_param(param.0, param.1))
        .respond_with(ResponseTemplate::new(200).set_body_json(body))
        .mount(&app.gaana)
        .await;
}

async fn not_found_fallback(app: &TestApp, route: &str) {
    Mock::given(method("GET"))
        .and(path(route))
        .respond_with(ResponseTemplate::new(404).set_body_json(fixture("err_404")))
        .with_priority(10)
        .mount(&app.gaana)
        .await;
}

async fn mount_catalogue(app: &TestApp) {
    for a in ARTISTS {
        mount(app, "/artists/info/", ("seokey", a.seokey), json!([raw_artist(a, true)])).await;
        for n in 1..=3 {
            mount(app, "/songs/info/", ("seokey", &song_key(a.seokey, n)), json!([raw_song(a, n)])).await;
        }
    }
    let hindi: Vec<&Artist> =
        ARTISTS.iter().filter(|a| a.language == "Hindi" && a.id.parse::<u32>().unwrap() < 107).collect();
    let trending_hindi: Vec<Value> = hindi.iter().flat_map(|a| (1..=3).map(|n| raw_song(a, n))).collect();
    mount(app, "/trending", ("language", "Hindi"), json!(trending_hindi)).await;
    let tamil: Vec<Value> =
        ["anirudh-r", "sid-t"].iter().flat_map(|k| [raw_song(artist(k), 1), raw_song(artist(k), 2)]).collect();
    mount(app, "/trending", ("language", "Tamil"), json!(tamil)).await;
    mount(
        app,
        "/newreleases",
        ("language", "Hindi"),
        json!({
            "tracks": [raw_song(artist("arijit-sen"), 3), raw_song(artist("neha-kapur"), 3)],
            "albums": [raw_album(artist("arijit-sen")), raw_album(artist("pritam-das"))],
        }),
    )
    .await;
    mount(app, "/newreleases", ("language", "Tamil"), json!({ "tracks": [], "albums": [raw_album(artist("sid-t"))] }))
        .await;
    mount(
        app,
        "/artists/similar/",
        ("artist_id", "101"),
        json!([raw_artist(artist("jubin-n"), false), raw_artist(artist("darshan-r"), false)]),
    )
    .await;
    mount(app, "/artists/similar/", ("artist_id", "102"), json!([raw_artist(artist("jubin-n"), false)])).await;
    // Genre searches ("romantic songs Hindi") and artist search.
    Mock::given(method("GET"))
        .and(path("/songs/search/"))
        .respond_with(ResponseTemplate::new(200).set_body_json(json!([
            raw_song(artist("kk-menon"), 3),
            raw_song(artist("jubin-n"), 3),
            raw_song(artist("darshan-r"), 3),
        ])))
        .mount(&app.gaana)
        .await;
    Mock::given(method("GET"))
        .and(path("/artists/search/"))
        .respond_with(ResponseTemplate::new(200).set_body_json(json!([raw_artist(artist("arijit-sen"), false)])))
        .mount(&app.gaana)
        .await;
    for route in ["/artists/info/", "/songs/info/", "/trending", "/newreleases", "/artists/similar/"] {
        not_found_fallback(app, route).await;
    }
}

fn section<'a>(home: &'a Value, id: &str) -> Option<&'a Value> {
    home["sections"].as_array().unwrap().iter().find(|s| s["id"] == id)
}

fn section_ids(home: &Value) -> Vec<String> {
    home["sections"].as_array().unwrap().iter().map(|s| s["id"].as_str().unwrap().to_owned()).collect()
}

/// Every recommended song key, from every section and mix.
fn all_song_keys(home: &Value) -> Vec<String> {
    let mut keys = Vec::new();
    for section in home["sections"].as_array().unwrap() {
        for item in section["songs"].as_array().unwrap() {
            keys.push(item["song"]["seokey"].as_str().unwrap().to_owned());
        }
        for mix in section["mixes"].as_array().unwrap() {
            for song in mix["songs"].as_array().unwrap() {
                keys.push(song["seokey"].as_str().unwrap().to_owned());
            }
        }
    }
    keys
}

/// Waits for the background write of shown recommendations.
async fn wait_for_recommendations(app: &TestApp, token: &str) -> u64 {
    for _ in 0..50 {
        let history = app.get("/api/v1/recommendations/history?per_page=5", token).await;
        let total = history.body["meta"]["total"].as_u64().unwrap_or(0);
        if total > 0 {
            return total;
        }
        tokio::time::sleep(Duration::from_millis(40)).await;
    }
    0
}

async fn home_for(app: &TestApp, token: &str) -> Value {
    home(app, token).await
}

async fn home(app: &TestApp, token: &str) -> Value {
    let response = app.get("/api/v1/recommendations/home?utc_offset_minutes=330", token).await;
    assert_eq!(response.status, StatusCode::OK, "{}", response.text);
    response.data().clone()
}

async fn play(app: &TestApp, token: &str, seokey: &str, event: &str, position: u32) {
    let session = app
        .post(
            "/api/v1/playback/sessions",
            token,
            json!({ "song_seokey": seokey, "context": { "type": "recommendation", "id": "made-for-you" } }),
        )
        .await;
    assert_eq!(session.status, StatusCode::CREATED, "{}", session.text);
    let id = session.data()["session"]["id"].as_str().unwrap().to_owned();
    let ended = app
        .post(
            "/api/v1/playback/events",
            token,
            json!({ "session_id": id, "event": event, "position_seconds": position, "duration_seconds": 200 }),
        )
        .await;
    assert_eq!(ended.status, StatusCode::OK, "{}", ended.text);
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
async fn onboarding_offers_real_choices_and_saves_preferences(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_catalogue(&app).await;
    let user = app.register("newcomer").await;
    let me = app.get("/api/v1/auth/me", &user.access).await;
    assert_eq!(me.data()["onboarding_completed"], false);

    let languages = app.get("/api/v1/onboarding/languages", &user.access).await;
    let malayalam = languages.data().as_array().unwrap().iter().find(|l| l["name"] == "Malayalam").unwrap();
    assert_eq!(malayalam["native_name"], "മലയാളം");
    let genres = app.get("/api/v1/onboarding/genres", &user.access).await;
    let ids: Vec<&str> = genres.data().as_array().unwrap().iter().map(|g| g["id"].as_str().unwrap()).collect();
    for wanted in [
        "pop",
        "rock",
        "hip-hop",
        "rap",
        "classical",
        "romantic",
        "melodic",
        "indie",
        "edm",
        "jazz",
        "devotional",
        "folk",
        "lofi",
        "instrumental",
        "acoustic",
        "film",
    ] {
        assert!(ids.contains(&wanted), "missing genre {wanted}");
    }

    // Artists come from the catalogue, lead artists (with images) first.
    let page = app.get("/api/v1/onboarding/artists?languages=hindi,tamil&limit=4", &user.access).await;
    assert_eq!(page.status, StatusCode::OK, "{}", page.text);
    let artists = page.data()["artists"].as_array().unwrap();
    assert_eq!(artists.len(), 4);
    assert_eq!(artists[0]["seokey"], "arijit-sen");
    assert_eq!(artists[1]["seokey"], "anirudh-r", "languages are interleaved");
    assert_eq!(artists[0]["image"], "https://img.example/artists/arijit-sen.jpg");
    assert_eq!(page.data()["has_more"], true);
    // "Discover more" goes past the trending artists into similar ones.
    let all = app.get("/api/v1/onboarding/artists?languages=Hindi&limit=60", &user.access).await;
    let keys: Vec<&str> =
        all.data()["artists"].as_array().unwrap().iter().map(|a| a["seokey"].as_str().unwrap()).collect();
    assert!(keys.contains(&"jubin-n"), "{keys:?}");
    assert_eq!(keys.iter().filter(|k| **k == "arijit-sen").count(), 1);
    let search = app.get("/api/v1/onboarding/artists?q=arijit", &user.access).await;
    assert_eq!(search.data()["artists"][0]["name"], "Arijit Sen");
    let bad = app.get("/api/v1/onboarding/artists?languages=Klingon", &user.access).await;
    assert_eq!(bad.status, StatusCode::BAD_REQUEST);

    // Unknown choices are rejected and nothing is saved.
    let fake_artist = app
        .put(
            "/api/v1/users/me/preferences",
            &user.access,
            json!({ "artist_seokeys": ["made-up-artist"], "complete_onboarding": true }),
        )
        .await;
    assert_eq!(fake_artist.status, StatusCode::BAD_REQUEST, "{}", fake_artist.text);
    let fake_genre = app.put("/api/v1/users/me/preferences", &user.access, json!({ "genres": ["yodel-core"] })).await;
    assert_eq!(fake_genre.status, StatusCode::BAD_REQUEST);
    let fake_language =
        app.put("/api/v1/users/me/preferences", &user.access, json!({ "languages": ["Klingon"] })).await;
    assert_eq!(fake_language.status, StatusCode::BAD_REQUEST, "only catalogue languages are accepted");
    assert_eq!(app.get("/api/v1/auth/me", &user.access).await.data()["onboarding_completed"], false);

    let saved = app
        .put(
            "/api/v1/users/me/preferences",
            &user.access,
            json!({
                "languages": ["hindi", "Tamil"],
                "genres": ["Romantic", "lofi"],
                "artist_seokeys": ["arijit-sen", "anirudh-r"],
                "complete_onboarding": true
            }),
        )
        .await;
    assert_eq!(saved.status, StatusCode::OK, "{}", saved.text);
    assert_eq!(saved.data()["languages"], json!(["Hindi", "Tamil"]));
    assert_eq!(saved.data()["genres"], json!(["romantic", "lofi"]));
    assert_eq!(saved.data()["onboarding_completed"], true);
    let favourites: HashSet<&str> =
        saved.data()["favorite_artists"].as_array().unwrap().iter().map(|a| a.as_str().unwrap()).collect();
    assert_eq!(favourites, HashSet::from(["arijit-sen", "anirudh-r"]));

    // Persisted, reflected in the profile and in later sign-ins.
    let read = app.get("/api/v1/users/me/preferences", &user.access).await;
    assert_eq!(read.data()["languages"], json!(["Hindi", "Tamil"]));
    let settings = app.get("/api/v1/users/me/settings", &user.access).await;
    assert_eq!(settings.data()["preferred_language"], "Hindi");
    let again = app.google(&common::id_token("newcomer"), "android").await;
    assert_eq!(again.data()["is_new_user"], false);
    assert_eq!(again.data()["user"]["onboarding_completed"], true, "onboarding is shown only once");

    // The choices seed the taste profile.
    app.settle().await;
    let profile = app.get("/api/v1/recommendations/profile", &user.access).await;
    let artist_keys: Vec<&str> =
        profile.data()["artists"].as_array().unwrap().iter().map(|a| a["key"].as_str().unwrap()).collect();
    assert!(artist_keys.contains(&"arijit-sen"));
    assert_eq!(profile.data()["languages"][0]["label"], "Hindi");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn onboarding_can_be_skipped(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_catalogue(&app).await;
    let user = app.register("skipper").await;
    let skipped = app.put("/api/v1/users/me/preferences", &user.access, json!({ "complete_onboarding": true })).await;
    assert_eq!(skipped.status, StatusCode::OK, "{}", skipped.text);
    assert_eq!(skipped.data()["onboarding_completed"], true);

    // With nothing chosen the home still has real music (popular and genre
    // picks for the account's language) and never placeholders.
    let home = home(&app, &user.access).await;
    assert_eq!(home["cold_start"], true);
    for key in all_song_keys(&home) {
        assert!(catalogue_keys().contains(&key), "{key} is not a catalogue song");
    }
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn home_is_personalised_and_has_no_placeholders(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_catalogue(&app).await;
    let user = app.register("listener").await;
    app.put(
        "/api/v1/users/me/preferences",
        &user.access,
        json!({ "languages": ["Hindi"], "genres": ["romantic"], "artist_seokeys": ["arijit-sen"], "complete_onboarding": true }),
    )
    .await;
    app.settle().await;

    let home = home(&app, &user.access).await;
    let ids = section_ids(&home);
    assert_eq!(ids[0], "made-for-you", "{ids:?}");
    for expected in ["favorite-artists", "trending-hindi", "new-releases", "discover-artists"] {
        assert!(ids.contains(&expected.to_owned()), "missing {expected}: {ids:?}");
    }
    assert_eq!(home["cold_start"], false);
    assert_eq!(home["languages"], json!(["Hindi"]));
    assert!(home["daypart"].is_string());
    assert_eq!(section(&home, "favorite-artists").unwrap()["artists"][0]["seokey"], "arijit-sen");
    let discover = section(&home, "discover-artists").unwrap()["artists"].as_array().unwrap();
    assert!(discover.iter().any(|a| a["seokey"] == "jubin-n" && a["reason"] == "Similar to Arijit Sen"));

    // Every song is a real catalogue song, and no song appears in two shelves.
    let made = &section(&home, "made-for-you").unwrap()["songs"];
    assert!(made.as_array().unwrap().iter().any(|s| s["reason"] == "Because you like Arijit Sen"));
    let mut seen = HashSet::new();
    for section in home["sections"].as_array().unwrap() {
        for item in section["songs"].as_array().unwrap() {
            let key = item["song"]["seokey"].as_str().unwrap().to_owned();
            assert!(catalogue_keys().contains(&key), "{key} is not a catalogue song");
            assert!(seen.insert(key.clone()), "{key} repeated across shelves");
            assert!(!item["reason"].as_str().unwrap().is_empty());
        }
    }

    // Shown recommendations are recorded (in the background).
    assert!(wait_for_recommendations(&app, &user.access).await > 0, "recommendations were not recorded");
    let history = app.get("/api/v1/recommendations/history?per_page=5", &user.access).await;
    assert_eq!(history.data()[0]["status"], "shown");
    assert!(history.data()[0]["song"]["title"].is_string(), "history entries carry the song");

    // A second request is served from the cache: identical shelves.
    let again = home_for(&app, &user.access).await;
    assert_eq!(again["generated_at"], home["generated_at"]);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn listening_teaches_the_recommender(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_catalogue(&app).await;
    let user = app.register("learner").await;
    app.put(
        "/api/v1/users/me/preferences",
        &user.access,
        json!({ "languages": ["Hindi"], "complete_onboarding": true }),
    )
    .await;
    app.settle().await;
    let before = home(&app, &user.access).await;
    assert!(section(&before, "favorite-artists").is_none(), "nothing learned yet");

    // Completing songs, replaying and liking raise the artist; skipping early lowers a song.
    play(&app, &user.access, "badshah-raj-song-1", "complete", 200).await;
    play(&app, &user.access, "badshah-raj-song-1", "complete", 200).await;
    let liked =
        app.post("/api/v1/library/favorites", &user.access, json!({ "song_seokey": "badshah-raj-song-2" })).await;
    assert!(liked.status.is_success(), "{}", liked.text);
    play(&app, &user.access, "neha-kapur-song-1", "skip", 3).await;
    play(&app, &user.access, "neha-kapur-song-1", "skip", 4).await;
    app.settle().await;

    let badshah = taste_score(&app, &user.user_id, "artist", "badshah-raj").await.unwrap();
    assert!(badshah > 3.0, "plays, a replay and a like: {badshah}");
    let replayed = taste_score(&app, &user.user_id, "song", "badshah-raj-song-1").await.unwrap();
    assert!(replayed > 2.5, "a replay counts more than a single play: {replayed}");
    let skipped = taste_score(&app, &user.user_id, "song", "neha-kapur-song-1").await.unwrap();
    assert!(skipped < -2.5, "two early skips: {skipped}");
    let genre = taste_score(&app, &user.user_id, "genre", "hip-hop").await.unwrap();
    assert!(genre > 0.0);
    let daypart: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM user_taste WHERE user_id = $1::uuid AND dimension = 'daypart'")
            .bind(&user.user_id)
            .fetch_one(app.db())
            .await
            .unwrap();
    assert!(daypart > 0, "time-of-day patterns are learned");
    let history: (bool, Option<String>) = sqlx::query_as(
        "SELECT completed, source FROM listening_history WHERE user_id = $1::uuid ORDER BY played_at LIMIT 1",
    )
    .bind(&user.user_id)
    .fetch_one(app.db())
    .await
    .unwrap();
    assert_eq!(history, (true, Some("recommendation".to_owned())));

    // The like bumped the taste version, so the home was rebuilt around it.
    let after = home(&app, &user.access).await;
    assert_ne!(after["generated_at"], before["generated_at"]);
    let favourites = section(&after, "favorite-artists").expect("favourite artists appear").clone();
    assert_eq!(favourites["artists"][0]["seokey"], "badshah-raj");
    assert!(after["taste"]["top_artists"].as_array().unwrap().iter().any(|a| a == "Badshah Raj"));
    assert!(
        !all_song_keys(&after).contains(&"neha-kapur-song-1".to_owned()),
        "a song skipped twice right away is not recommended"
    );
    let recent = section(&after, "recently-played").expect("recently played");
    assert_eq!(recent["songs"][0]["song"]["seokey"], "badshah-raj-song-1");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn not_interested_removes_a_song_right_away(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_catalogue(&app).await;
    let user = app.onboarded("picky", &["Hindi"], &["romantic"]).await;
    app.settle().await;
    let before = home(&app, &user.access).await;
    let target = section(&before, "made-for-you").unwrap()["songs"][0]["song"]["seokey"].as_str().unwrap().to_owned();
    assert!(wait_for_recommendations(&app, &user.access).await > 0);

    let bad = app
        .post("/api/v1/recommendations/feedback", &user.access, json!({ "song_seokey": "../x", "action": "dislike" }))
        .await;
    assert_eq!(bad.status, StatusCode::BAD_REQUEST);
    let dislike = app
        .post("/api/v1/recommendations/feedback", &user.access, json!({ "song_seokey": target, "action": "dislike" }))
        .await;
    assert_eq!(dislike.status, StatusCode::NO_CONTENT, "{}", dislike.text);

    let after = home(&app, &user.access).await;
    assert!(!all_song_keys(&after).contains(&target), "{target} still recommended");
    app.settle().await;
    let status: String = sqlx::query_scalar("SELECT status FROM recommendations WHERE song_seokey = $1")
        .bind(&target)
        .fetch_one(app.db())
        .await
        .unwrap();
    assert_eq!(status, "dismissed");

    let undo = app
        .post("/api/v1/recommendations/feedback", &user.access, json!({ "song_seokey": target, "action": "undislike" }))
        .await;
    assert_eq!(undo.status, StatusCode::NO_CONTENT);
    let feedback: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM recommendation_feedback").fetch_one(app.db()).await.unwrap();
    assert_eq!(feedback, 0);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn continue_listening_and_recently_played_are_always_fresh(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_catalogue(&app).await;
    let user = app.onboarded("resumer", &["Hindi"], &[]).await;
    let first = home(&app, &user.access).await;
    assert!(section(&first, "continue-listening").is_none());

    // Stopped two minutes into a song, without skipping.
    play(&app, &user.access, "kk-menon-song-2", "stop", 75).await;
    let second = home(&app, &user.access).await;
    assert_eq!(second["generated_at"], first["generated_at"], "the expensive shelves are still cached");
    let resume = section(&second, "continue-listening").expect("continue listening");
    assert_eq!(resume["songs"][0]["song"]["seokey"], "kk-menon-song-2");
    let ids = section_ids(&second);
    assert_eq!(ids.iter().position(|i| i == "continue-listening"), Some(1), "{ids:?}");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn listeners_with_overlapping_taste_inform_each_other(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_catalogue(&app).await;
    // Three listeners completed both songs; a pair shared by one listener only
    // must never surface (k-anonymity).
    for name in ["fan-1", "fan-2", "fan-3"] {
        let fan = app.register(name).await;
        for song in ["shreya-rao-song-3", "pritam-das-song-3"] {
            sqlx::query(
                "INSERT INTO listening_history (user_id, song_seokey, progress_seconds, duration_seconds, completed) \
                 VALUES ($1::uuid, $2, 200, 200, TRUE)",
            )
            .bind(&fan.user_id)
            .bind(song)
            .execute(app.db())
            .await
            .unwrap();
        }
    }
    let loner = app.register("loner").await;
    for song in ["shreya-rao-song-3", "kk-menon-song-1"] {
        sqlx::query(
            "INSERT INTO listening_history (user_id, song_seokey, progress_seconds, duration_seconds, completed) \
             VALUES ($1::uuid, $2, 200, 200, TRUE)",
        )
        .bind(&loner.user_id)
        .bind(song)
        .execute(app.db())
        .await
        .unwrap();
    }
    let summary = collaborative::run_once(app.db(), 3, Some(730)).await.unwrap();
    assert!(summary.ran);
    let pairs: Vec<(String, String, i32)> =
        sqlx::query_as("SELECT song_seokey, neighbor_seokey, listeners FROM song_neighbors ORDER BY 1")
            .fetch_all(app.db())
            .await
            .unwrap();
    assert_eq!(
        pairs,
        vec![
            ("pritam-das-song-3".to_owned(), "shreya-rao-song-3".to_owned(), 3),
            ("shreya-rao-song-3".to_owned(), "pritam-das-song-3".to_owned(), 3),
        ],
        "only pairs shared by enough listeners, and no user ids"
    );

    let newcomer = app.onboarded("newcomer", &["Hindi"], &[]).await;
    play(&app, &newcomer.access, "shreya-rao-song-3", "complete", 200).await;
    app.settle().await;
    sqlx::query("UPDATE user_preferences SET taste_version = taste_version + 1").execute(app.db()).await.unwrap();
    let home = home(&app, &newcomer.access).await;
    let reasons: Vec<(String, String)> = home["sections"]
        .as_array()
        .unwrap()
        .iter()
        .flat_map(|s| s["songs"].as_array().unwrap().iter())
        .map(|i| (i["song"]["seokey"].as_str().unwrap().to_owned(), i["reason"].as_str().unwrap().to_owned()))
        .collect();
    assert!(
        reasons.iter().any(|(k, r)| k == "pritam-das-song-3" && r.starts_with("Listeners who enjoyed")),
        "{reasons:?}"
    );
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn personal_data_is_isolated_between_listeners(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_catalogue(&app).await;
    let alice = app.onboarded("alice", &["Hindi"], &["romantic"]).await;
    let bob = app.onboarded("bob", &["Tamil"], &["lofi"]).await;
    play(&app, &alice.access, "arijit-sen-song-1", "complete", 200).await;
    app.post(
        "/api/v1/recommendations/feedback",
        &alice.access,
        json!({ "song_seokey": "sid-t-song-1", "action": "dislike" }),
    )
    .await;
    app.settle().await;
    let alice_home = home(&app, &alice.access).await;
    let bob_home = home(&app, &bob.access).await;

    assert_eq!(bob_home["languages"], json!(["Tamil"]));
    assert!(all_song_keys(&bob_home).contains(&"sid-t-song-1".to_owned()), "Alice's dislike does not affect Bob");
    assert!(section(&bob_home, "recently-played").is_none(), "Alice's history is not Bob's");
    assert_ne!(alice_home["sections"], bob_home["sections"]);

    let bob_profile = app.get("/api/v1/recommendations/profile", &bob.access).await;
    assert!(!bob_profile.text.contains("arijit-sen"));
    let bob_history = app.get("/api/v1/library/history", &bob.access).await;
    assert_eq!(bob_history.body["meta"]["total"], 0);
    let bob_prefs = app.get("/api/v1/users/me/preferences", &bob.access).await;
    assert_eq!(bob_prefs.data()["genres"], json!(["lofi"]));

    // Resetting Bob's profile leaves Alice's untouched.
    let reset = app.delete("/api/v1/recommendations/profile", &bob.access).await;
    assert_eq!(reset.status, StatusCode::NO_CONTENT);
    let empty = app.get("/api/v1/recommendations/profile", &bob.access).await;
    assert_eq!(empty.data()["artists"], json!([]));
    let alice_profile = app.get("/api/v1/recommendations/profile", &alice.access).await;
    assert!(alice_profile.text.contains("arijit-sen"));
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn forced_refreshes_are_rate_limited(pool: PgPool) {
    let app = TestApp::new(pool).await;
    mount_catalogue(&app).await;
    let user = app.onboarded("refresher", &["Hindi"], &[]).await;
    for _ in 0..6 {
        let response = app.get("/api/v1/recommendations/home?refresh=true", &user.access).await;
        assert_eq!(response.status, StatusCode::OK, "{}", response.text);
    }
    let blocked = app.get("/api/v1/recommendations/home?refresh=true", &user.access).await;
    assert_eq!(blocked.status, StatusCode::TOO_MANY_REQUESTS);
    // The normal (cached) home is not limited.
    assert_eq!(app.get("/api/v1/recommendations/home", &user.access).await.status, StatusCode::OK);
}
