// Catalogue entities. Every field mirrors `backend/src/models/music.rs`; the
// client never sees raw GaanaPy payloads and adds no fields of its own.

import 'package:freezed_annotation/freezed_annotation.dart';

import 'playback.dart';

part 'music.freezed.dart';
part 'music.g.dart';

@freezed
abstract class Artwork with _$Artwork {
  const Artwork._();

  const factory Artwork({String? small, String? medium, String? large}) =
      _Artwork;

  factory Artwork.fromJson(Map<String, dynamic> json) =>
      _$ArtworkFromJson(json);

  bool get isEmpty => small == null && medium == null && large == null;

  /// Best URL for a target size in logical pixels.
  String? bestFor(double size) {
    if (size <= 80) return small ?? medium ?? large;
    if (size <= 200) return medium ?? large ?? small;
    return large ?? medium ?? small;
  }
}

@freezed
abstract class ArtistRef with _$ArtistRef {
  const factory ArtistRef({
    required String seokey,
    String? id,
    required String name,
  }) = _ArtistRef;

  factory ArtistRef.fromJson(Map<String, dynamic> json) =>
      _$ArtistRefFromJson(json);
}

@freezed
abstract class AlbumRef with _$AlbumRef {
  const factory AlbumRef({
    required String seokey,
    String? id,
    required String title,
  }) = _AlbumRef;

  factory AlbumRef.fromJson(Map<String, dynamic> json) =>
      _$AlbumRefFromJson(json);
}

@freezed
abstract class Song with _$Song {
  const Song._();

  const factory Song({
    required String seokey,
    String? trackId,
    required String title,
    @Default('') String artistNames,
    @Default(<ArtistRef>[]) List<ArtistRef> artists,
    AlbumRef? album,
    int? durationSeconds,
    @Default(<String>[]) List<String> genres,
    String? language,
    String? label,
    String? releaseDate,
    @Default(false) bool isExplicit,
    String? playCount,
    int? favoriteCount,
    @Default(Artwork()) Artwork artwork,
    String? artistImage,
    String? providerUrl,
  }) = _Song;

  factory Song.fromJson(Map<String, dynamic> json) => _$SongFromJson(json);

  /// Display string for artists, falling back to linked artist names.
  String get artistLine => artistNames.isNotEmpty
      ? artistNames
      : artists.map((a) => a.name).join(', ');

  Duration? get duration =>
      durationSeconds == null ? null : Duration(seconds: durationSeconds!);
}

@freezed
abstract class Album with _$Album {
  const Album._();

  const factory Album({
    required String seokey,
    String? albumId,
    required String title,
    @Default('') String artistNames,
    @Default(<ArtistRef>[]) List<ArtistRef> artists,
    int? durationSeconds,
    @Default(false) bool isExplicit,
    String? language,
    String? label,
    int? trackCount,
    String? releaseDate,
    String? playCount,
    int? favoriteCount,
    @Default(Artwork()) Artwork artwork,
    String? providerUrl,

    /// Only populated by the album details endpoint.
    List<Song>? tracks,
  }) = _Album;

  factory Album.fromJson(Map<String, dynamic> json) => _$AlbumFromJson(json);

  String get artistLine => artistNames.isNotEmpty
      ? artistNames
      : artists.map((a) => a.name).join(', ');
}

@freezed
abstract class Artist with _$Artist {
  const factory Artist({
    required String seokey,
    String? artistId,
    required String name,
    int? songCount,
    int? albumCount,
    int? favoriteCount,
    @Default(Artwork()) Artwork artwork,
    String? providerUrl,

    /// Only populated by the artist details endpoint.
    List<Song>? topTracks,
    int? totalTracks,
  }) = _Artist;

  factory Artist.fromJson(Map<String, dynamic> json) => _$ArtistFromJson(json);
}

@freezed
abstract class ArtistTracks with _$ArtistTracks {
  const factory ArtistTracks({
    required ArtistRef artist,
    @Default(<Song>[]) List<Song> tracks,
    int? total,
    required int page,
    required int limit,
  }) = _ArtistTracks;

