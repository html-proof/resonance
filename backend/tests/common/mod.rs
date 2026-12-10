//! Shared helpers for the HTTP integration tests.
//!
//! Each test gets a fresh PostgreSQL database from `#[sqlx::test]` (migrations
//! applied), an in-memory cache and a wiremock server standing in for GaanaPy,
//! loaded with fixtures captured from a real GaanaPy instance (stream URLs
//! replaced by `example.invalid` placeholders). The same mock server serves a
//! test JWKS, so Google sign-in works with ID tokens minted here from the
//! throwaway key in `tests/fixtures/firebase`. No Gaana or Google account and
//! no network access is needed.
#![allow(dead_code)]

use axum::{
    Router,
    body::Body,
    http::{HeaderMap, HeaderValue, Method, Request, StatusCode, header},
};
use http_body_util::BodyExt;
use jsonwebtoken::{Algorithm, EncodingKey, Header, encode};
use resonance_api::{AppState, Config, build_router, cache::Cache};
use serde_json::{Value, json};
use sqlx::PgPool;
use tower::ServiceExt;
use wiremock::{
    Mock, MockServer, ResponseTemplate,
    matchers::{method, path, query_param},
};

pub const FIREBASE_PROJECT: &str = "resonance-test";
pub const FIREBASE_KID: &str = "resonance-test-key-1";

fn firebase_file(name: &str) -> String {
    let file = format!("{}/tests/fixtures/firebase/{name}", env!("CARGO_MANIFEST_DIR"));
    std::fs::read_to_string(&file).unwrap_or_else(|e| panic!("reading {file}: {e}"))
}

/// Claims of a Google sign-in ID token as Firebase issues them.
pub fn id_token_claims(uid: &str) -> Value {
    let now = chrono::Utc::now().timestamp();
    json!({
        "iss": format!("https://securetoken.google.com/{FIREBASE_PROJECT}"),
        "aud": FIREBASE_PROJECT,
        "sub": uid,
        "user_id": uid,
        "iat": now - 5,
        "exp": now + 3600,
        "auth_time": now - 5,
        "email": format!("{uid}@example.com"),
        "email_verified": true,
        "name": format!("{uid} listener"),
        "picture": format!("https://lh3.googleusercontent.com/a/{uid}"),
        "firebase": { "sign_in_provider": "google.com", "identities": { "google.com": [format!("g-{uid}")] } }
    })
}

/// Signs claims with the test key the mocked JWKS publishes.
pub fn sign_id_token(claims: &Value) -> String {
    sign_id_token_with(claims, &firebase_file("test-signing-key.pem"), FIREBASE_KID)
}

pub fn sign_id_token_with(claims: &Value, pem: &str, kid: &str) -> String {
    let mut header = Header::new(Algorithm::RS256);
    header.kid = Some(kid.to_owned());
    encode(&header, claims, &EncodingKey::from_rsa_pem(pem.as_bytes()).expect("test key")).expect("sign")
}

/// A key the JWKS does not publish (forged tokens).
pub fn untrusted_key() -> String {
    firebase_file("untrusted-signing-key.pem")
}

/// A valid Google sign-in ID token for the Firebase user `uid`.
pub fn id_token(uid: &str) -> String {
    sign_id_token(&id_token_claims(uid))
}

pub fn fixture(name: &str) -> Value {
    let file = format!("{}/tests/fixtures/gaanapy/{name}.json", env!("CARGO_MANIFEST_DIR"));
    let text = std::fs::read_to_string(&file).unwrap_or_else(|e| panic!("reading {file}: {e}"));
    serde_json::from_str(&text).unwrap_or_else(|e| panic!("parsing {file}: {e}"))
}

/// All songs in the fixture set, as `/songs/info/` returns them.
pub fn fixture_songs() -> Vec<Value> {
    fixture("songs").as_array().cloned().unwrap_or_default()
}

pub fn song_keys() -> Vec<String> {
    fixture_songs().iter().map(|s| s["seokey"].as_str().unwrap().to_ascii_lowercase()).collect()
}

