//! Application configuration loaded from environment variables.
//!
//! Every setting is documented in `backend/.env.example` and `docs/development.md`.
//! Secrets (JWT secret, database password, playback signing secret) are only
//! ever read from the environment and are redacted from `Debug` output.

use std::{env, fmt, str::FromStr, time::Duration};

use anyhow::{Context, bail};
use url::Url;

use crate::models::playback::{Quality, StreamFormat};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Environment {
    Development,
    Production,
    Test,
}

impl FromStr for Environment {
    type Err = anyhow::Error;

    fn from_str(value: &str) -> Result<Self, Self::Err> {
        match value.trim().to_ascii_lowercase().as_str() {
            "development" | "dev" | "local" => Ok(Self::Development),
            "production" | "prod" => Ok(Self::Production),
            "test" => Ok(Self::Test),
            other => bail!("unknown APP_ENV '{other}' (expected development, production or test)"),
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LogFormat {
    Pretty,
    Json,
}

#[derive(Clone)]
pub struct GaanaConfig {
    /// Base URL of the GaanaPy service, always ending with `/`.
    pub base_url: Url,
    pub timeout: Duration,
    pub connect_timeout: Duration,
    pub max_retries: u32,
    pub health_check_interval: Duration,
    /// Maximum parallel provider requests used when hydrating library items.
    pub hydrate_concurrency: usize,
}

#[derive(Clone)]
pub struct AuthConfig {
    pub jwt_secret: String,
    pub jwt_issuer: String,
    pub jwt_audience: String,
    pub access_token_ttl: Duration,
    pub refresh_token_ttl: Duration,
    pub cookie_secure: bool,
    pub cookie_domain: Option<String>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PlaybackMode {
    /// No authorized media source is configured. Playback requests report
    /// `playback_disabled` instead of returning a URL.
    Disabled,
    /// Short-lived signed URLs to an operator-controlled media origin that only
    /// serves media the operator is licensed to distribute. The signature is
    /// compatible with nginx's `secure_link` module.
    SecureLink,
}

#[derive(Clone)]
pub struct PlaybackConfig {
    pub mode: PlaybackMode,
    /// Public base URL clients use, e.g. `https://music.example.com/media`.
    pub media_base_url: Option<Url>,
    /// Optional internal base URL the API uses to check that a file exists.
    pub media_probe_url: Option<Url>,
    pub signing_secret: Option<String>,
    pub url_ttl: Duration,
    /// File name inside a track directory, `{quality}` is substituted.
    pub entry_template: String,
    pub format: StreamFormat,
    pub qualities: Vec<Quality>,
}

/// Firebase Authentication (Google sign-in). ID tokens are verified locally
/// against Google's public keys; no service account is needed.
#[derive(Clone, Debug)]
pub struct FirebaseConfig {
    /// Firebase project id: the expected `aud`, and `iss` suffix, of ID tokens.
    /// `None` disables sign-in (allowed outside production only).
    pub project_id: Option<String>,
    /// JWKS of the `securetoken@system.gserviceaccount.com` signing keys.
    pub jwks_url: Url,
    /// Account deletion requires an ID token whose `auth_time` is this recent.
    pub recent_sign_in: Duration,
}

pub const DEFAULT_FIREBASE_JWKS_URL: &str =
    "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com";

#[derive(Clone, Copy, Debug)]
pub struct RecommendationConfig {
    /// How long a generated personalised home is reused (per taste version).
    pub home_ttl: Duration,
    /// Distinct listeners a song pair needs before collaborative filtering
    /// uses it (k-anonymity of the aggregate).
    pub cf_min_listeners: u32,
    /// How often the collaborative-filtering neighbours are recomputed.
    pub cf_interval: Duration,
    /// Listening history older than this is deleted (0 keeps it forever).
    pub history_retention_days: u32,
    /// Parallel signal workers (taste updates run off the request path).
    pub signal_workers: usize,
}

#[derive(Clone, Copy, Debug)]
pub struct RateLimitConfig {
    pub api_requests_per_minute: u32,
    /// Google sign-ins per IP address per 15 minutes.
    pub sign_ins_per_15_minutes: u32,
    pub refreshes_per_minute: u32,
}

#[derive(Clone)]
pub struct Config {
    pub environment: Environment,
    pub host: String,
    pub port: u16,
    pub database_url: String,
    pub database_max_connections: u32,
    pub redis_url: Option<String>,
    pub redis_required: bool,
    pub cache_prefix: String,
    pub gaana: GaanaConfig,
    pub auth: AuthConfig,
    pub firebase: FirebaseConfig,
    pub recommendations: RecommendationConfig,
    pub cors_allowed_origins: Vec<String>,
    pub trust_proxy_headers: bool,
    pub enable_swagger: bool,
    pub log_format: LogFormat,
    pub default_language: String,
    pub playback: PlaybackConfig,
    pub rate_limit: RateLimitConfig,
    pub request_timeout: Duration,
}

impl fmt::Debug for Config {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.debug_struct("Config")
            .field("environment", &self.environment)
            .field("host", &self.host)
            .field("port", &self.port)
            .field("database_url", &redact_url(&self.database_url))
            .field("redis_url", &self.redis_url.as_deref().map(redact_url))
            .field("gaana_base_url", &self.gaana.base_url.as_str())
            .field("cors_allowed_origins", &self.cors_allowed_origins)
            .field("trust_proxy_headers", &self.trust_proxy_headers)
            .field("enable_swagger", &self.enable_swagger)
            .field("playback_mode", &self.playback.mode)
            .field("firebase_project_id", &self.firebase.project_id)
            .field("jwt_secret", &"<redacted>")
            .finish()
    }
}

/// Replaces the password in a connection URL with `***` for logging.
pub fn redact_url(raw: &str) -> String {
    match Url::parse(raw) {
        Ok(mut url) => {
            if url.password().is_some() {
                let _ = url.set_password(Some("***"));
            }
            url.to_string()
        }
        Err(_) => "<unparseable url>".to_owned(),
    }
}

fn var(name: &str) -> Option<String> {
    env::var(name).ok().map(|v| v.trim().to_owned()).filter(|v| !v.is_empty())
}

fn parse_var<T>(name: &str, default: T) -> anyhow::Result<T>
where
    T: FromStr,
    T::Err: fmt::Display,
{
    match var(name) {
        Some(raw) => raw.parse::<T>().map_err(|e| anyhow::anyhow!("invalid value for {name}: {e}")),
        None => Ok(default),
    }
}

fn parse_bool(name: &str, default: bool) -> anyhow::Result<bool> {
    match var(name) {
        None => Ok(default),
        Some(raw) => match raw.to_ascii_lowercase().as_str() {
            "1" | "true" | "yes" | "on" => Ok(true),
            "0" | "false" | "no" | "off" => Ok(false),
            other => bail!("invalid boolean for {name}: '{other}'"),
        },
    }
}

fn parse_base_url(name: &str, raw: &str) -> anyhow::Result<Url> {
    let mut url = Url::parse(raw).with_context(|| format!("{name} must be an absolute URL"))?;
    if !matches!(url.scheme(), "http" | "https") {
        bail!("{name} must use http or https");
    }
    if !url.path().ends_with('/') {
        let path = format!("{}/", url.path());
        url.set_path(&path);
    }
    Ok(url)
}

impl Config {
    pub fn from_env() -> anyhow::Result<Self> {
        let environment: Environment = parse_var("APP_ENV", Environment::Development)?;
        let is_dev = environment != Environment::Production;

        let database_url = var("DATABASE_URL").context("DATABASE_URL is required")?;

        let jwt_secret = var("JWT_SECRET").context("JWT_SECRET is required")?;
        if jwt_secret.len() < 32 {
            bail!("JWT_SECRET must be at least 32 characters");
        }
        if environment == Environment::Production && jwt_secret.contains("change-me") {
            bail!("JWT_SECRET still contains the example value; generate a random secret");
        }

        let gaana_base = var("GAANAPY_BASE_URL").unwrap_or_else(|| "http://127.0.0.1:8000/".into());

        let cors_allowed_origins = var("CORS_ALLOWED_ORIGINS")
            .map(|raw| {
                raw.split(',').map(|o| o.trim().trim_end_matches('/').to_owned()).filter(|o| !o.is_empty()).collect()
            })
            .unwrap_or_default();

        let playback = Self::playback_from_env()?;

        let firebase_project_id = var("FIREBASE_PROJECT_ID");
        if let Some(project) = &firebase_project_id
            && !project.chars().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '-')
        {
            bail!("FIREBASE_PROJECT_ID must be a Firebase project id (lowercase letters, digits and '-')");
        }
        let jwks_raw = var("FIREBASE_JWKS_URL").unwrap_or_else(|| DEFAULT_FIREBASE_JWKS_URL.into());
        let jwks_url = Url::parse(&jwks_raw).context("FIREBASE_JWKS_URL must be an absolute URL")?;

        let log_format = match var("LOG_FORMAT").as_deref() {
            Some("json") => LogFormat::Json,
            Some("pretty") | None => {
                if is_dev {
                    LogFormat::Pretty
                } else {
                    LogFormat::Json
                }
            }
            Some(other) => bail!("invalid LOG_FORMAT '{other}' (expected pretty or json)"),
        };

        let default_language = var("DEFAULT_LANGUAGE").unwrap_or_else(|| "English".into());
        crate::utils::validation::validate_language(&default_language)
            .map_err(|e| anyhow::anyhow!("DEFAULT_LANGUAGE: {e}"))?;

        let config = Self {
            environment,
            host: var("HOST").unwrap_or_else(|| "0.0.0.0".into()),
            port: parse_var("PORT", 8080u16)?,
            database_url,
            database_max_connections: parse_var("DATABASE_MAX_CONNECTIONS", 20u32)?,
            redis_url: var("REDIS_URL"),
            redis_required: parse_bool("REDIS_REQUIRED", environment == Environment::Production)?,
            cache_prefix: var("CACHE_PREFIX").unwrap_or_else(|| "resonance".into()),
            gaana: GaanaConfig {
                base_url: parse_base_url("GAANAPY_BASE_URL", &gaana_base)?,
                timeout: Duration::from_secs(parse_var("GAANAPY_TIMEOUT_SECS", 20u64)?),
                connect_timeout: Duration::from_secs(parse_var("GAANAPY_CONNECT_TIMEOUT_SECS", 3u64)?),
                max_retries: parse_var("GAANAPY_MAX_RETRIES", 2u32)?,
                health_check_interval: Duration::from_secs(parse_var("GAANAPY_HEALTH_INTERVAL_SECS", 30u64)?),
                hydrate_concurrency: parse_var("GAANAPY_HYDRATE_CONCURRENCY", 6usize)?.clamp(1, 32),
            },
            auth: AuthConfig {
                jwt_secret,
                jwt_issuer: var("JWT_ISSUER").unwrap_or_else(|| "resonance-api".into()),
                jwt_audience: var("JWT_AUDIENCE").unwrap_or_else(|| "resonance-clients".into()),
                access_token_ttl: Duration::from_secs(parse_var("ACCESS_TOKEN_TTL_SECS", 900u64)?),
                refresh_token_ttl: Duration::from_secs(parse_var("REFRESH_TOKEN_TTL_DAYS", 30u64)? * 24 * 3600),
                cookie_secure: parse_bool("COOKIE_SECURE", !is_dev)?,
                cookie_domain: var("COOKIE_DOMAIN"),
            },
            firebase: FirebaseConfig {
                project_id: firebase_project_id,
                jwks_url,
                recent_sign_in: Duration::from_secs(parse_var("ACCOUNT_DELETION_MAX_AUTH_AGE_SECS", 600u64)?),
            },
            recommendations: RecommendationConfig {
                home_ttl: Duration::from_secs(parse_var("RECS_HOME_TTL_SECS", 1800u64)?),
                cf_min_listeners: parse_var("RECS_CF_MIN_LISTENERS", 3u32)?,
                cf_interval: Duration::from_secs(parse_var("RECS_CF_INTERVAL_SECS", 3600u64)?),
                history_retention_days: parse_var("LISTENING_HISTORY_RETENTION_DAYS", 730u32)?,
                signal_workers: parse_var("RECS_SIGNAL_WORKERS", 4usize)?.clamp(1, 32),
            },
            cors_allowed_origins,
            trust_proxy_headers: parse_bool("TRUST_PROXY_HEADERS", false)?,
            enable_swagger: parse_bool("ENABLE_SWAGGER", is_dev)?,
            log_format,
            default_language,
            playback,
            rate_limit: RateLimitConfig {
                api_requests_per_minute: parse_var("RATE_LIMIT_API_PER_MINUTE", 600u32)?,
                sign_ins_per_15_minutes: parse_var("RATE_LIMIT_SIGN_IN_PER_15_MIN", 30u32)?,
                refreshes_per_minute: parse_var("RATE_LIMIT_REFRESH_PER_MINUTE", 30u32)?,
            },
            request_timeout: Duration::from_secs(parse_var("REQUEST_TIMEOUT_SECS", 30u64)?),
        };
        config.validate()?;
        Ok(config)
    }

    fn playback_from_env() -> anyhow::Result<PlaybackConfig> {
        let mode = match var("PLAYBACK_MODE").as_deref().unwrap_or("disabled") {
            "disabled" | "off" => PlaybackMode::Disabled,
            "secure_link" => PlaybackMode::SecureLink,
            other => bail!("invalid PLAYBACK_MODE '{other}' (expected disabled or secure_link)"),
        };
        let media_base_url =
            var("PLAYBACK_MEDIA_BASE_URL").map(|raw| parse_base_url("PLAYBACK_MEDIA_BASE_URL", &raw)).transpose()?;
        let media_probe_url =
            var("PLAYBACK_MEDIA_PROBE_URL").map(|raw| parse_base_url("PLAYBACK_MEDIA_PROBE_URL", &raw)).transpose()?;
        let format = match var("PLAYBACK_FORMAT").as_deref().unwrap_or("hls") {
            "hls" => StreamFormat::Hls,
            "progressive" => StreamFormat::Progressive,
            other => bail!("invalid PLAYBACK_FORMAT '{other}' (expected hls or progressive)"),
        };
        let default_entry = match format {
            StreamFormat::Hls => "{quality}.m3u8",
            StreamFormat::Progressive => "{quality}.mp3",
        };
        let qualities = var("PLAYBACK_QUALITIES")
            .unwrap_or_else(|| "low,medium,high".into())
            .split(',')
            .map(|q| q.trim().parse::<Quality>())
            .collect::<Result<Vec<_>, _>>()
            .map_err(|e| anyhow::anyhow!("PLAYBACK_QUALITIES: {e}"))?;
        Ok(PlaybackConfig {
            mode,
            media_base_url,
            media_probe_url,
            signing_secret: var("PLAYBACK_SIGNING_SECRET"),
            url_ttl: Duration::from_secs(parse_var("PLAYBACK_URL_TTL_SECS", 300u64)?),
            entry_template: var("PLAYBACK_ENTRY_TEMPLATE").unwrap_or_else(|| default_entry.into()),
            format,
            qualities,
        })
    }

    fn validate(&self) -> anyhow::Result<()> {
        if self.auth.access_token_ttl < Duration::from_secs(60)
            || self.auth.access_token_ttl > Duration::from_secs(3600)
        {
            bail!("ACCESS_TOKEN_TTL_SECS must be between 60 and 3600");
        }
        if self.auth.refresh_token_ttl < Duration::from_secs(24 * 3600) {
            bail!("REFRESH_TOKEN_TTL_DAYS must be at least 1");
        }
        if self.environment == Environment::Production && !self.auth.cookie_secure {
            bail!("COOKIE_SECURE must be true in production");
        }
        if self.environment == Environment::Production && self.firebase.project_id.is_none() {
            bail!("FIREBASE_PROJECT_ID is required in production (Google sign-in is the only way to sign in)");
        }
        if self.environment == Environment::Production && self.firebase.jwks_url.scheme() != "https" {
            bail!("FIREBASE_JWKS_URL must use https in production");
        }
        let auth_age = self.firebase.recent_sign_in.as_secs();
        if !(60..=3600).contains(&auth_age) {
            bail!("ACCOUNT_DELETION_MAX_AUTH_AGE_SECS must be between 60 and 3600");
        }
        if self.recommendations.cf_min_listeners < 2 {
            bail!("RECS_CF_MIN_LISTENERS must be at least 2 (one listener's history is not anonymous)");
        }
        if self.recommendations.home_ttl < Duration::from_secs(60) {
            bail!("RECS_HOME_TTL_SECS must be at least 60");
        }
        if self.recommendations.cf_interval < Duration::from_secs(60) {
            bail!("RECS_CF_INTERVAL_SECS must be at least 60");
        }
        if self.cors_allowed_origins.iter().any(|o| o == "*") {
            bail!("CORS_ALLOWED_ORIGINS must list explicit origins; '*' is not allowed with credentials");
        }
        if self.playback.mode == PlaybackMode::SecureLink {
            if self.playback.media_base_url.is_none() {
                bail!("PLAYBACK_MEDIA_BASE_URL is required when PLAYBACK_MODE=secure_link");
            }
            match &self.playback.signing_secret {
                Some(secret) if secret.len() >= 16 => {}
                _ => bail!("PLAYBACK_SIGNING_SECRET (16+ chars) is required when PLAYBACK_MODE=secure_link"),
            }
            if self.playback.qualities.is_empty() || self.playback.qualities.contains(&Quality::Auto) {
                bail!("PLAYBACK_QUALITIES must list concrete qualities (low, medium, high, very_high)");
            }
            if !self.playback.entry_template.contains("{quality}") {
                bail!("PLAYBACK_ENTRY_TEMPLATE must contain {{quality}}");
            }
            let ttl = self.playback.url_ttl.as_secs();
            if !(30..=3600).contains(&ttl) {
                bail!("PLAYBACK_URL_TTL_SECS must be between 30 and 3600");
            }
        }
        Ok(())
    }

    /// Configuration used by the integration test-suite. Firebase ID tokens are
    /// checked against `{gaana_base_url}/firebase-jwks` for project
    /// `resonance-test`.
    pub fn for_tests(database_url: String, gaana_base_url: &str) -> Self {
        Self {
            environment: Environment::Test,
            host: "127.0.0.1".into(),
            port: 0,
            database_url,
            database_max_connections: 5,
            redis_url: None,
            redis_required: false,
            cache_prefix: "resonance-test".into(),
            gaana: GaanaConfig {
                base_url: parse_base_url("GAANAPY_BASE_URL", gaana_base_url).expect("valid test GaanaPy URL"),
                timeout: Duration::from_secs(5),
                connect_timeout: Duration::from_secs(1),
                max_retries: 1,
                health_check_interval: Duration::from_secs(30),
                hydrate_concurrency: 4,
            },
            auth: AuthConfig {
                jwt_secret: "test-secret-that-is-long-enough-for-hs256-signing".into(),
                jwt_issuer: "resonance-api".into(),
                jwt_audience: "resonance-clients".into(),
                access_token_ttl: Duration::from_secs(900),
                refresh_token_ttl: Duration::from_secs(30 * 24 * 3600),
                cookie_secure: false,
                cookie_domain: None,
            },
            firebase: FirebaseConfig {
                project_id: Some("resonance-test".into()),
                jwks_url: Url::parse(&format!("{}/firebase-jwks", gaana_base_url.trim_end_matches('/')))
                    .expect("valid test JWKS URL"),
                recent_sign_in: Duration::from_secs(600),
            },
            recommendations: RecommendationConfig {
                home_ttl: Duration::from_secs(1800),
                cf_min_listeners: 2,
                cf_interval: Duration::from_secs(3600),
                history_retention_days: 730,
                signal_workers: 2,
            },
            cors_allowed_origins: vec!["http://localhost:3000".into()],
            trust_proxy_headers: false,
            enable_swagger: false,
            log_format: LogFormat::Pretty,
            default_language: "English".into(),
            playback: PlaybackConfig {
                mode: PlaybackMode::Disabled,
                media_base_url: None,
                media_probe_url: None,
                signing_secret: None,
                url_ttl: Duration::from_secs(300),
                entry_template: "{quality}.m3u8".into(),
                format: StreamFormat::Hls,
                qualities: vec![Quality::Low, Quality::Medium, Quality::High],
            },
            rate_limit: RateLimitConfig {
                api_requests_per_minute: 10_000,
                sign_ins_per_15_minutes: 1_000,
                refreshes_per_minute: 1_000,
            },
            request_timeout: Duration::from_secs(30),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn base_url_gets_trailing_slash() {
        let url = parse_base_url("X", "http://gaanapy:8000").unwrap();
        assert_eq!(url.as_str(), "http://gaanapy:8000/");
        let url = parse_base_url("X", "https://example.com/media").unwrap();
        assert_eq!(url.as_str(), "https://example.com/media/");
    }

    #[test]
    fn base_url_rejects_other_schemes() {
        assert!(parse_base_url("X", "ftp://example.com").is_err());
        assert!(parse_base_url("X", "not a url").is_err());
    }

    #[test]
    fn redacts_passwords() {
        let redacted = redact_url("postgres://user:secret@db:5432/app");
        assert!(!redacted.contains("secret"));
        assert!(redacted.contains("***"));
    }

    #[test]
    fn environment_parses() {
        assert_eq!("prod".parse::<Environment>().unwrap(), Environment::Production);
        assert!("staging".parse::<Environment>().is_err());
    }
}
