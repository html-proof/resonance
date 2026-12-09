//! Browser session cookies.
//!
//! * `resonance_rt` — refresh token. HttpOnly, SameSite=Strict, Secure (outside
//!   development), scoped to `/api/v1/auth` so it is only sent to auth routes.
//! * `resonance_csrf` — double-submit CSRF token, readable by JavaScript, which
//!   must echo it in the `X-CSRF-Token` header for cookie-authenticated calls.

use axum::http::HeaderMap;
use axum_extra::extract::cookie::{Cookie, CookieJar, SameSite};

use super::tokens::constant_time_eq;
use crate::{
    config::AuthConfig,
    error::{AppError, AppResult},
};

pub const REFRESH_COOKIE: &str = "resonance_rt";
pub const CSRF_COOKIE: &str = "resonance_csrf";
pub const CSRF_HEADER: &str = "x-csrf-token";
const REFRESH_COOKIE_PATH: &str = "/api/v1/auth";

fn base<'a>(name: &'a str, value: String, path: &'a str, config: &AuthConfig) -> Cookie<'a> {
    let mut cookie = Cookie::build((name, value))
        .path(path)
        .secure(config.cookie_secure)
        .same_site(SameSite::Strict)
        .max_age(time::Duration::seconds(config.refresh_token_ttl.as_secs() as i64))
        .build();
    if let Some(domain) = &config.cookie_domain {
        cookie.set_domain(domain.clone());
    }
    cookie
}

pub fn set_session_cookies(
    jar: CookieJar,
    refresh_token: String,
    csrf_token: String,
    config: &AuthConfig,
) -> CookieJar {
    let mut refresh = base(REFRESH_COOKIE, refresh_token, REFRESH_COOKIE_PATH, config);
    refresh.set_http_only(true);
    let mut csrf = base(CSRF_COOKIE, csrf_token, "/", config);
    csrf.set_http_only(false);
    jar.add(refresh).add(csrf)
}

pub fn clear_session_cookies(jar: CookieJar, config: &AuthConfig) -> CookieJar {
    let mut refresh = base(REFRESH_COOKIE, String::new(), REFRESH_COOKIE_PATH, config);
    refresh.make_removal();
    let mut csrf = base(CSRF_COOKIE, String::new(), "/", config);
    csrf.make_removal();
    jar.add(refresh).add(csrf)
}

pub fn refresh_cookie(jar: &CookieJar) -> Option<String> {
    jar.get(REFRESH_COOKIE).map(|c| c.value().to_owned()).filter(|v| !v.is_empty())
}

/// Double-submit check: the `X-CSRF-Token` header must equal the CSRF cookie.
pub fn verify_csrf(jar: &CookieJar, headers: &HeaderMap) -> AppResult<()> {
    let cookie = jar.get(CSRF_COOKIE).map(|c| c.value().to_owned()).unwrap_or_default();
    let header = headers.get(CSRF_HEADER).and_then(|v| v.to_str().ok()).unwrap_or_default();
    if cookie.is_empty() || header.is_empty() || !constant_time_eq(&cookie, header) {
        return Err(AppError::Forbidden("CSRF token missing or invalid".into()));
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use axum::http::HeaderValue;
    use std::time::Duration;

    fn config() -> AuthConfig {
        AuthConfig {
            jwt_secret: "x".repeat(32),
            jwt_issuer: "i".into(),
            jwt_audience: "a".into(),
            access_token_ttl: Duration::from_secs(900),
            refresh_token_ttl: Duration::from_secs(86400),
            cookie_secure: true,
            cookie_domain: None,
        }
    }

    #[test]
    fn refresh_cookie_is_http_only_and_scoped() {
        let jar = set_session_cookies(CookieJar::new(), "rt".into(), "csrf".into(), &config());
        let refresh = jar.get(REFRESH_COOKIE).unwrap();
        assert_eq!(refresh.http_only(), Some(true));
        assert_eq!(refresh.secure(), Some(true));
        assert_eq!(refresh.same_site(), Some(SameSite::Strict));
        assert_eq!(refresh.path(), Some("/api/v1/auth"));
        assert_eq!(jar.get(CSRF_COOKIE).unwrap().http_only(), Some(false));
    }

    #[test]
    fn csrf_must_match() {
        let jar = set_session_cookies(CookieJar::new(), "rt".into(), "csrf-value".into(), &config());
        let mut headers = HeaderMap::new();
        assert!(verify_csrf(&jar, &headers).is_err());
        headers.insert(CSRF_HEADER, HeaderValue::from_static("other"));
        assert!(verify_csrf(&jar, &headers).is_err());
        headers.insert(CSRF_HEADER, HeaderValue::from_static("csrf-value"));
        assert!(verify_csrf(&jar, &headers).is_ok());
    }
}
