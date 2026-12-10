// Typed request bodies matching the Rust API's request structs.

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/playback.dart';

part 'requests.freezed.dart';
part 'requests.g.dart';

/// `POST /auth/google`: a Firebase ID token from Google sign-in.
@Freezed(fromJson: false, toJson: true)
abstract class GoogleSignInRequest with _$GoogleSignInRequest {
  const factory GoogleSignInRequest({
    required String idToken,
    required String platform,
    String? deviceName,
  }) = _GoogleSignInRequest;
}

/// `PUT /users/me/preferences`. A null list leaves that choice unchanged;
/// artists are added (followed), never removed here.
@Freezed(fromJson: false, toJson: true)
abstract class UpdatePreferencesRequest with _$UpdatePreferencesRequest {
  const factory UpdatePreferencesRequest({
    List<String>? languages,
    List<String>? genres,
    @Default(<String>[]) List<String> artistSeokeys,
    @Default(false) bool completeOnboarding,
  }) = _UpdatePreferencesRequest;
}

/// `PATCH /users/me`. An empty string clears a nullable field.
@Freezed(fromJson: false, toJson: true)
abstract class UpdateProfileRequest with _$UpdateProfileRequest {
  const factory UpdateProfileRequest({
    String? username,
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? country,
  }) = _UpdateProfileRequest;
}

@Freezed(fromJson: false, toJson: true)
abstract class CreatePlaylistRequest with _$CreatePlaylistRequest {
  const factory CreatePlaylistRequest({
    required String name,
    String? description,
    String? coverImage,
    @Default(false) bool isPublic,
  }) = _CreatePlaylistRequest;
}

/// `PATCH /playlists/{id}`. An empty string clears description/cover.
@Freezed(fromJson: false, toJson: true)
abstract class UpdatePlaylistRequest with _$UpdatePlaylistRequest {
  const factory UpdatePlaylistRequest({
    String? name,
    String? description,
    String? coverImage,
    bool? isPublic,
  }) = _UpdatePlaylistRequest;
}

@Freezed(fromJson: false, toJson: true)
abstract class AddTracksRequest with _$AddTracksRequest {
  const factory AddTracksRequest({
    required List<String> songSeokeys,

    /// 0-based insert position; defaults to the end.
    int? position,
  }) = _AddTracksRequest;
}

/// Either the full order or a single move.
@Freezed(fromJson: false, toJson: true)
abstract class ReorderTracksRequest with _$ReorderTracksRequest {
  const factory ReorderTracksRequest({
    List<String>? songSeokeys,
    int? fromPosition,
    int? toPosition,
  }) = _ReorderTracksRequest;
}

@Freezed(fromJson: false, toJson: true)
abstract class CreatePlaybackSessionRequest
    with _$CreatePlaybackSessionRequest {
  const factory CreatePlaybackSessionRequest({
    required String songSeokey,
    List<String>? queue,
    int? queueIndex,
    Quality? quality,
    @Default(false) bool shuffle,
    @Default(RepeatMode.off) RepeatMode repeatMode,
    PlaybackContext? context,
    @Default(0) int progressSeconds,
  }) = _CreatePlaybackSessionRequest;
}

@Freezed(fromJson: false, toJson: true)
abstract class UpdatePlaybackSessionRequest
    with _$UpdatePlaybackSessionRequest {
  const factory UpdatePlaybackSessionRequest({
    PlaybackState? state,
    int? progressSeconds,
    int? durationSeconds,
    Quality? quality,
    bool? shuffle,
    RepeatMode? repeatMode,
    List<String>? queue,
    int? queueIndex,
    QueueAction? action,
  }) = _UpdatePlaybackSessionRequest;
}

@Freezed(fromJson: false, toJson: true)
abstract class PlaybackEventRequest with _$PlaybackEventRequest {
  const factory PlaybackEventRequest({
    required String sessionId,
    required PlaybackEventType event,
    required int positionSeconds,
    int? durationSeconds,

    /// Required for `error` events: 1-64 chars of `[a-z_]`.
    String? errorCode,
  }) = _PlaybackEventRequest;
}

@Freezed(fromJson: false, toJson: true)
abstract class PlaybackProgressRequest with _$PlaybackProgressRequest {
  const factory PlaybackProgressRequest({
    required String sessionId,
    required int positionSeconds,
    int? durationSeconds,

    /// `playing` or `paused` only.
    PlaybackState? state,
  }) = _PlaybackProgressRequest;
}
