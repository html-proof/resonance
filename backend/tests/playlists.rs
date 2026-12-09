mod common;

use axum::http::StatusCode;
use common::TestApp;
use serde_json::{Value, json};
use sqlx::PgPool;

fn keys(detail: &Value) -> Vec<String> {
    detail["tracks"].as_array().unwrap().iter().map(|t| t["song_seokey"].as_str().unwrap().to_owned()).collect()
}

fn positions(detail: &Value) -> Vec<i64> {
    detail["tracks"].as_array().unwrap().iter().map(|t| t["position"].as_i64().unwrap()).collect()
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn playlist_crud(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let user = app.register("curator").await;

    let created = app
        .post("/api/v1/playlists", &user.access, json!({"name": "  Late night drive ", "description": "Chill"}))
        .await;
    assert_eq!(created.status, StatusCode::CREATED, "{}", created.text);
    let id = created.data()["id"].as_str().unwrap().to_owned();
    assert_eq!(created.data()["name"], "Late night drive", "names are trimmed");
    assert_eq!(created.data()["is_public"], false);
    assert_eq!(created.data()["is_owner"], true);
    assert_eq!(created.data()["track_count"], 0);

    for name in ["Second", "Third"] {
        app.post("/api/v1/playlists", &user.access, json!({ "name": name })).await;
    }
    let list = app.get("/api/v1/playlists?per_page=2", &user.access).await;
    assert_eq!(list.status, StatusCode::OK);
    assert_eq!(list.data().as_array().unwrap().len(), 2);
    assert_eq!(list.body["meta"]["total"], 3);
    assert_eq!(list.body["meta"]["total_pages"], 2);

    let updated = app
        .patch(
            &format!("/api/v1/playlists/{id}"),
            &user.access,
            json!({"name": "Renamed", "description": "", "is_public": true}),
        )
        .await;
    assert_eq!(updated.status, StatusCode::OK, "{}", updated.text);
    assert_eq!(updated.data()["name"], "Renamed");
    assert!(updated.data()["description"].is_null(), "an empty string clears the description");
    let nothing = app.patch(&format!("/api/v1/playlists/{id}"), &user.access, json!({})).await;
    assert_eq!(nothing.status, StatusCode::BAD_REQUEST, "an empty update is rejected");
    assert_eq!(updated.data()["is_public"], true);

    let invalid = app.post("/api/v1/playlists", &user.access, json!({"name": "   "})).await;
    assert_eq!(invalid.status, StatusCode::BAD_REQUEST);
    let too_long = app.post("/api/v1/playlists", &user.access, json!({"name": "x".repeat(101)})).await;
    assert_eq!(too_long.status, StatusCode::BAD_REQUEST);
    let bad_id = app.get("/api/v1/playlists/not-a-uuid", &user.access).await;
    assert_eq!(bad_id.status, StatusCode::BAD_REQUEST);
    assert_eq!(bad_id.body["success"], false);

    let deleted = app.delete(&format!("/api/v1/playlists/{id}"), &user.access).await;
    assert_eq!(deleted.status, StatusCode::NO_CONTENT);
    assert_eq!(app.get(&format!("/api/v1/playlists/{id}"), &user.access).await.status, StatusCode::NOT_FOUND);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn tracks_can_be_added_removed_and_reordered(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_songs().await;
    let user = app.register("deejay").await;
    let id = app.post("/api/v1/playlists", &user.access, json!({"name": "Mix"})).await.data()["id"]
        .as_str()
        .unwrap()
        .to_owned();
    let tracks_url = format!("/api/v1/playlists/{id}/tracks");

    let added = app
        .post(&tracks_url, &user.access, json!({"song_seokeys": ["sapphire-358", "industry-baby", "tyler-herro"]}))
        .await;
    assert_eq!(added.status, StatusCode::OK, "{}", added.text);
    assert_eq!(added.data()["added"], json!(["sapphire-358", "industry-baby", "tyler-herro"]));
    assert_eq!(added.data()["track_count"], 3);

    // Duplicates are skipped; insertion at a position shifts later tracks.
    let inserted = app
        .post(&tracks_url, &user.access, json!({"song_seokeys": ["industry-baby", "industry-baby-23"], "position": 1}))
        .await;
    assert_eq!(inserted.status, StatusCode::OK, "{}", inserted.text);
    assert_eq!(inserted.data()["added"], json!(["industry-baby-23"]));
    assert_eq!(inserted.data()["skipped_duplicates"], json!(["industry-baby"]));

    let detail = app.get(&format!("/api/v1/playlists/{id}"), &user.access).await;
    assert_eq!(detail.status, StatusCode::OK, "{}", detail.text);
    assert_eq!(keys(detail.data()), ["sapphire-358", "industry-baby-23", "industry-baby", "tyler-herro"]);
    assert_eq!(positions(detail.data()), [0, 1, 2, 3]);
    assert_eq!(detail.data()["tracks"][0]["song"]["title"], "Sapphire", "tracks are hydrated from the catalogue");
    assert!(detail.data()["artwork"]["large"].is_string());
    assert!(!detail.text.contains("m3u8"));

    let unknown = app.post(&tracks_url, &user.access, json!({"song_seokeys": ["does-not-exist"]})).await;
    assert_eq!(unknown.status, StatusCode::NOT_FOUND, "{}", unknown.text);
    let invalid = app.post(&tracks_url, &user.access, json!({"song_seokeys": ["Bad Key"]})).await;
    assert_eq!(invalid.status, StatusCode::BAD_REQUEST);
    let empty = app.post(&tracks_url, &user.access, json!({"song_seokeys": []})).await;
    assert_eq!(empty.status, StatusCode::BAD_REQUEST);

    // Single move.
    let moved =
        app.put(&format!("{tracks_url}/reorder"), &user.access, json!({"from_position": 3, "to_position": 0})).await;
    assert_eq!(moved.status, StatusCode::OK, "{}", moved.text);
    assert_eq!(moved.data(), &json!(["tyler-herro", "sapphire-358", "industry-baby-23", "industry-baby"]));

    // Full order must be a permutation of the current tracks.
    let incomplete =
        app.put(&format!("{tracks_url}/reorder"), &user.access, json!({"song_seokeys": ["tyler-herro"]})).await;
    assert_eq!(incomplete.status, StatusCode::BAD_REQUEST);
    let full = app
        .put(
            &format!("{tracks_url}/reorder"),
            &user.access,
            json!({"song_seokeys": ["industry-baby", "industry-baby-23", "sapphire-358", "tyler-herro"]}),
        )
        .await;
    assert_eq!(full.status, StatusCode::OK, "{}", full.text);

    // Removing closes the gap.
    let removed = app.delete(&format!("{tracks_url}/industry-baby-23"), &user.access).await;
    assert_eq!(removed.status, StatusCode::NO_CONTENT);
    let detail = app.get(&format!("/api/v1/playlists/{id}"), &user.access).await;
    assert_eq!(keys(detail.data()), ["industry-baby", "sapphire-358", "tyler-herro"]);
    assert_eq!(positions(detail.data()), [0, 1, 2]);
    assert_eq!(detail.data()["track_count"], 3);
    let again = app.delete(&format!("{tracks_url}/industry-baby-23"), &user.access).await;
    assert_eq!(again.status, StatusCode::NOT_FOUND);

    // Track pages.
    let page = app.get(&format!("/api/v1/playlists/{id}?per_page=2&page=2"), &user.access).await;
    assert_eq!(keys(page.data()), ["tyler-herro"]);
    assert_eq!(page.body["meta"]["total"], 3);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn playlists_enforce_ownership(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.mount_songs().await;
    let owner = app.register("owner").await;
    let other = app.register("intruder").await;

    let private = app.post("/api/v1/playlists", &owner.access, json!({"name": "Secret"})).await.data()["id"]
        .as_str()
        .unwrap()
        .to_owned();
    let public =
        app.post("/api/v1/playlists", &owner.access, json!({"name": "Shared", "is_public": true})).await.data()["id"]
            .as_str()
            .unwrap()
            .to_owned();

    // Private playlists are invisible to others (404, not 403, to avoid leaking existence).
    assert_eq!(app.get(&format!("/api/v1/playlists/{private}"), &other.access).await.status, StatusCode::NOT_FOUND);
    let tamper = app.patch(&format!("/api/v1/playlists/{private}"), &other.access, json!({"name": "Mine"})).await;
    assert_eq!(tamper.status, StatusCode::NOT_FOUND);
    let add = app
        .post(&format!("/api/v1/playlists/{private}/tracks"), &other.access, json!({"song_seokeys": ["tyler-herro"]}))
        .await;
    assert_eq!(add.status, StatusCode::NOT_FOUND);

    // Public playlists can be read but not modified.
    let view = app.get(&format!("/api/v1/playlists/{public}"), &other.access).await;
    assert_eq!(view.status, StatusCode::OK);
    assert_eq!(view.data()["is_owner"], false);
    assert_eq!(view.data()["owner"]["username"], "owner");
    let rename = app.patch(&format!("/api/v1/playlists/{public}"), &other.access, json!({"name": "Mine"})).await;
    assert_eq!(rename.status, StatusCode::FORBIDDEN);
    let delete = app.delete(&format!("/api/v1/playlists/{public}"), &other.access).await;
    assert_eq!(delete.status, StatusCode::FORBIDDEN);
    let add = app
        .post(&format!("/api/v1/playlists/{public}/tracks"), &other.access, json!({"song_seokeys": ["tyler-herro"]}))
        .await;
    assert_eq!(add.status, StatusCode::FORBIDDEN);

    // Others' playlists never appear in my list.
    let mine = app.get("/api/v1/playlists", &other.access).await;
    assert_eq!(mine.data().as_array().unwrap().len(), 0);
}
