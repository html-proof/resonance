//! Argon2id password hashing (OWASP parameters: m=19 MiB, t=2, p=1).
//! Hashing runs on the blocking thread pool so it never stalls the runtime.

use std::sync::LazyLock;

use anyhow::Context;
use argon2::{
    Argon2,
    password_hash::{PasswordHash, PasswordHasher, PasswordVerifier, SaltString, rand_core::OsRng},
};

use crate::error::{AppError, AppResult};

/// Hash of a random password used to equalise timing when the user does not exist.
static DUMMY_HASH: LazyLock<String> = LazyLock::new(|| {
    let salt = SaltString::generate(&mut OsRng);
    Argon2::default().hash_password(b"resonance-timing-equaliser", &salt).map(|h| h.to_string()).unwrap_or_default()
});

pub async fn hash_password(password: String) -> AppResult<String> {
    tokio::task::spawn_blocking(move || {
        let salt = SaltString::generate(&mut OsRng);
        Argon2::default()
            .hash_password(password.as_bytes(), &salt)
            .map(|hash| hash.to_string())
            .map_err(|e| anyhow::anyhow!("password hashing failed: {e}"))
    })
    .await
    .context("password hashing task panicked")?
    .map_err(AppError::Internal)
}

/// Verifies `password` against a PHC string. `None` runs against a dummy hash
/// and always returns false (prevents user enumeration by timing).
pub async fn verify_password(password: String, hash: Option<String>) -> AppResult<bool> {
    tokio::task::spawn_blocking(move || {
        let known_user = hash.is_some();
        let hash = hash.unwrap_or_else(|| DUMMY_HASH.clone());
        let parsed = PasswordHash::new(&hash).map_err(|e| anyhow::anyhow!("stored password hash is invalid: {e}"))?;
        let matches = Argon2::default().verify_password(password.as_bytes(), &parsed).is_ok();
        Ok::<_, anyhow::Error>(known_user && matches)
    })
    .await
    .context("password verification task panicked")?
    .map_err(AppError::Internal)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn hash_and_verify() {
        let hash = hash_password("hunter22-password".into()).await.unwrap();
        assert!(hash.starts_with("$argon2id$"));
        assert!(verify_password("hunter22-password".into(), Some(hash.clone())).await.unwrap());
        assert!(!verify_password("wrong-password1".into(), Some(hash)).await.unwrap());
    }

    #[tokio::test]
    async fn unknown_user_never_verifies() {
        assert!(!verify_password("resonance-timing-equaliser".into(), None).await.unwrap());
    }

    #[tokio::test]
    async fn salts_differ() {
        let a = hash_password("same-password1".into()).await.unwrap();
        let b = hash_password("same-password1".into()).await.unwrap();
        assert_ne!(a, b);
    }
}