pub struct TestApp {
    pub router: Router,
    pub state: AppState,
    pub gaana: MockServer,
}

pub struct TestResponse {
    pub status: StatusCode,
    pub headers: HeaderMap,
    pub body: Value,
    pub text: String,
}

impl TestResponse {
    pub fn data(&self) -> &Value {
        &self.body["data"]
    }

    pub fn error_code(&self) -> &str {
        self.body["error"]["code"].as_str().unwrap_or_default()
    }

    /// All `Set-Cookie` headers joined, for assertions.
    pub fn cookies(&self) -> Vec<String> {
        self.headers.get_all(header::SET_COOKIE).iter().map(|v| v.to_str().unwrap().to_owned()).collect()
    }

    pub fn cookie_value(&self, name: &str) -> Option<String> {
        self.cookies().iter().find_map(|c| {
            let pair = c.split(';').next()?;
            let (k, v) = pair.split_once('=')?;
            (k == name && !v.is_empty()).then(|| v.to_owned())
        })
    }
}

#[derive(Debug, Clone)]
pub struct Session {
    pub user_id: String,
    pub access: String,
    pub refresh: String,
    pub device_id: String,
}

impl TestApp {
    pub async fn new(pool: PgPool) -> Self {
        Self::with_config(pool, |_| {}).await
    }

    pub async fn with_config(pool: PgPool, configure: impl FnOnce(&mut Config)) -> Self {
        let gaana = MockServer::start().await;
        let mut config = Config::for_tests(String::new(), &gaana.uri());
        configure(&mut config);
        Mock::given(method("GET"))
            .and(path("/firebase-jwks"))
            .respond_with(
                ResponseTemplate::new(200)
                    .insert_header("cache-control", "public, max-age=3600")
                    .set_body_raw(firebase_file("jwks.json"), "application/json"),
            )
            .mount(&gaana)
            .await;
        let state = AppState::new(config, pool, Cache::memory("test")).expect("state");
        let router = build_router(state.clone());
        Self { router, state, gaana }
    }

    /// Waits until queued listening signals have been applied to taste.
    pub async fn settle(&self) {
        self.state.signals.flush().await;
    }

    pub fn db(&self) -> &PgPool {
        &self.state.db
    }

    /// Serves every fixture song from `/songs/info/` and 404s anything else,
    /// exactly like GaanaPy (`{"detail": "Unable to find any results!"}`).
    pub async fn mount_songs(&self) {
        for song in fixture_songs() {
            let key = song["seokey"].as_str().unwrap().to_ascii_lowercase();
            Mock::given(method("GET"))
                .and(path("/songs/info/"))
                .and(query_param("seokey", key.as_str()))
                .respond_with(ResponseTemplate::new(200).set_body_json(json!([song])))
                .mount(&self.gaana)
                .await;
        }
        Mock::given(method("GET"))
            .and(path("/songs/info/"))
            .respond_with(ResponseTemplate::new(404).set_body_json(fixture("err_404")))
            .with_priority(10)
            .mount(&self.gaana)
            .await;
    }

    pub async fn mount_json(&self, route: &str, body: Value) {
        Mock::given(method("GET"))
            .and(path(route))
            .respond_with(ResponseTemplate::new(200).set_body_json(body))
            .mount(&self.gaana)
            .await;
    }

    pub async fn send(&self, request: Request<Body>) -> TestResponse {
        let response = self.router.clone().oneshot(request).await.expect("router never fails");
        let status = response.status();
        let headers = response.headers().clone();
        let bytes = response.into_body().collect().await.expect("body").to_bytes();
        let text = String::from_utf8_lossy(&bytes).into_owned();
        let body = if text.is_empty() { Value::Null } else { serde_json::from_str(&text).unwrap_or(Value::Null) };
        TestResponse { status, headers, body, text }
    }

