//! Listening signals → incremental taste updates, off the request path.
//!
//! Handlers call [`SignalQueue::send`], which never blocks: the signal goes to
//! one of a few worker tasks (sharded by user, so one listener's signals stay
//! in order). A worker turns it into a handful of [`TasteDelta`]s, applies them
//! with a single upsert and, for signals that should change recommendations
//! right away, bumps the user's taste version (which invalidates the cached
//! personalised home). Plays bump the version only every few plays, so the
//! home is rebuilt at most that often while someone is listening.
//!
//! Signals are best effort: if a queue is full or the process stops, a signal
//! is dropped and logged. The facts themselves (history, favourites, follows,
//! playlists) are already stored by the handler.

use std::{
    hash::{DefaultHasher, Hash, Hasher},
    sync::Arc,
};

use chrono::{DateTime, Duration as ChronoDuration, Timelike, Utc};
use sqlx::PgPool;
use tokio::sync::{mpsc, oneshot};
use uuid::Uuid;

use super::taxonomy::{Daypart, GENRES, LANGUAGES, canonical_language, genre_by_id, song_genres};
use crate::{
    models::music::Song,
    repositories::{
        preferences,
        taste::{self, Dimension, TasteDelta},
    },
    services::{catalog::CatalogService, catalog_fallback},
};

/// Plays recorded before the personalised home is rebuilt.
pub const PLAYS_PER_REFRESH: i32 = 5;
/// A skip before this point is a strong "not this one".
pub const EARLY_SKIP_SECONDS: u32 = 30;
const QUEUE_CAPACITY: usize = 4096;

/// How a play ended, from the listener's point of view.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PlayOutcome {
    /// Played to the end.
    Completed,
    /// At least half was heard.
    Listened,
    /// Stopped early without skipping (closed the app, paused for good).
    Partial,
    /// Skipped after the first 30 seconds but before half way.
    Skipped,
    /// Skipped within the first 30 seconds.
    EarlySkip,
}

impl PlayOutcome {
    pub fn classify(progress: u32, duration: Option<u32>, completed: bool, user_skip: bool) -> Self {
        if completed {
            return Self::Completed;
        }
        let half_heard = match duration.filter(|d| *d > 0) {
            Some(duration) => progress.saturating_mul(2) >= duration,
            None => progress >= 120,
        };
        match (half_heard, user_skip) {
            (true, _) => Self::Listened,
            (false, false) => Self::Partial,
            (false, true) if progress < EARLY_SKIP_SECONDS => Self::EarlySkip,
            (false, true) => Self::Skipped,
        }
    }

    pub fn is_skip(self) -> bool {
        matches!(self, Self::Skipped | Self::EarlySkip)
    }

    /// Recommendation status this play implies.
    pub fn status(self) -> &'static str {
        match self {
            Self::Completed | Self::Listened => "completed",
            Self::Partial => "played",
            Self::Skipped | Self::EarlySkip => "skipped",
        }
    }

    fn weights(self) -> Weights {
        match self {
            Self::Completed => Weights { song: 1.0, artist: 1.0, genre: 0.6, language: 0.4, daypart: 0.5 },
            Self::Listened => Weights { song: 0.5, artist: 0.6, genre: 0.35, language: 0.25, daypart: 0.3 },
            Self::Partial => Weights { song: 0.1, artist: 0.15, genre: 0.05, language: 0.05, daypart: 0.0 },
            Self::Skipped => Weights { song: -0.6, artist: -0.25, genre: -0.1, language: 0.0, daypart: -0.1 },
            Self::EarlySkip => Weights { song: -1.5, artist: -0.5, genre: -0.2, language: -0.05, daypart: -0.2 },
        }
    }
}

/// Per-dimension deltas for one song-level signal.
#[derive(Debug, Clone, Copy, PartialEq)]
struct Weights {
    song: f64,
    artist: f64,
    genre: f64,
    language: f64,
    daypart: f64,
}

