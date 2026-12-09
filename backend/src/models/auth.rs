use serde::{Deserialize, Serialize};
use utoipa::ToSchema;
use uuid::Uuid;

use super::user::{Platform, UserDto};
use crate::{
    error::{AppError, AppResult},
    utils::validation::{Validate, optional_text, validate_email, validate_password, validate_username},
};

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct RegisterRequest {
    #[schema(example = "listener@example.com")]
    pub email: String,
    #[schema(example = "listener")]
    pub username: String,
    #[schema(example = "correct horse 42", format = Password)]
    pub password: String,
    /// `web` receives the refresh token as an HttpOnly cookie; other platforms
    /// receive it in the response body.
    #[serde(default)]
    pub platform: Platform,
    #[schema(example = "Pixel 9")]
    pub device_name: Option<String>,
}

impl Validate for RegisterRequest {
    fn validate(&mut self) -> AppResult<()> {
        self.email = validate_email(&self.email).map_err(|e| AppError::field("email", e))?;
        self.username = validate_username(&self.username).map_err(|e| AppError::field("username", e))?;
        validate_password(&self.password).map_err(|e| AppError::field("password", e))?;
        self.device_name = optional_text("device_name", self.device_name.take(), 100)?;
        Ok(())
    }
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct LoginRequest {
    #[schema(example = "listener@example.com")]
    pub email: String,
    #[schema(format = Password)]
    pub password: String,
    #[serde(default)]
    pub platform: Platform,
    pub device_name: Option<String>,
}

impl Validate for LoginRequest {
    fn validate(&mut self) -> AppResult<()> {
        self.email = validate_email(&self.email).map_err(|e| AppError::field("email", e))?;
        if self.password.is_empty() || self.password.len() > 1024 {
            return Err(AppError::field("password", "is required"));
        }
        self.device_name = optional_text("device_name", self.device_name.take(), 100)?;
        Ok(())
    }
}

/// Body for `/auth/refresh` and `/auth/logout`. Browser clients omit it and rely
/// on the HttpOnly cookie plus the `X-CSRF-Token` header.
#[derive(Debug, Clone, Default, Deserialize, ToSchema)]
pub struct RefreshRequest {
    pub refresh_token: Option<String>,
}

#[derive(Debug, Clone, Deserialize, ToSchema)]
pub struct ChangePasswordRequest {
    #[schema(format = Password)]
    pub current_password: String,
    #[schema(format = Password)]
    pub new_password: String,
}

impl Validate for ChangePasswordRequest {
    fn validate(&mut self) -> AppResult<()> {
        if self.current_password.is_empty() || self.current_password.len() > 1024 {
            return Err(AppError::field("current_password", "is required"));
        }
        validate_password(&self.new_password).map_err(|e| AppError::field("new_password", e))?;
        if self.current_password == self.new_password {
            return Err(AppError::field("new_password", "must differ from the current password"));
        }
        Ok(())
    }
}

#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct AuthResponse {
    pub user: UserDto,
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
    fn register_normalises_email() {
        let mut req = RegisterRequest {
            email: " Fan@Example.com".into(),
            username: "fan_1".into(),
            password: "password123".into(),
            platform: Platform::Web,
            device_name: Some("  ".into()),
        };
        req.validate().unwrap();
        assert_eq!(req.email, "fan@example.com");
        assert_eq!(req.device_name, None);
    }

    #[test]
    fn register_rejects_weak_password() {
        let mut req = RegisterRequest {
            email: "fan@example.com".into(),
            username: "fan_1".into(),
            password: "password".into(),
            platform: Platform::Android,
            device_name: None,
        };
        assert!(req.validate().is_err());
    }

    #[test]
    fn change_password_requires_new_value() {
        let mut req = ChangePasswordRequest { current_password: "same1234".into(), new_password: "same1234".into() };
        assert!(req.validate().is_err());
    }
}
