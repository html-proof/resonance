//! Candidate scoring and re-ranking. Pure functions: no I/O, fully unit-tested.
//!
//! A candidate song is scored as a weighted blend of
//!
//! * artist affinity (followed, liked, completed, skipped artists),
//! * genre and language affinity (onboarding picks plus learned listening),
//! * the song's own affinity (replays raise it, skips and dislikes lower it),
//! * collaborative evidence (listeners with overlapping taste completed it),
//! * popularity and freshness,
//!
//! minus penalties for songs heard very recently or shown repeatedly without
//! a play. Re-ranking then limits songs per artist and reserves slots for
//! exploration, so the feed does not collapse onto a handful of artists.

use std::{
    collections::{HashMap, HashSet},
    hash::{DefaultHasher, Hash, Hasher},
};

use chrono::{Datelike, NaiveDate};

use super::taxonomy::{Daypart, song_genres};
use crate::models::music::Song;

/// Decayed affinity scores per dimension (keys as stored in `user_taste`).
#[derive(Debug, Clone, Default)]
pub struct TasteProfile {
    pub artists: HashMap<String, f64>,
    pub artist_labels: HashMap<String, String>,
    pub genres: HashMap<String, f64>,
    pub genre_labels: HashMap<String, String>,
    /// Lowercase language name → score.
    pub languages: HashMap<String, f64>,
    /// `"{daypart}:{genre}"` → score.
    pub dayparts: HashMap<String, f64>,
    /// Song seokey → score (only loaded for candidates).
    pub songs: HashMap<String, f64>,
}

/// Squashes an unbounded score into (-1, 1); `scale` is the score at which
/// affinity reaches about 0.76.
fn squash(value: Option<&f64>, scale: f64) -> f64 {
    value.map_or(0.0, |v| (v / scale).tanh())
}

fn top(map: &HashMap<String, f64>, n: usize, min: f64) -> Vec<(String, f64)> {
    let mut items: Vec<(String, f64)> = map.iter().filter(|(_, v)| **v > min).map(|(k, v)| (k.clone(), *v)).collect();
    items.sort_by(|a, b| b.1.total_cmp(&a.1).then_with(|| a.0.cmp(&b.0)));
    items.truncate(n);
    items
}

impl TasteProfile {
    pub fn artist(&self, seokey: &str) -> f64 {
        squash(self.artists.get(seokey), 6.0)
    }

    pub fn genre(&self, id: &str) -> f64 {
        squash(self.genres.get(id), 5.0)
    }

    pub fn language(&self, language: &str) -> f64 {
        squash(self.languages.get(&language.to_lowercase()), 5.0)
    }

    pub fn song(&self, seokey: &str) -> f64 {
        squash(self.songs.get(seokey), 4.0)
    }

    pub fn daypart(&self, part: Daypart, genre: &str) -> f64 {
        squash(self.dayparts.get(&format!("{}:{genre}", part.as_str())), 3.0)
    }

    pub fn top_artists(&self, n: usize) -> Vec<(String, f64)> {
        top(&self.artists, n, 0.25)
    }

    pub fn top_genres(&self, n: usize) -> Vec<(String, f64)> {
        top(&self.genres, n, 0.25)
    }

    pub fn top_languages(&self, n: usize) -> Vec<(String, f64)> {
        top(&self.languages, n, 0.25)
    }

    /// Nothing learned yet: rely on popularity and onboarding choices.
    pub fn is_cold(&self) -> bool {
        self.top_artists(1).is_empty() && self.top_genres(1).is_empty()
    }

    pub fn artist_label(&self, seokey: &str) -> String {
        self.artist_labels.get(seokey).cloned().unwrap_or_else(|| crate::models::music::humanize_seokey(seokey))
    }
}

/// Where a candidate came from. A song can have several sources.
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub enum Source {
    /// Top tracks of an artist the listener likes.
    Artist {
        seokey: String,
        name: String,
    },
    /// Top tracks of an artist similar to one the listener likes.
    SimilarArtist {
        seokey: String,
        of: String,
    },
    Trending {
        language: String,
    },
    NewRelease {
        language: String,
    },
    Genre {
        id: String,
        label: String,
    },
    /// Completed by listeners who also completed `seed`.
    Collaborative {
        seed: String,
    },
}