impl Weights {
    const FAVORITE: Self = Self { song: 3.0, artist: 2.0, genre: 1.0, language: 0.5, daypart: 0.0 };
    const UNFAVORITE: Self = Self { song: -2.0, artist: -1.0, genre: -0.4, language: 0.0, daypart: 0.0 };
    const PLAYLIST_ADD: Self = Self { song: 2.0, artist: 1.2, genre: 0.6, language: 0.3, daypart: 0.0 };
    const DISLIKE: Self = Self { song: -10.0, artist: -1.5, genre: -0.4, language: -0.1, daypart: 0.0 };

    fn negate(self) -> Self {
        Self {
            song: -self.song,
            artist: -self.artist,
            genre: -self.genre,
            language: -self.language,
            daypart: -self.daypart,
        }
    }
}

#[derive(Debug)]
pub enum Signal {
    Play {
        user_id: Uuid,
        seokey: String,
        outcome: PlayOutcome,
        at: DateTime<Utc>,
    },
    Favorite {
        user_id: Uuid,
        seokey: String,
        added: bool,
    },
    Follow {
        user_id: Uuid,
        artist_seokey: String,
        artist_name: Option<String>,
        followed: bool,
    },
    PlaylistAdd {
        user_id: Uuid,
        seokeys: Vec<String>,
    },
    PlaylistCreated {
        user_id: Uuid,
        name: String,
    },
    /// Artists returned for a search the listener made.
    Search {
        user_id: Uuid,
        query: String,
        artists: Vec<(String, String)>,
    },
    Dislike {
        user_id: Uuid,
        seokey: String,
        undo: bool,
    },
    Preferences(PreferenceChange),
    /// Resolves once every signal queued before it was handled (tests, shutdown).
    Flush(oneshot::Sender<()>),
}

/// What changed when preferences were saved.
#[derive(Debug, Default, Clone, PartialEq)]
pub struct PreferenceChange {
    pub user_id: Uuid,
    /// Newly chosen languages, in the order chosen.
    pub added_languages: Vec<String>,
    pub removed_languages: Vec<String>,
    pub added_genres: Vec<String>,
    pub removed_genres: Vec<String>,
    /// Newly followed artists (seokey, name).
    pub artists: Vec<(String, Option<String>)>,
}

impl Signal {
    fn user_id(&self) -> Option<Uuid> {
        match self {
            Self::Play { user_id, .. }
            | Self::Favorite { user_id, .. }
            | Self::Follow { user_id, .. }
            | Self::PlaylistAdd { user_id, .. }
            | Self::PlaylistCreated { user_id, .. }
            | Self::Search { user_id, .. }
            | Self::Dislike { user_id, .. } => Some(*user_id),
            Self::Preferences(change) => Some(change.user_id),
            Self::Flush(_) => None,
        }
    }

    fn kind(&self) -> &'static str {
        match self {
            Self::Play { .. } => "play",
            Self::Favorite { .. } => "favorite",
            Self::Follow { .. } => "follow",
            Self::PlaylistAdd { .. } => "playlist_add",
            Self::PlaylistCreated { .. } => "playlist_created",
            Self::Search { .. } => "search",
            Self::Dislike { .. } => "dislike",
            Self::Preferences(_) => "preferences",
            Self::Flush(_) => "flush",
        }
    }
}

#[derive(Clone)]
pub struct SignalQueue {
    shards: Arc<Vec<mpsc::Sender<Signal>>>,
}

impl SignalQueue {
    /// Starts `workers` worker tasks. Must be called inside a Tokio runtime.
    pub fn start(db: PgPool, catalog: CatalogService, workers: usize) -> Self {
        let shards = (0..workers.max(1))
            .map(|shard| {
                let (tx, rx) = mpsc::channel(QUEUE_CAPACITY);
                let worker = Worker { db: db.clone(), catalog: catalog.clone() };
                tokio::spawn(worker.run(shard, rx));
                tx
            })
            .collect();
        Self { shards: Arc::new(shards) }
    }

    fn shard_for(&self, user_id: Uuid) -> usize {
        let mut hasher = DefaultHasher::new();
        user_id.hash(&mut hasher);
        (hasher.finish() % self.shards.len() as u64) as usize
    }

    /// Queues a signal without waiting. Drops it (and logs) if the queue is full.
    pub fn send(&self, signal: Signal) {
        let Some(user_id) = signal.user_id() else {
            return;
        };
        let kind = signal.kind();
        if let Err(error) = self.shards[self.shard_for(user_id)].try_send(signal) {
            tracing::warn!(kind, %error, "dropping listening signal");
        }
    }

