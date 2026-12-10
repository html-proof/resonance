//! Personalised recommendations: the home feed, "not interested" feedback,
//! recommendation history and the learned profile.
//!
//! Generating the home is the only expensive step. It runs at most once per
//! taste version, local day and part of the day (the result is cached), and a
//! version only changes after an explicit signal (like, follow, playlist add,
//! dislike, preferences) or every few plays. Learning itself is incremental:
//! see [`signals`].
//!
//! Candidates come from the catalogue: top tracks of artists the listener
//! likes and of similar artists, trending songs and new releases in their
//! languages, genre searches, and songs that listeners with overlapping
//! taste completed (collaborative filtering). [`scoring`] ranks them; the
//! sections below are cut from the ranked pool so a song appears once.

pub mod collaborative;
pub mod scoring;
pub mod signals;
pub mod taxonomy;

use std::{
    collections::{HashMap, HashSet},
    future::Future,
    pin::Pin,
    time::Duration,
};

use chrono::{NaiveDate, Utc};
use futures::{StreamExt, stream};
use serde::{Deserialize, Serialize};
use uuid::Uuid;

pub use self::signals::{PlayOutcome, PreferenceChange, Signal, SignalQueue};
use self::{
    scoring::{
        Candidate, ScoreContext, Scored, Source, TasteProfile, daily_seed, diversify, freshness, jitter, merge, score,
    },
    signals::local_daypart,
    taxonomy::{Daypart, canonical_language, genre_by_id, song_genres},
};
use crate::{
    error::AppResult,
    middleware::rate_limit::{self, Rule},
    models::{
        music::{Album, Artist, Artwork, SearchType, Song, humanize_seokey},
        personalization::{
            FeedbackAction, FeedbackRequest, HomeQuery, HomeSection, Mix, PersonalHome, RecommendationHistoryEntry,
            RecommendedArtist, RecommendedSong, SectionKind, TasteEntry, TasteProfileDto, TasteSummary,
        },
    },
    repositories::{
        preferences::{self, PreferencesRecord},
        taste::{self, RecommendationWrite, TasteRow},
    },
    services::{catalog_fallback, users},
    state::AppState,
    utils::{PageMeta, PageRequest},
};

/// Songs in "Made for you".
pub const HOME_SONGS: usize = 20;
/// Songs in the other song shelves.
const SHELF_SONGS: usize = 15;
const TRENDING_SONGS: usize = 12;
const MIX_SONGS: usize = 25;
const MIN_MIX_SONGS: usize = 6;
const MAX_ARTISTS_SHELF: usize = 12;
/// Languages whose trending songs and releases are fetched.
const SOURCED_LANGUAGES: usize = 3;
const FETCH_CONCURRENCY: usize = 6;
/// Popular catalogue tracks a genre shelf is picked from when the provider's
/// genre search has nothing.
const STORED_GENRE_POOL: u32 = 300;
/// Rebuilds a listener can force, per five minutes.
const REFRESH_LIMIT: u32 = 6;

fn home_key(user_id: Uuid) -> String {
    format!("recs:v1:home:{user_id}")
}

/// The generated (expensive) part of the home and what it was built for.
#[derive(Serialize, Deserialize)]
struct CachedHome {
    version: i32,
    daypart: Daypart,
    date: NaiveDate,
    home: PersonalHome,
}

// --- public API --------------------------------------------------------------------

/// The personalised home. Recommendation shelves come from the cache when the
/// taste version, local date and part of the day are unchanged; "Continue
/// listening" and "Recently played" are always read fresh.
pub async fn home(state: &AppState, user_id: Uuid, query: HomeQuery) -> AppResult<PersonalHome> {
    if query.refresh {
        let rule = Rule::new("home-refresh", REFRESH_LIMIT, Duration::from_secs(300));
        rate_limit::check(state, rule, &user_id.to_string()).await?;
    }
    let prefs = preferences::get(&state.db, user_id).await?;
    let stored_offset = prefs.as_ref().and_then(|p| p.utc_offset_minutes);
    if let Some(offset) = query.utc_offset_minutes
        && prefs.is_some()
        && stored_offset != Some(offset)
    {
        preferences::set_utc_offset(&state.db, user_id, offset).await?;
    }
    let offset = query.utc_offset_minutes.or(stored_offset).unwrap_or(0);
    let now = Utc::now();
    let today = (now + chrono::Duration::minutes(i64::from(offset))).date_naive();
    let daypart = local_daypart(now, offset);
    let version = prefs.as_ref().map_or(0, |p| p.taste_version);

    let key = home_key(user_id);
    let cached = if query.refresh { None } else { state.cache.get_json::<CachedHome>(&key).await };
    let core = match cached {
        Some(c) if c.version == version && c.daypart == daypart && c.date == today => c.home,
        _ => {
            let started = std::time::Instant::now();
            let home = build(state, user_id, prefs.as_ref(), today, daypart, query.refresh).await?;
            tracing::info!(
                user = %user_id,
                version,
                sections = home.sections.len(),
                cold_start = home.cold_start,
                elapsed_ms = started.elapsed().as_millis() as u64,
                "personalised home generated"
            );
            let entry = CachedHome { version, daypart, date: today, home };
            state.cache.set_json(&key, &entry, state.config.recommendations.home_ttl).await;
            entry.home
        }
    };
    let fresh = history_sections(state, user_id).await?;
    Ok(with_sections(core, fresh))
}

/// Drops the cached home (account deletion, profile reset).
pub async fn forget(state: &AppState, user_id: Uuid) {
    state.cache.delete(&home_key(user_id)).await;
}

/// "Not interested" and its undo. Takes effect on the next home request.
pub async fn feedback(state: &AppState, user_id: Uuid, req: FeedbackRequest) -> AppResult<()> {
    let changed = match req.action {
        FeedbackAction::Dislike => {
            let added = taste::add_dislike(&state.db, user_id, &req.song_seokey).await?;
            taste::mark_recommendation(&state.db, user_id, &req.song_seokey, "dismissed").await?;
            added
        }
        FeedbackAction::Undislike => taste::remove_dislike(&state.db, user_id, &req.song_seokey).await?,
    };
    if changed {
        preferences::bump_taste_version(&state.db, user_id).await?;
        state.signals.send(Signal::Dislike {
            user_id,
            seokey: req.song_seokey,
            undo: req.action == FeedbackAction::Undislike,
        });
    }
    Ok(())
}

