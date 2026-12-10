//! Verification of Firebase Authentication ID tokens.
//!
//! Clients sign in with Google through the Firebase SDK and send the resulting
//! ID token to `POST /auth/google`. The token is verified here, locally, as
//! Firebase documents for third-party backends:
//!
//! * RS256 signature by one of Google's `securetoken@system.gserviceaccount.com`
//!   keys (fetched as a JWKS and cached for as long as `Cache-Control` allows);
//! * `aud` is the project id and `iss` is `https://securetoken.google.com/<project>`;
//! * `exp` in the future, `iat` and `auth_time` not in the future;
//! * `sub` (the Firebase UID) is non-empty and at most 128 characters;
//! * the sign-in provider is `google.com` (Resonance offers Google only).
//!
//! No service-account credential is needed, so none is stored on the server.

use std::time::{Duration, Instant};

use jsonwebtoken::{Algorithm, DecodingKey, Validation, decode, decode_header, errors::ErrorKind, jwk::JwkSet};
use serde::Deserialize;
use tokio::sync::{Mutex, RwLock};

use crate::{
    config::FirebaseConfig,
    error::{AppError, AppResult},
};

/// Clock skew tolerated on `exp`, `iat` and `auth_time`.
const LEEWAY_SECS: u64 = 30;
/// Used when Google sends no usable `Cache-Control: max-age`.
const DEFAULT_KEY_TTL: Duration = Duration::from_secs(3600);
/// An unknown `kid` triggers a refetch at most this often (key rotation).
const MIN_REFETCH_INTERVAL: Duration = Duration::from_secs(60);
const MAX_TOKEN_LEN: usize = 8 * 1024;

/// The verified identity carried by a Firebase ID token.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FirebaseIdentity {
    /// Firebase UID: permanent and unique within the project.
    pub uid: String,
    pub email: Option<String>,
    pub email_verified: bool,
    pub name: Option<String>,
    pub picture: Option<String>,
    /// UNIX time of the user's last interactive sign-in.
    pub auth_time: i64,
    pub sign_in_provider: String,
}

#[derive(Debug, Deserialize)]
struct FirebaseInfo {
    sign_in_provider: String,
}

#[derive(Debug, Deserialize)]
struct Claims {
    sub: String,
    iat: i64,
    auth_time: i64,
    #[serde(default)]
    email: Option<String>,
    #[serde(default)]
    email_verified: Option<bool>,
    #[serde(default)]
    name: Option<String>,
    #[serde(default)]
    picture: Option<String>,
    firebase: FirebaseInfo,
}

struct CachedKeys {
    keys: JwkSet,
    expires_at: Instant,
    fetched_at: Instant,
}

pub struct FirebaseVerifier {
    project_id: Option<String>,
    jwks_url: url::Url,
    http: reqwest::Client,
    keys: RwLock<Option<CachedKeys>>,
    /// Single-flight guard for key fetches.
    fetching: Mutex<()>,
}

fn invalid() -> AppError {
    AppError::Unauthorized("Invalid Google sign-in token".into())
}

/// `max-age` from a `Cache-Control` header value.
fn max_age(header: &str) -> Option<Duration> {
    header
        .split(',')
        .find_map(|part| {
            let (name, value) = part.trim().split_once('=')?;
            name.trim().eq_ignore_ascii_case("max-age").then(|| value.trim().parse::<u64>().ok()).flatten()
        })
        .map(Duration::from_secs)
}

impl FirebaseVerifier {
    pub fn new(config: &FirebaseConfig) -> anyhow::Result<Self> {
        let http = reqwest::Client::builder()
            .timeout(Duration::from_secs(10))
            .connect_timeout(Duration::from_secs(5))
            .user_agent(concat!("resonance-api/", env!("CARGO_PKG_VERSION")))
            .build()?;
        Ok(Self {
            project_id: config.project_id.clone(),
            jwks_url: config.jwks_url.clone(),
            http,
            keys: RwLock::new(None),
            fetching: Mutex::new(()),
        })
    }