    /// Waits until everything queued so far has been handled.
    pub async fn flush(&self) {
        let mut waiting = Vec::with_capacity(self.shards.len());
        for shard in self.shards.iter() {
            let (tx, rx) = oneshot::channel();
            if shard.send(Signal::Flush(tx)).await.is_ok() {
                waiting.push(rx);
            }
        }
        for rx in waiting {
            let _ = rx.await;
        }
    }
}

struct Worker {
    db: PgPool,
    catalog: CatalogService,
}

impl Worker {
    async fn run(self, shard: usize, mut rx: mpsc::Receiver<Signal>) {
        while let Some(signal) = rx.recv().await {
            if let Signal::Flush(done) = signal {
                let _ = done.send(());
                continue;
            }
            let kind = signal.kind();
            if let Err(error) = self.handle(signal).await {
                tracing::warn!(shard, kind, error = %error, "failed to apply listening signal");
            }
        }
        tracing::debug!(shard, "signal worker stopped");
    }

    async fn song(&self, seokey: &str) -> Option<Song> {
        match catalog_fallback::find_song(&self.db, &self.catalog, seokey).await {
            Ok(song) => Some(song),
            Err(error) => {
                tracing::debug!(seokey, %error, "song metadata unavailable for signal");
                None
            }
        }
    }

    async fn handle(&self, signal: Signal) -> anyhow::Result<()> {
        match signal {
            Signal::Play { user_id, seokey, outcome, at } => {
                let mut weights = outcome.weights();
                if outcome == PlayOutcome::Completed {
                    // The play being handled is already in the history.
                    let completions = taste::recent_completions(&self.db, user_id, &seokey, 30).await?;
                    if completions > 1 {
                        weights.song += 1.0;
                        weights.artist += 0.5;
                    }
                }
                let song = self.song(&seokey).await;
                let mut deltas = vec![song_delta(&seokey, song.as_ref(), weights.song)];
                if let Some(song) = &song {
                    deltas.extend(metadata_deltas(song, weights));
                    if weights.daypart != 0.0 {
                        let offset = preferences::utc_offset(&self.db, user_id).await?.unwrap_or(0);
                        deltas.extend(daypart_deltas(song, local_daypart(at, offset), weights.daypart));
                    }
                }
                taste::apply(&self.db, user_id, deltas).await?;
                taste::mark_recommendation(&self.db, user_id, &seokey, outcome.status()).await?;
                preferences::count_play(&self.db, user_id, PLAYS_PER_REFRESH).await?;
            }
            Signal::Favorite { user_id, seokey, added } => {
                let weights = if added { Weights::FAVORITE } else { Weights::UNFAVORITE };
                self.song_signal(user_id, &seokey, weights).await?;
                if added {
                    taste::mark_recommendation(&self.db, user_id, &seokey, "liked").await?;
                }
                preferences::bump_taste_version(&self.db, user_id).await?;
            }
            Signal::PlaylistAdd { user_id, seokeys } => {
                let songs = catalog_fallback::find_songs(&self.db, &self.catalog, &seokeys).await;
                let mut deltas = Vec::new();
                for seokey in &seokeys {
                    let song = songs.get(seokey);
                    deltas.push(song_delta(seokey, song, Weights::PLAYLIST_ADD.song));
                    if let Some(song) = song {
                        deltas.extend(metadata_deltas(song, Weights::PLAYLIST_ADD));
                    }
                }
                taste::apply(&self.db, user_id, deltas).await?;
                for seokey in &seokeys {
                    taste::mark_recommendation(&self.db, user_id, seokey, "liked").await?;
                }
                preferences::bump_taste_version(&self.db, user_id).await?;
            }
            Signal::Dislike { user_id, seokey, undo } => {
                let weights = if undo { Weights::DISLIKE.negate() } else { Weights::DISLIKE };
                self.song_signal(user_id, &seokey, weights).await?;
                preferences::bump_taste_version(&self.db, user_id).await?;
            }
            Signal::Follow { user_id, artist_seokey, artist_name, followed } => {
                let delta = if followed { 4.0 } else { -3.0 };
                taste::apply(
                    &self.db,
                    user_id,
                    vec![TasteDelta::new(Dimension::Artist, artist_seokey, artist_name, delta)],
                )
                .await?;
                preferences::bump_taste_version(&self.db, user_id).await?;
            }
            Signal::PlaylistCreated { user_id, name } => {
                let deltas = name_hints(&name, 0.8);
                if !deltas.is_empty() {
                    taste::apply(&self.db, user_id, deltas).await?;
                }
            }
            Signal::Search { user_id, query, artists } => {
                let deltas = search_deltas(&query, &artists);
                if !deltas.is_empty() {
                    taste::apply(&self.db, user_id, deltas).await?;
                }
            }
            Signal::Preferences(change) => {
                let user_id = change.user_id;
                taste::apply(&self.db, user_id, preference_deltas(&change)).await?;
                preferences::bump_taste_version(&self.db, user_id).await?;
            }
            Signal::Flush(done) => {
                let _ = done.send(());
            }
        }
        Ok(())
    }