pub async fn history(
    state: &AppState,
    user_id: Uuid,
    page: PageRequest,
) -> AppResult<(Vec<RecommendationHistoryEntry>, PageMeta)> {
    let (records, total) = taste::list_recommendations(&state.db, user_id, page.limit(), page.offset()).await?;
    let keys: Vec<String> = records.iter().map(|r| r.song_seokey.clone()).collect();
    let mut songs = catalog_fallback::songs(state, &keys).await;
    let items = records
        .into_iter()
        .map(|r| RecommendationHistoryEntry {
            song: songs.remove(&r.song_seokey),
            song_seokey: r.song_seokey,
            section: r.section,
            reason: r.reason,
            score: round(r.score),
            impressions: r.impressions,
            status: r.status,
            generated_at: r.generated_at,
            interacted_at: r.interacted_at,
        })
        .collect();
    Ok((items, page.meta(total)))
}

/// What has been learned, strongest first per dimension.
pub async fn taste_profile(state: &AppState, user_id: Uuid) -> AppResult<TasteProfileDto> {
    let rows = taste::profile(&state.db, user_id, 400).await?;
    let pick = |dimension: &str| {
        let mut entries: Vec<TasteEntry> = rows
            .iter()
            .filter(|r| r.dimension == dimension)
            .map(|r| TasteEntry {
                key: r.key.clone(),
                label: r.label.clone().unwrap_or_else(|| label_for(dimension, &r.key)),
                score: round(r.score),
            })
            .collect();
        entries.sort_by(|a, b| b.score.total_cmp(&a.score).then_with(|| a.key.cmp(&b.key)));
        entries.truncate(25);
        entries
    };
    Ok(TasteProfileDto { artists: pick("artist"), genres: pick("genre"), languages: pick("language") })
}

/// Forgets everything learned (preferences and follows are kept).
pub async fn reset(state: &AppState, user_id: Uuid) -> AppResult<()> {
    taste::reset(&state.db, user_id).await?;
    preferences::bump_taste_version(&state.db, user_id).await?;
    forget(state, user_id).await;
    tracing::info!(user = %user_id, "taste profile reset");
    Ok(())
}

// --- profile -------------------------------------------------------------------------

fn label_for(dimension: &str, key: &str) -> String {
    match dimension {
        "genre" => genre_by_id(key).map_or_else(|| humanize_seokey(key), |g| g.label.to_owned()),
        "language" => canonical_language(key).map_or_else(|| humanize_seokey(key), str::to_owned),
        _ => humanize_seokey(key),
    }
}

fn round(value: f64) -> f64 {
    (value * 10_000.0).round() / 10_000.0
}

pub fn profile_from_rows(rows: Vec<TasteRow>) -> TasteProfile {
    let mut profile = TasteProfile::default();
    for row in rows {
        match row.dimension.as_str() {
            "artist" => {
                if let Some(label) = row.label {
                    profile.artist_labels.insert(row.key.clone(), label);
                }
                profile.artists.insert(row.key, row.score);
            }
            "genre" => {
                if let Some(label) = row.label {
                    profile.genre_labels.insert(row.key.clone(), label);
                }
                profile.genres.insert(row.key, row.score);
            }
            "language" => {
                profile.languages.insert(row.key.to_lowercase(), row.score);
            }
            "daypart" => {
                profile.dayparts.insert(row.key, row.score);
            }
            _ => {}
        }
    }
    profile
}

/// Explicit choices count even before the signal worker has applied them.
fn overlay_preferences(profile: &mut TasteProfile, prefs: Option<&PreferencesRecord>, followed: &[String]) {
    if let Some(prefs) = prefs {
        for (i, language) in prefs.languages.iter().enumerate() {
            profile.languages.entry(language.to_lowercase()).or_insert(if i == 0 { 4.0 } else { 3.0 });
        }
        for id in &prefs.genres {
            if let Some(genre) = genre_by_id(id) {
                profile.genres.entry(id.clone()).or_insert(2.5);
                profile.genre_labels.entry(id.clone()).or_insert_with(|| genre.label.to_owned());
            }
        }
    }
    for seokey in followed {
        profile.artists.entry(seokey.clone()).or_insert(4.0);
    }
}

/// Languages to build the home for, most important first.
fn home_languages(prefs: Option<&PreferencesRecord>, profile: &TasteProfile, fallback: &[&str]) -> Vec<String> {
    let mut languages: Vec<String> = prefs.map(|p| p.languages.clone()).unwrap_or_default();
    if languages.is_empty() {
        languages = profile
            .top_languages(SOURCED_LANGUAGES)
            .into_iter()
            .filter_map(|(k, _)| canonical_language(&k))
            .map(str::to_owned)
            .collect();
    }
    if languages.is_empty() {
        languages = fallback.iter().filter_map(|l| canonical_language(l)).map(str::to_owned).take(1).collect();
    }
    if languages.is_empty() {
        languages.push("English".to_owned());
    }
    languages
}

// --- candidate gathering --------------------------------------------------------------

enum Fetched {
    /// An artist the listener likes, with top tracks.
    Liked(Artist),
    /// The lead artist of a song the listener enjoyed recently.
    HistoryArtist(Artist),
    /// Artists similar to `of`, with top tracks.
    Similar {
        of: String,
        artists: Vec<Artist>,
    },
    Trending {
        language: String,
        songs: Vec<Song>,
    },
    Releases {
        language: String,
        songs: Vec<Song>,
        albums: Vec<Album>,
    },
    Genre {
        id: String,
        label: String,
        songs: Vec<Song>,
    },
}

type Job<'a> = Pin<Box<dyn Future<Output = Option<Fetched>> + Send + 'a>>;

fn soft<T>(what: &'static str, result: AppResult<T>) -> Option<T> {
    match result {
        Ok(value) => Some(value),
        Err(error) => {
            tracing::debug!(source = what, %error, "recommendation source unavailable");
            None
        }
    }
}

