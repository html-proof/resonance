//! Music preferences and onboarding.
//!
//! Onboarding artists come from the live catalogue (the artists behind
//! trending songs and new releases in the chosen languages, then artists
//! similar to those for "discover more"), never from a fixed list. When the
//! provider has nothing, the synced catalogue stands in for it. Artists a
//! listener picks are checked against the catalogue and followed.

use std::{collections::HashSet, time::Duration};

use futures::{StreamExt, stream};
use uuid::Uuid;

use crate::{
    cache::keys,
    error::{AppError, AppResult},
    models::{
        music::{Artist, SearchType, Song},
        personalization::{
            OnboardingArtist, OnboardingArtistPage, OnboardingArtistsQuery, OnboardingLanguage, PreferencesDto,
            UpdatePreferencesRequest,
        },
    },
    repositories::{catalog, preferences},
    services::{
        catalog_fallback, discovery,
        recommendations::{
            PreferenceChange, Signal,
            taxonomy::{LANGUAGES, canonical_language},
        },
        users,
    },
    state::AppState,
};

const ARTIST_LIST_TTL: Duration = Duration::from_secs(60 * 60);
/// Languages browsed at once for onboarding artists.
const MAX_BROWSED_LANGUAGES: usize = 5;
/// Base artists whose similar artists make up "discover more".
const DISCOVERY_SEEDS: usize = 8;

pub async fn get(state: &AppState, user_id: Uuid) -> AppResult<PreferencesDto> {
    let (prefs, followed) =
        tokio::try_join!(preferences::get(&state.db, user_id), preferences::followed_artists(&state.db, user_id, 100))?;
    Ok(match prefs {
        Some(p) => PreferencesDto {
            languages: p.languages,
            genres: p.genres,
            favorite_artists: followed,
            onboarding_completed: p.onboarding_completed_at.is_some(),
            onboarding_completed_at: p.onboarding_completed_at,
            updated_at: p.updated_at,
        },
        None => PreferencesDto {
            languages: Vec::new(),
            genres: Vec::new(),
            favorite_artists: followed,
            onboarding_completed: false,
            onboarding_completed_at: None,
            updated_at: None,
        },
    })
}

/// Checks picked artists against the provider, then the synced catalogue
/// (the provider says "not found" while it is blocked). Artists neither
/// knows are rejected; if the provider cannot be reached the pick is kept
/// without a name (it came from a catalogue listing).
async fn verify_artists(state: &AppState, seokeys: &[String]) -> AppResult<Vec<(String, Option<String>)>> {
    let checked: Vec<(String, AppResult<Artist>, Option<Artist>)> = stream::iter(seokeys.iter().cloned())
        .map(|seokey| async move {
            let result = state.catalog.artist(&seokey, 1, 1).await;
            let stored = if result.is_err() { catalog_fallback::artist(state, &seokey, 0).await } else { None };
            (seokey, result, stored)
        })
        .buffered(state.config.gaana.hydrate_concurrency)
        .collect()
        .await;
    let mut verified = Vec::with_capacity(checked.len());
    for (seokey, result, stored) in checked {
        match (result, stored) {
            (Ok(artist), _) | (Err(_), Some(artist)) => verified.push((seokey, Some(artist.name))),
            (Err(AppError::NotFound(_)), None) => {
                return Err(AppError::field("artist_seokeys", format!("'{seokey}' was not found in the catalogue")));
            }
            (Err(error), None) => {
                tracing::warn!(artist = seokey, %error, "could not verify onboarding artist; keeping it");
                verified.push((seokey, None));
            }
        }
    }
    Ok(verified)
}

/// Values in `new` that are not in `old`.
fn added(new: &[String], old: &[String]) -> Vec<String> {
    new.iter().filter(|v| !old.contains(v)).cloned().collect()
}

/// Saves languages, genres and favourite artists; finishing onboarding is a
/// one-way switch. Learning from the choices happens in the background.
/// Accent colours for catalogue languages the built-in list lacks.
const EXTRA_LANGUAGE_COLORS: &[&str] = &["#7C5CFF", "#FF7AA2", "#3DDC97", "#FFB86B", "#5AC8FA", "#C77DFF"];

