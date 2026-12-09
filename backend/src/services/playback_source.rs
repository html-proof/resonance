//! Authorized playback source selection.
//!
//! Resonance never relays GaanaPy's `stream_urls` (see `models::gaana`). Audio is
//! only handed to clients from a source the operator has configured and is
//! authorized to distribute:
//!
//! * [`PlaybackProvider::Disabled`] (default): songs report
//!   `playback_disabled`; clients show metadata only.
//! * [`PlaybackProvider::SecureLink`]: short-lived URLs into an
//!   operator-controlled media origin (e.g. the bundled nginx `/media/`
//!   location) holding licensed files laid out as
//!   `<root>/<seokey>/<quality>.<ext>`. URLs have the form
//!   `<base>/<token>/<expires>/<seokey>/<file>` where
//!   `token = base64url(md5("<expires>/<seokey> <secret>"))`, which nginx's
//!   `secure_link` module verifies. Because the token covers the whole track
//!   directory, relative HLS segment URLs inherit it.
//!
//! The availability of a file (not the URL) is cached for a few minutes.

use std::{sync::Arc, time::Duration};

use base64::{Engine, engine::general_purpose::URL_SAFE_NO_PAD};
use chrono::{TimeZone, Utc};
use md5::{Digest, Md5};
use url::Url;

use crate::{
    cache::{
        Cache,
        keys::{self, ttl},
    },
    config::{PlaybackConfig, PlaybackMode},
    models::{
        music::Song,
        playback::{PlaybackAvailability, PlaybackResolution, PlaybackSource, Quality, StreamFormat},
    },
    utils::unix_now,
};

#[derive(Clone)]
pub enum PlaybackProvider {
    Disabled,
    SecureLink(Arc<SecureLinkProvider>),
}

pub struct SecureLinkProvider {
    public_base: Url,
    probe_base: Option<Url>,
    secret: String,
    ttl: Duration,
    entry_template: String,
    format: StreamFormat,
    /// Configured qualities, lowest first.
    qualities: Vec<Quality>,
    http: reqwest::Client,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Probe {
    Available,
    Missing,
    Unreachable,
}

impl PlaybackProvider {
    pub fn from_config(config: &PlaybackConfig) -> anyhow::Result<Self> {
        match config.mode {
            PlaybackMode::Disabled => Ok(Self::Disabled),
            PlaybackMode::SecureLink => {
                let mut qualities = config.qualities.clone();
                qualities.sort();
                qualities.dedup();
                let http = reqwest::Client::builder()
                    .timeout(Duration::from_secs(3))
                    .connect_timeout(Duration::from_secs(2))
                    .redirect(reqwest::redirect::Policy::none())
                    .build()?;
                Ok(Self::SecureLink(Arc::new(SecureLinkProvider {
                    public_base: config
                        .media_base_url
                        .clone()
                        .ok_or_else(|| anyhow::anyhow!("media base URL missing"))?,
                    probe_base: config.media_probe_url.clone(),
                    secret: config.signing_secret.clone().ok_or_else(|| anyhow::anyhow!("signing secret missing"))?,
                    ttl: config.url_ttl,
                    entry_template: config.entry_template.clone(),
                    format: config.format,
                    qualities,
                    http,
                })))
            }
        }
    }

    pub fn name(&self) -> &'static str {
        match self {
            Self::Disabled => "disabled",
            Self::SecureLink(_) => "secure_link",
        }
    }

    /// Availability only (no URL), used by song details.
    pub async fn availability(&self, cache: &Cache, song: &Song) -> PlaybackAvailability {
        self.resolve(cache, song, Quality::Auto).await.availability
    }

    /// Resolves an authorized source for `song`, preferring `requested`
    /// quality and falling back to the closest available one.
    pub async fn resolve(&self, cache: &Cache, song: &Song, requested: Quality) -> PlaybackResolution {
        match self {
            Self::Disabled => PlaybackResolution {
                availability: PlaybackAvailability::unavailable(
                    "playback_disabled",
                    "No authorized playback source is configured for this server",
                ),
                source: None,
            },
            Self::SecureLink(provider) => provider.resolve(cache, &song.seokey, requested).await,
        }
    }
}

impl SecureLinkProvider {
    /// `base64url(md5("<expires>/<seokey> <secret>"))`, as verified by nginx
    /// `secure_link_md5 "$expires/$track $secret"`.
    pub fn token(secret: &str, seokey: &str, expires: i64) -> String {
        let mut hasher = Md5::new();
        hasher.update(format!("{expires}/{seokey} {secret}").as_bytes());
        URL_SAFE_NO_PAD.encode(hasher.finalize())
    }

    fn file_name(&self, quality: Quality) -> String {
        self.entry_template.replace("{quality}", quality.as_str())
    }

    fn signed_url(&self, base: &Url, seokey: &str, quality: Quality, expires: i64) -> Option<Url> {
        let token = Self::token(&self.secret, seokey, expires);
        base.join(&format!("{token}/{expires}/{seokey}/{}", self.file_name(quality))).ok()
    }

    /// Preference order: requested quality, then lower ones (descending), then
    /// higher ones (ascending). `Auto` prefers the highest configured quality.
    fn preference(&self, requested: Quality) -> Vec<Quality> {
        let target = if requested == Quality::Auto {
            self.qualities.last().copied().unwrap_or(Quality::Medium)
        } else {
            requested
        };
        let mut lower: Vec<Quality> = self.qualities.iter().copied().filter(|q| *q <= target).collect();
        lower.reverse();
        let higher = self.qualities.iter().copied().filter(|q| *q > target);
        lower.into_iter().chain(higher).collect()
    }