    pub fn is_configured(&self) -> bool {
        self.project_id.is_some()
    }

    /// Verifies `token` and returns the identity it proves.
    pub async fn verify(&self, token: &str) -> AppResult<FirebaseIdentity> {
        let project = self
            .project_id
            .as_deref()
            .ok_or_else(|| AppError::ServiceUnavailable("Google sign-in is not configured on this server".into()))?;
        let token = token.trim();
        if token.is_empty() || token.len() > MAX_TOKEN_LEN {
            return Err(invalid());
        }

        let header = decode_header(token).map_err(|_| invalid())?;
        if header.alg != Algorithm::RS256 {
            return Err(invalid());
        }
        let kid = header.kid.ok_or_else(invalid)?;
        let key = self.key_for(&kid).await?;

        let mut validation = Validation::new(Algorithm::RS256);
        validation.set_audience(&[project]);
        validation.set_issuer(&[format!("https://securetoken.google.com/{project}")]);
        validation.set_required_spec_claims(&["exp", "iat", "sub", "aud", "iss"]);
        validation.leeway = LEEWAY_SECS;

        let claims = decode::<Claims>(token, &key, &validation)
            .map_err(|error| match error.kind() {
                ErrorKind::ExpiredSignature => AppError::Unauthorized("Google sign-in token has expired".into()),
                _ => invalid(),
            })?
            .claims;

        let now = chrono::Utc::now().timestamp();
        let leeway = LEEWAY_SECS as i64;
        if claims.iat > now + leeway || claims.auth_time > now + leeway {
            return Err(invalid());
        }
        let uid = claims.sub.trim();
        if uid.is_empty() || uid.len() > 128 || uid != claims.sub {
            return Err(invalid());
        }
        if claims.firebase.sign_in_provider != "google.com" {
            return Err(AppError::Unauthorized("Only Google sign-in is supported".into()));
        }

        Ok(FirebaseIdentity {
            uid: claims.sub,
            email: claims.email.map(|e| e.trim().to_ascii_lowercase()).filter(|e| !e.is_empty()),
            email_verified: claims.email_verified.unwrap_or(false),
            name: claims.name.map(|n| n.trim().to_owned()).filter(|n| !n.is_empty()),
            picture: claims.picture.filter(|p| p.starts_with("https://")),
            auth_time: claims.auth_time,
            sign_in_provider: claims.firebase.sign_in_provider,
        })
    }

    /// The decoding key for `kid`, refetching the key set when it has expired
    /// or does not know `kid` (Google rotates keys every few hours).
    async fn key_for(&self, kid: &str) -> AppResult<DecodingKey> {
        if let Some(key) = self.cached_key(kid, false).await {
            return key;
        }
        let _guard = self.fetching.lock().await;
        // Another request may have refreshed the keys while we waited; then
        // the refetch interval has not elapsed and this answers from cache.
        if let Some(key) = self.cached_key(kid, false).await {
            return key;
        }
        self.fetch_keys().await?;
        self.cached_key(kid, true).await.unwrap_or_else(|| Err(invalid()))
    }

    /// `None` means "fetch": nothing cached, expired, or (unless `final_try`)
    /// an unknown kid with a refetch allowed.
    async fn cached_key(&self, kid: &str, final_try: bool) -> Option<AppResult<DecodingKey>> {
        let guard = self.keys.read().await;
        let cached = guard.as_ref()?;
        let now = Instant::now();
        if now >= cached.expires_at {
            return None;
        }
        match cached.keys.find(kid) {
            Some(jwk) => Some(DecodingKey::from_jwk(jwk).map_err(|error| {
                tracing::error!(%error, kid, "unusable Firebase signing key");
                invalid()
            })),
            None if !final_try && now.duration_since(cached.fetched_at) >= MIN_REFETCH_INTERVAL => None,
            None => Some(Err(invalid())),
        }
    }

