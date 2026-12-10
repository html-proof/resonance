//! Catalogue routes (all require authentication so the API cannot be used as an
//! anonymous proxy to the provider).

use axum::{Json, Router, extract::State, routing::get};
use serde::Deserialize;
use utoipa::IntoParams;

use crate::{
    auth::AuthUser,
    error::{AppError, AppResult, ErrorResponse},
    models::music::{
        Album, Artist, ArtistTracks, Chart, HomeFeed, NewReleases, ProviderPlaylist, Recommendations, SearchResults,
        SearchType, Song, SongDetail,
    },
    repositories::library,
    services::{catalog_fallback, recommendations::Signal, users as user_service},
    state::AppState,
    utils::{
        ApiPath, ApiResponse, Validate, ValidatedQuery,
        validation::{sanitize_search_query, seokey, validate_language},
    },
};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/search", get(search))
        .route("/home", get(home))
        .route("/recommendations", get(recommendations))
        .route("/songs/{seokey}", get(song))
        .route("/albums/{seokey}", get(album))
        .route("/albums/{seokey}/similar", get(similar_albums))
        .route("/artists/{seokey}", get(artist))
        .route("/artists/{seokey}/tracks", get(artist_tracks))
        .route("/artists/{seokey}/similar", get(similar_artists))
        .route("/playlists/{seokey}", get(provider_playlist))
        .route("/trending", get(trending))
        .route("/releases", get(releases))
        .route("/charts", get(charts))
}

fn check_limit(limit: Option<u32>, default: u32, max: u32) -> AppResult<u32> {
    let limit = limit.unwrap_or(default);
    if !(1..=max).contains(&limit) {
        return Err(AppError::field("limit", format!("must be between 1 and {max}")));
    }
    Ok(limit)
}

#[derive(Debug, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct SearchQuery {
    /// Search text. Accents are folded and unsupported characters removed.
    #[param(example = "tyler herro")]
    pub q: String,
    /// `all` (default), `songs`, `albums` or `artists`.
    #[serde(rename = "type", default)]
    #[param(inline)]
    pub kind: SearchType,
    /// Results per type (1-50, default 20).
    pub limit: Option<u32>,
}

impl Validate for SearchQuery {
    fn validate(&mut self) -> AppResult<()> {
        self.q = sanitize_search_query(&self.q)?;
        self.limit = Some(check_limit(self.limit, 20, 50)?);
        Ok(())
    }
}

#[derive(Debug, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct LanguageQuery {
    /// Provider language (case-sensitive), e.g. `English`, `Hindi`. Defaults to the user's preferred language.
    pub language: Option<String>,
    /// 1-50, default 20.
    pub limit: Option<u32>,
}

impl Validate for LanguageQuery {
    fn validate(&mut self) -> AppResult<()> {
        if let Some(language) = &self.language {
            validate_language(language).map_err(|e| AppError::field("language", e))?;
        }
        self.limit = Some(check_limit(self.limit, 20, 50)?);
        Ok(())
    }
}

#[derive(Debug, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct LimitQuery {
    /// 1-50, default 20.
    pub limit: Option<u32>,
}

impl Validate for LimitQuery {
    fn validate(&mut self) -> AppResult<()> {
        self.limit = Some(check_limit(self.limit, 20, 50)?);
        Ok(())
    }
}

#[derive(Debug, Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct TracksPageQuery {
    /// Tracks per page (1-50, default 20).
    pub limit: Option<u32>,
    /// Page number (1-1000, default 1).
    pub page: Option<u32>,
}

impl Validate for TracksPageQuery {
    fn validate(&mut self) -> AppResult<()> {
        self.limit = Some(check_limit(self.limit, 20, 50)?);
        let page = self.page.unwrap_or(1);
        if !(1..=1000).contains(&page) {
            return Err(AppError::field("page", "must be between 1 and 1000"));
        }
        self.page = Some(page);
        Ok(())
    }
}

