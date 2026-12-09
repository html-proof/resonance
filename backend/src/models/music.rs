//! Normalised catalogue models exposed by the Resonance API.
//!
//! Both clients consume these types; they never see raw GaanaPy payloads.

use serde::{Deserialize, Serialize};
use utoipa::ToSchema;

use super::gaana::{GaanaAlbum, GaanaArtist, GaanaArtistTracks, GaanaChart, GaanaImages, GaanaNewReleases, GaanaSong};
use super::playback::PlaybackAvailability;

#[derive(Debug, Clone, Default, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
pub struct Artwork {
    pub small: Option<String>,
    pub medium: Option<String>,
    pub large: Option<String>,
}

impl From<&GaanaImages> for Artwork {
    fn from(images: &GaanaImages) -> Self {
        Self {
            small: image_url(&images.urls.small_artwork),
            medium: image_url(&images.urls.medium_artwork),
            large: image_url(&images.urls.large_artwork),
        }
    }
}

impl Artwork {
    pub fn from_single(url: &str) -> Self {
        let url = image_url(url);
        Self { small: url.clone(), medium: url.clone(), large: url }
    }

    pub fn is_empty(&self) -> bool {
        self.small.is_none() && self.medium.is_none() && self.large.is_none()
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
pub struct ArtistRef {
    #[schema(example = "jack-harlow")]
    pub seokey: String,
    #[schema(example = "817522")]
    pub id: Option<String>,
    #[schema(example = "Jack Harlow")]
    pub name: String,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
pub struct AlbumRef {
    pub seokey: String,
    pub id: Option<String>,
    pub title: String,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct Song {
    #[schema(example = "tyler-herro")]
    pub seokey: String,
    pub track_id: Option<String>,
    #[schema(example = "Tyler Herro")]
    pub title: String,
    /// Artist names as displayed by the provider.
    #[schema(example = "Jack Harlow")]
    pub artist_names: String,
    pub artists: Vec<ArtistRef>,
    pub album: Option<AlbumRef>,
    pub duration_seconds: Option<u32>,
    pub genres: Vec<String>,
    pub language: Option<String>,
    pub label: Option<String>,
    pub release_date: Option<String>,
    pub is_explicit: bool,
    /// Popularity bucket such as `"9M+"`.
    pub play_count: Option<String>,
    pub favorite_count: Option<u64>,
    pub artwork: Artwork,
    pub artist_image: Option<String>,
    /// Attribution link to the provider page.
    pub provider_url: Option<String>,
}

impl From<GaanaSong> for Song {
    fn from(raw: GaanaSong) -> Self {
        let artists = artist_refs(&raw.artists, &raw.artist_seokeys, &raw.artist_ids);
        let album = (!raw.album_seokey.is_empty()).then(|| AlbumRef {
            seokey: raw.album_seokey.clone(),
            id: non_empty(&raw.album_id),
            title: raw.album.clone(),
        });
        Self {
            artwork: Artwork::from(&raw.images),
            seokey: raw.seokey,
            track_id: non_empty(&raw.track_id),
            title: raw.title,
            artist_names: raw.artists,
            artists,
            album,
            duration_seconds: raw.duration.parse().ok(),
            genres: split_list(&raw.genres),
            language: non_empty(&raw.language),
            label: non_empty(&raw.label),
            release_date: non_empty(&raw.release_date),
            is_explicit: raw.is_explicit,
            play_count: non_empty(&raw.play_count),
            favorite_count: raw.favorite_count.parse().ok(),
            artist_image: image_url(&raw.artist_image),
            provider_url: non_empty(&raw.song_url),
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct Album {
    #[schema(example = "tyler-herro")]
    pub seokey: String,
    pub album_id: Option<String>,
    pub title: String,
    pub artist_names: String,
    pub artists: Vec<ArtistRef>,
    pub duration_seconds: Option<u32>,
    pub is_explicit: bool,
    pub language: Option<String>,
    pub label: Option<String>,
    pub track_count: Option<u32>,
    pub release_date: Option<String>,
    pub play_count: Option<String>,
    pub favorite_count: Option<u64>,
    pub artwork: Artwork,
    pub provider_url: Option<String>,
    /// Only populated by the album details endpoint.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub tracks: Option<Vec<Song>>,
}

impl Album {
    pub fn from_gaana(raw: GaanaAlbum, include_tracks: bool) -> Self {
        let artists = artist_refs(&raw.artists, &raw.artist_seokeys, &raw.artist_ids);
        let tracks = include_tracks.then(|| raw.tracks.into_iter().map(Song::from).collect());
        Self {
            artwork: Artwork::from(&raw.images),
            seokey: raw.seokey,
            album_id: non_empty(&raw.album_id),
            title: raw.title,
            artist_names: raw.artists,
            artists,
            duration_seconds: raw.duration.parse().ok(),
            is_explicit: raw.is_explicit,
            language: non_empty(&raw.language),
            label: non_empty(&raw.label),
            track_count: raw.track_count.parse().ok(),
            release_date: non_empty(&raw.release_date),
            play_count: non_empty(&raw.play_count),
            favorite_count: raw.favorite_count.parse().ok(),
            provider_url: non_empty(&raw.album_url),
            tracks,
        }
    }

    /// Copy without the track list (for summaries).
    pub fn summary(&self) -> Self {
        Self { tracks: None, ..self.clone() }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct Artist {
    #[schema(example = "jack-harlow")]
    pub seokey: String,
    pub artist_id: Option<String>,
    pub name: String,
    pub song_count: Option<u32>,
    pub album_count: Option<u32>,
    pub favorite_count: Option<u64>,
    pub artwork: Artwork,
    pub provider_url: Option<String>,
    /// Only populated by the artist details endpoint.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub top_tracks: Option<Vec<Song>>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub total_tracks: Option<u32>,
}

impl Artist {
    pub fn from_gaana(raw: GaanaArtist, include_tracks: bool) -> Self {
        let total_tracks = raw.total_tracks.parse().ok();
        let top_tracks = include_tracks.then(|| raw.top_tracks.into_iter().map(Song::from).collect());
        Self {
            artwork: Artwork::from(&raw.images),
            seokey: raw.seokey,
            artist_id: non_empty(&raw.artist_id),
            name: raw.name,
            song_count: raw.song_count.parse().ok(),
            album_count: raw.album_count.parse().ok(),
            favorite_count: raw.favorite_count.parse().ok(),
            provider_url: non_empty(&raw.artist_url),
            top_tracks,
            total_tracks: if include_tracks { total_tracks } else { None },
        }
    }

    pub fn summary(&self) -> Self {
        Self { top_tracks: None, total_tracks: None, ..self.clone() }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct ArtistTracks {
    pub artist: ArtistRef,
    pub tracks: Vec<Song>,
    pub total: Option<u32>,
    pub page: u32,
    pub limit: u32,
}

impl ArtistTracks {
    pub fn from_gaana(artist: ArtistRef, raw: GaanaArtistTracks, page: u32, limit: u32) -> Self {
        Self {
            artist,
            total: raw.total.parse().ok(),
            tracks: raw.tracks.into_iter().map(Song::from).collect(),
            page,
            limit,
        }
    }
}

/// A provider chart. Gaana charts are provider playlists.
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct Chart {
    #[schema(example = "gaana-dj-hindi-top-50-1")]
    pub seokey: String,
    pub playlist_id: Option<String>,
    pub title: String,
    pub language: Option<String>,
    pub favorite_count: Option<u64>,
    pub is_explicit: bool,
    pub play_count: Option<String>,
    pub artwork: Artwork,
    pub provider_url: Option<String>,
}

impl From<GaanaChart> for Chart {
    fn from(raw: GaanaChart) -> Self {
        Self {
            artwork: Artwork::from(&raw.images),
            seokey: raw.seokey,
            playlist_id: non_empty(&raw.playlist_id),
            title: raw.title,
            language: non_empty(&raw.language),
            favorite_count: raw.favorite_count.parse().ok(),
            is_explicit: raw.is_explicit,
            play_count: non_empty(&raw.play_count),
            provider_url: non_empty(&raw.playlist_url),
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct NewReleases {
    pub language: String,
    pub tracks: Vec<Song>,
    pub albums: Vec<Album>,
}

impl NewReleases {
    pub fn from_gaana(language: String, raw: GaanaNewReleases) -> Self {
        Self {
            language,
            tracks: raw.tracks.into_iter().map(Song::from).collect(),
            albums: raw.albums.into_iter().map(|a| Album::from_gaana(a, false)).collect(),
        }
    }
}

/// A provider playlist. GaanaPy's `/playlists/info/` returns only the tracks,
/// so metadata is filled from the charts listing when the playlist is a chart.
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct ProviderPlaylist {
    pub seokey: String,
    pub chart: Option<Chart>,
    pub tracks: Vec<Song>,
}

#[derive(Debug, Clone, Copy, Default, Serialize, Deserialize, ToSchema, PartialEq, Eq)]
#[serde(rename_all = "lowercase")]
pub enum SearchType {
    #[default]
    All,
    Songs,
    Albums,
    Artists,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct SearchResults {
    /// The normalised query that was sent to the provider.
    pub query: String,
    pub songs: Vec<Song>,
    pub albums: Vec<Album>,
    pub artists: Vec<Artist>,
}

/// Song details plus whether an authorized playback source exists.
#[derive(Debug, Clone, Serialize, ToSchema)]
pub struct SongDetail {
    #[serde(flatten)]
    pub song: Song,
    pub playback: PlaybackAvailability,
}

/// Artist summary derived from trending tracks (no extra provider calls).
#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct PopularArtist {
    pub seokey: String,
    pub name: String,
    pub image: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct HomeFeed {
    pub language: String,
    pub trending: Vec<Song>,
    pub new_releases: Vec<Album>,
    pub new_tracks: Vec<Song>,
    pub charts: Vec<Chart>,
    pub popular_artists: Vec<PopularArtist>,
    /// Sections that could not be loaded from the provider.
    pub unavailable_sections: Vec<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema, PartialEq)]
pub struct Recommendations {
    /// The recently played song the recommendations are based on, if any.
    pub based_on: Option<Song>,
    pub albums: Vec<Album>,
    pub artists: Vec<Artist>,
    /// Charts are returned as a fallback when there is no listening history.
    pub charts: Vec<Chart>,
}

pub fn non_empty(value: &str) -> Option<String> {
    let trimmed = value.trim();
    (!trimmed.is_empty()).then(|| trimmed.to_owned())
}

/// Provider image URL, upgraded to HTTPS. The provider CDN serves every image
/// over HTTPS but some records still carry `http://` links, which browsers
/// (mixed content, CSP) and Android (cleartext policy) refuse to load.
/// Anything that is not an http(s) URL is dropped.
pub fn image_url(value: &str) -> Option<String> {
    let url = non_empty(value)?;
    let lower = url.to_ascii_lowercase();
    if lower.starts_with("https://") {
        Some(url)
    } else if lower.starts_with("http://") {
        Some(format!("https://{}", &url["http://".len()..]))
    } else {
        None
    }
}

pub fn split_list(value: &str) -> Vec<String> {
    value.split(',').map(str::trim).filter(|s| !s.is_empty()).map(str::to_owned).collect()
}

/// Turns `jack-harlow` into `Jack Harlow`; used when provider names and
/// seokeys cannot be paired reliably.
pub fn humanize_seokey(seokey: &str) -> String {
    seokey
        .split('-')
        .filter(|part| !part.is_empty())
        .map(|part| {
            let mut chars = part.chars();
            match chars.next() {
                Some(first) => first.to_uppercase().collect::<String>() + chars.as_str(),
                None => String::new(),
            }
        })
        .collect::<Vec<_>>()
        .join(" ")
}

/// Pairs GaanaPy's comma separated artist names, seokeys and ids.
///
/// Names can themselves contain commas and album responses take seokeys from the
/// first track only, so names are only zipped when the counts match; otherwise
/// names are derived from the seokeys to avoid attaching a name to the wrong link.
pub fn artist_refs(names: &str, seokeys: &str, ids: &str) -> Vec<ArtistRef> {
    let seokeys = split_list(seokeys);
    let ids = split_list(ids);
    let names = split_list(names);
    let names_match = names.len() == seokeys.len();
    seokeys
        .iter()
        .enumerate()
        .map(|(i, seokey)| ArtistRef {
            seokey: seokey.clone(),
            id: ids.get(i).cloned(),
            name: if names_match { names[i].clone() } else { humanize_seokey(seokey) },
        })
        .collect()
}

#[cfg(test)]
mod tests {
    #[test]
    fn image_urls_are_upgraded_to_https() {
        assert_eq!(image_url(" http://a10.gaanacdn.com/x.jpg "), Some("https://a10.gaanacdn.com/x.jpg".into()));
        assert_eq!(image_url("HTTP://cdn/x.jpg"), Some("https://cdn/x.jpg".into()));
        assert_eq!(image_url("https://cdn/x.jpg"), Some("https://cdn/x.jpg".into()));
        assert_eq!(image_url("javascript:alert(1)"), None);
        assert_eq!(image_url("//cdn/x.jpg"), None);
        assert_eq!(image_url(""), None);
    }

    use super::*;
    use crate::models::gaana::{GaanaImageUrls, parse_items};

    fn fixture_song() -> GaanaSong {
        serde_json::from_value(serde_json::json!({
            "seokey": "industry-baby",
            "album_seokey": "industry-baby",
            "track_id": "37456154",
            "title": "INDUSTRY BABY",
            "artists": "Lil Nas X, Jack Harlow",
            "artist_seokeys": "lil-nas-x, jack-harlow",
            "artist_ids": "1764015, 817522",
            "album": "INDUSTRY BABY",
            "album_id": "4441426",
            "duration": "214",
            "genres": "Hip Hop, Rap",
            "is_explicit": true,
            "language": "English",
            "play_count": "9M+",
            "favorite_count": 107245,
            "song_url": "https://gaana.com/song/industry-baby",
            "images": {"urls": {"large_artwork": "https://img/l.jpg", "medium_artwork": "", "small_artwork": "https://img/s.jpg"}}
        }))
        .unwrap()
    }

    #[test]
    fn song_conversion() {
        let song = Song::from(fixture_song());
        assert_eq!(song.duration_seconds, Some(214));
        assert_eq!(song.favorite_count, Some(107245));
        assert_eq!(song.genres, vec!["Hip Hop", "Rap"]);
        assert_eq!(song.artists.len(), 2);
        assert_eq!(
            song.artists[1],
            ArtistRef { seokey: "jack-harlow".into(), id: Some("817522".into()), name: "Jack Harlow".into() }
        );
        assert_eq!(song.album.as_ref().unwrap().id.as_deref(), Some("4441426"));
        assert_eq!(song.artwork.medium, None);
        assert_eq!(song.artwork.large.as_deref(), Some("https://img/l.jpg"));
    }

    #[test]
    fn mismatched_artist_counts_use_seokeys() {
        let refs = artist_refs("Anthony Hamilton, R. Kelly, Tamika Scott", "whitney-houston", "23480");
        assert_eq!(refs.len(), 1);
        assert_eq!(refs[0].name, "Whitney Houston");
        assert_eq!(refs[0].id.as_deref(), Some("23480"));
    }

    #[test]
    fn names_with_commas_do_not_shift_links() {
        let refs = artist_refs("Tyler, The Creator", "tyler-the-creator", "1");
        assert_eq!(refs[0].name, "Tyler The Creator");
    }

    #[test]
    fn empty_artwork() {
        let art = Artwork::from(&GaanaImages { urls: GaanaImageUrls::default() });
        assert!(art.is_empty());
    }

    #[test]
    fn album_summary_drops_tracks() {
        let raw: Vec<GaanaAlbum> = parse_items(
            serde_json::json!([{ "seokey": "an-album", "track_count": "2", "tracks": [{"seokey": "a"}, {"seokey": "b"}] }]),
            "test",
        );
        let album = Album::from_gaana(raw.into_iter().next().unwrap(), true);
        assert_eq!(album.tracks.as_ref().unwrap().len(), 2);
        assert_eq!(album.track_count, Some(2));
        assert!(album.summary().tracks.is_none());
    }
}