#[derive(Default)]
struct Gathered {
    candidates: Vec<Candidate>,
    liked_artists: Vec<Artist>,
    discover_artists: Vec<(Artist, String)>,
    trending: Vec<(String, Vec<Song>)>,
    albums: Vec<Album>,
}

struct Plan<'a> {
    liked: Vec<String>,
    history_artists: Vec<String>,
    similar_seeds: Vec<(String, String)>,
    languages: &'a [String],
    genres: Vec<(String, String, &'static str)>,
}

/// An artist with top tracks: the provider's page, or the synced
/// catalogue's when the provider has no tracks for them.
async fn artist_with_tracks(state: &AppState, seokey: &str, limit: u32) -> Option<Artist> {
    let provider = soft("artist", state.catalog.artist(seokey, limit, 1).await);
    if provider.as_ref().is_some_and(|a| a.top_tracks.as_ref().is_some_and(|t| !t.is_empty())) {
        return provider;
    }
    catalog_fallback::artist(state, seokey, limit).await.or(provider)
}

/// Popular catalogue tracks of `language` in genre `id`, for when the
/// provider's genre search has nothing.
async fn stored_genre_songs(state: &AppState, id: &str, language: &str, limit: usize) -> Vec<Song> {
    catalog_fallback::popular_tracks(state, language, STORED_GENRE_POOL)
        .await
        .into_iter()
        .filter(|song| song_genres(&song.genres).iter().any(|(genre, _)| genre == id))
        .take(limit)
        .collect()
}

/// Every source asks the provider first. When it has nothing (it answers
/// "not found" when its CDN blocks it), the source falls back to what the
/// catalogue sync stored, so the home is never empty while the catalogue
/// has music.
async fn gather(state: &AppState, plan: Plan<'_>, profile: &TasteProfile) -> Gathered {
    let catalog = &state.catalog;
    let liked_set: HashSet<&str> = plan.liked.iter().map(String::as_str).collect();
    let mut jobs: Vec<Job<'_>> = Vec::new();
    for seokey in &plan.liked {
        jobs.push(Box::pin(async move { artist_with_tracks(state, seokey, 20).await.map(Fetched::Liked) }));
    }
    for seokey in &plan.history_artists {
        jobs.push(Box::pin(async move { artist_with_tracks(state, seokey, 10).await.map(Fetched::HistoryArtist) }));
    }
    for (seokey, name) in &plan.similar_seeds {
        let liked_set = &liked_set;
        jobs.push(Box::pin(async move {
            let mut similar = soft("similar artists", catalog.similar_artists(seokey, 8).await).unwrap_or_default();
            if similar.is_empty() {
                similar = catalog_fallback::similar_artists(state, seokey, 8).await;
            }
            let picks: Vec<Artist> = similar
                .into_iter()
                .filter(|a| !liked_set.contains(a.seokey.as_str()) && profile.artist(&a.seokey) > -0.3)
                .take(3)
                .collect();
            let mut artists = Vec::with_capacity(picks.len());
            for artist in &picks {
                artists.extend(artist_with_tracks(state, &artist.seokey, 10).await);
            }
            Some(Fetched::Similar { of: name.clone(), artists })
        }));
    }
    for language in plan.languages.iter().take(SOURCED_LANGUAGES) {
        jobs.push(Box::pin(async move {
            let mut songs = soft("trending", catalog.trending(language, 30).await).unwrap_or_default();
            if songs.is_empty() {
                songs = catalog_fallback::trending(state, language, 30).await;
            }
            // A language with nothing trending leaves its shelf to the next one.
            (!songs.is_empty()).then(|| Fetched::Trending { language: language.clone(), songs })
        }));
        jobs.push(Box::pin(async move {
            let (mut songs, mut albums) = soft("new releases", catalog.new_releases(language, 20).await)
                .map(|r| (r.tracks, r.albums))
                .unwrap_or_default();
            if songs.is_empty() && albums.is_empty() {
                (songs, albums) = catalog_fallback::new_releases(state, language, 20).await;
            }
            Some(Fetched::Releases { language: language.clone(), songs, albums })
        }));
    }
    if let Some(language) = plan.languages.first() {
        for (id, label, term) in &plan.genres {
            jobs.push(Box::pin(async move {
                let query = format!("{term} {language}");
                let mut songs = soft("genre search", catalog.search(&query, SearchType::Songs, 15).await)
                    .map(|r| r.songs)
                    .unwrap_or_default();
                if songs.is_empty() {
                    songs = stored_genre_songs(state, id, language, 15).await;
                }
                Some(Fetched::Genre { id: id.clone(), label: label.clone(), songs })
            }));
        }
    }

    let fetched: Vec<Option<Fetched>> = stream::iter(jobs).buffered(FETCH_CONCURRENCY).collect().await;
    let mut out = Gathered::default();
    let mut liked: HashMap<String, Artist> = HashMap::new();
    for item in fetched.into_iter().flatten() {
        match item {
            Fetched::Liked(artist) | Fetched::HistoryArtist(artist) => {
                let source = Source::Artist { seokey: artist.seokey.clone(), name: artist.name.clone() };
                for song in artist.top_tracks.clone().unwrap_or_default() {
                    out.candidates.push(Candidate::new(song, source.clone()));
                }
                if liked_set.contains(artist.seokey.as_str()) {
                    liked.insert(artist.seokey.clone(), artist.summary());
                }
            }
            Fetched::Similar { of, artists } => {
                for artist in artists {
                    let source = Source::SimilarArtist { seokey: artist.seokey.clone(), of: of.clone() };
                    for song in artist.top_tracks.clone().unwrap_or_default() {
                        out.candidates.push(Candidate::new(song, source.clone()));
                    }
                    out.discover_artists.push((artist.summary(), of.clone()));
                }
            }
            Fetched::Trending { language, songs } => {
                for song in &songs {
                    out.candidates.push(Candidate::new(song.clone(), Source::Trending { language: language.clone() }));
                }
                out.trending.push((language, songs));
            }
            Fetched::Releases { language, songs, albums } => {
                for song in songs {
                    out.candidates.push(Candidate::new(song, Source::NewRelease { language: language.clone() }));
                }
                out.albums.extend(albums);
            }
            Fetched::Genre { id, label, songs } => {
                for song in songs {
                    out.candidates.push(Candidate::new(song, Source::Genre { id: id.clone(), label: label.clone() }));
                }
            }
        }
    }
    // Keep the listener's order of liked artists.
    out.liked_artists = plan.liked.iter().filter_map(|k| liked.remove(k)).collect();
    // Trending in the order of the listener's languages.
    out.trending.sort_by_key(|(language, _)| plan.languages.iter().position(|l| l == language).unwrap_or(usize::MAX));
    out
}

