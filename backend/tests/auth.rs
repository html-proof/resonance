mod common;

use axum::http::{Method, StatusCode, header};
use common::{TestApp, cookie_request, id_token, id_token_claims, sign_id_token, sign_id_token_with, untrusted_key};
use serde_json::{Value, json};
use sqlx::PgPool;

async fn user_count(app: &TestApp) -> i64 {
    sqlx::query_scalar("SELECT COUNT(*) FROM users").fetch_one(app.db()).await.unwrap()
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn first_google_sign_in_creates_the_account_and_later_ones_reuse_it(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let first = app.google(&id_token("uid-listener"), "android").await;
    assert_eq!(first.status, StatusCode::OK, "{}", first.text);
    assert_eq!(first.data()["is_new_user"], true);
    assert_eq!(first.data()["token_type"], "Bearer");
    assert_eq!(first.data()["expires_in"], 900);
    let user = &first.data()["user"];
    assert_eq!(user["email"], "uid-listener@example.com");
    assert_eq!(user["onboarding_completed"], false, "new listeners go to onboarding");
    assert!(user.get("password_hash").is_none());
    let user_id = user["id"].as_str().unwrap().to_owned();
    let access = first.data()["access_token"].as_str().unwrap().to_owned();
    assert!(!first.data()["refresh_token"].as_str().unwrap().is_empty(), "mobile clients get the refresh token");

    let me = app.get("/api/v1/auth/me", &access).await;
    assert_eq!(me.status, StatusCode::OK);
    assert_eq!(me.data()["id"], user_id.as_str());
    assert_eq!(me.data()["display_name"], "uid-listener listener");

    // Same Google account on another device: same Resonance account.
    let again = app.google(&id_token("uid-listener"), "ios").await;
    assert_eq!(again.status, StatusCode::OK, "{}", again.text);
    assert_eq!(again.data()["is_new_user"], false);
    assert_eq!(again.data()["user"]["id"], user_id.as_str(), "the Firebase UID maps to one stable account");

    // The Google account's email changed: still the same account, email updated.
    let mut claims = id_token_claims("uid-listener");
    claims["email"] = json!("renamed@example.com");
    let renamed = app.google(&sign_id_token(&claims), "android").await;
    assert_eq!(renamed.data()["user"]["id"], user_id.as_str());
    assert_eq!(renamed.data()["user"]["email"], "renamed@example.com");

    assert_eq!(user_count(&app).await, 1);
    let (uid, password): (Option<String>, Option<String>) =
        sqlx::query_as("SELECT firebase_uid, password_hash FROM users").fetch_one(app.db()).await.unwrap();
    assert_eq!(uid.as_deref(), Some("uid-listener"));
    assert_eq!(password, None, "Google accounts have no password");
    let devices: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM user_devices").fetch_one(app.db()).await.unwrap();
    assert_eq!(devices, 3);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn accounts_are_keyed_by_uid_not_by_email_or_name(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let a = app.google(&id_token("uid-a"), "android").await;
    let mut claims = id_token_claims("uid-b");
    claims["email"] = json!("uid-a@example.com");
    claims["name"] = json!("uid-a listener");
    let b = app.google(&sign_id_token(&claims), "android").await;
    assert_eq!(b.status, StatusCode::OK, "{}", b.text);
    assert_eq!(b.data()["is_new_user"], true);
    assert_ne!(a.data()["user"]["id"], b.data()["user"]["id"], "same email and name, different Google account");
    assert_ne!(a.data()["user"]["username"], b.data()["user"]["username"], "usernames stay unique");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn invalid_id_tokens_are_rejected(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let now = chrono::Utc::now().timestamp();
    let edited = |edit: &dyn Fn(&mut Value)| {
        let mut claims = id_token_claims("uid-mallory");
        edit(&mut claims);
        sign_id_token(&claims)
    };
    let cases = [
        (
            "expired",
            edited(&|c| {
                c["exp"] = json!(now - 120);
                c["iat"] = json!(now - 4000);
            }),
        ),
        ("other project", edited(&|c| c["aud"] = json!("someone-elses-project"))),
        ("other issuer", edited(&|c| c["iss"] = json!("https://securetoken.google.com/someone-elses-project"))),
        ("email/password provider", edited(&|c| c["firebase"]["sign_in_provider"] = json!("password"))),
        ("anonymous provider", edited(&|c| c["firebase"]["sign_in_provider"] = json!("anonymous"))),
        ("issued in the future", edited(&|c| c["iat"] = json!(now + 600))),
        ("empty uid", edited(&|c| c["sub"] = json!(""))),
        (
            "forged signature",
            sign_id_token_with(&id_token_claims("uid-mallory"), &untrusted_key(), "resonance-test-key-1"),
        ),
        ("unknown key", sign_id_token_with(&id_token_claims("uid-mallory"), &untrusted_key(), "unknown-kid")),
    ];
    for (case, token) in cases {
        let response = app.google(&token, "android").await;
        assert_eq!(response.status, StatusCode::UNAUTHORIZED, "{case}: {}", response.text);
        assert_eq!(response.body["success"], false);
    }
    let malformed = app.google("not-a-jwt", "android").await;
    assert_eq!(malformed.status, StatusCode::BAD_REQUEST);
    let missing = app.request(Method::POST, "/api/v1/auth/google", None, Some(json!({}))).await;
    assert_eq!(missing.status, StatusCode::BAD_REQUEST);
    // The old email/password endpoints are gone.
    let register = app
        .request(Method::POST, "/api/v1/auth/register", None, Some(json!({"email": "a@b.c", "password": "x"})))
        .await;
    assert_eq!(register.status, StatusCode::NOT_FOUND);
    let login = app.request(Method::POST, "/api/v1/auth/login", None, Some(json!({}))).await;
    assert_eq!(login.status, StatusCode::NOT_FOUND);

    assert_eq!(user_count(&app).await, 0, "no account was created");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn legacy_accounts_are_linked_once_by_verified_email(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let legacy_id: uuid::Uuid = sqlx::query_scalar(
        "INSERT INTO users (email, username, password_hash) VALUES ('Veteran@Example.com', 'veteran', '$argon2id$x') \
         RETURNING id",
    )
    .fetch_one(app.db())
    .await
    .unwrap();
    sqlx::query("INSERT INTO playlists (user_id, name) VALUES ($1, 'Old favourites')")
        .bind(legacy_id)
        .execute(app.db())
        .await
        .unwrap();

    // An unverified address is never enough to take over an account.
    let mut unverified = id_token_claims("uid-imposter");
    unverified["email"] = json!("veteran@example.com");
    unverified["email_verified"] = json!(false);
    let imposter = app.google(&sign_id_token(&unverified), "android").await;
    assert_eq!(imposter.data()["is_new_user"], true);
    assert_ne!(imposter.data()["user"]["id"], legacy_id.to_string().as_str());

    let mut verified = id_token_claims("uid-veteran");
    verified["email"] = json!("veteran@example.com");
    let linked = app.google(&sign_id_token(&verified), "android").await;
    assert_eq!(linked.status, StatusCode::OK, "{}", linked.text);
    assert_eq!(linked.data()["is_new_user"], false);
    assert_eq!(linked.data()["user"]["id"], legacy_id.to_string().as_str(), "existing data carries over");
    assert_eq!(linked.data()["user"]["onboarding_completed"], true, "existing listeners skip onboarding");
    let access = linked.data()["access_token"].as_str().unwrap().to_owned();
    let playlists = app.get("/api/v1/playlists", &access).await;
    assert_eq!(playlists.data()[0]["name"], "Old favourites");

    let (uid, password): (Option<String>, Option<String>) =
        sqlx::query_as("SELECT firebase_uid, password_hash FROM users WHERE id = $1")
            .bind(legacy_id)
            .fetch_one(app.db())
            .await
            .unwrap();
    assert_eq!(uid.as_deref(), Some("uid-veteran"));
    assert_eq!(password, None, "the old password no longer exists");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn disabled_accounts_cannot_sign_in(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.register("banned").await;
    sqlx::query("UPDATE users SET is_active = FALSE").execute(app.db()).await.unwrap();
    let response = app.google(&id_token("banned"), "android").await;
    assert_eq!(response.status, StatusCode::FORBIDDEN);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn sign_in_needs_firebase_configuration(pool: PgPool) {
    let app = TestApp::with_config(pool, |c| c.firebase.project_id = None).await;
    let response = app.google(&id_token("anyone"), "android").await;
    assert_eq!(response.status, StatusCode::SERVICE_UNAVAILABLE);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn refresh_tokens_are_hashed_at_rest(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let session = app.register("hashed").await;
    let stored: Vec<String> =
        sqlx::query_scalar("SELECT token_hash FROM refresh_tokens").fetch_all(app.db()).await.unwrap();
    assert_eq!(stored.len(), 1);
    assert_ne!(stored[0], session.refresh, "refresh tokens are stored hashed");
    assert_eq!(stored[0].len(), 64);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn refresh_rotates_and_detects_reuse(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let first = app.register("rotator").await;
    let refresh = |token: String| {
        app.request(Method::POST, "/api/v1/auth/refresh", None, Some(json!({ "refresh_token": token })))
    };

    let rotated = refresh(first.refresh.clone()).await;
    assert_eq!(rotated.status, StatusCode::OK, "{}", rotated.text);
    let second = rotated.data()["refresh_token"].as_str().unwrap().to_owned();
    assert_ne!(second, first.refresh);
    let new_access = rotated.data()["access_token"].as_str().unwrap().to_owned();
    assert_eq!(app.get("/api/v1/auth/me", &new_access).await.status, StatusCode::OK);

    // Re-using the rotated token revokes the whole family, including the new token.
    let reused = refresh(first.refresh.clone()).await;
    assert_eq!(reused.status, StatusCode::UNAUTHORIZED);
    let after_reuse = refresh(second).await;
    assert_eq!(after_reuse.status, StatusCode::UNAUTHORIZED);
    // ...and the access tokens of that session stop working immediately.
    assert_eq!(app.get("/api/v1/auth/me", &new_access).await.status, StatusCode::UNAUTHORIZED);

    let garbage = refresh("not-a-token".into()).await;
    assert_eq!(garbage.status, StatusCode::UNAUTHORIZED);
    let missing = app.request(Method::POST, "/api/v1/auth/refresh", None, None).await;
    assert_eq!(missing.status, StatusCode::UNAUTHORIZED, "no body token and no refresh cookie");
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn browser_sessions_use_httponly_cookie_and_csrf(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let response = app.google(&id_token("webuser"), "web").await;
    assert_eq!(response.status, StatusCode::OK, "{}", response.text);
    assert!(response.data()["refresh_token"].is_null(), "browsers never see the refresh token");
    let csrf = response.data()["csrf_token"].as_str().unwrap().to_owned();

    let cookies = response.cookies();
    let refresh_cookie = cookies.iter().find(|c| c.starts_with("resonance_rt=")).expect("refresh cookie");
    assert!(refresh_cookie.contains("HttpOnly"));
    assert!(refresh_cookie.contains("SameSite=Strict"));
    assert!(refresh_cookie.contains("Path=/api/v1/auth"));
    let csrf_cookie = cookies.iter().find(|c| c.starts_with("resonance_csrf=")).expect("csrf cookie");
    assert!(!csrf_cookie.contains("HttpOnly"), "the CSRF cookie must be readable by the page");
    let rt = response.cookie_value("resonance_rt").unwrap();

    // No cookie at all means no browser session: 401, not a CSRF failure.
    let anonymous = app.send(cookie_request("/api/v1/auth/refresh", &[], None)).await;
    assert_eq!(anonymous.status, StatusCode::UNAUTHORIZED);
    assert_eq!(anonymous.error_code(), "unauthorized");

    // Without the double-submit header the cookie is ignored.
    let no_csrf = app
        .send(cookie_request("/api/v1/auth/refresh", &[("resonance_rt", &rt), ("resonance_csrf", &csrf)], None))
        .await;
    assert_eq!(no_csrf.status, StatusCode::FORBIDDEN);
    let wrong_csrf = app
        .send(cookie_request(
            "/api/v1/auth/refresh",
            &[("resonance_rt", &rt), ("resonance_csrf", &csrf)],
            Some("forged"),
        ))
        .await;
    assert_eq!(wrong_csrf.status, StatusCode::FORBIDDEN);

    let refreshed = app
        .send(cookie_request("/api/v1/auth/refresh", &[("resonance_rt", &rt), ("resonance_csrf", &csrf)], Some(&csrf)))
        .await;
    assert_eq!(refreshed.status, StatusCode::OK, "{}", refreshed.text);
    assert!(refreshed.data()["refresh_token"].is_null());
    let new_rt = refreshed.cookie_value("resonance_rt").expect("rotated cookie");
    assert_ne!(new_rt, rt);
    let new_csrf = refreshed.data()["csrf_token"].as_str().unwrap().to_owned();

    let logout = app
        .send(cookie_request(
            "/api/v1/auth/logout",
            &[("resonance_rt", &new_rt), ("resonance_csrf", &new_csrf)],
            Some(&new_csrf),
        ))
        .await;
    assert_eq!(logout.status, StatusCode::OK, "{}", logout.text);
    assert!(logout.cookies().iter().any(|c| c.starts_with("resonance_rt=;") || c.starts_with("resonance_rt=\"\"")));

    let after = app
        .send(cookie_request(
            "/api/v1/auth/refresh",
            &[("resonance_rt", &new_rt), ("resonance_csrf", &new_csrf)],
            Some(&new_csrf),
        ))
        .await;
    assert_eq!(after.status, StatusCode::UNAUTHORIZED);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn logout_revokes_only_that_session(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let session = app.register("leaver").await;
    let other = app.sign_in("leaver").await;

    let logout = app.request(Method::POST, "/api/v1/auth/logout", Some(&session.access), None).await;
    assert_eq!(logout.status, StatusCode::OK, "{}", logout.text);
    assert_eq!(app.get("/api/v1/auth/me", &session.access).await.status, StatusCode::UNAUTHORIZED);
    let refresh =
        app.request(Method::POST, "/api/v1/auth/refresh", None, Some(json!({"refresh_token": session.refresh}))).await;
    assert_eq!(refresh.status, StatusCode::UNAUTHORIZED);

    // Other devices stay signed in, and signing in again restores access.
    assert_eq!(app.get("/api/v1/auth/me", &other.access).await.status, StatusCode::OK);
    let back = app.sign_in("leaver").await;
    assert_eq!(back.user_id, session.user_id);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn sign_in_is_rate_limited(pool: PgPool) {
    let app = TestApp::with_config(pool, |c| c.rate_limit.sign_ins_per_15_minutes = 3).await;
    for _ in 0..3 {
        assert_eq!(app.google(&id_token("eager"), "android").await.status, StatusCode::OK);
    }
    let blocked = app.google(&id_token("eager"), "android").await;
    assert_eq!(blocked.status, StatusCode::TOO_MANY_REQUESTS);
    assert_eq!(blocked.error_code(), "rate_limited");
    let retry_after: u64 = blocked.headers[header::RETRY_AFTER].to_str().unwrap().parse().unwrap();
    assert!((1..=900).contains(&retry_after));
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn account_deletion_needs_a_fresh_token_for_the_same_google_account(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let user = app.register("leaving").await;
    let bystander = app.register("staying").await;
    let created = app.post("/api/v1/playlists", &user.access, json!({"name": "Road trip"})).await;
    assert_eq!(created.status, StatusCode::CREATED, "{}", created.text);
    app.post("/api/v1/playlists", &bystander.access, json!({"name": "Mine"})).await;
    let delete = |token: String| {
        app.request(Method::DELETE, "/api/v1/users/me", Some(&user.access), Some(json!({ "id_token": token })))
    };

    let someone_else = delete(id_token("staying")).await;
    assert_eq!(someone_else.status, StatusCode::FORBIDDEN, "{}", someone_else.text);

    let mut stale = id_token_claims("leaving");
    let now = chrono::Utc::now().timestamp();
    stale["auth_time"] = json!(now - 3600);
    let stale = delete(sign_id_token(&stale)).await;
    assert_eq!(stale.status, StatusCode::FORBIDDEN, "an old sign-in is not enough");

    let forged =
        delete(sign_id_token_with(&id_token_claims("leaving"), &untrusted_key(), "resonance-test-key-1")).await;
    assert_eq!(forged.status, StatusCode::UNAUTHORIZED);

    let deleted = delete(id_token("leaving")).await;
    assert_eq!(deleted.status, StatusCode::NO_CONTENT, "{}", deleted.text);

    assert_eq!(app.get("/api/v1/auth/me", &user.access).await.status, StatusCode::UNAUTHORIZED);
    let refresh =
        app.request(Method::POST, "/api/v1/auth/refresh", None, Some(json!({"refresh_token": user.refresh}))).await;
    assert_eq!(refresh.status, StatusCode::UNAUTHORIZED);
    let left: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM playlists").fetch_one(app.db()).await.unwrap();
    assert_eq!(left, 1, "only the other listener's playlist remains");
    assert_eq!(user_count(&app).await, 1);
    assert_eq!(app.get("/api/v1/auth/me", &bystander.access).await.status, StatusCode::OK);

    // Signing in again starts over with a new, empty account.
    let fresh = app.google(&id_token("leaving"), "android").await;
    assert_eq!(fresh.data()["is_new_user"], true);
    assert_ne!(fresh.data()["user"]["id"], user.user_id.as_str());
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn protected_routes_require_a_valid_token(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let anonymous = app.request(Method::GET, "/api/v1/users/me", None, None).await;
    assert_eq!(anonymous.status, StatusCode::UNAUTHORIZED);
    assert_eq!(anonymous.body["success"], false);
    assert_eq!(anonymous.headers[header::WWW_AUTHENTICATE], "Bearer");

    let forged = app.get("/api/v1/users/me", "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.c2lnbmF0dXJl").await;
    assert_eq!(forged.status, StatusCode::UNAUTHORIZED);

    // A Firebase ID token is not an API access token.
    let id = app.get("/api/v1/users/me", &id_token("sneaky")).await;
    assert_eq!(id.status, StatusCode::UNAUTHORIZED);

    // A token signed with another secret is rejected.
    let other =
        TestApp::with_config(app.db().clone(), |c| c.auth.jwt_secret = "another-secret-that-is-long-enough-x".into())
            .await;
    let foreign = other.register("foreigner").await;
    assert_eq!(app.get("/api/v1/users/me", &foreign.access).await.status, StatusCode::UNAUTHORIZED);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn responses_carry_security_headers(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let session = app.register("headers").await;
    let response = app.get("/api/v1/users/me", &session.access).await;
    assert_eq!(response.headers[header::CACHE_CONTROL], "no-store");
    assert_eq!(response.headers[header::X_CONTENT_TYPE_OPTIONS], "nosniff");
    assert!(response.headers.contains_key("x-request-id"));

    let missing = app.get("/api/v1/does-not-exist", &session.access).await;
    assert_eq!(missing.status, StatusCode::NOT_FOUND);
    assert_eq!(missing.body["success"], false);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn cors_only_allows_configured_origins(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let preflight = |origin: &'static str| {
        axum::http::Request::builder()
            .method(Method::OPTIONS)
            .uri("/api/v1/auth/google")
            .header(header::ORIGIN, origin)
            .header(header::ACCESS_CONTROL_REQUEST_METHOD, "POST")
            .body(axum::body::Body::empty())
            .unwrap()
    };
    let allowed = app.send(preflight("http://localhost:3000")).await;
    assert_eq!(allowed.headers[header::ACCESS_CONTROL_ALLOW_ORIGIN], "http://localhost:3000");
    assert_eq!(allowed.headers[header::ACCESS_CONTROL_ALLOW_CREDENTIALS], "true");
    let denied = app.send(preflight("https://evil.example")).await;
    assert!(!denied.headers.contains_key(header::ACCESS_CONTROL_ALLOW_ORIGIN));
}
