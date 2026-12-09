//! Input validation helpers and validating extractors.
//!
//! The provider-facing rules mirror GaanaPy's own FastAPI validators
//! (`app.py`): seokeys are `^[a-z0-9-]+$` with at least one letter, languages are
//! letters separated by single spaces, artist/album ids are numeric and search
//! queries only contain `[a-zA-Z0-9 -'.&]`. Validating here lets us return a
//! clear 400 instead of forwarding requests GaanaPy would reject with a 422.

use axum::{
    Json,
    extract::{FromRequest, FromRequestParts, Path, Query, Request},
    http::request::Parts,
};
use serde::de::DeserializeOwned;
use unicode_normalization::UnicodeNormalization;

use crate::error::{AppError, AppResult};

pub const MAX_SEOKEY_LEN: usize = 200;
pub const MAX_QUERY_LEN: usize = 200;
pub const MAX_LANGUAGE_LEN: usize = 50;
pub const MAX_PROVIDER_ID_LEN: usize = 20;

/// Implemented by request payloads that need semantic validation.
pub trait Validate {
    fn validate(&mut self) -> AppResult<()>;
}

/// JSON body extractor that maps deserialisation failures to the standard
/// validation error and then runs [`Validate::validate`].
pub struct ValidatedJson<T>(pub T);

impl<S, T> FromRequest<S> for ValidatedJson<T>
where
    S: Send + Sync,
    T: DeserializeOwned + Validate,
{
    type Rejection = AppError;

    async fn from_request(req: Request, state: &S) -> Result<Self, Self::Rejection> {
        let Json(mut value) = Json::<T>::from_request(req, state)
            .await
            .map_err(|rejection| AppError::validation(rejection.body_text()))?;
        value.validate()?;
        Ok(Self(value))
    }
}

/// Query string extractor with validation.
pub struct ValidatedQuery<T>(pub T);

impl<S, T> FromRequestParts<S> for ValidatedQuery<T>
where
    S: Send + Sync,
    T: DeserializeOwned + Validate,
{
    type Rejection = AppError;

    async fn from_request_parts(parts: &mut Parts, state: &S) -> Result<Self, Self::Rejection> {
        let Query(mut value) = Query::<T>::from_request_parts(parts, state)
            .await
            .map_err(|rejection| AppError::validation(rejection.body_text()))?;
        value.validate()?;
        Ok(Self(value))
    }
}

/// Path extractor that maps malformed parameters (e.g. a non-UUID id) to the
/// standard validation error instead of axum's plain-text rejection.
pub struct ApiPath<T>(pub T);

impl<S, T> FromRequestParts<S> for ApiPath<T>
where
    S: Send + Sync,
    T: DeserializeOwned + Send,
{
    type Rejection = AppError;

    async fn from_request_parts(parts: &mut Parts, state: &S) -> Result<Self, Self::Rejection> {
        let Path(value) = Path::<T>::from_request_parts(parts, state)
            .await
            .map_err(|rejection| AppError::validation(rejection.body_text()))?;
        Ok(Self(value))
    }
}

/// Normalises and validates an email address. Returns the lower-cased address.
pub fn validate_email(raw: &str) -> Result<String, &'static str> {
    let email = raw.trim().to_lowercase();
    if email.len() < 3 || email.len() > 254 {
        return Err("must be between 3 and 254 characters");
    }
    let (local, domain) = email.split_once('@').ok_or("must contain '@'")?;
    if local.is_empty() || local.len() > 64 {
        return Err("local part must be between 1 and 64 characters");
    }
    if domain.contains('@') {
        return Err("must contain a single '@'");
    }
    let local_ok = local.chars().all(|c| c.is_ascii_alphanumeric() || "!#$%&'*+/=?^_`{|}~.-".contains(c));
    if !local_ok || local.starts_with('.') || local.ends_with('.') || local.contains("..") {
        return Err("local part contains invalid characters");
    }
    let labels: Vec<&str> = domain.split('.').collect();
    if labels.len() < 2 {
        return Err("domain must contain a dot");
    }
    for label in &labels {
        if label.is_empty()
            || label.len() > 63
            || label.starts_with('-')
            || label.ends_with('-')
            || !label.chars().all(|c| c.is_ascii_alphanumeric() || c == '-')
        {
            return Err("domain is invalid");
        }
    }
    let tld = labels.last().copied().unwrap_or_default();
    if tld.len() < 2 || !tld.chars().all(|c| c.is_ascii_alphabetic()) {
        return Err("top-level domain is invalid");
    }
    Ok(email)
}