/// Songs completed by listeners who also completed the seeds.
async fn collaborative(state: &AppState, seeds: &[String]) -> (Vec<Candidate>, HashMap<String, Song>) {
    if seeds.is_empty() {
        return Default::default();
    }
    let neighbors = match taste::neighbors(&state.db, seeds, 60).await {
        Ok(rows) => rows,
        Err(error) => {
            tracing::warn!(%error, "collaborative neighbours unavailable");
            Vec::new()
        }
    };
    let mut keys: Vec<String> = seeds.to_vec();
    keys.extend(neighbors.iter().map(|(_, neighbor, _)| neighbor.clone()));
    let songs = catalog_fallback::songs(state, &keys).await;
    let strongest = neighbors.iter().map(|(_, _, s)| *s).fold(0.0_f64, f64::max);
    let candidates = neighbors
        .iter()
        .filter_map(|(seed, neighbor, strength)| {
            let song = songs.get(neighbor)?.clone();
            let seed_title = songs.get(seed).map_or_else(|| humanize_seokey(seed), |s| s.title.clone());
            let mut candidate = Candidate::new(song, Source::Collaborative { seed: seed_title });
            candidate.cf = if strongest > 0.0 { (strength / strongest).clamp(0.0, 1.0) } else { 0.0 };
            Some(candidate)
        })
        .collect();
    let seed_songs = seeds.iter().filter_map(|s| songs.get(s).map(|song| (s.clone(), song.clone()))).collect();
    (candidates, seed_songs)
}

// --- building ---------------------------------------------------------------------------

async fn build(
    state: &AppState,
    user_id: Uuid,
    prefs: Option<&PreferencesRecord>,
    today: NaiveDate,
    daypart: Daypart,
    refresh: bool,
) -> AppResult<PersonalHome> {
    let settings = users::settings(state, user_id).await?;
    let db = &state.db;
    let (rows, followed, disliked, ignored, recent, seeds) = tokio::try_join!(
        taste::profile(db, user_id, 400),
        preferences::followed_artists(db, user_id, 50),
        taste::disliked(db, user_id),
        taste::ignored_impressions(db, user_id, 3),
        taste::recently_played(db, user_id, 48),
        taste::positive_seeds(db, user_id, 20),
    )?;
    let mut profile = profile_from_rows(rows);
    overlay_preferences(&mut profile, prefs, &followed);
    let fallback = [settings.preferred_language.as_str(), state.config.default_language.as_str()];
    let languages = home_languages(prefs, &profile, &fallback);

    let mut seed = daily_seed(user_id, today);
    if refresh {
        seed ^= (Utc::now().timestamp() / 60) as u64;
    }

    // Liked artists: strongest affinities, ties rotating daily, then follows.
    let mut ranked: Vec<(String, f64)> = profile.top_artists(12);
    ranked.sort_by(|a, b| (b.1 + jitter(seed, &b.0) * 10.0).total_cmp(&(a.1 + jitter(seed, &a.0) * 10.0)));
    let mut liked: Vec<String> = ranked.into_iter().map(|(k, _)| k).take(6).collect();
    for seokey in &followed {
        if liked.len() >= 8 {
            break;
        }
        if !liked.contains(seokey) && profile.artist(seokey) > 0.0 {
            liked.push(seokey.clone());
        }
    }

    let (cf_candidates, seed_songs) = collaborative(state, &seeds).await;
    // Seed artists, most recent seed first: artist seokey → seed song title.
    let mut seed_artists: HashMap<String, String> = HashMap::new();
    let mut history_artists = Vec::new();
    for seokey in &seeds {
        if let Some(song) = seed_songs.get(seokey)
            && let Some(lead) = song.artists.first()
            && !seed_artists.contains_key(&lead.seokey)
        {
            seed_artists.insert(lead.seokey.clone(), song.title.clone());
            if !liked.contains(&lead.seokey) && history_artists.len() < 2 && profile.artist(&lead.seokey) >= 0.0 {
                history_artists.push(lead.seokey.clone());
            }
        }
    }

    let similar_seeds: Vec<(String, String)> =
        liked.iter().take(3).map(|k| (k.clone(), profile.artist_label(k))).collect();
    let mut genre_ids: Vec<String> = profile.top_genres(3).into_iter().map(|(k, _)| k).collect();
    if genre_ids.is_empty() {
        genre_ids = prefs.map(|p| p.genres.iter().take(3).cloned().collect()).unwrap_or_default();
    }
    if let Some(extra) = daypart.default_genres().iter().find(|g| !genre_ids.iter().any(|id| id == *g)) {
        genre_ids.push((*extra).to_owned());
    }
    let genres = genre_ids
        .iter()
        .filter_map(|id| genre_by_id(id))
        .map(|g| (g.id.to_owned(), g.label.to_owned(), g.search_term))
        .collect();

    let plan = Plan { liked, history_artists, similar_seeds, languages: &languages, genres };
    let mut gathered = gather(state, plan, &profile).await;
    gathered.candidates.extend(cf_candidates);
    let candidates = merge(std::mem::take(&mut gathered.candidates));

    let keys: Vec<String> = candidates.iter().map(|c| c.song.seokey.clone()).collect();
    profile.songs = taste::song_scores(db, user_id, &keys).await?.into_iter().collect();

    let ctx = ScoreContext {
        today: Some(today),
        daypart: Some(daypart),
        recently_played: recent.into_iter().collect(),
        disliked: disliked.into_iter().collect(),
        ignored_impressions: ignored.into_iter().collect(),
        languages: languages.iter().map(|l| l.to_lowercase()).collect(),
        allow_explicit: settings.explicit_content,
        seed,
    };
    let followed: HashSet<String> = followed.into_iter().collect();
    let assembly = Assembly {
        profile: &profile,
        ctx: &ctx,
        daypart,
        followed: &followed,
        seed_artists: &seed_artists,
        candidates,
        gathered,
    };
    let (sections, writes) = assemble(assembly);

    if !writes.is_empty() {
        let db = state.db.clone();
        tokio::spawn(async move {
            if let Err(error) = taste::record_recommendations(&db, user_id, &writes).await {
                tracing::warn!(%error, "failed to record recommendations");
            }
        });
    }

    Ok(PersonalHome {
        generated_at: Utc::now(),
        daypart,
        languages,
        cold_start: profile.is_cold(),
        taste: summary(&profile),
        sections,
    })
}