    pub async fn request(&self, method: Method, uri: &str, token: Option<&str>, body: Option<Value>) -> TestResponse {
        let mut builder = Request::builder().method(method).uri(uri);
        if let Some(token) = token {
            builder = builder.header(header::AUTHORIZATION, format!("Bearer {token}"));
        }
        let request = match body {
            Some(body) => {
                builder.header(header::CONTENT_TYPE, "application/json").body(Body::from(body.to_string())).unwrap()
            }
            None => builder.body(Body::empty()).unwrap(),
        };
        self.send(request).await
    }

    pub async fn get(&self, uri: &str, token: &str) -> TestResponse {
        self.request(Method::GET, uri, Some(token), None).await
    }

    pub async fn post(&self, uri: &str, token: &str, body: Value) -> TestResponse {
        self.request(Method::POST, uri, Some(token), Some(body)).await
    }

    pub async fn patch(&self, uri: &str, token: &str, body: Value) -> TestResponse {
        self.request(Method::PATCH, uri, Some(token), Some(body)).await
    }

    pub async fn put(&self, uri: &str, token: &str, body: Value) -> TestResponse {
        self.request(Method::PUT, uri, Some(token), Some(body)).await
    }

    pub async fn delete(&self, uri: &str, token: &str) -> TestResponse {
        self.request(Method::DELETE, uri, Some(token), None).await
    }

    /// `POST /auth/google` with an ID token.
    pub async fn google(&self, id_token: &str, platform: &str) -> TestResponse {
        self.request(
            Method::POST,
            "/api/v1/auth/google",
            None,
            Some(json!({ "id_token": id_token, "platform": platform, "device_name": "Integration test" })),
        )
        .await
    }

    /// Signs the Firebase user `uid` in with Google as an Android client
    /// (refresh token in the body). Creates the account on first use.
    pub async fn sign_in(&self, uid: &str) -> Session {
        let response = self.google(&id_token(uid), "android").await;
        assert_eq!(response.status, StatusCode::OK, "Google sign-in failed: {}", response.text);
        session_from(&response)
    }

    /// A new listener (Google account `username`), signed in.
    pub async fn register(&self, username: &str) -> Session {
        let response = self.google(&id_token(username), "android").await;
        assert_eq!(response.status, StatusCode::OK, "Google sign-in failed: {}", response.text);
        assert_eq!(response.data()["is_new_user"], true, "{username} already existed");
        session_from(&response)
    }

    /// A new listener who has finished onboarding with these choices.
    pub async fn onboarded(&self, username: &str, languages: &[&str], genres: &[&str]) -> Session {
        let session = self.register(username).await;
        let response = self
            .put(
                "/api/v1/users/me/preferences",
                &session.access,
                json!({ "languages": languages, "genres": genres, "complete_onboarding": true }),
            )
            .await;
        assert_eq!(response.status, StatusCode::OK, "onboarding failed: {}", response.text);
        // Let the background worker apply the choices before the test goes on.
        self.settle().await;
        session
    }
}

pub fn session_from(response: &TestResponse) -> Session {
    let data = response.data();
    Session {
        user_id: data["user"]["id"].as_str().unwrap_or_default().to_owned(),
        access: data["access_token"].as_str().expect("access token").to_owned(),
        refresh: data["refresh_token"].as_str().unwrap_or_default().to_owned(),
        device_id: data["device_id"].as_str().unwrap_or_default().to_owned(),
    }
}

/// Request with cookies and optional CSRF header (browser refresh/logout).
pub fn cookie_request(uri: &str, cookies: &[(&str, &str)], csrf: Option<&str>) -> Request<Body> {
    let cookie = cookies.iter().map(|(k, v)| format!("{k}={v}")).collect::<Vec<_>>().join("; ");
    let mut builder = Request::builder()
        .method(Method::POST)
        .uri(uri)
        .header(header::COOKIE, HeaderValue::from_str(&cookie).unwrap())
        .header(header::CONTENT_TYPE, "application/json");
    if let Some(csrf) = csrf {
        builder = builder.header("x-csrf-token", csrf);
    }
    builder.body(Body::empty()).unwrap()
}