impl Source {
    /// Sources that introduce music the listener has not engaged with.
    pub fn is_exploration(&self) -> bool {
        matches!(self, Self::SimilarArtist { .. } | Self::Genre { .. } | Self::Trending { .. })
    }

    fn bonus(&self) -> f64 {
        match self {
            Self::Artist { .. } | Self::Collaborative { .. } => 0.05,
            Self::SimilarArtist { .. } | Self::Genre { .. } => 0.03,
            Self::Trending { .. } | Self::NewRelease { .. } => 0.02,
        }
    }
}

#[derive(Debug, Clone)]
pub struct Candidate {
    pub song: Song,
    pub sources: Vec<Source>,
    /// Collaborative-filtering strength in [0, 1].
    pub cf: f64,
}

impl Candidate {
    pub fn new(song: Song, source: Source) -> Self {
        Self { song, sources: vec![source], cf: 0.0 }
    }

    pub fn lead_artist(&self) -> Option<&str> {
        self.song.artists.first().map(|a| a.seokey.as_str())
    }

    pub fn has_source(&self, predicate: impl Fn(&Source) -> bool) -> bool {
        self.sources.iter().any(predicate)
    }
}

/// Merges candidates by seokey, keeping every source and the strongest CF.
pub fn merge(candidates: impl IntoIterator<Item = Candidate>) -> Vec<Candidate> {
    let mut index: HashMap<String, usize> = HashMap::new();
    let mut out: Vec<Candidate> = Vec::new();
    for candidate in candidates {
        match index.get(&candidate.song.seokey) {
            Some(&i) => {
                let existing = &mut out[i];
                for source in candidate.sources {
                    if !existing.sources.contains(&source) {
                        existing.sources.push(source);
                    }
                }
                existing.cf = existing.cf.max(candidate.cf);
            }
            None => {
                index.insert(candidate.song.seokey.clone(), out.len());
                out.push(candidate);
            }
        }
    }
    out
}

/// Request-specific facts used while scoring.
#[derive(Debug, Clone, Default)]
pub struct ScoreContext {
    pub today: Option<NaiveDate>,
    pub daypart: Option<Daypart>,
    /// Songs played in the last two days.
    pub recently_played: HashSet<String>,
    /// "Not interested" songs: never returned.
    pub disliked: HashSet<String>,
    /// Times a song was recommended without being played.
    pub ignored_impressions: HashMap<String, i32>,
    /// Lowercase preferred languages.
    pub languages: Vec<String>,
    pub allow_explicit: bool,
    /// Varies the exploration jitter per listener and day.
    pub seed: u64,
}

#[derive(Debug, Clone)]
pub struct Scored {
    pub candidate: Candidate,
    pub score: f64,
    pub reason: String,
    /// Artist affinity of the lead artist, for exploration decisions.
    pub familiarity: f64,
}

/// Popularity in [0, 1] from the provider's play-count bucket ("9M+") or
/// favourite count.
pub fn popularity(song: &Song) -> f64 {
    let plays = song.play_count.as_deref().and_then(parse_count).map(|n| (n.max(1.0).log10() / 9.0).clamp(0.0, 1.0));
    let favourites = song.favorite_count.map(|n| ((n.max(1) as f64).log10() / 6.0).clamp(0.0, 1.0));
    plays.unwrap_or(0.0).max(favourites.unwrap_or(0.0))
}

fn parse_count(raw: &str) -> Option<f64> {
    let cleaned: String = raw.trim().trim_start_matches('<').trim_end_matches('+').replace(',', "");
    let (digits, multiplier) = match cleaned.chars().last()? {
        'K' | 'k' => (&cleaned[..cleaned.len() - 1], 1e3),
        'M' | 'm' => (&cleaned[..cleaned.len() - 1], 1e6),
        'B' | 'b' => (&cleaned[..cleaned.len() - 1], 1e9),
        _ => (cleaned.as_str(), 1.0),
    };
    digits.trim().parse::<f64>().ok().map(|n| n * multiplier)
}

