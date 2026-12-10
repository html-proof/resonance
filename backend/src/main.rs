use std::net::SocketAddr;

use anyhow::Context;
use resonance_api::{
    AppState, Config, MIGRATOR, build_router,
    cache::Cache,
    config::LogFormat,
    services::{
        auth::spawn_token_cleanup,
        catalog_sync::{CatalogSyncConfig, SyncOutcome, run_once, spawn_catalog_sync},
        gaana::spawn_health_monitor,
        recommendations::collaborative,
    },
};
use sqlx::postgres::PgPoolOptions;
use tokio::net::TcpListener;
use tracing_subscriber::{EnvFilter, layer::SubscriberExt, util::SubscriberInitExt};

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    // `resonance-api healthcheck` probes the local liveness endpoint, so the
    // container image does not need curl. Exit code 0 = healthy.
    let command = std::env::args().nth(1);
    if command.as_deref() == Some("healthcheck") {
        return healthcheck().await;
    }
    // `resonance-api catalog-sync` runs one catalogue sync and exits, e.g. to
    // fill the catalogue right after a deploy or from an external scheduler.
    let sync_once = match command.as_deref() {
        None => false,
        Some("catalog-sync") => true,
        Some(other) => anyhow::bail!("unknown command '{other}' (expected healthcheck or catalog-sync)"),
    };

    // A missing .env file is normal in containers; any other problem is reported.
    if let Err(error) = dotenvy::dotenv()
        && !error.not_found()
    {
        eprintln!("failed to load .env: {error}");
    }

    let config = Config::from_env().context("invalid configuration")?;
    init_tracing(config.log_format);
    tracing::info!(config = ?config, "starting resonance-api");

    let db = PgPoolOptions::new()
        .max_connections(config.database_max_connections)
        .acquire_timeout(std::time::Duration::from_secs(5))
        .connect(&config.database_url)
        .await
        .context("failed to connect to PostgreSQL")?;
    MIGRATOR.run(&db).await.context("failed to run database migrations")?;
    tracing::info!("database migrations applied");

    let cache = Cache::connect(config.redis_url.as_deref(), config.redis_required, &config.cache_prefix)
        .await
        .context("failed to initialise cache")?;
    tracing::info!(backend = cache.backend_name(), "cache ready");

    let addr: SocketAddr =
        format!("{}:{}", config.host, config.port).parse().context("HOST/PORT do not form a valid socket address")?;
    let health_interval = config.gaana.health_check_interval;
    let sync_config =
        CatalogSyncConfig::from_env(&config.default_language).context("invalid catalogue sync configuration")?;

    let state = AppState::new(config, db, cache)?;
    tracing::info!(playback = state.playback.name(), "playback provider configured");
    if sync_once {
        return match run_once(&state, &sync_config).await? {
            SyncOutcome::Skipped => {
                tracing::warn!("another catalogue sync holds the lock; nothing to do");
                Ok(())
            }
            SyncOutcome::Completed { run_id, status, stats, errors } => {
                tracing::info!(run_id, status, ?stats, errors = errors.len(), "catalogue sync done");
                anyhow::ensure!(status != "failed", "catalogue sync run {run_id} failed: {}", errors.join("; "));
                Ok(())
            }
        };
    }
    if state.firebase.is_configured() {
        tracing::info!("Google sign-in (Firebase) enabled");
    } else {
        tracing::warn!("FIREBASE_PROJECT_ID is not set: Google sign-in is disabled");
    }
    let monitor = spawn_health_monitor(state.gaana.clone(), health_interval);
    let cleanup = spawn_token_cleanup(state.clone());
    let maintenance = collaborative::spawn(state.clone());
    let catalog_sync = sync_config.enabled.then(|| spawn_catalog_sync(state.clone(), sync_config));
    let signals = state.signals.clone();

    let app = build_router(state);
    let listener = TcpListener::bind(addr).await.with_context(|| format!("failed to bind {addr}"))?;
    tracing::info!(%addr, "listening");

    axum::serve(listener, app.into_make_service_with_connect_info::<SocketAddr>())
        .with_graceful_shutdown(shutdown_signal())
        .await
        .context("server error")?;

    monitor.abort();
    cleanup.abort();
    maintenance.abort();
    if let Some(catalog_sync) = catalog_sync {
        catalog_sync.abort();
    }
    // Apply listening signals that are still queued.
    if tokio::time::timeout(std::time::Duration::from_secs(5), signals.flush()).await.is_err() {
        tracing::warn!("timed out applying queued listening signals");
    }
    tracing::info!("shut down cleanly");
    Ok(())
}

async fn healthcheck() -> anyhow::Result<()> {
    let port = std::env::var("PORT").ok().and_then(|p| p.parse::<u16>().ok()).unwrap_or(8080);
    let response = reqwest::Client::builder()
        .timeout(std::time::Duration::from_secs(4))
        .build()?
        .get(format!("http://127.0.0.1:{port}/health"))
        .send()
        .await
        .context("health endpoint unreachable")?;
    anyhow::ensure!(response.status().is_success(), "health endpoint returned {}", response.status());
    Ok(())
}

fn init_tracing(format: LogFormat) {
    let filter = EnvFilter::try_from_default_env()
        .unwrap_or_else(|_| EnvFilter::new("info,resonance_api=info,tower_http=info,sqlx=warn"));
    let registry = tracing_subscriber::registry().with(filter);
    match format {
        LogFormat::Json => registry.with(tracing_subscriber::fmt::layer().json().flatten_event(true)).init(),
        LogFormat::Pretty => registry.with(tracing_subscriber::fmt::layer()).init(),
    }
}

async fn shutdown_signal() {
    let ctrl_c = async {
        if let Err(error) = tokio::signal::ctrl_c().await {
            tracing::error!(%error, "failed to listen for ctrl-c");
            std::future::pending::<()>().await;
        }
    };
    #[cfg(unix)]
    let terminate = async {
        match tokio::signal::unix::signal(tokio::signal::unix::SignalKind::terminate()) {
            Ok(mut signal) => {
                signal.recv().await;
            }
            Err(error) => {
                tracing::error!(%error, "failed to listen for SIGTERM");
                std::future::pending::<()>().await;
            }
        }
    };
    #[cfg(not(unix))]
    let terminate = std::future::pending::<()>();
    tokio::select! {
        () = ctrl_c => {},
        () = terminate => {},
    }
    tracing::info!("shutdown signal received");
}