fn summary(profile: &TasteProfile) -> TasteSummary {
    TasteSummary {
        top_artists: profile.top_artists(5).into_iter().map(|(k, _)| profile.artist_label(&k)).collect(),
        top_genres: profile
            .top_genres(5)
            .into_iter()
            .map(|(k, _)| profile.genre_labels.get(&k).cloned().unwrap_or_else(|| label_for("genre", &k)))
            .collect(),
        top_languages: profile.top_languages(3).into_iter().map(|(k, _)| label_for("language", &k)).collect(),
    }
}

struct Assembly<'a> {
    profile: &'a TasteProfile,
    ctx: &'a ScoreContext,
    daypart: Daypart,
    followed: &'a HashSet<String>,
    /// Lead artist of a recently enjoyed song → that song's title.
    seed_artists: &'a HashMap<String, String>,
    candidates: Vec<Candidate>,
    gathered: Gathered,
}

fn recommended(scored: &Scored) -> RecommendedSong {
    RecommendedSong { song: scored.candidate.song.clone(), reason: scored.reason.clone(), score: round(scored.score) }
}

fn song_section(
    id: String,
    title: String,
    subtitle: Option<String>,
    songs: Vec<RecommendedSong>,
) -> Option<HomeSection> {
    (!songs.is_empty()).then(|| HomeSection {
        id,
        kind: SectionKind::Songs,
        title,
        subtitle,
        songs,
        artists: Vec::new(),
        albums: Vec::new(),
        mixes: Vec::new(),
    })
}

fn empty_section(id: &str, kind: SectionKind, title: &str, subtitle: Option<String>) -> HomeSection {
    HomeSection {
        id: id.to_owned(),
        kind,
        title: title.to_owned(),
        subtitle,
        songs: Vec::new(),
        artists: Vec::new(),
        albums: Vec::new(),
        mixes: Vec::new(),
    }
}

fn slug(value: &str) -> String {
    value
        .to_lowercase()
        .split(|c: char| !c.is_ascii_alphanumeric())
        .filter(|w| !w.is_empty())
        .collect::<Vec<_>>()
        .join("-")
}

/// Marks the picks as used and converts them.
fn take(picks: &[Scored], used: &mut HashSet<String>) -> Vec<RecommendedSong> {
    picks
        .iter()
        .map(|s| {
            used.insert(s.candidate.song.seokey.clone());
            recommended(s)
        })
        .collect()
}

