use std::sync::Arc;

use sqlx::PgPool;

use crate::{
    auth::{FirebaseVerifier, JwtKeys},
    cache::Cache,
    config::Config,
    services::{
        catalog::CatalogService, gaana::GaanaClient, playback_source::PlaybackProvider, recommendations::SignalQueue,
    },
};

/// Shared application state. Cloning is cheap (everything is reference counted).
#[derive(Clone)]
pub struct AppState {
    pub config: Arc<Config>,
    pub db: PgPool,
    pub cache: Cache,
    pub jwt: Arc<JwtKeys>,
    pub gaana: Arc<GaanaClient>,
    pub catalog: CatalogService,
    pub playback: PlaybackProvider,
    /// Verifies Firebase (Google sign-in) ID tokens against Google's public keys.
    pub firebase: Arc<FirebaseVerifier>,
    /// Listening signals, applied to taste profiles off the request path.
    pub signals: SignalQueue,
}

impl AppState {
    /// Must be called inside a Tokio runtime (it starts the signal workers).
    pub fn new(config: Config, db: PgPool, cache: Cache) -> anyhow::Result<Self> {
        let gaana = Arc::new(GaanaClient::new(&config.gaana)?);
        let catalog = CatalogService::new(gaana.clone(), cache.clone(), config.gaana.hydrate_concurrency);
        let playback = PlaybackProvider::from_config(&config.playback)?;
        let firebase = Arc::new(FirebaseVerifier::new(&config.firebase)?);
        let signals = SignalQueue::start(db.clone(), catalog.clone(), config.recommendations.signal_workers);
        Ok(Self {
            jwt: Arc::new(JwtKeys::new(&config.auth)),
            config: Arc::new(config),
            db,
            cache,
            gaana,
            catalog,
            playback,
            firebase,
            signals,
        })
    }
}