    async fn fetch_keys(&self) -> AppResult<()> {
        let unavailable = || AppError::ServiceUnavailable("Google sign-in is temporarily unavailable".into());
        let response = self.http.get(self.jwks_url.clone()).send().await.map_err(|error| {
            tracing::error!(%error, "failed to fetch Firebase signing keys");
            unavailable()
        })?;
        if !response.status().is_success() {
            tracing::error!(status = %response.status(), "Firebase signing keys endpoint failed");
            return Err(unavailable());
        }
        let ttl = response
            .headers()
            .get(reqwest::header::CACHE_CONTROL)
            .and_then(|v| v.to_str().ok())
            .and_then(max_age)
            .unwrap_or(DEFAULT_KEY_TTL)
            .clamp(Duration::from_secs(60), Duration::from_secs(24 * 3600));
        let keys: JwkSet = response.json().await.map_err(|error| {
            tracing::error!(%error, "Firebase signing keys could not be parsed");
            unavailable()
        })?;
        let now = Instant::now();
        tracing::debug!(keys = keys.keys.len(), ttl_secs = ttl.as_secs(), "Firebase signing keys refreshed");
        *self.keys.write().await = Some(CachedKeys { keys, expires_at: now + ttl, fetched_at: now });
        Ok(())
    }
}

#[cfg(test)]
pub mod test_support {
    //! Mints Firebase-style ID tokens signed with the test key in
    //! `tests/fixtures/firebase` (never a real Google key).

    use jsonwebtoken::{EncodingKey, Header, encode};
    use serde_json::{Value, json};

    pub const TEST_KID: &str = "resonance-test-key-1";
    pub const TEST_PROJECT: &str = "resonance-test";
    pub const SIGNING_KEY: &str = include_str!("../../tests/fixtures/firebase/test-signing-key.pem");
    pub const UNTRUSTED_KEY: &str = include_str!("../../tests/fixtures/firebase/untrusted-signing-key.pem");
    pub const JWKS: &str = include_str!("../../tests/fixtures/firebase/jwks.json");

    pub fn claims(uid: &str) -> Value {
        let now = chrono::Utc::now().timestamp();
        json!({
            "iss": format!("https://securetoken.google.com/{TEST_PROJECT}"),
            "aud": TEST_PROJECT,
            "sub": uid,
            "user_id": uid,
            "iat": now - 10,
            "exp": now + 3600,
            "auth_time": now - 10,
            "email": format!("{uid}@example.com"),
            "email_verified": true,
            "name": "Test Listener",
            "picture": "https://lh3.googleusercontent.com/a/test",
            "firebase": { "sign_in_provider": "google.com", "identities": { "google.com": ["1"] } }
        })
    }

    pub fn sign_with(claims: &Value, pem: &str, kid: &str) -> String {
        let mut header = Header::new(jsonwebtoken::Algorithm::RS256);
        header.kid = Some(kid.into());
        encode(&header, claims, &EncodingKey::from_rsa_pem(pem.as_bytes()).unwrap()).unwrap()
    }

    pub fn sign(claims: &Value) -> String {
        sign_with(claims, SIGNING_KEY, TEST_KID)
    }
}

#[cfg(test)]
mod tests {
    use super::{test_support::*, *};
    use wiremock::{
        Mock, MockServer, ResponseTemplate,
        matchers::{method, path},
    };

    async fn verifier() -> (FirebaseVerifier, MockServer) {
        let server = MockServer::start().await;
        Mock::given(method("GET"))
            .and(path("/jwks"))
            .respond_with(
                ResponseTemplate::new(200)
                    .insert_header("cache-control", "public, max-age=19800, must-revalidate")
                    .set_body_raw(JWKS, "application/json"),
            )
            .mount(&server)
            .await;
        let config = FirebaseConfig {
            project_id: Some(TEST_PROJECT.into()),
            jwks_url: format!("{}/jwks", server.uri()).parse().unwrap(),
            recent_sign_in: Duration::from_secs(600),
        };
        (FirebaseVerifier::new(&config).unwrap(), server)
    }