/// Usernames: 3-32 characters of letters, digits, `_` and `.`.
pub fn validate_username(raw: &str) -> Result<String, &'static str> {
    let username = raw.trim();
    if !(3..=32).contains(&username.chars().count()) {
        return Err("must be between 3 and 32 characters");
    }
    if !username.chars().all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '.') {
        return Err("may only contain letters, digits, '_' and '.'");
    }
    if username.starts_with('.') || username.ends_with('.') || username.contains("..") {
        return Err("may not start or end with '.' or contain '..'");
    }
    Ok(username.to_owned())
}

/// Passwords: 8-128 characters with at least one letter and one digit.
pub fn validate_password(password: &str) -> Result<(), &'static str> {
    let len = password.chars().count();
    if len < 8 {
        return Err("must be at least 8 characters");
    }
    if len > 128 {
        return Err("must be at most 128 characters");
    }
    if !password.chars().any(|c| c.is_alphabetic()) || !password.chars().any(|c| c.is_ascii_digit()) {
        return Err("must contain at least one letter and one digit");
    }
    if password.trim().len() != password.len() {
        return Err("must not start or end with whitespace");
    }
    Ok(())
}

/// Provider seokey: `^[a-z0-9-]{1,200}$` containing at least one letter.
pub fn validate_seokey(raw: &str) -> Result<(), &'static str> {
    if raw.is_empty() || raw.len() > MAX_SEOKEY_LEN {
        return Err("must be between 1 and 200 characters");
    }
    if !raw.chars().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '-') {
        return Err("may only contain lowercase letters, digits and '-'");
    }
    if !raw.chars().any(|c| c.is_ascii_lowercase()) {
        return Err("must contain at least one letter");
    }
    Ok(())
}

pub fn seokey(field: &str, raw: &str) -> AppResult<()> {
    validate_seokey(raw).map_err(|e| AppError::field(field, e))
}

/// Provider language (`English`, `Hindi`, `Tamil` ...).
pub fn validate_language(raw: &str) -> Result<(), &'static str> {
    if raw.is_empty() || raw.len() > MAX_LANGUAGE_LEN {
        return Err("must be between 1 and 50 characters");
    }
    let words_ok = raw.split(' ').all(|w| !w.is_empty() && w.chars().all(|c| c.is_ascii_alphabetic()));
    if !words_ok {
        return Err("must contain letters separated by single spaces");
    }
    Ok(())
}

/// Numeric provider identifier (artist or album id).
pub fn validate_provider_id(raw: &str) -> Result<(), &'static str> {
    if raw.is_empty() || raw.len() > MAX_PROVIDER_ID_LEN || !raw.chars().all(|c| c.is_ascii_digit()) {
        return Err("must be a numeric identifier");
    }
    Ok(())
}

/// Normalises a free-text search query to the character set GaanaPy accepts.
///
/// Accents are folded (`Beyoncé` -> `Beyonce`), unsupported characters become
/// spaces and whitespace is collapsed. Returns an error if nothing searchable
/// remains.
pub fn sanitize_search_query(raw: &str) -> AppResult<String> {
    let folded: String = raw
        .nfd()
        .filter(|c| !unicode_normalization::char::is_combining_mark(*c))
        .map(|c| if c.is_ascii_alphanumeric() || "-'.&".contains(c) { c } else { ' ' })
        .collect();
    let collapsed = folded.split_whitespace().collect::<Vec<_>>().join(" ");
    if collapsed.is_empty() || !collapsed.chars().any(|c| c.is_ascii_alphanumeric()) {
        return Err(AppError::field(
            "q",
            "must contain letters or digits (the catalogue provider supports Latin characters only)",
        ));
    }
    if collapsed.len() > MAX_QUERY_LEN {
        return Err(AppError::field("q", "must be at most 200 characters"));
    }
    Ok(collapsed)
}

