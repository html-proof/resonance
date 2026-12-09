mod common;

use axum::http::{Method, StatusCode, header};
use common::{PASSWORD, TestApp, cookie_request, session_from};
use serde_json::json;
use sqlx::PgPool;

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn register_login_and_me(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let session = app.register("listener").await;
    assert!(!session.refresh.is_empty(), "mobile clients receive the refresh token in the body");

    let me = app.get("/api/v1/auth/me", &session.access).await;
    assert_eq!(me.status, StatusCode::OK);
    assert_eq!(me.body["success"], true);
    assert_eq!(me.data()["username"], "listener");
    assert_eq!(me.data()["email"], "listener@example.com");
    assert!(me.data().get("password_hash").is_none());

    let wrong = app.login("listener", "wrong password 1").await;
    assert_eq!(wrong.status, StatusCode::UNAUTHORIZED);
    assert_eq!(wrong.body["success"], false);
    assert_eq!(wrong.error_code(), "unauthorized");

    let unknown = app.login("nobody", PASSWORD).await;
    assert_eq!(unknown.status, StatusCode::UNAUTHORIZED);
    assert_eq!(unknown.body["error"]["message"], wrong.body["error"]["message"], "no account enumeration");

    let ok = app.login("listener", PASSWORD).await;
    assert_eq!(ok.status, StatusCode::OK, "{}", ok.text);
    assert_eq!(ok.data()["token_type"], "Bearer");
    assert_eq!(ok.data()["expires_in"], 900);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn register_validates_and_rejects_duplicates(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let register = |body: serde_json::Value| app.request(Method::POST, "/api/v1/auth/register", None, Some(body));

    let bad_email = register(json!({"email": "not-an-email", "username": "valid_name", "password": PASSWORD})).await;
    assert_eq!(bad_email.status, StatusCode::BAD_REQUEST);
    assert_eq!(bad_email.error_code(), "validation_error");
    assert!(bad_email.body["error"]["details"]["email"].is_string());

    let weak = register(json!({"email": "a@example.com", "username": "valid_name", "password": "short"})).await;
    assert_eq!(weak.status, StatusCode::BAD_REQUEST);
    assert!(weak.body["error"]["details"]["password"].is_string());

    let bad_name = register(json!({"email": "a@example.com", "username": "no spaces!", "password": PASSWORD})).await;
    assert_eq!(bad_name.status, StatusCode::BAD_REQUEST);

    let malformed = app
        .send(
            axum::http::Request::post("/api/v1/auth/register")
                .header(header::CONTENT_TYPE, "application/json")
                .body(axum::body::Body::from("{not json"))
                .unwrap(),
        )
        .await;
    assert_eq!(malformed.status, StatusCode::BAD_REQUEST);
    assert_eq!(malformed.body["success"], false);

    app.register("taken").await;
    let same_email =
        register(json!({"email": "TAKEN@example.com", "username": "other_name", "password": PASSWORD})).await;
    assert_eq!(same_email.status, StatusCode::CONFLICT);
    let same_name = register(json!({"email": "new@example.com", "username": "Taken", "password": PASSWORD})).await;
    assert_eq!(same_name.status, StatusCode::CONFLICT);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn secrets_are_hashed_at_rest(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let session = app.register("hashed").await;

    let hash: String = sqlx::query_scalar("SELECT password_hash FROM users WHERE username = 'hashed'")
        .fetch_one(app.db())
        .await
        .unwrap();
    assert!(hash.starts_with("$argon2id$"), "password stored as Argon2id");
    assert!(!hash.contains(PASSWORD));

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
    let response = app
        .request(
            Method::POST,
            "/api/v1/auth/register",
            None,
            Some(json!({"email": "web@example.com", "username": "webuser", "password": PASSWORD, "platform": "web"})),
        )
        .await;
    assert_eq!(response.status, StatusCode::CREATED, "{}", response.text);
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
async fn logout_revokes_the_session(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let session = app.register("leaver").await;
    let other = session_from(&app.login("leaver", PASSWORD).await);

    let logout = app.request(Method::POST, "/api/v1/auth/logout", Some(&session.access), None).await;
    assert_eq!(logout.status, StatusCode::OK, "{}", logout.text);
    assert_eq!(app.get("/api/v1/auth/me", &session.access).await.status, StatusCode::UNAUTHORIZED);
    let refresh =
        app.request(Method::POST, "/api/v1/auth/refresh", None, Some(json!({"refresh_token": session.refresh}))).await;
    assert_eq!(refresh.status, StatusCode::UNAUTHORIZED);

    // Other devices stay signed in.
    assert_eq!(app.get("/api/v1/auth/me", &other.access).await.status, StatusCode::OK);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn password_change_revokes_other_sessions(pool: PgPool) {
    let app = TestApp::new(pool).await;
    let current = app.register("changer").await;
    let other = session_from(&app.login("changer", PASSWORD).await);

    let wrong = app
        .put(
            "/api/v1/auth/password",
            &current.access,
            json!({"current_password": "incorrect 99", "new_password": "a brand new pass 7"}),
        )
        .await;
    assert_eq!(wrong.status, StatusCode::BAD_REQUEST, "a wrong current password is not an auth failure");
    assert!(wrong.body["error"]["details"]["current_password"].is_string());

    let changed = app
        .put(
            "/api/v1/auth/password",
            &current.access,
            json!({"current_password": PASSWORD, "new_password": "a brand new pass 7"}),
        )
        .await;
    assert_eq!(changed.status, StatusCode::OK, "{}", changed.text);

    assert_eq!(app.get("/api/v1/auth/me", &current.access).await.status, StatusCode::OK);
    assert_eq!(app.get("/api/v1/auth/me", &other.access).await.status, StatusCode::UNAUTHORIZED);
    assert_eq!(app.login("changer", PASSWORD).await.status, StatusCode::UNAUTHORIZED);
    assert_eq!(app.login("changer", "a brand new pass 7").await.status, StatusCode::OK);
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn login_is_rate_limited(pool: PgPool) {
    let app = TestApp::new(pool).await;
    app.register("target").await;
    let limit = app.state.config.rate_limit.login_attempts_per_15_minutes;
    for _ in 0..limit {
        assert_eq!(app.login("target", "wrong password 1").await.status, StatusCode::UNAUTHORIZED);
    }
    let blocked = app.login("target", PASSWORD).await;
    assert_eq!(blocked.status, StatusCode::TOO_MANY_REQUESTS);
    assert_eq!(blocked.error_code(), "rate_limited");
    let retry_after: u64 = blocked.headers[header::RETRY_AFTER].to_str().unwrap().parse().unwrap();
    assert!((1..=900).contains(&retry_after));
}

#[sqlx::test(migrator = "resonance_api::MIGRATOR")]
async fn registration_is_rate_limited(pool: PgPool) {
    let app = TestApp::with_config(pool, |c| c.rate_limit.registrations_per_hour = 2).await;
    app.register("first").await;
    app.register("second").await;
    let third = app
        .request(
            Method::POST,
            "/api/v1/auth/register",
            None,
            Some(json!({"email": "third@example.com", "username": "third", "password": PASSWORD})),
        )
        .await;
    assert_eq!(third.status, StatusCode::TOO_MANY_REQUESTS);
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
            .uri("/api/v1/auth/login")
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