    async fn probe(&self, cache: &Cache, seokey: &str, quality: Quality) -> Probe {
        let key = keys::media_availability(seokey, quality.as_str());
        match cache.get_raw(&key).await.as_deref() {
            Some("1") => return Probe::Available,
            Some("0") => return Probe::Missing,
            _ => {}
        }
        let base = self.probe_base.as_ref().unwrap_or(&self.public_base);
        let expires = unix_now() + 60;
        let Some(url) = self.signed_url(base, seokey, quality, expires) else {
            return Probe::Missing;
        };
        match self.http.head(url).send().await {
            Ok(response) if response.status().is_success() => {
                cache.set_raw(&key, "1", ttl::MEDIA_AVAILABILITY).await;
                Probe::Available
            }
            Ok(response) if matches!(response.status().as_u16(), 404 | 410) => {
                cache.set_raw(&key, "0", ttl::MEDIA_AVAILABILITY).await;
                Probe::Missing
            }
            Ok(response) => {
                tracing::warn!(seokey, status = response.status().as_u16(), "media origin rejected probe");
                Probe::Unreachable
            }
            Err(error) => {
                tracing::warn!(seokey, %error, "media origin unreachable");
                Probe::Unreachable
            }
        }
    }

    async fn resolve(&self, cache: &Cache, seokey: &str, requested: Quality) -> PlaybackResolution {
        let mut available = Vec::new();
        let mut unreachable = false;
        for quality in &self.qualities {
            match self.probe(cache, seokey, *quality).await {
                Probe::Available => available.push(*quality),
                Probe::Missing => {}
                Probe::Unreachable => unreachable = true,
            }
        }
        let Some(chosen) = self.preference(requested).into_iter().find(|q| available.contains(q)) else {
            let availability = if unreachable {
                PlaybackAvailability::unavailable("media_origin_unavailable", "The media server could not be reached")
            } else {
                PlaybackAvailability::unavailable(
                    "not_licensed",
                    "This song is not available for playback on this server",
                )
            };
            return PlaybackResolution { availability, source: None };
        };
        let expires = unix_now() + self.ttl.as_secs() as i64;
        let Some(url) = self.signed_url(&self.public_base, seokey, chosen, expires) else {
            tracing::error!(seokey, "failed to build media URL");
            return PlaybackResolution {
                availability: PlaybackAvailability::unavailable("media_origin_unavailable", "Invalid media URL"),
                source: None,
            };
        };
        let source = PlaybackSource {
            mime_type: self.format.mime_type(url.path()).to_owned(),
            url: url.to_string(),
            format: self.format,
            quality: chosen,
            expires_at: Utc.timestamp_opt(expires, 0).single().unwrap_or_else(Utc::now),
            provider: "secure_link".into(),
        };
        PlaybackResolution {
            availability: PlaybackAvailability { available: true, reason: None, message: None, qualities: available },
            source: Some(source),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn provider(qualities: Vec<Quality>) -> SecureLinkProvider {
        SecureLinkProvider {
            public_base: Url::parse("https://music.example.com/media/").unwrap(),
            probe_base: None,
            secret: "s3cret-signing-key".into(),
            ttl: Duration::from_secs(300),
            entry_template: "{quality}.m3u8".into(),
            format: StreamFormat::Hls,
            qualities,
            http: reqwest::Client::new(),
        }
    }

    #[test]
    fn token_matches_nginx_secure_link() {
        // python: base64.urlsafe_b64encode(md5(b"1800000000/tyler-herro s3cret-signing-key").digest()).rstrip(b"=")
        assert_eq!(
            SecureLinkProvider::token("s3cret-signing-key", "tyler-herro", 1_800_000_000),
            "dm7NTzcqeF-0auDH4mQ8lQ"
        );
    }

    #[test]
    fn signed_url_layout() {
        let p = provider(vec![Quality::Low, Quality::High]);
        let url = p.signed_url(&p.public_base, "tyler-herro", Quality::High, 1_800_000_000).unwrap();
        assert_eq!(
            url.as_str(),
            "https://music.example.com/media/dm7NTzcqeF-0auDH4mQ8lQ/1800000000/tyler-herro/high.m3u8"
        );
    }

    #[test]
    fn quality_preference() {
        let p = provider(vec![Quality::Low, Quality::Medium, Quality::High]);
        assert_eq!(p.preference(Quality::Auto), vec![Quality::High, Quality::Medium, Quality::Low]);
        assert_eq!(p.preference(Quality::Medium), vec![Quality::Medium, Quality::Low, Quality::High]);
        assert_eq!(p.preference(Quality::VeryHigh), vec![Quality::High, Quality::Medium, Quality::Low]);
        assert_eq!(p.preference(Quality::Low), vec![Quality::Low, Quality::Medium, Quality::High]);
    }

    #[tokio::test]
    async fn disabled_provider_reports_reason() {
        let cache = Cache::memory("t");
        let song: Song = serde_json::from_value(serde_json::json!({
            "seokey": "x-song", "track_id": null, "title": "X", "artist_names": "", "artists": [], "album": null,
            "duration_seconds": null, "genres": [], "language": null, "label": null, "release_date": null,
            "is_explicit": false, "play_count": null, "favorite_count": null,
            "artwork": {"small": null, "medium": null, "large": null}, "artist_image": null, "provider_url": null
        }))
        .unwrap();
        let resolution = PlaybackProvider::Disabled.resolve(&cache, &song, Quality::High).await;
        assert!(!resolution.availability.available);
        assert_eq!(resolution.availability.reason.as_deref(), Some("playback_disabled"));
        assert!(resolution.source.is_none());
    }
}