async fn language_for(state: &AppState, user: AuthUser, requested: Option<String>) -> String {
    if let Some(language) = requested {
        return language;
    }
    match user_service::settings(state, user.user_id).await {
        Ok(settings) => settings.preferred_language,
        Err(error) => {
            tracing::warn!(%error, "could not load settings; using default language");
            state.config.default_language.clone()
        }
    }
}

#[utoipa::path(
    get, path = "/api/v1/music/search", tag = "music", params(SearchQuery),
    responses(
        (status = 200, description = "Search results", body = ApiResponse<SearchResults>),
        (status = 400, description = "Invalid query", body = ErrorResponse),
        (status = 401, description = "Not signed in", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn search(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<SearchQuery>,
) -> AppResult<Json<ApiResponse<SearchResults>>> {
    let limit = query.limit.unwrap_or(20);
    let results = state.catalog.search(&query.q, query.kind, limit).await?;
    // Searching for an artist by name is a (small) taste signal; the query
    // itself is not stored.
    if !results.artists.is_empty() {
        state.signals.send(Signal::Search {
            user_id: user.user_id,
            query: results.query.clone(),
            artists: results.artists.iter().take(5).map(|a| (a.seokey.clone(), a.name.clone())).collect(),
        });
    }
    Ok(ApiResponse::ok(results))
}

#[utoipa::path(
    get, path = "/api/v1/music/home", tag = "music",
    params(("language" = Option<String>, Query, description = "Provider language; defaults to the user's preference")),
    responses(
        (status = 200, description = "Trending songs, new releases, charts and popular artists. Sections the provider could not serve are listed in `unavailable_sections`.", body = ApiResponse<HomeFeed>),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn home(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<LanguageQuery>,
) -> AppResult<Json<ApiResponse<HomeFeed>>> {
    let language = language_for(&state, user, query.language).await;
    Ok(ApiResponse::ok(state.catalog.home(&language).await))
}

#[utoipa::path(
    get, path = "/api/v1/music/recommendations", tag = "music",
    responses(
        (status = 200, description = "Albums and artists similar to the most recently played song (artists from the synced catalogue when the provider has none); charts when there is no history", body = ApiResponse<Recommendations>),
        (status = 401, description = "Not signed in", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn recommendations(
    State(state): State<AppState>,
    user: AuthUser,
) -> AppResult<Json<ApiResponse<Recommendations>>> {
    let recent = library::recent_song_keys(&state.db, user.user_id, 3).await?;
    let mut based_on = None;
    for key in &recent {
        match catalog_fallback::song(&state, key).await {
            Ok(song) => {
                based_on = Some(song);
                break;
            }
            Err(error) => tracing::debug!(%error, key, "recent song unavailable for recommendations"),
        }
    }
    let mut result = Recommendations { based_on: None, albums: Vec::new(), artists: Vec::new(), charts: Vec::new() };
    if let Some(song) = based_on {
        let album_id = song.album.as_ref().and_then(|a| a.id.clone());
        let lead_artist = song.artists.first().map(|a| a.seokey.clone());
        let albums = async {
            match &album_id {
                Some(id) => state.catalog.similar_albums_by_id(id, 12).await,
                None => Ok(Vec::new()),
            }
        };
        // The provider first; the synced catalogue when it has nothing.
        let artists = async {
            let Some(seokey) = &lead_artist else { return Vec::new() };
            match state.catalog.similar_artists(seokey, 12).await {
                Ok(artists) if !artists.is_empty() => artists,
                result => {
                    if let Err(error) = result {
                        tracing::warn!(%error, "similar artists unavailable from the provider");
                    }
                    catalog_fallback::similar_artists(&state, seokey, 12).await
                }
            }
        };
        let (albums, artists) = tokio::join!(albums, artists);
        result.albums = albums.unwrap_or_else(|error| {
            tracing::warn!(%error, "similar albums unavailable");
            Vec::new()
        });
        result.artists = artists;
        result.based_on = Some(song);
    }
    if result.albums.is_empty() && result.artists.is_empty() {
        result.charts = state.catalog.charts(12).await.unwrap_or_else(|error| {
            tracing::warn!(%error, "charts unavailable for recommendations");
            Vec::new()
        });
    }
    Ok(ApiResponse::ok(result))
}

#[utoipa::path(
    get, path = "/api/v1/music/songs/{seokey}", tag = "music",
    params(("seokey" = String, Path, description = "Song seokey", example = "tyler-herro")),
    responses(
        (status = 200, description = "Song metadata and playback availability", body = ApiResponse<SongDetail>),
        (status = 400, description = "Invalid seokey", body = ErrorResponse),
        (status = 404, description = "Song not found", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn song(
    State(state): State<AppState>,
    _user: AuthUser,
    ApiPath(key): ApiPath<String>,
) -> AppResult<Json<ApiResponse<SongDetail>>> {
    seokey("seokey", &key)?;
    let song: Song = catalog_fallback::song(&state, &key).await?;
    let playback = state.playback.availability(&state.cache, &song).await;
    Ok(ApiResponse::ok(SongDetail { song, playback }))
}

#[utoipa::path(
    get, path = "/api/v1/music/albums/{seokey}", tag = "music",
    params(("seokey" = String, Path, description = "Album seokey", example = "tyler-herro")),
    responses(
        (status = 200, description = "Album with tracks", body = ApiResponse<Album>),
        (status = 404, description = "Album not found", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn album(
    State(state): State<AppState>,
    _user: AuthUser,
    ApiPath(key): ApiPath<String>,
) -> AppResult<Json<ApiResponse<Album>>> {
    seokey("seokey", &key)?;
    Ok(ApiResponse::ok(state.catalog.album(&key).await?))
}

#[utoipa::path(
    get, path = "/api/v1/music/albums/{seokey}/similar", tag = "music",
    params(("seokey" = String, Path, description = "Album seokey"), LimitQuery),
    responses(
        (status = 200, description = "Similar albums", body = ApiResponse<Vec<Album>>),
        (status = 404, description = "Album not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn similar_albums(
    State(state): State<AppState>,
    _user: AuthUser,
    ApiPath(key): ApiPath<String>,
    ValidatedQuery(query): ValidatedQuery<LimitQuery>,
) -> AppResult<Json<ApiResponse<Vec<Album>>>> {
    seokey("seokey", &key)?;
    Ok(ApiResponse::ok(state.catalog.similar_albums(&key, query.limit.unwrap_or(20)).await?))
}

#[utoipa::path(
    get, path = "/api/v1/music/artists/{seokey}", tag = "music",
    params(("seokey" = String, Path, description = "Artist seokey", example = "jack-harlow"), TracksPageQuery),
    responses(
        (status = 200, description = "Artist with a page of top tracks", body = ApiResponse<Artist>),
        (status = 404, description = "Artist not found", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn artist(
    State(state): State<AppState>,
    _user: AuthUser,
    ApiPath(key): ApiPath<String>,
    ValidatedQuery(query): ValidatedQuery<TracksPageQuery>,
) -> AppResult<Json<ApiResponse<Artist>>> {
    seokey("seokey", &key)?;
    let artist = state.catalog.artist(&key, query.limit.unwrap_or(20), query.page.unwrap_or(1)).await?;
    Ok(ApiResponse::ok(artist))
}

#[utoipa::path(
    get, path = "/api/v1/music/artists/{seokey}/tracks", tag = "music",
    params(("seokey" = String, Path, description = "Artist seokey", example = "jack-harlow"), TracksPageQuery),
    responses(
        (status = 200, description = "Paginated tracks by the artist", body = ApiResponse<ArtistTracks>),
        (status = 404, description = "Artist not found", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn artist_tracks(
    State(state): State<AppState>,
    _user: AuthUser,
    ApiPath(key): ApiPath<String>,
    ValidatedQuery(query): ValidatedQuery<TracksPageQuery>,
) -> AppResult<Json<ApiResponse<ArtistTracks>>> {
    seokey("seokey", &key)?;
    let tracks = state.catalog.artist_tracks(&key, query.limit.unwrap_or(20), query.page.unwrap_or(1)).await?;
    Ok(ApiResponse::ok(tracks))
}

#[utoipa::path(
    get, path = "/api/v1/music/artists/{seokey}/similar", tag = "music",
    params(("seokey" = String, Path, description = "Artist seokey"), LimitQuery),
    responses(
        (status = 200, description = "Similar artists", body = ApiResponse<Vec<Artist>>),
        (status = 404, description = "Artist not found", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn similar_artists(
    State(state): State<AppState>,
    _user: AuthUser,
    ApiPath(key): ApiPath<String>,
    ValidatedQuery(query): ValidatedQuery<LimitQuery>,
) -> AppResult<Json<ApiResponse<Vec<Artist>>>> {
    seokey("seokey", &key)?;
    Ok(ApiResponse::ok(state.catalog.similar_artists(&key, query.limit.unwrap_or(20)).await?))
}

#[utoipa::path(
    get, path = "/api/v1/music/playlists/{seokey}", tag = "music",
    params(("seokey" = String, Path, description = "Provider playlist / chart seokey", example = "gaana-dj-hindi-top-50-1")),
    responses(
        (status = 200, description = "Provider playlist tracks (chart metadata when available)", body = ApiResponse<ProviderPlaylist>),
        (status = 404, description = "Playlist not found", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn provider_playlist(
    State(state): State<AppState>,
    _user: AuthUser,
    ApiPath(key): ApiPath<String>,
) -> AppResult<Json<ApiResponse<ProviderPlaylist>>> {
    seokey("seokey", &key)?;
    Ok(ApiResponse::ok(state.catalog.provider_playlist(&key).await?))
}

#[utoipa::path(
    get, path = "/api/v1/music/trending", tag = "music", params(LanguageQuery),
    responses(
        (status = 200, description = "Trending songs", body = ApiResponse<Vec<Song>>),
        (status = 400, description = "Invalid language", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn trending(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<LanguageQuery>,
) -> AppResult<Json<ApiResponse<Vec<Song>>>> {
    let language = language_for(&state, user, query.language).await;
    Ok(ApiResponse::ok(state.catalog.trending(&language, query.limit.unwrap_or(20)).await?))
}

#[utoipa::path(
    get, path = "/api/v1/music/releases", tag = "music", params(LanguageQuery),
    responses(
        (status = 200, description = "New releases (tracks and albums)", body = ApiResponse<NewReleases>),
        (status = 400, description = "Invalid language", body = ErrorResponse),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn releases(
    State(state): State<AppState>,
    user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<LanguageQuery>,
) -> AppResult<Json<ApiResponse<NewReleases>>> {
    let language = language_for(&state, user, query.language).await;
    Ok(ApiResponse::ok(state.catalog.new_releases(&language, query.limit.unwrap_or(20)).await?))
}

#[utoipa::path(
    get, path = "/api/v1/music/charts", tag = "music", params(LimitQuery),
    responses(
        (status = 200, description = "Top charts (provider playlists)", body = ApiResponse<Vec<Chart>>),
        (status = 503, description = "Catalogue provider unavailable", body = ErrorResponse),
    ),
    security(("bearer_auth" = []))
)]
pub async fn charts(
    State(state): State<AppState>,
    _user: AuthUser,
    ValidatedQuery(query): ValidatedQuery<LimitQuery>,
) -> AppResult<Json<ApiResponse<Vec<Chart>>>> {
    Ok(ApiResponse::ok(state.catalog.charts(query.limit.unwrap_or(20)).await?))
}