    async fn song_signal(&self, user_id: Uuid, seokey: &str, weights: Weights) -> anyhow::Result<()> {
        let song = self.song(seokey).await;
        let mut deltas = vec![song_delta(seokey, song.as_ref(), weights.song)];
        if let Some(song) = &song {
            deltas.extend(metadata_deltas(song, weights));
        }
        taste::apply(&self.db, user_id, deltas).await?;
        Ok(())
    }
}

/// The listener's part of the day at `at`, given their UTC offset in minutes.
pub fn local_daypart(at: DateTime<Utc>, utc_offset_minutes: i16) -> Daypart {
    let local = at + ChronoDuration::minutes(i64::from(utc_offset_minutes));
    Daypart::from_hour(local.hour())
}

fn song_delta(seokey: &str, song: Option<&Song>, delta: f64) -> TasteDelta {
    TasteDelta::new(Dimension::Song, seokey, song.map(|s| s.title.clone()), delta)
}

/// Artist, genre and language deltas for a song. Featured artists count a
/// little over half as much as the lead.
fn metadata_deltas(song: &Song, weights: Weights) -> Vec<TasteDelta> {
    let mut deltas = Vec::new();
    if weights.artist != 0.0 {
        for (i, artist) in song.artists.iter().take(4).enumerate() {
            let factor = if i == 0 { 1.0 } else { 0.55 };
            deltas.push(TasteDelta::new(
                Dimension::Artist,
                artist.seokey.clone(),
                Some(artist.name.clone()),
                weights.artist * factor,
            ));
        }
    }
    if weights.genre != 0.0 {
        for (id, label) in song_genres(&song.genres) {
            deltas.push(TasteDelta::new(Dimension::Genre, id, Some(label), weights.genre));
        }
    }
    if weights.language != 0.0
        && let Some(language) = song.language.as_deref().filter(|l| !l.trim().is_empty())
    {
        let name = canonical_language(language).map_or_else(|| language.trim().to_owned(), str::to_owned);
        deltas.push(TasteDelta::new(Dimension::Language, name.to_lowercase(), Some(name), weights.language));
    }
    deltas
}

fn daypart_deltas(song: &Song, part: Daypart, delta: f64) -> Vec<TasteDelta> {
    song_genres(&song.genres)
        .into_iter()
        .map(|(id, label)| {
            TasteDelta::new(
                Dimension::Daypart,
                format!("{}:{id}", part.as_str()),
                Some(format!("{} {}", label, part.as_str())),
                delta,
            )
        })
        .collect()
}

fn normalise(raw: &str) -> String {
    raw.to_lowercase().split(|c: char| !c.is_alphanumeric()).filter(|w| !w.is_empty()).collect::<Vec<_>>().join(" ")
}

/// Searching for an artist by name is interest in that artist.
fn search_deltas(query: &str, artists: &[(String, String)]) -> Vec<TasteDelta> {
    let query = normalise(query);
    if query.len() < 3 {
        return Vec::new();
    }
    artists
        .iter()
        .filter(|(_, name)| {
            let name = normalise(name);
            !name.is_empty() && (name == query || name.starts_with(&format!("{query} ")) || query.contains(&name))
        })
        .take(2)
        .map(|(seokey, name)| TasteDelta::new(Dimension::Artist, seokey.clone(), Some(name.clone()), 0.6))
        .collect()
}