/// Optional free-text field: trims, converts empty strings to `None` and
/// enforces a maximum length in characters.
pub fn optional_text(field: &str, value: Option<String>, max: usize) -> AppResult<Option<String>> {
    match value.map(|v| v.trim().to_owned()) {
        None => Ok(None),
        Some(v) if v.is_empty() => Ok(None),
        Some(v) if v.chars().count() > max => Err(AppError::field(field, format!("must be at most {max} characters"))),
        Some(v) => Ok(Some(v)),
    }
}

/// Validates an optional image URL (https only, or http for local development).
pub fn optional_image_url(field: &str, value: Option<String>) -> AppResult<Option<String>> {
    let Some(value) = optional_text(field, value, 2048)? else {
        return Ok(None);
    };
    let url = url::Url::parse(&value).map_err(|_| AppError::field(field, "must be an absolute URL"))?;
    if !matches!(url.scheme(), "https" | "http") {
        return Err(AppError::field(field, "must use https"));
    }
    Ok(Some(value))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn emails() {
        assert_eq!(validate_email(" User@Example.COM ").unwrap(), "user@example.com");
        assert!(validate_email("user.name+tag@sub.example.org").is_ok());
        for bad in ["", "plain", "a@b", "a@@b.com", "a@b..com", ".a@b.com", "a@-b.com", "a b@c.com", "a@b.c1"] {
            assert!(validate_email(bad).is_err(), "{bad} should be invalid");
        }
    }

    #[test]
    fn usernames() {
        assert!(validate_username("dj_khaled.2").is_ok());
        assert!(validate_username("ab").is_err());
        assert!(validate_username("has space").is_err());
        assert!(validate_username(".dot").is_err());
        assert!(validate_username(&"x".repeat(33)).is_err());
    }

    #[test]
    fn passwords() {
        assert!(validate_password("correct horse 1").is_ok());
        assert!(validate_password("short1").is_err());
        assert!(validate_password("nodigitshere").is_err());
        assert!(validate_password("12345678").is_err());
        assert!(validate_password(" leading1space").is_err());
        assert!(validate_password(&"a1".repeat(65)).is_err());
    }

    #[test]
    fn seokeys_follow_gaanapy_rules() {
        assert!(validate_seokey("tyler-herro").is_ok());
        assert!(validate_seokey("gaana-dj-hindi-top-50-1").is_ok());
        assert!(validate_seokey("1234").is_err(), "needs a letter");
        assert!(validate_seokey("Tyler").is_err(), "uppercase rejected");
        assert!(validate_seokey("a/b").is_err());
        assert!(validate_seokey("").is_err());
        assert!(validate_seokey(&"a".repeat(201)).is_err());
    }

    #[test]
    fn languages() {
        assert!(validate_language("English").is_ok());
        assert!(validate_language("Old Hindi").is_ok());
        assert!(validate_language("English ").is_err());
        assert!(validate_language("Eng1ish").is_err());
        assert!(validate_language("").is_err());
    }

    #[test]
    fn provider_ids() {
        assert!(validate_provider_id("817522").is_ok());
        assert!(validate_provider_id("81a").is_err());
        assert!(validate_provider_id("").is_err());
    }

    #[test]
    fn search_queries_are_sanitised() {
        assert_eq!(sanitize_search_query("  tyler   herro ").unwrap(), "tyler herro");
        assert_eq!(sanitize_search_query("Beyoncé").unwrap(), "Beyonce");
        assert_eq!(sanitize_search_query("AC/DC <live>").unwrap(), "AC DC live");
        assert_eq!(sanitize_search_query("Guns N' Roses & co.").unwrap(), "Guns N' Roses & co.");
        assert!(sanitize_search_query("???").is_err());
        assert!(sanitize_search_query("तुम").is_err());
        assert!(sanitize_search_query(&"a".repeat(201)).is_err());
    }

    #[test]
    fn optional_fields() {
        assert_eq!(optional_text("f", Some("  ".into()), 10).unwrap(), None);
        assert_eq!(optional_text("f", Some(" hi ".into()), 10).unwrap(), Some("hi".into()));
        assert!(optional_text("f", Some("x".repeat(11)), 10).is_err());
        assert!(optional_image_url("f", Some("javascript:alert(1)".into())).is_err());
        assert!(optional_image_url("f", Some("https://cdn.example.com/a.jpg".into())).is_ok());
    }
}