/// 1 for songs released in the last 60 days, fading to 0 after a year.
pub fn freshness(song: &Song, today: Option<NaiveDate>) -> f64 {
    let (Some(today), Some(raw)) = (today, song.release_date.as_deref()) else {
        return 0.0;
    };
    let Some(released) = parse_date(raw) else {
        return 0.0;
    };
    let days = (today - released).num_days();
    match days {
        d if d < 0 => 0.5,
        0..=60 => 1.0,
        61..=365 => 1.0 - (days - 60) as f64 / 305.0,
        _ => 0.0,
    }
}

fn parse_date(raw: &str) -> Option<NaiveDate> {
    let raw = raw.trim();
    NaiveDate::parse_from_str(raw, "%Y-%m-%d")
        .ok()
        .or_else(|| NaiveDate::parse_from_str(raw.get(..10)?, "%Y-%m-%d").ok())
        .or_else(|| raw.get(..4)?.parse::<i32>().ok().and_then(|y| NaiveDate::from_ymd_opt(y, 1, 1)))
}

/// Deterministic noise in [0, 0.04) per seed and key.
pub fn jitter(seed: u64, key: &str) -> f64 {
    let mut hasher = DefaultHasher::new();
    seed.hash(&mut hasher);
    key.hash(&mut hasher);
    (hasher.finish() % 10_000) as f64 / 10_000.0 * 0.04
}

/// A seed that changes every day for each listener.
pub fn daily_seed(user: uuid::Uuid, today: NaiveDate) -> u64 {
    let mut hasher = DefaultHasher::new();
    user.hash(&mut hasher);
    today.num_days_from_ce().hash(&mut hasher);
    hasher.finish()
}

/// Scores a candidate, or `None` when it must not be recommended.
pub fn score(candidate: &Candidate, profile: &TasteProfile, ctx: &ScoreContext) -> Option<Scored> {
    let song = &candidate.song;
    if ctx.disliked.contains(&song.seokey) || (song.is_explicit && !ctx.allow_explicit) {
        return None;
    }
    let song_affinity = profile.song(&song.seokey);
    if song_affinity < -0.5 {
        // Skipped repeatedly or disliked.
        return None;
    }

    let artist = song
        .artists
        .iter()
        .enumerate()
        .map(|(i, a)| profile.artist(&a.seokey) * if i == 0 { 1.0 } else { 0.6 })
        .fold(0.0_f64, |best, v| if v.abs() > best.abs() { v } else { best });
    let genres = song_genres(&song.genres);
    let genre = if genres.is_empty() {
        0.0
    } else {
        genres.iter().map(|(id, _)| profile.genre(id)).sum::<f64>() / genres.len() as f64
    };
    let language_name = song.language.as_deref().unwrap_or_default().to_lowercase();
    let language = if language_name.is_empty() { 0.0 } else { profile.language(&language_name) };
    let daypart = match (ctx.daypart, genres.is_empty()) {
        (Some(part), false) => genres.iter().map(|(id, _)| profile.daypart(part, id)).fold(0.0, f64::max),
        _ => 0.0,
    };

    let mut value = 0.32 * artist
        + 0.18 * genre
        + 0.14 * language
        + 0.12 * popularity(song)
        + 0.14 * candidate.cf
        + 0.05 * freshness(song, ctx.today)
        + 0.05 * song_affinity
        + 0.04 * daypart
        + candidate.sources.iter().map(Source::bonus).fold(0.0, f64::max)
        + jitter(ctx.seed, &song.seokey);

    if ctx.recently_played.contains(&song.seokey) {
        value -= 0.25;
    }
    if let Some(&ignored) = ctx.ignored_impressions.get(&song.seokey)
        && ignored >= 3
    {
        value -= 0.08 * f64::from((ignored - 2).min(4));
    }
    if !ctx.languages.is_empty()
        && !language_name.is_empty()
        && !ctx.languages.contains(&language_name)
        && language <= 0.0
    {
        value -= 0.15;
    }

    Some(Scored { reason: reason(candidate, profile), candidate: candidate.clone(), score: value, familiarity: artist })
}