/// Languages to offer at onboarding: the built-in list (with native names
/// and colours), then any other language the catalogue has tracks in.
pub async fn onboarding_languages(state: &AppState) -> Vec<OnboardingLanguage> {
    let mut out: Vec<OnboardingLanguage> = LANGUAGES.iter().map(OnboardingLanguage::from).collect();
    match discovery::languages(state).await {
        Ok(catalogue) => {
            for language in catalogue {
                if canonical_language(&language.id).is_some()
                    || out.iter().any(|o| o.name.eq_ignore_ascii_case(&language.id))
                {
                    continue;
                }
                let glyph = language
                    .native_name
                    .as_deref()
                    .unwrap_or(&language.name)
                    .chars()
                    .next()
                    .map(|c| c.to_uppercase().collect::<String>())
                    .unwrap_or_default();
                let color = EXTRA_LANGUAGE_COLORS[out.len() % EXTRA_LANGUAGE_COLORS.len()];
                out.push(OnboardingLanguage {
                    native_name: language.native_name.unwrap_or_else(|| language.name.clone()),
                    name: language.id,
                    glyph,
                    color: color.to_owned(),
                });
            }
        }
        // The built-in list still works without the catalogue.
        Err(error) => tracing::warn!(%error, "catalogue languages unavailable for onboarding"),
    }
    out
}

/// Resolves languages to provider spellings: the built-in list first, then
/// active catalogue languages. Anything else is refused.
async fn resolve_languages(state: &AppState, field: &'static str, languages: Vec<String>) -> AppResult<Vec<String>> {
    let mut out: Vec<String> = Vec::with_capacity(languages.len());
    for language in languages {
        let resolved = match canonical_language(&language) {
            Some(known) => known.to_owned(),
            None => catalog::active_language(&state.db, &language)
                .await?
                .ok_or_else(|| AppError::field(field, format!("'{language}' is not an available language")))?,
        };
        if !out.contains(&resolved) {
            out.push(resolved);
        }
    }
    Ok(out)
}

pub async fn update(state: &AppState, user_id: Uuid, mut req: UpdatePreferencesRequest) -> AppResult<PreferencesDto> {
    if let Some(languages) = req.languages.take() {
        req.languages = Some(resolve_languages(state, "languages", languages).await?);
    }
    let artists = verify_artists(state, &req.artist_seokeys).await?;
    let previous = preferences::get(&state.db, user_id).await?;
    let (old_languages, old_genres) = previous.map(|p| (p.languages, p.genres)).unwrap_or_default();

    let mut tx = state.db.begin().await?;
    preferences::save(&mut *tx, user_id, req.languages.as_deref(), req.genres.as_deref(), req.complete_onboarding)
        .await?;
    let seokeys: Vec<String> = artists.iter().map(|(k, _)| k.clone()).collect();
    let newly_followed: HashSet<String> = if seokeys.is_empty() {
        HashSet::new()
    } else {
        preferences::follow_many(&mut *tx, user_id, &seokeys).await?.into_iter().collect()
    };
    let primary_language = req.languages.as_ref().and_then(|l| l.first());
    if let Some(language) = primary_language {
        preferences::set_preferred_language(&mut *tx, user_id, language).await?;
    }
    tx.commit().await?;
    if primary_language.is_some() {
        state.cache.delete(&keys::user_settings(user_id)).await;
    }

    let mut change = PreferenceChange { user_id, ..Default::default() };
    if let Some(languages) = &req.languages {
        change.added_languages = added(languages, &old_languages);
        change.removed_languages = added(&old_languages, languages);
    }
    if let Some(genres) = &req.genres {
        change.added_genres = added(genres, &old_genres);
        change.removed_genres = added(&old_genres, genres);
    }
    change.artists = artists.into_iter().filter(|(k, _)| newly_followed.contains(k)).collect();
    tracing::info!(
        user = %user_id,
        languages = req.languages.as_ref().map_or(0, Vec::len),
        genres = req.genres.as_ref().map_or(0, Vec::len),
        followed = change.artists.len(),
        completed = req.complete_onboarding,
        "preferences saved"
    );
    state.signals.send(Signal::Preferences(change));
    get(state, user_id).await
}

// --- onboarding artists ---------------------------------------------------------------

fn image_of(artist: &Artist) -> Option<String> {
    artist.artwork.medium.clone().or_else(|| artist.artwork.large.clone()).or_else(|| artist.artwork.small.clone())
}

/// Artists behind a list of songs: lead artists (who have an image) first,
/// then featured artists.
fn song_artists(songs: &[Song], language: &str) -> Vec<OnboardingArtist> {
    let mut leads = Vec::new();
    let mut featured = Vec::new();
    for song in songs {
        for (i, artist) in song.artists.iter().enumerate() {
            if artist.name.trim().is_empty() {
                continue;
            }
            let entry = OnboardingArtist {
                seokey: artist.seokey.clone(),
                name: artist.name.clone(),
                image: if i == 0 { song.artist_image.clone() } else { None },
                language: Some(language.to_owned()),
            };
            if i == 0 { leads.push(entry) } else { featured.push(entry) }
        }
    }
    leads.extend(featured);
    leads
}

