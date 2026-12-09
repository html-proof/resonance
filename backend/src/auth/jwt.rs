//! HS256 access tokens.
//!
//! Claims: `sub` (user id), `sid` (sign-in session = refresh token family),
//! `did` (device id), `jti`, `iat`, `exp`, `iss`, `aud`, `typ = "access"`.

use chrono::{DateTime, TimeZone, Utc};
use jsonwebtoken::{Algorithm, DecodingKey, EncodingKey, Header, Validation, decode, encode, errors::ErrorKind};
use serde::{Deserialize, Serialize};
use uuid::Uuid;

use crate::{
    config::AuthConfig,
    error::{AppError, AppResult},
};

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct AccessClaims {
    pub sub: Uuid,
    pub sid: Uuid,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub did: Option<Uuid>,
    pub jti: Uuid,
    pub iat: i64,
    pub exp: i64,
    pub iss: String,
    pub aud: String,
    pub typ: String,
}

pub struct JwtKeys {
    encoding: EncodingKey,
    decoding: DecodingKey,
    validation: Validation,
    issuer: String,
    audience: String,
    ttl_secs: i64,
}

pub struct IssuedToken {
    pub token: String,
    pub expires_at: DateTime<Utc>,
    pub expires_in: u64,
}

impl JwtKeys {
    pub fn new(config: &AuthConfig) -> Self {
        let mut validation = Validation::new(Algorithm::HS256);
        validation.set_issuer(&[config.jwt_issuer.as_str()]);
        validation.set_audience(&[config.jwt_audience.as_str()]);
        validation.set_required_spec_claims(&["exp", "sub", "iss", "aud"]);
        validation.leeway = 5;
        Self {
            encoding: EncodingKey::from_secret(config.jwt_secret.as_bytes()),
            decoding: DecodingKey::from_secret(config.jwt_secret.as_bytes()),
            validation,
            issuer: config.jwt_issuer.clone(),
            audience: config.jwt_audience.clone(),
            ttl_secs: config.access_token_ttl.as_secs() as i64,
        }
    }

    pub fn issue(&self, user_id: Uuid, session_id: Uuid, device_id: Option<Uuid>) -> AppResult<IssuedToken> {
        let now = Utc::now().timestamp();
        let exp = now + self.ttl_secs;
        let claims = AccessClaims {
            sub: user_id,
            sid: session_id,
            did: device_id,
            jti: Uuid::new_v4(),
            iat: now,
            exp,
            iss: self.issuer.clone(),
            aud: self.audience.clone(),
            typ: "access".into(),
        };
        let token = encode(&Header::new(Algorithm::HS256), &claims, &self.encoding)
            .map_err(|e| AppError::Internal(anyhow::anyhow!("failed to sign access token: {e}")))?;
        Ok(IssuedToken {
            token,
            expires_at: Utc.timestamp_opt(exp, 0).single().unwrap_or_else(Utc::now),
            expires_in: self.ttl_secs as u64,
        })
    }

    pub fn verify(&self, token: &str) -> AppResult<AccessClaims> {
        let data = decode::<AccessClaims>(token, &self.decoding, &self.validation).map_err(|e| match e.kind() {
            ErrorKind::ExpiredSignature => AppError::Unauthorized("Access token has expired".into()),
            _ => AppError::Unauthorized("Invalid access token".into()),
        })?;
        if data.claims.typ != "access" {
            return Err(AppError::Unauthorized("Invalid access token".into()));
        }
        Ok(data.claims)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::time::Duration;

    fn config(secret: &str) -> AuthConfig {
        AuthConfig {
            jwt_secret: secret.into(),
            jwt_issuer: "resonance-api".into(),
            jwt_audience: "resonance-clients".into(),
            access_token_ttl: Duration::from_secs(900),
            refresh_token_ttl: Duration::from_secs(86400),
            cookie_secure: false,
            cookie_domain: None,
        }
    }

    #[test]
    fn round_trip() {
        let keys = JwtKeys::new(&config("a-very-long-secret-value-for-testing-only"));
        let (user, sid, did) = (Uuid::new_v4(), Uuid::new_v4(), Some(Uuid::new_v4()));
        let issued = keys.issue(user, sid, did).unwrap();
        let claims = keys.verify(&issued.token).unwrap();
        assert_eq!((claims.sub, claims.sid, claims.did), (user, sid, did));
        assert_eq!(issued.expires_in, 900);
    }

    #[test]
    fn rejects_other_secret_and_garbage() {
        let a = JwtKeys::new(&config("a-very-long-secret-value-for-testing-only"));
        let b = JwtKeys::new(&config("another-very-long-secret-value-for-tests"));
        let token = a.issue(Uuid::new_v4(), Uuid::new_v4(), None).unwrap().token;
        assert!(b.verify(&token).is_err());
        assert!(a.verify("not.a.jwt").is_err());
    }

    #[test]
    fn rejects_expired_tokens() {
        let keys = JwtKeys::new(&config("a-very-long-secret-value-for-testing-only"));
        let claims = AccessClaims {
            sub: Uuid::new_v4(),
            sid: Uuid::new_v4(),
            did: None,
            jti: Uuid::new_v4(),
            iat: 1,
            exp: 2,
            iss: "resonance-api".into(),
            aud: "resonance-clients".into(),
            typ: "access".into(),
        };
        let token = encode(&Header::new(Algorithm::HS256), &claims, &keys.encoding).unwrap();
        let err = keys.verify(&token).unwrap_err();
        assert!(err.to_string().contains("expired"));
    }

    #[test]
    fn rejects_wrong_audience() {
        let keys = JwtKeys::new(&config("a-very-long-secret-value-for-testing-only"));
        let mut other = config("a-very-long-secret-value-for-testing-only");
        other.jwt_audience = "someone-else".into();
        let token = JwtKeys::new(&other).issue(Uuid::new_v4(), Uuid::new_v4(), None).unwrap().token;
        assert!(keys.verify(&token).is_err());
    }
}