    #[tokio::test]
    async fn accepts_a_valid_google_token() {
        let (verifier, server) = verifier().await;
        let identity = verifier.verify(&sign(&claims("uid-123"))).await.unwrap();
        assert_eq!(identity.uid, "uid-123");
        assert_eq!(identity.email.as_deref(), Some("uid-123@example.com"));
        assert!(identity.email_verified);
        assert_eq!(identity.sign_in_provider, "google.com");

        // Keys are cached: a second verification does not refetch.
        verifier.verify(&sign(&claims("uid-456"))).await.unwrap();
        assert_eq!(server.received_requests().await.unwrap().len(), 1);
    }

    #[tokio::test]
    async fn rejects_tampered_or_foreign_tokens() {
        let (verifier, _server) = verifier().await;
        let mut wrong_aud = claims("u");
        wrong_aud["aud"] = "another-project".into();
        let mut wrong_iss = claims("u");
        wrong_iss["iss"] = "https://securetoken.google.com/another-project".into();
        let mut expired = claims("u");
        expired["exp"] = (chrono::Utc::now().timestamp() - 3600).into();
        let mut future = claims("u");
        future["iat"] = (chrono::Utc::now().timestamp() + 3600).into();
        let mut empty_sub = claims("u");
        empty_sub["sub"] = "".into();
        let mut long_sub = claims("u");
        long_sub["sub"] = "x".repeat(129).into();

        for (name, token) in [
            ("audience", sign(&wrong_aud)),
            ("issuer", sign(&wrong_iss)),
            ("expired", sign(&expired)),
            ("issued in the future", sign(&future)),
            ("empty uid", sign(&empty_sub)),
            ("long uid", sign(&long_sub)),
            ("untrusted key", sign_with(&claims("u"), UNTRUSTED_KEY, TEST_KID)),
            ("unknown kid", sign_with(&claims("u"), SIGNING_KEY, "other-kid")),
            ("garbage", "not.a.token".into()),
        ] {
            let result = verifier.verify(&token).await;
            assert!(matches!(result, Err(AppError::Unauthorized(_))), "{name} must be rejected: {result:?}");
        }

        // Signature stripped / alg=none style tampering.
        let token = sign(&claims("u"));
        let mut parts: Vec<&str> = token.split('.').collect();
        parts[2] = "AAAA";
        assert!(verifier.verify(&parts.join(".")).await.is_err());
    }

    #[tokio::test]
    async fn rejects_other_sign_in_providers() {
        let (verifier, _server) = verifier().await;
        for provider in ["password", "phone", "anonymous", "custom"] {
            let mut c = claims("u");
            c["firebase"]["sign_in_provider"] = provider.into();
            let error = verifier.verify(&sign(&c)).await.unwrap_err();
            assert!(error.to_string().contains("Only Google"), "{provider}: {error}");
        }
    }

    #[tokio::test]
    async fn unknown_kids_refetch_at_most_once_per_interval() {
        let (verifier, server) = verifier().await;
        verifier.verify(&sign(&claims("u"))).await.unwrap();
        let foreign = sign_with(&claims("u"), SIGNING_KEY, "rotated-kid");
        assert!(verifier.verify(&foreign).await.is_err());
        assert!(verifier.verify(&foreign).await.is_err());
        // The first fetch was moments ago, so the unknown kid did not refetch.
        assert_eq!(server.received_requests().await.unwrap().len(), 1);
    }

    #[tokio::test]
    async fn unconfigured_project_is_unavailable() {
        let config = FirebaseConfig {
            project_id: None,
            jwks_url: "https://example.invalid/jwks".parse().unwrap(),
            recent_sign_in: Duration::from_secs(600),
        };
        let verifier = FirebaseVerifier::new(&config).unwrap();
        assert!(!verifier.is_configured());
        assert!(matches!(verifier.verify("x").await, Err(AppError::ServiceUnavailable(_))));
    }

    #[test]
    fn parses_cache_control() {
        assert_eq!(max_age("public, max-age=19800, must-revalidate"), Some(Duration::from_secs(19800)));
        assert_eq!(max_age("no-cache"), None);
        assert_eq!(max_age("MAX-AGE = 60"), Some(Duration::from_secs(60)));
    }
}