/// A short, human explanation of the strongest source.
pub fn reason(candidate: &Candidate, profile: &TasteProfile) -> String {
    let liked_artist = candidate
        .sources
        .iter()
        .filter_map(|s| match s {
            Source::Artist { seokey, name } => Some((profile.artist(seokey), name)),
            _ => None,
        })
        .max_by(|a, b| a.0.total_cmp(&b.0));
    if let Some((_, name)) = liked_artist {
        return format!("Because you like {name}");
    }
    for source in &candidate.sources {
        if let Source::Collaborative { seed } = source {
            return format!("Listeners who enjoyed {seed} also played this");
        }
    }
    for source in &candidate.sources {
        match source {
            Source::SimilarArtist { of, .. } => return format!("Similar to {of}"),
            Source::Genre { label, .. } => return format!("{label} pick for you"),
            _ => {}
        }
    }
    for source in &candidate.sources {
        match source {
            Source::NewRelease { language } => return format!("New in {language}"),
            Source::Trending { language } => return format!("Trending in {language}"),
            _ => {}
        }
    }
    "Recommended for you".into()
}

/// Greedy re-rank: highest score first, a repeated lead artist loses 0.12 per
/// earlier pick and is capped at `max_per_artist`. When `explore` is set, about
/// a fifth of the slots go to the best unfamiliar candidates.
pub fn diversify(scored: &[Scored], limit: usize, max_per_artist: usize, explore: bool) -> Vec<Scored> {
    let mut pool: Vec<&Scored> = scored.iter().collect();
    pool.sort_by(|a, b| b.score.total_cmp(&a.score));

    let explore_slots = if explore { limit / 5 } else { 0 };
    let mut picked: Vec<Scored> = Vec::with_capacity(limit);
    let mut per_artist: HashMap<String, usize> = HashMap::new();
    let mut taken: HashSet<String> = HashSet::new();

    let mut take_from = |pool: &mut Vec<&Scored>, wanted: usize, picked: &mut Vec<Scored>, only_new: bool| {
        let mut added = 0;
        while added < wanted {
            let best = pool
                .iter()
                .enumerate()
                .filter(|(_, s)| !taken.contains(&s.candidate.song.seokey))
                .filter(|(_, s)| !only_new || (s.familiarity <= 0.1 && s.candidate.has_source(Source::is_exploration)))
                .filter(|(_, s)| {
                    s.candidate.lead_artist().is_none_or(|a| per_artist.get(a).copied().unwrap_or(0) < max_per_artist)
                })
                .map(|(i, s)| {
                    let repeats = s.candidate.lead_artist().and_then(|a| per_artist.get(a)).copied().unwrap_or(0);
                    (i, s.score - 0.12 * repeats as f64)
                })
                .max_by(|a, b| a.1.total_cmp(&b.1));
            let Some((index, _)) = best else { break };
            let chosen = pool.remove(index);
            taken.insert(chosen.candidate.song.seokey.clone());
            if let Some(artist) = chosen.candidate.lead_artist() {
                *per_artist.entry(artist.to_owned()).or_default() += 1;
            }
            picked.push(chosen.clone());
            added += 1;
        }
    };

    take_from(&mut pool, limit - explore_slots, &mut picked, false);
    let mut discoveries = Vec::new();
    take_from(&mut pool, explore_slots, &mut discoveries, true);
    // Fill any slots exploration could not.
    let missing = limit.saturating_sub(picked.len() + discoveries.len());
    take_from(&mut pool, missing, &mut picked, false);

    // Spread discoveries through the list (positions 3, 7, 11, ...).
    for (n, discovery) in discoveries.into_iter().enumerate() {
        let position = (3 + n * 4).min(picked.len());
        picked.insert(position, discovery);
    }
    picked
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::models::music::{ArtistRef, Artwork};

    pub fn song(seokey: &str, artist: &str, genres: &[&str], language: &str) -> Song {
        Song {
            seokey: seokey.into(),
            track_id: None,
            title: seokey.into(),
            artist_names: artist.into(),
            artists: vec![ArtistRef { seokey: artist.into(), id: None, name: artist.into() }],
            album: None,
            duration_seconds: Some(200),
            genres: genres.iter().map(|g| (*g).to_owned()).collect(),
            language: Some(language.into()),
            label: None,
            release_date: None,
            is_explicit: false,
            play_count: Some("1M+".into()),
            favorite_count: None,
            artwork: Artwork::default(),
            artist_image: None,
            provider_url: None,
        }
    }

    fn ctx() -> ScoreContext {
        ScoreContext { allow_explicit: true, ..Default::default() }
    }

    fn trending(s: Song) -> Candidate {
        Candidate::new(s, Source::Trending { language: "Malayalam".into() })
    }

    #[test]
    fn liked_artists_and_genres_rank_first() {
        let mut profile = TasteProfile::default();
        profile.artists.insert("arijit".into(), 8.0);
        profile.genres.insert("romantic".into(), 6.0);
        profile.languages.insert("malayalam".into(), 4.0);
        let liked = score(&trending(song("a", "arijit", &["Romantic"], "Hindi")), &profile, &ctx()).unwrap();
        let genre_only = score(&trending(song("b", "other", &["Romantic"], "Malayalam")), &profile, &ctx()).unwrap();
        let neither = score(&trending(song("c", "nobody", &["Rock"], "English")), &profile, &ctx()).unwrap();
        assert!(liked.score > genre_only.score, "{} > {}", liked.score, genre_only.score);
        assert!(genre_only.score > neither.score);
    }

    #[test]
    fn dislikes_explicit_and_repeated_skips_are_excluded() {
        let mut profile = TasteProfile::default();
        let mut context = ctx();
        context.disliked.insert("hated".into());
        assert!(score(&trending(song("hated", "x", &[], "Hindi")), &profile, &context).is_none());

        profile.songs.insert("skipped".into(), -6.0);
        assert!(score(&trending(song("skipped", "x", &[], "Hindi")), &profile, &context).is_none());

        let mut explicit = song("explicit", "x", &[], "Hindi");
        explicit.is_explicit = true;
        context.allow_explicit = false;
        assert!(score(&trending(explicit.clone()), &profile, &context).is_none());
        context.allow_explicit = true;
        assert!(score(&trending(explicit), &profile, &context).is_some());
    }

    #[test]
    fn recent_plays_and_ignored_impressions_are_penalised() {
        let profile = TasteProfile::default();
        let base = score(&trending(song("s", "x", &[], "Hindi")), &profile, &ctx()).unwrap().score;
        let mut context = ctx();
        context.recently_played.insert("s".into());
        assert!(score(&trending(song("s", "x", &[], "Hindi")), &profile, &context).unwrap().score < base);
        let mut context = ctx();
        context.ignored_impressions.insert("s".into(), 5);
        assert!(score(&trending(song("s", "x", &[], "Hindi")), &profile, &context).unwrap().score < base);
    }

    #[test]
    fn unpreferred_languages_are_penalised_until_learned() {
        let mut profile = TasteProfile::default();
        let mut context = ctx();
        context.languages = vec!["malayalam".into()];
        let tamil = score(&trending(song("t", "x", &[], "Tamil")), &profile, &context).unwrap().score;
        let malayalam = score(&trending(song("m", "x", &[], "Malayalam")), &profile, &context).unwrap().score;
        assert!(malayalam > tamil + 0.1);
        // Listening to Tamil music lifts it.
        profile.languages.insert("tamil".into(), 3.0);
        let learned = score(&trending(song("t", "x", &[], "Tamil")), &profile, &context).unwrap().score;
        assert!(learned > malayalam);
    }

    #[test]
    fn reasons_name_the_strongest_source() {
        let mut profile = TasteProfile::default();
        profile.artists.insert("a".into(), 5.0);
        let mut c = Candidate::new(song("s", "a", &[], "Hindi"), Source::Trending { language: "Hindi".into() });
        assert_eq!(reason(&c, &profile), "Trending in Hindi");
        c.sources.push(Source::SimilarArtist { seokey: "a".into(), of: "Shreya".into() });
        assert_eq!(reason(&c, &profile), "Similar to Shreya");
        c.sources.push(Source::Artist { seokey: "a".into(), name: "Arijit Singh".into() });
        assert_eq!(reason(&c, &profile), "Because you like Arijit Singh");
    }

    #[test]
    fn merge_combines_sources() {
        let a = Candidate::new(song("s", "a", &[], "Hindi"), Source::Trending { language: "Hindi".into() });
        let mut b =
            Candidate::new(song("s", "a", &[], "Hindi"), Source::Genre { id: "pop".into(), label: "Pop".into() });
        b.cf = 0.7;
        let merged =
            merge([a, b, Candidate::new(song("t", "a", &[], "Hindi"), Source::Collaborative { seed: "x".into() })]);
        assert_eq!(merged.len(), 2);
        assert_eq!(merged[0].sources.len(), 2);
        assert_eq!(merged[0].cf, 0.7);
    }

    fn scored(seokey: &str, artist: &str, score: f64, familiarity: f64, source: Source) -> Scored {
        Scored {
            candidate: Candidate::new(song(seokey, artist, &[], "Hindi"), source),
            score,
            reason: String::new(),
            familiarity,
        }
    }

    #[test]
    fn diversify_caps_artists_and_reserves_exploration() {
        let artist = |name: &str| Source::Artist { seokey: name.into(), name: name.into() };
        let mut items: Vec<Scored> =
            (0..10).map(|i| scored(&format!("a{i}"), "star", 0.9 - i as f64 * 0.01, 0.9, artist("star"))).collect();
        items.extend((0..10).map(|i| scored(&format!("b{i}"), &format!("fav{i}"), 0.7, 0.8, artist("fav"))));
        items.push(scored(
            "new-1",
            "stranger",
            0.2,
            0.0,
            Source::SimilarArtist { seokey: "stranger".into(), of: "star".into() },
        ));
        items.push(scored("new-2", "newcomer", 0.1, 0.0, Source::Genre { id: "pop".into(), label: "Pop".into() }));

        let picked = diversify(&items, 10, 2, true);
        assert_eq!(picked.len(), 10);
        let stars = picked.iter().filter(|s| s.candidate.lead_artist() == Some("star")).count();
        assert_eq!(stars, 2, "an artist is capped");
        let discoveries: Vec<_> = picked.iter().filter(|s| s.candidate.song.seokey.starts_with("new")).collect();
        assert_eq!(discoveries.len(), 2, "a fifth of the slots explore");
        assert_eq!(picked[3].candidate.song.seokey, "new-1", "discoveries are spread out");

        let unique: HashSet<_> = picked.iter().map(|s| s.candidate.song.seokey.clone()).collect();
        assert_eq!(unique.len(), picked.len());
    }

    #[test]
    fn diversify_fills_when_nothing_to_explore() {
        let items: Vec<Scored> = (0..6)
            .map(|i| {
                scored(
                    &format!("s{i}"),
                    &format!("a{i}"),
                    1.0 - i as f64 * 0.1,
                    0.9,
                    Source::Artist { seokey: "x".into(), name: "x".into() },
                )
            })
            .collect();
        let picked = diversify(&items, 5, 2, true);
        assert_eq!(
            picked.iter().map(|s| s.candidate.song.seokey.as_str()).collect::<Vec<_>>(),
            vec!["s0", "s1", "s2", "s3", "s4"]
        );
    }

    #[test]
    fn popularity_and_freshness() {
        let mut s = song("s", "a", &[], "Hindi");
        s.play_count = Some("9M+".into());
        assert!(popularity(&s) > 0.7);
        s.play_count = Some("<1K".into());
        assert!(popularity(&s) < 0.4);
        assert_eq!(parse_count("1,200"), Some(1200.0));
        assert_eq!(parse_count("2B+"), Some(2e9));

        let today = NaiveDate::from_ymd_opt(2026, 12, 10);
        s.release_date = Some("2026-11-30".into());
        assert_eq!(freshness(&s, today), 1.0);
        s.release_date = Some("2020".into());
        assert_eq!(freshness(&s, today), 0.0);
        s.release_date = Some("garbage".into());
        assert_eq!(freshness(&s, today), 0.0);
    }

    #[test]
    fn profile_helpers() {
        let mut p = TasteProfile::default();
        assert!(p.is_cold());
        p.artists.insert("a".into(), 3.0);
        p.artists.insert("b".into(), -2.0);
        p.artists.insert("c".into(), 5.0);
        assert_eq!(p.top_artists(5).iter().map(|a| a.0.as_str()).collect::<Vec<_>>(), vec!["c", "a"]);
        assert!(!p.is_cold());
        assert!(p.artist("c") > p.artist("a") && p.artist("b") < 0.0);
        assert_eq!(p.artist_label("jack-harlow"), "Jack Harlow");
    }
}