/// Genres and languages named in free text (playlist names): "Malayalam
/// melodies", "Late night lofi".
fn name_hints(name: &str, delta: f64) -> Vec<TasteDelta> {
    let text = format!(" {} ", normalise(name));
    let mut deltas = Vec::new();
    for genre in GENRES {
        let hit = genre.keywords.iter().any(|k| text.contains(&format!(" {} ", normalise(k))))
            || text.contains(&format!(" {} ", normalise(genre.label)));
        if hit {
            deltas.push(TasteDelta::new(Dimension::Genre, genre.id, Some(genre.label.to_owned()), delta));
        }
    }
    for language in LANGUAGES {
        if text.contains(&format!(" {} ", language.name.to_lowercase())) {
            deltas.push(TasteDelta::new(
                Dimension::Language,
                language.name.to_lowercase(),
                Some(language.name.to_owned()),
                delta,
            ));
        }
    }
    deltas
}

fn preference_deltas(change: &PreferenceChange) -> Vec<TasteDelta> {
    let mut deltas = Vec::new();
    for (i, language) in change.added_languages.iter().enumerate() {
        let delta = if i == 0 { 4.0 } else { 3.0 };
        deltas.push(TasteDelta::new(Dimension::Language, language.to_lowercase(), Some(language.clone()), delta));
    }
    for language in &change.removed_languages {
        deltas.push(TasteDelta::new(Dimension::Language, language.to_lowercase(), Some(language.clone()), -3.0));
    }
    for id in &change.added_genres {
        let label = genre_by_id(id).map(|g| g.label.to_owned());
        deltas.push(TasteDelta::new(Dimension::Genre, id.clone(), label, 2.5));
    }
    for id in &change.removed_genres {
        let label = genre_by_id(id).map(|g| g.label.to_owned());
        deltas.push(TasteDelta::new(Dimension::Genre, id.clone(), label, -2.5));
    }
    for (seokey, name) in &change.artists {
        deltas.push(TasteDelta::new(Dimension::Artist, seokey.clone(), name.clone(), 4.0));
    }
    deltas
}

#[cfg(test)]
mod tests {
    use chrono::TimeZone;

    use super::*;
    use crate::models::music::{ArtistRef, Artwork};

    fn song() -> Song {
        Song {
            seokey: "kesariya".into(),
            track_id: None,
            title: "Kesariya".into(),
            artist_names: "Arijit Singh, Pritam".into(),
            artists: vec![
                ArtistRef { seokey: "arijit-singh".into(), id: None, name: "Arijit Singh".into() },
                ArtistRef { seokey: "pritam".into(), id: None, name: "Pritam".into() },
            ],
            album: None,
            duration_seconds: Some(268),
            genres: vec!["Bollywood".into(), "Romantic".into()],
            language: Some("Hindi".into()),
            label: None,
            release_date: None,
            is_explicit: false,
            play_count: None,
            favorite_count: None,
            artwork: Artwork::default(),
            artist_image: None,
            provider_url: None,
        }
    }

    #[test]
    fn plays_are_classified() {
        use PlayOutcome::*;
        assert_eq!(PlayOutcome::classify(10, Some(200), true, false), Completed);
        assert_eq!(PlayOutcome::classify(100, Some(200), false, true), Listened);
        assert_eq!(PlayOutcome::classify(150, None, false, false), Listened);
        assert_eq!(PlayOutcome::classify(40, Some(200), false, false), Partial);
        assert_eq!(PlayOutcome::classify(12, Some(200), false, true), EarlySkip);
        assert_eq!(PlayOutcome::classify(45, Some(200), false, true), Skipped);
        assert!(EarlySkip.is_skip() && Skipped.is_skip() && !Partial.is_skip());
        assert_eq!(Listened.status(), "completed");
        assert_eq!(EarlySkip.status(), "skipped");
    }

