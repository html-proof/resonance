// Library, playlist and account entities mirroring
// `backend/src/models/{library,playlist,user,auth}.rs`.

import 'package:freezed_annotation/freezed_annotation.dart';

import 'music.dart';
import 'playback.dart';

part 'library.freezed.dart';
part 'library.g.dart';

@freezed
abstract class FavoriteEntry with _$FavoriteEntry {
  const factory FavoriteEntry({
    required String songSeokey,
    required DateTime addedAt,

    /// `null` when the provider no longer returns this song.
    Song? song,
  }) = _FavoriteEntry;

  factory FavoriteEntry.fromJson(Map<String, dynamic> json) =>
      _$FavoriteEntryFromJson(json);
}

@freezed
abstract class AddFavoriteResponse with _$AddFavoriteResponse {
  const factory AddFavoriteResponse({
    required String songSeokey,
    required bool created,
  }) = _AddFavoriteResponse;

  factory AddFavoriteResponse.fromJson(Map<String, dynamic> json) =>
      _$AddFavoriteResponseFromJson(json);
}

@freezed
abstract class HistoryEntry with _$HistoryEntry {
  const factory HistoryEntry({
    required String id,
    required String songSeokey,
    required DateTime playedAt,
    @Default(0) int progressSeconds,
    int? durationSeconds,
    @Default(false) bool completed,
    Song? song,
  }) = _HistoryEntry;

  factory HistoryEntry.fromJson(Map<String, dynamic> json) =>
      _$HistoryEntryFromJson(json);
}

@freezed
abstract class PlaylistRef with _$PlaylistRef {
  const factory PlaylistRef({required String id, required String name}) =
      _PlaylistRef;

  factory PlaylistRef.fromJson(Map<String, dynamic> json) =>
      _$PlaylistRefFromJson(json);
}

@freezed
abstract class RecentlyPlayed with _$RecentlyPlayed {
  const factory RecentlyPlayed({
    /// `song`, `album`, `artist`, `playlist` or `chart`.
    required String entityType,

    /// Seokey, or playlist UUID for `playlist`.
    required String entityId,
    @Default(0) int playCount,
    required DateTime lastPlayedAt,
    Song? song,
    Album? album,
    Artist? artist,
    PlaylistRef? playlist,
    Chart? chart,
  }) = _RecentlyPlayed;

  factory RecentlyPlayed.fromJson(Map<String, dynamic> json) =>
      _$RecentlyPlayedFromJson(json);
}

@freezed
abstract class FollowedArtist with _$FollowedArtist {
  const factory FollowedArtist({
    required String artistSeokey,
    required DateTime followedAt,
    Artist? artist,
  }) = _FollowedArtist;

  factory FollowedArtist.fromJson(Map<String, dynamic> json) =>
      _$FollowedArtistFromJson(json);
}

@freezed
abstract class PlaylistOwner with _$PlaylistOwner {
  const factory PlaylistOwner({required String id, required String username}) =
      _PlaylistOwner;

  factory PlaylistOwner.fromJson(Map<String, dynamic> json) =>
      _$PlaylistOwnerFromJson(json);
}