/// Round-robin across languages, keeping the first occurrence of an artist
/// (and filling in a missing image from a later one).
fn interleave(lists: Vec<Vec<OnboardingArtist>>) -> Vec<OnboardingArtist> {
    let mut out: Vec<OnboardingArtist> = Vec::new();
    let longest = lists.iter().map(Vec::len).max().unwrap_or(0);
    for i in 0..longest {
        for list in &lists {
            let Some(candidate) = list.get(i) else { continue };
            match out.iter_mut().find(|a| a.seokey == candidate.seokey) {
                Some(existing) => {
                    if existing.image.is_none() {
                        existing.image.clone_from(&candidate.image);
                    }
                }
                None => out.push(candidate.clone()),
            }
        }
    }
    out
}

async fn base_artists(state: &AppState, languages: &[String]) -> Vec<OnboardingArtist> {
    let key = format!("onboarding:v1:artists:{}", languages.join(","));
    if let Some(cached) = state.cache.get_json::<Vec<OnboardingArtist>>(&key).await {
        return cached;
    }
    let per_language = futures::future::join_all(languages.iter().cloned().map(|language: String| async move {
        let (trending, releases) =
            tokio::join!(state.catalog.trending(&language, 50), state.catalog.new_releases(&language, 50));
        let mut songs = trending.unwrap_or_else(|error| {
            tracing::warn!(language = %language, %error, "onboarding: trending unavailable");
            Vec::new()
        });
        match releases {
            Ok(releases) => songs.extend(releases.tracks),
            Err(error) => tracing::warn!(language = %language, %error, "onboarding: new releases unavailable"),
        }
        if songs.is_empty() {
            // The provider has nothing (or is blocked): use the synced catalogue.
            let (trending, (newest, _)) = tokio::join!(
                catalog_fallback::trending(state, &language, 50),
                catalog_fallback::new_releases(state, &language, 50),
            );
            songs = trending;
            songs.extend(newest);
        }
        song_artists(&songs, &language)
    }))
    .await;
    let artists = interleave(per_language);
    if !artists.is_empty() {
        state.cache.set_json(&key, &artists, ARTIST_LIST_TTL).await;
    }
    artists
}

async fn discovered_artists(
    state: &AppState,
    languages: &[String],
    base: &[OnboardingArtist],
) -> Vec<OnboardingArtist> {
    let key = format!("onboarding:v1:artists-more:{}", languages.join(","));
    if let Some(cached) = state.cache.get_json::<Vec<OnboardingArtist>>(&key).await {
        return cached;
    }
    let seeds: Vec<OnboardingArtist> = base.iter().take(DISCOVERY_SEEDS).cloned().collect();
    let lists = stream::iter(seeds)
        .map(|seed: OnboardingArtist| async move {
            let mut similar = state.catalog.similar_artists(&seed.seokey, 10).await.unwrap_or_else(|error| {
                tracing::debug!(artist = seed.seokey, %error, "onboarding: similar artists unavailable");
                Vec::new()
            });
            if similar.is_empty() {
                similar = catalog_fallback::similar_artists(state, &seed.seokey, 10).await;
            }
            similar
                .into_iter()
                .filter(|a| !a.name.trim().is_empty())
                .map(|a| OnboardingArtist {
                    image: image_of(&a),
                    seokey: a.seokey,
                    name: a.name,
                    language: seed.language.clone(),
                })
                .collect::<Vec<_>>()
        })
        .buffered(4)
        .collect::<Vec<Vec<OnboardingArtist>>>()
        .await;
    let known: HashSet<&str> = base.iter().map(|a| a.seokey.as_str()).collect();
    let artists: Vec<OnboardingArtist> =
        interleave(lists).into_iter().filter(|a| !known.contains(a.seokey.as_str())).collect();
    if !artists.is_empty() {
        state.cache.set_json(&key, &artists, ARTIST_LIST_TTL).await;
    }
    artists
}