    #[test]
    fn positive_and_negative_signals_point_the_right_way() {
        for outcome in [PlayOutcome::Completed, PlayOutcome::Listened, PlayOutcome::Partial] {
            let w = outcome.weights();
            assert!(w.song > 0.0 && w.artist > 0.0);
        }
        for outcome in [PlayOutcome::Skipped, PlayOutcome::EarlySkip] {
            let w = outcome.weights();
            assert!(w.song < 0.0 && w.artist < 0.0);
        }
        assert!(PlayOutcome::EarlySkip.weights().song < PlayOutcome::Skipped.weights().song);
        assert_eq!(Weights::DISLIKE.negate().song, 10.0);
    }

    #[test]
    fn song_metadata_becomes_deltas() {
        let deltas = metadata_deltas(&song(), PlayOutcome::Completed.weights());
        let get =
            |dim: Dimension, key: &str| deltas.iter().find(|d| d.dimension == dim && d.key == key).map(|d| d.delta);
        assert_eq!(get(Dimension::Artist, "arijit-singh"), Some(1.0));
        assert!((get(Dimension::Artist, "pritam").unwrap() - 0.55).abs() < 1e-9);
        assert_eq!(get(Dimension::Genre, "film"), Some(0.6));
        assert_eq!(get(Dimension::Genre, "romantic"), Some(0.6));
        assert_eq!(get(Dimension::Language, "hindi"), Some(0.4));
        assert_eq!(deltas.iter().find(|d| d.dimension == Dimension::Language).unwrap().label.as_deref(), Some("Hindi"));
    }

    #[test]
    fn dayparts_follow_the_listeners_clock() {
        let at = Utc.with_ymd_and_hms(2026, 12, 10, 15, 0, 0).unwrap();
        assert_eq!(local_daypart(at, 0), Daypart::Afternoon);
        assert_eq!(local_daypart(at, 330), Daypart::Evening); // 20:30 IST
        assert_eq!(local_daypart(at, -600), Daypart::Morning); // 05:00
        let deltas = daypart_deltas(&song(), Daypart::Evening, 0.5);
        assert!(deltas.iter().any(|d| d.key == "evening:romantic" && d.dimension == Dimension::Daypart));
    }

    #[test]
    fn searches_for_an_artist_count_as_interest() {
        let artists = vec![
            ("arijit-singh".to_owned(), "Arijit Singh".to_owned()),
            ("arijit-singh-tribute".to_owned(), "Arijit Fans".to_owned()),
        ];
        let deltas = search_deltas("arijit singh", &artists);
        assert_eq!(deltas.len(), 1);
        assert_eq!(deltas[0].key, "arijit-singh");
        assert!(search_deltas("ar", &artists).is_empty());
        assert!(search_deltas("kesariya", &artists).is_empty());
    }

    #[test]
    fn playlist_names_hint_at_genres_and_languages() {
        let deltas = name_hints("Late night LOFI & Malayalam melody", 0.8);
        let keys: Vec<&str> = deltas.iter().map(|d| d.key.as_str()).collect();
        assert!(keys.contains(&"lofi"));
        assert!(keys.contains(&"melodic"));
        assert!(keys.contains(&"malayalam"));
        assert!(name_hints("My playlist #3", 0.8).is_empty());
    }

    #[test]
    fn preferences_seed_the_profile() {
        let change = PreferenceChange {
            user_id: Uuid::nil(),
            added_languages: vec!["Malayalam".into(), "Tamil".into()],
            removed_languages: vec!["English".into()],
            added_genres: vec!["romantic".into()],
            removed_genres: vec![],
            artists: vec![("arijit-singh".into(), Some("Arijit Singh".into()))],
        };
        let deltas = preference_deltas(&change);
        assert_eq!(deltas[0].key, "malayalam");
        assert_eq!(deltas[0].delta, 4.0);
        assert_eq!(deltas[1].delta, 3.0);
        assert!(deltas.iter().any(|d| d.key == "english" && d.delta < 0.0));
        assert!(deltas.iter().any(|d| d.key == "romantic" && d.label.as_deref() == Some("Romantic")));
        assert!(deltas.iter().any(|d| d.dimension == Dimension::Artist && d.delta == 4.0));
    }
}
