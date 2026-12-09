//! Cache abstraction backed by Redis, with an in-process fallback.
//!
//! * `REDIS_URL` set and reachable → Redis (shared between API replicas).
//! * `REDIS_URL` unset, or unreachable with `REDIS_REQUIRED=false` → a bounded
//!   in-memory TTL map. This keeps local development working without Redis; it
//!   is per-process, so rate limits and caches are not shared between replicas.
//!
//! Cache failures never fail a request: reads degrade to a miss and writes are
//! skipped, and every failure is logged.

pub mod keys;

use std::{
    collections::HashMap,
    sync::{Arc, Mutex},
    time::{Duration, Instant},
};

use redis::{AsyncCommands, aio::ConnectionManager};
use serde::{Serialize, de::DeserializeOwned};

const MEMORY_MAX_ENTRIES: usize = 50_000;

#[derive(Clone)]
pub struct Cache {
    backend: Backend,
    prefix: Arc<str>,
}

#[derive(Clone)]
// `ConnectionManager` is large but there is a single long-lived `Cache`
// (clones share the manager's internal Arc), so boxing buys nothing.
#[allow(clippy::large_enum_variant)]
enum Backend {
    Redis(ConnectionManager),
    Memory(Arc<MemoryStore>),
}

impl Cache {
    /// Connects to Redis when a URL is given, falling back to memory if allowed.
    pub async fn connect(redis_url: Option<&str>, required: bool, prefix: &str) -> anyhow::Result<Self> {
        let Some(url) = redis_url else {
            tracing::warn!("REDIS_URL not set; using in-memory cache (single instance only)");
            return Ok(Self::memory(prefix));
        };
        let attempt = async {
            let client = redis::Client::open(url)?;
            let mut manager = tokio::time::timeout(Duration::from_secs(5), client.get_connection_manager())
                .await
                .map_err(|_| redis::RedisError::from((redis::ErrorKind::IoError, "connection timed out")))??;
            redis::cmd("PING").query_async::<String>(&mut manager).await?;
            Ok::<_, redis::RedisError>(manager)
        };
        match attempt.await {
            Ok(manager) => {
                tracing::info!("connected to Redis");
                Ok(Self { backend: Backend::Redis(manager), prefix: prefix.into() })
            }
            Err(error) if !required => {
                tracing::warn!(%error, "Redis unavailable; falling back to in-memory cache");
                Ok(Self::memory(prefix))
            }
            Err(error) => Err(anyhow::anyhow!("failed to connect to Redis: {error}")),
        }
    }

    pub fn memory(prefix: &str) -> Self {
        Self { backend: Backend::Memory(Arc::new(MemoryStore::default())), prefix: prefix.into() }
    }

    pub fn backend_name(&self) -> &'static str {
        match self.backend {
            Backend::Redis(_) => "redis",
            Backend::Memory(_) => "memory",
        }
    }

    fn key(&self, key: &str) -> String {
        format!("{}:{key}", self.prefix)
    }

    pub async fn ping(&self) -> bool {
        match &self.backend {
            Backend::Redis(manager) => {
                let mut conn = manager.clone();
                match redis::cmd("PING").query_async::<String>(&mut conn).await {
                    Ok(_) => true,
                    Err(error) => {
                        tracing::warn!(%error, "Redis ping failed");
                        false
                    }
                }
            }
            Backend::Memory(_) => true,
        }
    }

    pub async fn get_raw(&self, key: &str) -> Option<String> {
        let key = self.key(key);
        match &self.backend {
            Backend::Redis(manager) => {
                let mut conn = manager.clone();
                match conn.get::<_, Option<String>>(&key).await {
                    Ok(value) => value,
                    Err(error) => {
                        tracing::warn!(%error, key, "cache read failed");
                        None
                    }
                }
            }
            Backend::Memory(store) => store.get(&key),
        }
    }

    pub async fn get_many_raw(&self, keys: &[String]) -> Vec<Option<String>> {
        if keys.is_empty() {
            return Vec::new();
        }
        let full: Vec<String> = keys.iter().map(|k| self.key(k)).collect();
        match &self.backend {
            Backend::Redis(manager) => {
                let mut conn = manager.clone();
                match redis::cmd("MGET").arg(&full).query_async::<Vec<Option<String>>>(&mut conn).await {
                    Ok(values) if values.len() == full.len() => values,
                    Ok(_) => vec![None; full.len()],
                    Err(error) => {
                        tracing::warn!(%error, "cache multi-read failed");
                        vec![None; full.len()]
                    }
                }
            }
            Backend::Memory(store) => full.iter().map(|k| store.get(k)).collect(),
        }
    }

    pub async fn set_raw(&self, key: &str, value: &str, ttl: Duration) {
        let key = self.key(key);
        let seconds = ttl.as_secs().max(1);
        match &self.backend {
            Backend::Redis(manager) => {
                let mut conn = manager.clone();
                if let Err(error) = conn.set_ex::<_, _, ()>(&key, value, seconds).await {
                    tracing::warn!(%error, key, "cache write failed");
                }
            }
            Backend::Memory(store) => store.set(key, value.to_owned(), Duration::from_secs(seconds)),
        }
    }

    pub async fn delete(&self, key: &str) {
        let key = self.key(key);
        match &self.backend {
            Backend::Redis(manager) => {
                let mut conn = manager.clone();
                if let Err(error) = conn.del::<_, ()>(&key).await {
                    tracing::warn!(%error, key, "cache delete failed");
                }
            }
            Backend::Memory(store) => store.delete(&key),
        }
    }

    pub async fn get_json<T: DeserializeOwned>(&self, key: &str) -> Option<T> {
        let raw = self.get_raw(key).await?;
        match serde_json::from_str(&raw) {
            Ok(value) => Some(value),
            Err(error) => {
                // A schema change makes old entries unreadable; drop them.
                tracing::warn!(%error, key, "discarding undecodable cache entry");
                self.delete(key).await;
                None
            }
        }
    }

    pub async fn get_many_json<T: DeserializeOwned>(&self, keys: &[String]) -> Vec<Option<T>> {
        self.get_many_raw(keys).await.into_iter().map(|raw| raw.and_then(|r| serde_json::from_str(&r).ok())).collect()
    }

    pub async fn set_json<T: Serialize + ?Sized>(&self, key: &str, value: &T, ttl: Duration) {
        match serde_json::to_string(value) {
            Ok(raw) => self.set_raw(key, &raw, ttl).await,
            Err(error) => tracing::error!(%error, key, "failed to serialise cache value"),
        }
    }

    /// Increments a fixed-window counter and returns the new count.
    /// Returns `Err` only when the backend fails, so callers can decide policy.
    pub async fn increment_window(&self, key: &str, window: Duration) -> Result<u64, String> {
        let key = self.key(key);
        let seconds = window.as_secs().max(1);
        match &self.backend {
            Backend::Redis(manager) => {
                let mut conn = manager.clone();
                let count: u64 = conn.incr(&key, 1u64).await.map_err(|e| e.to_string())?;
                if count == 1 {
                    conn.expire::<_, ()>(&key, seconds as i64).await.map_err(|e| e.to_string())?;
                }
                Ok(count)
            }
            Backend::Memory(store) => Ok(store.increment(key, Duration::from_secs(seconds))),
        }
    }
}