/// Cuts the ranked pool into sections. Pure: no I/O.
fn assemble(a: Assembly<'_>) -> (Vec<HomeSection>, Vec<RecommendationWrite>) {
    let Assembly { profile, ctx, daypart, followed, seed_artists, candidates, gathered } = a;
    let scored: Vec<Scored> = candidates.iter().filter_map(|c| score(c, profile, ctx)).collect();
    let mut used: HashSet<String> = HashSet::new();
    let mut sections: Vec<HomeSection> = Vec::new();
    let remaining = |used: &HashSet<String>| -> Vec<Scored> {
        scored.iter().filter(|s| !used.contains(&s.candidate.song.seokey)).cloned().collect()
    };

    // Made for you: the best of everything, with exploration slots.
    let made = diversify(&scored, HOME_SONGS, 2, true);
    let songs = take(&made, &mut used);
    sections.extend(song_section(
        "made-for-you".into(),
        "Made for You".into(),
        Some(if profile.is_cold() {
            "Popular picks in your languages while we learn your taste".into()
        } else {
            "Fresh picks based on everything you play".into()
        }),
        songs,
    ));

    // Your favourite artists.
    let artists: Vec<RecommendedArtist> = gathered
        .liked_artists
        .iter()
        .take(MAX_ARTISTS_SHELF)
        .map(|artist| RecommendedArtist {
            seokey: artist.seokey.clone(),
            name: artist.name.clone(),
            artwork: artist.artwork.clone(),
            reason: if followed.contains(&artist.seokey) {
                format!("You follow {}", artist.name)
            } else {
                "In your rotation".into()
            },
        })
        .collect();
    if !artists.is_empty() {
        let mut section = empty_section("favorite-artists", SectionKind::Artists, "Your Favourite Artists", None);
        section.artists = artists;
        sections.push(section);
    }

    // Based on your listening history.
    let history_pool: Vec<Scored> = remaining(&used)
        .into_iter()
        .filter(|s| {
            s.candidate.has_source(|src| match src {
                Source::Collaborative { .. } => true,
                Source::Artist { seokey, .. } => seed_artists.contains_key(seokey),
                _ => false,
            })
        })
        .map(|mut s| {
            let collaborative = s.candidate.has_source(|src| matches!(src, Source::Collaborative { .. }));
            if !collaborative && let Some(title) = s.candidate.lead_artist().and_then(|a| seed_artists.get(a)) {
                s.reason = format!("Because you played {title}");
            }
            s
        })
        .collect();
    let picks = diversify(&history_pool, SHELF_SONGS, 2, false);
    let songs = take(&picks, &mut used);
    sections.extend(song_section(
        "based-on-history".into(),
        "Based on Your Listening History".into(),
        Some("More like what you have been playing".into()),
        songs,
    ));

    // Similar to your favourites.
    let similar_pool: Vec<Scored> = remaining(&used)
        .into_iter()
        .filter(|s| s.candidate.has_source(|src| matches!(src, Source::SimilarArtist { .. })))
        .collect();
    let picks = diversify(&similar_pool, SHELF_SONGS, 2, false);
    let songs = take(&picks, &mut used);
    sections.extend(song_section(
        "similar-to-favorites".into(),
        "Similar to Your Favourites".into(),
        Some("Sounds close to the artists you love".into()),
        songs,
    ));

    // Trending in your languages (first two languages).
    let scored_by_key: HashMap<&str, &Scored> = scored.iter().map(|s| (s.candidate.song.seokey.as_str(), s)).collect();
    for (language, songs) in gathered.trending.iter().take(2) {
        let picks: Vec<Scored> = songs
            .iter()
            .filter(|song| !used.contains(&song.seokey))
            .filter_map(|song| scored_by_key.get(song.seokey.as_str()).map(|s| (*s).clone()))
            .map(|mut s| {
                s.reason = format!("Trending in {language}");
                s
            })
            .take(TRENDING_SONGS)
            .collect();
        let songs = take(&picks, &mut used);
        sections.extend(song_section(
            format!("trending-{}", slug(language)),
            format!("Trending in {language}"),
            Some("What everyone is playing right now".into()),
            songs,
        ));
    }

    // Recommended for today: suits the part of the day.
    let today_pool: Vec<Scored> = remaining(&used)
        .into_iter()
        .map(|mut s| {
            let fits = song_genres(&s.candidate.song.genres)
                .iter()
                .any(|(id, _)| daypart.default_genres().contains(&id.as_str()));
            if fits {
                s.score += 0.12;
            }
            s.score += 0.05 * freshness(&s.candidate.song, ctx.today);
            s
        })
        .collect();
    let picks = diversify(&today_pool, SHELF_SONGS, 2, false);
    let songs = take(&picks, &mut used);
    sections.extend(song_section(
        "recommended-today".into(),
        "Recommended for Today".into(),
        Some(daypart.mood().into()),
        songs,
    ));

    // Discover new artists.
    let mut seen_artists: HashSet<String> = gathered.liked_artists.iter().map(|a| a.seokey.clone()).collect();
    let mut discover: Vec<RecommendedArtist> = Vec::new();
    for (artist, of) in &gathered.discover_artists {
        if discover.len() >= MAX_ARTISTS_SHELF {
            break;
        }
        if profile.artist(&artist.seokey) <= 0.1 && seen_artists.insert(artist.seokey.clone()) {
            discover.push(RecommendedArtist {
                seokey: artist.seokey.clone(),
                name: artist.name.clone(),
                artwork: artist.artwork.clone(),
                reason: format!("Similar to {of}"),
            });
        }
    }
    let mut by_score: Vec<&Scored> = scored.iter().filter(|s| s.familiarity <= 0.05).collect();
    by_score.sort_by(|x, y| y.score.total_cmp(&x.score));
    for s in by_score {
        if discover.len() >= MAX_ARTISTS_SHELF {
            break;
        }
        let song = &s.candidate.song;
        let (Some(lead), Some(image)) = (song.artists.first(), song.artist_image.as_deref()) else {
            continue;
        };
        if profile.artist(&lead.seokey) > 0.1 || !seen_artists.insert(lead.seokey.clone()) {
            continue;
        }
        let reason = s
            .candidate
            .sources
            .iter()
            .find_map(|src| match src {
                Source::Trending { language } => Some(format!("Popular in {language}")),
                Source::Genre { label, .. } => Some(format!("{label} artist")),
                Source::NewRelease { language } => Some(format!("New in {language}")),
                _ => None,
            })
            .unwrap_or_else(|| "New to you".into());
        discover.push(RecommendedArtist {
            seokey: lead.seokey.clone(),
            name: lead.name.clone(),
            artwork: Artwork::from_single(image),
            reason,
        });
    }
    if !discover.is_empty() {
        let mut section = empty_section(
            "discover-artists",
            SectionKind::Artists,
            "Discover New Artists",
            Some("Artists you have not played yet".into()),
        );
        section.artists = discover;
        sections.push(section);
    }

    // Daily mixes: built around favourite artists, or genres while cold.
    let mixes = daily_mixes(&scored, &gathered.liked_artists, profile, ctx.seed);
    if !mixes.is_empty() {
        let mut section =
            empty_section("daily-mixes", SectionKind::Mixes, "Daily Mix", Some("Refreshed every day".into()));
        section.mixes = mixes;
        sections.push(section);
    }

    // New releases for you.
    let mut seen_albums = HashSet::new();
    let mut albums: Vec<(f64, usize, Album)> = gathered
        .albums
        .iter()
        .enumerate()
        .filter(|(_, album)| ctx.allow_explicit || !album.is_explicit)
        .filter(|(_, album)| seen_albums.insert(album.seokey.clone()))
        .map(|(i, album)| {
            let affinity = album.artists.iter().map(|a| profile.artist(&a.seokey)).fold(0.0_f64, f64::max);
            let language = album.language.as_deref().map_or(0.0, |l| profile.language(l));
            (affinity + 0.3 * language, i, album.summary())
        })
        .filter(|(score, _, _)| *score > -0.3)
        .collect();
    albums.sort_by(|x, y| y.0.total_cmp(&x.0).then(x.1.cmp(&y.1)));
    if !albums.is_empty() {
        let mut section = empty_section(
            "new-releases",
            SectionKind::Albums,
            "New Releases for You",
            Some("Just out in your languages".into()),
        );
        section.albums = albums.into_iter().take(MAX_ARTISTS_SHELF).map(|(_, _, a)| a).collect();
        sections.push(section);
    }

    // Shelves are cut in the order that keeps each one full; show them in
    // the reading order.
    sections.sort_by_key(|s| section_rank(&s.id));

    let mut writes: Vec<RecommendationWrite> = Vec::new();
    let mut written = HashSet::new();
    for section in &sections {
        for item in &section.songs {
            if written.insert(item.song.seokey.clone()) {
                writes.push(RecommendationWrite {
                    song_seokey: item.song.seokey.clone(),
                    section: section.id.clone(),
                    reason: item.reason.clone(),
                    score: item.score,
                });
            }
        }
    }
    (sections, writes)
}

/// What a daily mix is built around: its id, title, which candidates belong
/// to it, and its cover.
type MixAnchor = (String, String, Box<dyn Fn(&Scored) -> bool>, Option<Artwork>);

