use serde::{Deserialize, Serialize};
use utoipa::ToSchema;
use uuid::Uuid;

use super::user::{Platform, UserDto};
use crate::{
    error::{AppError, AppResult},
    utils::validation::{Validate, optional_text},
};

/// Longest ID token accepted (Firebase tokens are about 1 KB).
const MAX_ID_TOKEN_LEN: usize = 8 * 1024;

fn validate_id_token(token: &mut String) -> AppResult<()> {
    *token = token.trim().to_owned();
    if token.is_empty() {
        return Err(AppError::field("id_token", "is required"));
    }
    if token.len() > MAX_ID_TOKEN_LEN || token.split('.').count() != 3 {
        return Err(AppError::field("id_token", "is not a Firebase ID token"));
    }
    Ok(())
}

/// `POST /auth/google`: the Firebase ID token the client obtained by signing in
/// with Google. The same call signs in existing users and creates new ones.
#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct GoogleSignInRequest {
    /// Firebase Authentication ID token (`User.getIdToken()`).
    pub id_token: String,
    /// `web` receives the refresh token as an HttpOnly cookie; other platforms
    /// receive it in the response body.
    #[serde(default)]
    pub platform: Platform,
    #[schema(example = "Pixel 9")]
    pub device_name: Option<String>,
}

impl Validate for GoogleSignInRequest {
    fn validate(&mut self) -> AppResult<()> {
        validate_id_token(&mut self.id_token)?;
        self.device_name = optional_text("device_name", self.device_name.take(), 100)?;
        Ok(())
    }
}

/// `DELETE /users/me`: a fresh Firebase ID token proves the account owner
/// signed in again just now (a stolen access token alone cannot delete).
#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct DeleteAccountRequest {
    pub id_token: String,
}

impl Validate for DeleteAccountRequest {
    fn validate(&mut self) -> AppResult<()> {
        validate_id_token(&mut self.id_token)
    }
}

/// Body for `/auth/refresh` and `/auth/logout`. Browser clients omit it and rely
/// on the HttpOnly cookie plus the `X-CSRF-Token` header.
#[derive(Debug, Clone, Default, Deserialize, ToSchema)]
pub struct RefreshRequest {
    pub refresh_token: Option<String>,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct AuthResponse {
    pub user: UserDto,
    /// True when this sign-in created the account (show onboarding).
    pub is_new_user: bool,
    pub access_token: String,
    #[schema(example = "Bearer")]
    pub token_type: String,
    /// Access token lifetime in seconds.
    pub expires_in: u64,
    /// Present for non-browser clients only. Browsers get an HttpOnly cookie.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub refresh_token: Option<String>,
    pub refresh_expires_in: u64,
    /// Double-submit CSRF token for browser clients (also set as a readable cookie).
    #[serde(skip_serializing_if = "Option::is_none")]
    pub csrf_token: Option<String>,
    pub device_id: Uuid,
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct TokenResponse {
    pub access_token: String,
    pub token_type: String,
    pub expires_in: u64,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub refresh_token: Option<String>,
    pub refresh_expires_in: u64,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub csrf_token: Option<String>,
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sign_in_request_is_normalised() {
        let mut req = GoogleSignInRequest {
            id_token: "  a.b.c ".into(),
            platform: Platform::Android,
            device_name: Some("  ".into()),
        };
        req.validate().unwrap();
        assert_eq!(req.id_token, "a.b.c");
        assert_eq!(req.device_name, None);
    }

    #[test]
    fn rejects_values_that_are_not_tokens() {
        for token in ["", "   ", "abc", "a.b", "a.b.c.d"] {
            let mut req = GoogleSignInRequest { id_token: token.into(), platform: Platform::Web, device_name: None };
            assert!(req.validate().is_err(), "{token:?}");
        }
        let mut long = DeleteAccountRequest { id_token: format!("{}.b.c", "a".repeat(MAX_ID_TOKEN_LEN)) };
        assert!(long.validate().is_err());
    }
}