  factory ArtistTracks.fromJson(Map<String, dynamic> json) =>
      _$ArtistTracksFromJson(json);
}

/// A provider chart (Gaana charts are provider playlists).
@freezed
abstract class Chart with _$Chart {
  const factory Chart({
    required String seokey,
    String? playlistId,
    required String title,
    String? language,
    int? favoriteCount,
    @Default(false) bool isExplicit,
    String? playCount,
    @Default(Artwork()) Artwork artwork,
    String? providerUrl,
  }) = _Chart;

  factory Chart.fromJson(Map<String, dynamic> json) => _$ChartFromJson(json);
}

@freezed
abstract class NewReleases with _$NewReleases {
  const factory NewReleases({
    required String language,
    @Default(<Song>[]) List<Song> tracks,
    @Default(<Album>[]) List<Album> albums,
  }) = _NewReleases;

  factory NewReleases.fromJson(Map<String, dynamic> json) =>
      _$NewReleasesFromJson(json);
}

@freezed
abstract class ProviderPlaylist with _$ProviderPlaylist {
  const factory ProviderPlaylist({
    required String seokey,
    Chart? chart,
    @Default(<Song>[]) List<Song> tracks,
  }) = _ProviderPlaylist;

  factory ProviderPlaylist.fromJson(Map<String, dynamic> json) =>
      _$ProviderPlaylistFromJson(json);
}

/// `type` query parameter of `GET /music/search`.
enum SearchType {
  all,
  songs,
  albums,
  artists;

  String get wire => name;
}

@freezed
abstract class SearchResults with _$SearchResults {
  const SearchResults._();

  const factory SearchResults({
    required String query,
    @Default(<Song>[]) List<Song> songs,
    @Default(<Album>[]) List<Album> albums,
    @Default(<Artist>[]) List<Artist> artists,
  }) = _SearchResults;

  factory SearchResults.fromJson(Map<String, dynamic> json) =>
      _$SearchResultsFromJson(json);

  bool get isEmpty => songs.isEmpty && albums.isEmpty && artists.isEmpty;
}

/// `GET /music/songs/{seokey}`: the song fields are flattened next to
/// `playback`, so this is parsed by hand.
class SongDetail {
  const SongDetail({required this.song, required this.playback});

  factory SongDetail.fromJson(Map<String, dynamic> json) => SongDetail(
    song: Song.fromJson(json),
    playback: PlaybackAvailability.fromJson(
      (json['playback'] as Map).cast<String, dynamic>(),
    ),
  );

  final Song song;
  final PlaybackAvailability playback;

  Map<String, dynamic> toJson() => {
    ...song.toJson(),
    'playback': playback.toJson(),
  };
}

@freezed
abstract class PopularArtist with _$PopularArtist {
  const factory PopularArtist({
    required String seokey,
    required String name,
    String? image,
  }) = _PopularArtist;

  factory PopularArtist.fromJson(Map<String, dynamic> json) =>
      _$PopularArtistFromJson(json);
}

@freezed
abstract class HomeFeed with _$HomeFeed {
  const factory HomeFeed({
    required String language,
    @Default(<Song>[]) List<Song> trending,
    @Default(<Album>[]) List<Album> newReleases,
    @Default(<Song>[]) List<Song> newTracks,
    @Default(<Chart>[]) List<Chart> charts,
    @Default(<PopularArtist>[]) List<PopularArtist> popularArtists,

    /// Sections the provider could not serve.
    @Default(<String>[]) List<String> unavailableSections,
  }) = _HomeFeed;

  factory HomeFeed.fromJson(Map<String, dynamic> json) =>
      _$HomeFeedFromJson(json);
}

@freezed
abstract class Recommendations with _$Recommendations {
  const factory Recommendations({
    Song? basedOn,
    @Default(<Album>[]) List<Album> albums,
    @Default(<Artist>[]) List<Artist> artists,
    @Default(<Chart>[]) List<Chart> charts,
  }) = _Recommendations;

  factory Recommendations.fromJson(Map<String, dynamic> json) =>
      _$RecommendationsFromJson(json);
}