#[derive(Default)]
struct MemoryStore {
    map: Mutex<HashMap<String, (Instant, String)>>,
}

impl MemoryStore {
    fn lock(&self) -> std::sync::MutexGuard<'_, HashMap<String, (Instant, String)>> {
        // A poisoned lock only means another thread panicked mid-operation; the
        // map itself is still structurally valid.
        self.map.lock().unwrap_or_else(|poisoned| poisoned.into_inner())
    }

    fn get(&self, key: &str) -> Option<String> {
        let mut map = self.lock();
        match map.get(key) {
            Some((expires, value)) if *expires > Instant::now() => Some(value.clone()),
            Some(_) => {
                map.remove(key);
                None
            }
            None => None,
        }
    }

    fn set(&self, key: String, value: String, ttl: Duration) {
        let mut map = self.lock();
        if map.len() >= MEMORY_MAX_ENTRIES {
            let now = Instant::now();
            map.retain(|_, (expires, _)| *expires > now);
            if map.len() >= MEMORY_MAX_ENTRIES {
                // Still full: drop an arbitrary tenth of the entries.
                let victims: Vec<String> = map.keys().take(MEMORY_MAX_ENTRIES / 10).cloned().collect();
                for victim in victims {
                    map.remove(&victim);
                }
            }
        }
        map.insert(key, (Instant::now() + ttl, value));
    }

    fn delete(&self, key: &str) {
        self.lock().remove(key);
    }

    fn increment(&self, key: String, window: Duration) -> u64 {
        let mut map = self.lock();
        let now = Instant::now();
        let entry = map.entry(key).or_insert_with(|| (now + window, "0".into()));
        if entry.0 <= now {
            *entry = (now + window, "0".into());
        }
        let count = entry.1.parse::<u64>().unwrap_or(0) + 1;
        entry.1 = count.to_string();
        count
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn memory_round_trip() {
        let cache = Cache::memory("t");
        cache.set_json("a", &vec![1, 2, 3], Duration::from_secs(60)).await;
        assert_eq!(cache.get_json::<Vec<i32>>("a").await, Some(vec![1, 2, 3]));
        cache.delete("a").await;
        assert_eq!(cache.get_json::<Vec<i32>>("a").await, None);
    }

    #[tokio::test]
    async fn memory_multi_get() {
        let cache = Cache::memory("t");
        cache.set_raw("x", "1", Duration::from_secs(60)).await;
        let values = cache.get_many_raw(&["x".into(), "y".into()]).await;
        assert_eq!(values, vec![Some("1".into()), None]);
    }

    #[tokio::test]
    async fn memory_expiry() {
        let store = MemoryStore::default();
        store.set("k".into(), "v".into(), Duration::from_millis(1));
        std::thread::sleep(Duration::from_millis(5));
        assert_eq!(store.get("k"), None);
    }

    #[tokio::test]
    async fn counters_increment_per_window() {
        let cache = Cache::memory("t");
        assert_eq!(cache.increment_window("rl", Duration::from_secs(60)).await.unwrap(), 1);
        assert_eq!(cache.increment_window("rl", Duration::from_secs(60)).await.unwrap(), 2);
    }

    #[tokio::test]
    async fn corrupt_entries_are_discarded() {
        let cache = Cache::memory("t");
        cache.set_raw("bad", "{not json", Duration::from_secs(60)).await;
        assert_eq!(cache.get_json::<Vec<i32>>("bad").await, None);
        assert_eq!(cache.get_raw("bad").await, None);
    }
}