fn daily_mixes(scored: &[Scored], liked: &[Artist], profile: &TasteProfile, seed: u64) -> Vec<Mix> {
    let mut mixes = Vec::new();
    let mut anchors: Vec<MixAnchor> = Vec::new();
    for artist in liked.iter().take(3) {
        let (seokey, name) = (artist.seokey.clone(), artist.name.clone());
        let (key, of) = (seokey.clone(), name.clone());
        let belongs = move |s: &Scored| {
            s.candidate.has_source(|src| match src {
                Source::Artist { seokey, .. } => *seokey == key,
                Source::SimilarArtist { of: similar_of, .. } => *similar_of == of,
                _ => false,
            })
        };
        let artwork = (!artist.artwork.is_empty()).then(|| artist.artwork.clone());
        anchors.push((seokey, name, Box::new(belongs), artwork));
    }
    if anchors.is_empty() {
        for (id, _) in profile.top_genres(3) {
            let label = profile.genre_labels.get(&id).cloned().unwrap_or_else(|| label_for("genre", &id));
            let key = id.clone();
            let belongs = move |s: &Scored| song_genres(&s.candidate.song.genres).iter().any(|(g, _)| *g == key);
            anchors.push((id, label, Box::new(belongs), None));
        }
    }
    for (anchor, name, belongs, artwork) in anchors {
        let pool: Vec<Scored> = scored
            .iter()
            .filter(|s| belongs(s))
            .cloned()
            .map(|mut s| {
                // Same day, same mix; a new mix tomorrow.
                s.score += jitter(seed, &format!("{anchor}:{}", s.candidate.song.seokey)) * 5.0;
                s
            })
            .collect();
        let picks = diversify(&pool, MIX_SONGS, 6, false);
        if picks.len() < MIN_MIX_SONGS {
            continue;
        }
        let mut names: Vec<String> = vec![name.clone()];
        for s in &picks {
            if let Some(artist) = s.candidate.song.artists.first()
                && !names.contains(&artist.name)
                && names.len() < 3
            {
                names.push(artist.name.clone());
            }
        }
        let subtitle = match names.len() {
            1 => format!("{} mix", names[0]),
            _ => format!("{} and more", names.join(", ")),
        };
        let artwork = artwork.unwrap_or_else(|| picks[0].candidate.song.artwork.clone());
        let n = mixes.len() + 1;
        mixes.push(Mix {
            id: format!("daily-mix-{n}"),
            title: format!("Daily Mix {n}"),
            subtitle,
            artwork,
            songs: picks.into_iter().map(|s| s.candidate.song).collect(),
        });
    }
    mixes
}

// --- history-based sections (never cached) ------------------------------------------------

async fn history_sections(state: &AppState, user_id: Uuid) -> AppResult<Vec<HomeSection>> {
    let (unfinished, recent) =
        tokio::try_join!(taste::unfinished(&state.db, user_id, 14, 10), taste::recent_songs(&state.db, user_id, 20))?;
    if unfinished.is_empty() && recent.is_empty() {
        return Ok(Vec::new());
    }
    let mut keys = unfinished.clone();
    keys.extend(recent.iter().cloned());
    let songs = catalog_fallback::songs(state, &keys).await;
    let shelf = |keys: &[String], reason: &str| -> Vec<RecommendedSong> {
        keys.iter()
            .filter_map(|k| songs.get(k))
            .map(|song| RecommendedSong { song: song.clone(), reason: reason.to_owned(), score: 0.0 })
            .collect()
    };
    let mut sections = Vec::new();
    sections.extend(song_section(
        "continue-listening".into(),
        "Continue Listening".into(),
        Some("Pick up where you left off".into()),
        shelf(&unfinished, "Pick up where you left off"),
    ));
    sections.extend(song_section(
        "recently-played".into(),
        "Recently Played".into(),
        None,
        shelf(&recent, "Played recently"),
    ));
    Ok(sections)
}

fn section_rank(id: &str) -> u8 {
    match id {
        "made-for-you" => 0,
        "continue-listening" => 1,
        "favorite-artists" => 2,
        "recommended-today" => 3,
        "based-on-history" => 4,
        "discover-artists" => 5,
        id if id.starts_with("trending-") => 6,
        "recently-played" => 7,
        "similar-to-favorites" => 8,
        "daily-mixes" => 9,
        "new-releases" => 10,
        _ => 11,
    }
}