@freezed
abstract class Playlist with _$Playlist {
  const factory Playlist({
    required String id,
    required String name,
    String? description,
    String? coverImage,
    @Default(false) bool isPublic,
    @Default(0) int trackCount,
    required PlaylistOwner owner,
    @Default(false) bool isOwner,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Playlist;

  factory Playlist.fromJson(Map<String, dynamic> json) =>
      _$PlaylistFromJson(json);
}

@freezed
abstract class PlaylistTrack with _$PlaylistTrack {
  const factory PlaylistTrack({
    required int position,
    required String songSeokey,
    required DateTime addedAt,

    /// `null` when the provider no longer returns this song.
    Song? song,
  }) = _PlaylistTrack;

  factory PlaylistTrack.fromJson(Map<String, dynamic> json) =>
      _$PlaylistTrackFromJson(json);
}

/// `GET /playlists/{id}`: playlist fields flattened next to `artwork` and
/// `tracks`.
@freezed
abstract class PlaylistDetail with _$PlaylistDetail {
  const PlaylistDetail._();

  const factory PlaylistDetail({
    required String id,
    required String name,
    String? description,
    String? coverImage,
    @Default(false) bool isPublic,
    @Default(0) int trackCount,
    required PlaylistOwner owner,
    @Default(false) bool isOwner,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(Artwork()) Artwork artwork,
    @Default(<PlaylistTrack>[]) List<PlaylistTrack> tracks,
  }) = _PlaylistDetail;

  factory PlaylistDetail.fromJson(Map<String, dynamic> json) =>
      _$PlaylistDetailFromJson(json);

  Playlist get summary => Playlist(
    id: id,
    name: name,
    description: description,
    coverImage: coverImage,
    isPublic: isPublic,
    trackCount: trackCount,
    owner: owner,
    isOwner: isOwner,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  /// Songs the provider still returns, in playlist order.
  List<Song> get playableSongs =>
      tracks.map((t) => t.song).whereType<Song>().toList(growable: false);
}

@freezed
abstract class AddTracksResponse with _$AddTracksResponse {
  const factory AddTracksResponse({
    @Default(<String>[]) List<String> added,
    @Default(<String>[]) List<String> skippedDuplicates,
    required int trackCount,
  }) = _AddTracksResponse;

  factory AddTracksResponse.fromJson(Map<String, dynamic> json) =>
      _$AddTracksResponseFromJson(json);
}

@freezed
abstract class User with _$User {
  const User._();

  const factory User({
    required String id,
    required String email,
    required String username,
    String? displayName,
    String? bio,
    String? avatarUrl,

    /// ISO 3166-1 alpha-2 country code.
    String? country,

    /// False until first-run onboarding is finished or skipped.
    @Default(false) bool onboardingCompleted,
    required DateTime createdAt,
    DateTime? lastLoginAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  String get shownName =>
      (displayName?.isNotEmpty ?? false) ? displayName! : username;
}

@freezed
abstract class UserSettings with _$UserSettings {
  const factory UserSettings({
    @Default(Quality.auto) Quality audioQuality,
    @Default('English') String preferredLanguage,
    @Default(true) bool explicitContent,
    @Default(true) bool autoplay,

    /// 0-12 seconds.
    @Default(0) int crossfadeSeconds,
  }) = _UserSettings;

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);
}

@freezed
abstract class Device with _$Device {
  const factory Device({
    required String id,
    required String deviceName,
    required String platform,
    required DateTime createdAt,
    required DateTime lastSeenAt,
    @Default(false) bool current,
  }) = _Device;

  factory Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);
}

@freezed
abstract class AuthSession with _$AuthSession {
  const factory AuthSession({
    required User user,

    /// True when this sign-in created the account.
    @Default(false) bool isNewUser,
    required String accessToken,
    @Default('Bearer') String tokenType,

    /// Access token lifetime in seconds.
    required int expiresIn,

    /// Present for non-browser clients only.
    String? refreshToken,
    required int refreshExpiresIn,

    /// Double-submit CSRF token for browser clients.
    String? csrfToken,
    required String deviceId,
  }) = _AuthSession;

  factory AuthSession.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionFromJson(json);
}

@freezed
abstract class TokenPair with _$TokenPair {
  const factory TokenPair({
    required String accessToken,
    @Default('Bearer') String tokenType,
    required int expiresIn,
    String? refreshToken,
    required int refreshExpiresIn,
    String? csrfToken,
  }) = _TokenPair;

  factory TokenPair.fromJson(Map<String, dynamic> json) =>
      _$TokenPairFromJson(json);
}

/// Pagination metadata of list responses.
@freezed
abstract class PageMeta with _$PageMeta {
  const PageMeta._();

  const factory PageMeta({
    required int page,
    required int perPage,
    required int total,
    required int totalPages,
  }) = _PageMeta;

  factory PageMeta.fromJson(Map<String, dynamic> json) =>
      _$PageMetaFromJson(json);

  bool get hasMore => page < totalPages;
}

/// A page of items plus its metadata.
class Paged<T> {
  const Paged(this.items, this.meta);

  final List<T> items;
  final PageMeta meta;
}

/// Platform value sent at sign-in.
enum ClientPlatform { web, android, ios, other }
