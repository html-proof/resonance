//! Shared helpers for the HTTP integration tests.
//!
//! Each test gets a fresh PostgreSQL database from `#[sqlx::test]` (migrations
//! applied), an in-memory cache and a wiremock server standing in for GaanaPy,
//! loaded with fixtures captured from a real GaanaPy instance (stream URLs
//! replaced by `example.invalid` placeholders). No Gaana account or network
//! access is needed.
#![allow(dead_code)]

use axum::{
    Router,
    body::Body,
    http::{HeaderMap, HeaderValue, Method, Request, StatusCode, header},
};
use http_body_util::BodyExt;
use resonance_api::{AppState, Config, build_router, cache::Cache};
use serde_json::{Value, json};
use sqlx::PgPool;
use tower::ServiceExt;
use wiremock::{
    Mock, MockServer, ResponseTemplate,
    matchers::{method, path, query_param},
};

pub const PASSWORD: &str = "correct horse 42";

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
        let state = AppState::new(config, pool, Cache::memory("test")).expect("state");
        let router = build_router(state.clone());
        Self { router, state, gaana }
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

    /// Registers `username` as an Android client (refresh token in the body).
    pub async fn register(&self, username: &str) -> Session {
        let response = self
            .request(
                Method::POST,
                "/api/v1/auth/register",
                None,
                Some(json!({
                    "email": format!("{username}@example.com"),
                    "username": username,
                    "password": PASSWORD,
                    "platform": "android",
                    "device_name": "Integration test"
                })),
            )
            .await;
        assert_eq!(response.status, StatusCode::CREATED, "register failed: {}", response.text);
        session_from(&response)
    }

    pub async fn login(&self, username: &str, password: &str) -> TestResponse {
        self.request(
            Method::POST,
            "/api/v1/auth/login",
            None,
            Some(json!({ "email": format!("{username}@example.com"), "password": password, "platform": "android" })),
        )
        .await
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