fn with_sections(mut home: PersonalHome, fresh: Vec<HomeSection>) -> PersonalHome {
    home.sections.extend(fresh);
    home.sections.sort_by_key(|s| section_rank(&s.id));
    home
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::models::music::ArtistRef;

    fn song(seokey: &str, artist: &str, genres: &[&str], language: &str) -> Song {
        Song {
            seokey: seokey.into(),
            track_id: None,
            title: seokey.to_uppercase(),
            artist_names: artist.into(),
            artists: vec![ArtistRef { seokey: artist.into(), id: None, name: humanize_seokey(artist) }],
            album: None,
            duration_seconds: Some(200),
            genres: genres.iter().map(|g| (*g).to_owned()).collect(),
            language: Some(language.into()),
            label: None,
            release_date: None,
            is_explicit: false,
            play_count: Some("1M+".into()),
            favorite_count: None,
            artwork: Artwork::from_single("https://img/x.jpg"),
            artist_image: Some(format!("https://img/{artist}.jpg")),
            provider_url: None,
        }
    }

    fn artist(seokey: &str) -> Artist {
        Artist {
            seokey: seokey.into(),
            artist_id: None,
            name: humanize_seokey(seokey),
            song_count: None,
            album_count: None,
            favorite_count: None,
            artwork: Artwork::from_single(&format!("https://img/{seokey}.jpg")),
            provider_url: None,
            top_tracks: None,
            total_tracks: None,
        }
    }

    fn fixture() -> (TasteProfile, Vec<Candidate>, Gathered) {
        let mut profile = TasteProfile::default();
        profile.artists.insert("liked".into(), 8.0);
        profile.artists.insert("skipped-artist".into(), -6.0);
        profile.genres.insert("romantic".into(), 4.0);
        profile.languages.insert("hindi".into(), 4.0);
        let mut candidates = Vec::new();
        for i in 0..8 {
            candidates.push(Candidate::new(
                song(&format!("liked-{i}"), "liked", &["Romantic"], "Hindi"),
                Source::Artist { seokey: "liked".into(), name: "Liked".into() },
            ));
        }
        for i in 0..8 {
            candidates.push(Candidate::new(
                song(&format!("similar-{i}"), &format!("sim-{}", i % 3), &["Romantic"], "Hindi"),
                Source::SimilarArtist { seokey: format!("sim-{}", i % 3), of: "Liked".into() },
            ));
        }
        let trending: Vec<Song> =
            (0..20).map(|i| song(&format!("trend-{i}"), &format!("pop-{}", i % 6), &["Pop"], "Hindi")).collect();
        for s in &trending {
            candidates.push(Candidate::new(s.clone(), Source::Trending { language: "Hindi".into() }));
        }
        candidates.push(Candidate::new(
            song("skipped-song", "skipped-artist", &["Pop"], "Hindi"),
            Source::Trending { language: "Hindi".into() },
        ));
        let gathered = Gathered {
            candidates: Vec::new(),
            liked_artists: vec![artist("liked")],
            discover_artists: vec![(artist("sim-0"), "Liked".into())],
            trending: vec![("Hindi".into(), trending)],
            albums: Vec::new(),
        };
        (profile, candidates, gathered)
    }

    #[test]
    fn sections_do_not_repeat_songs_and_respect_dislikes() {
        let (profile, candidates, gathered) = fixture();
        let ctx = ScoreContext {
            disliked: ["trend-0".to_owned()].into_iter().collect(),
            languages: vec!["hindi".into()],
            allow_explicit: true,
            ..Default::default()
        };
        let followed: HashSet<String> = ["liked".to_owned()].into_iter().collect();
        let seeds = HashMap::new();
        let (sections, writes) = assemble(Assembly {
            profile: &profile,
            ctx: &ctx,
            daypart: Daypart::Evening,
            followed: &followed,
            seed_artists: &seeds,
            candidates: merge(candidates),
            gathered,
        });
        let ids: Vec<&str> = sections.iter().map(|s| s.id.as_str()).collect();
        assert_eq!(ids[0], "made-for-you");
        assert!(ids.contains(&"favorite-artists"));
        assert!(ids.contains(&"trending-hindi"));
        assert!(ids.contains(&"discover-artists"));

        let mut seen = HashSet::new();
        for section in &sections {
            for item in &section.songs {
                assert!(seen.insert(item.song.seokey.clone()), "{} repeated", item.song.seokey);
                assert_ne!(item.song.seokey, "trend-0", "disliked song recommended");
            }
        }
        assert_eq!(writes.len(), seen.len());
        let made = &sections[0];
        assert!(made.songs.len() <= HOME_SONGS);
        // At most two songs per lead artist in "Made for you".
        let mut per_artist: HashMap<&str, usize> = HashMap::new();
        for item in &made.songs {
            *per_artist.entry(item.song.artists[0].seokey.as_str()).or_default() += 1;
        }
        assert!(per_artist.values().all(|n| *n <= 2), "{per_artist:?}");
        assert_eq!(sections.iter().find(|s| s.id == "favorite-artists").unwrap().artists[0].reason, "You follow Liked");
    }

    #[test]
    fn mixes_need_enough_songs() {
        let (profile, candidates, gathered) = fixture();
        let ctx = ScoreContext { allow_explicit: true, ..Default::default() };
        let scored: Vec<Scored> = merge(candidates).iter().filter_map(|c| score(c, &profile, &ctx)).collect();
        let mixes = daily_mixes(&scored, &gathered.liked_artists, &profile, 7);
        assert_eq!(mixes.len(), 1);
        assert!(mixes[0].songs.len() >= MIN_MIX_SONGS);
        assert!(mixes[0].subtitle.starts_with("Liked"));
        // Different days give a different order.
        let other = daily_mixes(&scored, &gathered.liked_artists, &profile, 8);
        let keys = |m: &Mix| m.songs.iter().map(|s| s.seokey.clone()).collect::<Vec<_>>();
        assert_ne!(keys(&mixes[0]), keys(&other[0]));
        assert!(daily_mixes(&scored[..3], &gathered.liked_artists, &profile, 7).is_empty());
    }

    #[test]
    fn history_sections_slot_into_place() {
        let home = PersonalHome {
            generated_at: Utc::now(),
            daypart: Daypart::Night,
            languages: vec!["Hindi".into()],
            cold_start: false,
            taste: TasteSummary { top_artists: vec![], top_genres: vec![], top_languages: vec![] },
            sections: vec![
                empty_section("made-for-you", SectionKind::Songs, "Made for You", None),
                empty_section("trending-hindi", SectionKind::Songs, "Trending", None),
                empty_section("new-releases", SectionKind::Albums, "New", None),
            ],
        };
        let fresh = vec![
            empty_section("continue-listening", SectionKind::Songs, "Continue", None),
            empty_section("recently-played", SectionKind::Songs, "Recent", None),
        ];
        let ids: Vec<String> = with_sections(home, fresh).sections.into_iter().map(|s| s.id).collect();
        assert_eq!(ids, ["made-for-you", "continue-listening", "trending-hindi", "recently-played", "new-releases"]);
    }

    #[test]
    fn preferences_fill_gaps_in_the_learned_profile() {
        let prefs = PreferencesRecord {
            languages: vec!["Tamil".into(), "Hindi".into()],
            genres: vec!["lofi".into(), "not-a-genre".into()],
            onboarding_completed_at: None,
            utc_offset_minutes: None,
            taste_version: 1,
            updated_at: None,
        };
        let mut profile = TasteProfile::default();
        profile.languages.insert("hindi".into(), -1.0);
        overlay_preferences(&mut profile, Some(&prefs), &["arijit-singh".to_owned()]);
        assert_eq!(profile.languages["tamil"], 4.0);
        assert_eq!(profile.languages["hindi"], -1.0, "learned values win");
        assert_eq!(profile.genres["lofi"], 2.5);
        assert!(!profile.genres.contains_key("not-a-genre"));
        assert_eq!(profile.artists["arijit-singh"], 4.0);
        assert_eq!(home_languages(Some(&prefs), &profile, &["English"]), vec!["Tamil", "Hindi"]);
        assert_eq!(home_languages(None, &TasteProfile::default(), &["malayalam"]), vec!["Malayalam"]);
    }
}
