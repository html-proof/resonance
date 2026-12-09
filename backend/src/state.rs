use std::sync::Arc;

use sqlx::PgPool;

use crate::{
    auth::JwtKeys,
    cache::Cache,
    config::Config,
    services::{catalog::CatalogService, gaana::GaanaClient, playback_source::PlaybackProvider},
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
}

impl AppState {
    pub fn new(config: Config, db: PgPool, cache: Cache) -> anyhow::Result<Self> {
        let gaana = Arc::new(GaanaClient::new(&config.gaana)?);
        let catalog = CatalogService::new(gaana.clone(), cache.clone(), config.gaana.hydrate_concurrency);
        let playback = PlaybackProvider::from_config(&config.playback)?;
        Ok(Self {
            jwt: Arc::new(JwtKeys::new(&config.auth)),
            config: Arc::new(config),
            db,
            cache,
            gaana,
            catalog,
            playback,
        })
    }
}