/// Languages to browse: the query's, else the saved preferences, else the
/// account's preferred language.
async fn browse_languages(state: &AppState, user_id: Uuid, requested: Option<&str>) -> AppResult<Vec<String>> {
    if let Some(raw) = requested {
        let requested = raw.split(',').map(str::to_owned).take(MAX_BROWSED_LANGUAGES).collect();
        return resolve_languages(state, "languages", requested).await;
    }
    if let Some(prefs) = preferences::get(&state.db, user_id).await?
        && !prefs.languages.is_empty()
    {
        return Ok(prefs.languages.into_iter().take(MAX_BROWSED_LANGUAGES).collect());
    }
    let settings = users::settings(state, user_id).await?;
    let language = canonical_language(&settings.preferred_language)
        .or_else(|| canonical_language(&state.config.default_language))
        .unwrap_or("English");
    Ok(vec![language.to_owned()])
}

pub async fn onboarding_artists(
    state: &AppState,
    user_id: Uuid,
    query: OnboardingArtistsQuery,
) -> AppResult<OnboardingArtistPage> {
    let page = query.page.unwrap_or(1);
    let limit = query.limit.unwrap_or(30) as usize;

    if let Some(q) = &query.q {
        let found = match state.catalog.search(q, SearchType::Artists, limit as u32).await {
            Ok(results) if !results.artists.is_empty() => results.artists,
            provider => {
                let stored = catalog_fallback::search_artists(state, q, limit as u32).await;
                match provider {
                    Err(error) if stored.is_empty() => return Err(error),
                    _ => stored,
                }
            }
        };
        let artists = found
            .into_iter()
            .filter(|a| !a.name.trim().is_empty())
            .map(|a| OnboardingArtist { image: image_of(&a), seokey: a.seokey, name: a.name, language: None })
            .collect();
        return Ok(OnboardingArtistPage { artists, page: 1, has_more: false });
    }

    let languages = browse_languages(state, user_id, query.languages.as_deref()).await?;
    let mut pool = base_artists(state, &languages).await;
    let start = (page as usize - 1) * limit;
    let end = start + limit;
    let mut exhausted = false;
    if end >= pool.len() {
        let more = discovered_artists(state, &languages, &pool).await;
        pool.extend(more);
        exhausted = true;
    }
    if pool.is_empty() {
        return Err(AppError::ProviderUnavailable("Artists are unavailable right now. Try again shortly.".into()));
    }
    let has_more = end < pool.len() || !exhausted;
    let artists = pool.into_iter().skip(start).take(limit).collect();
    Ok(OnboardingArtistPage { artists, page, has_more })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::models::music::{ArtistRef, Artwork};

    fn song(artists: &[&str]) -> Song {
        Song {
            seokey: artists.join("-"),
            track_id: None,
            title: "t".into(),
            artist_names: artists.join(", "),
            artists: artists
                .iter()
                .map(|a| ArtistRef { seokey: (*a).into(), id: None, name: a.to_uppercase() })
                .collect(),
            album: None,
            duration_seconds: None,
            genres: vec![],
            language: None,
            label: None,
            release_date: None,
            is_explicit: false,
            play_count: None,
            favorite_count: None,
            artwork: Artwork::default(),
            artist_image: Some(format!("https://img/{}.jpg", artists[0])),
            provider_url: None,
        }
    }

    #[test]
    fn lead_artists_come_first_and_keep_their_image() {
        let artists = song_artists(&[song(&["a", "b"]), song(&["c"])], "Tamil");
        let keys: Vec<&str> = artists.iter().map(|a| a.seokey.as_str()).collect();
        assert_eq!(keys, ["a", "c", "b"]);
        assert_eq!(artists[0].image.as_deref(), Some("https://img/a.jpg"));
        assert_eq!(artists[2].image, None);
        assert_eq!(artists[0].language.as_deref(), Some("Tamil"));
    }

    #[test]
    fn languages_are_interleaved_without_duplicates() {
        let tamil = song_artists(&[song(&["a"]), song(&["b"]), song(&["x", "shared"])], "Tamil");
        let hindi = song_artists(&[song(&["shared"]), song(&["h"])], "Hindi");
        let merged = interleave(vec![tamil, hindi]);
        let keys: Vec<&str> = merged.iter().map(|a| a.seokey.as_str()).collect();
        assert_eq!(keys, ["a", "shared", "b", "h", "x"]);
        // "shared" is a lead (with an image) in Hindi and featured in Tamil.
        let shared = merged.iter().find(|a| a.seokey == "shared").unwrap();
        assert_eq!(shared.image.as_deref(), Some("https://img/shared.jpg"));
    }

    #[test]
    fn added_lists_new_values_only() {
        let new = vec!["Tamil".to_owned(), "Hindi".to_owned()];
        let old = vec!["Hindi".to_owned(), "English".to_owned()];
        assert_eq!(added(&new, &old), vec!["Tamil"]);
        assert_eq!(added(&old, &new), vec!["English"]);
    }
}
