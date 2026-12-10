// Playback entities mirroring `backend/src/models/playback.rs`.

import 'package:freezed_annotation/freezed_annotation.dart';

import 'music.dart';

part 'playback.freezed.dart';
part 'playback.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum Quality {
  auto,
  low,
  medium,
  high,
  veryHigh;

  /// Wire value (`very_high` etc.).
  String get wire => switch (this) {
    Quality.veryHigh => 'very_high',
    _ => name,
  };

  String get label => switch (this) {
    Quality.auto => 'Auto',
    Quality.low => 'Low',
    Quality.medium => 'Medium',
    Quality.high => 'High',
    Quality.veryHigh => 'Very high',
  };

  static Quality fromWire(String? value) => Quality.values.firstWhere(
    (q) => q.wire == value,
    orElse: () => Quality.auto,
  );
}

@JsonEnum(fieldRename: FieldRename.snake)
enum StreamFormat { hls, progressive }

@JsonEnum(fieldRename: FieldRename.snake)
enum PlaybackState { playing, paused, stopped, completed, error }

@JsonEnum(fieldRename: FieldRename.snake)
enum RepeatMode {
  off,
  one,
  all;

  RepeatMode get next => switch (this) {
    RepeatMode.off => RepeatMode.all,
    RepeatMode.all => RepeatMode.one,
    RepeatMode.one => RepeatMode.off,
  };
}

@JsonEnum(fieldRename: FieldRename.snake)
enum ContextType {
  album,
  artist,
  playlist,
  chart,
  search,
  library,

  /// A personalised home section; the id is the section id.
  recommendation,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum QueueAction { next, previous }

@JsonEnum(fieldRename: FieldRename.snake)
enum PlaybackEventType {
  play,
  pause,
  resume,
  seek,
  stop,
  skip,
  complete,
  error,
}

/// Where a queue was started from.
@freezed
abstract class PlaybackContext with _$PlaybackContext {
  const factory PlaybackContext({
    @JsonKey(name: 'type') required ContextType kind,

    /// Album/artist/chart seokey or a Resonance playlist UUID.
    String? id,
  }) = _PlaybackContext;

  factory PlaybackContext.fromJson(Map<String, dynamic> json) =>
      _$PlaybackContextFromJson(json);
}

/// Whether a song can be played through an authorized source.
@freezed
abstract class PlaybackAvailability with _$PlaybackAvailability {
  const factory PlaybackAvailability({
    required bool available,

    /// `playback_disabled`, `not_licensed`, `media_origin_unavailable`,
    /// `song_unavailable`.
    String? reason,
    String? message,
    @Default(<Quality>[]) List<Quality> qualities,
  }) = _PlaybackAvailability;

  factory PlaybackAvailability.fromJson(Map<String, dynamic> json) =>
      _$PlaybackAvailabilityFromJson(json);
}

/// A short-lived, authorized media URL. Never persisted.
@freezed
abstract class PlaybackSource with _$PlaybackSource {
  const PlaybackSource._();

  const factory PlaybackSource({
    required String url,
    required StreamFormat format,
    required String mimeType,
    required Quality quality,
    required DateTime expiresAt,
    required String provider,
  }) = _PlaybackSource;

  factory PlaybackSource.fromJson(Map<String, dynamic> json) =>
      _$PlaybackSourceFromJson(json);

  bool isExpiredAt(
    DateTime now, {
    Duration margin = const Duration(seconds: 5),
  }) => !now.add(margin).isBefore(expiresAt);
}

@freezed
abstract class PlaybackResolution with _$PlaybackResolution {
  const factory PlaybackResolution({
    required PlaybackAvailability availability,
    PlaybackSource? source,
  }) = _PlaybackResolution;

  factory PlaybackResolution.fromJson(Map<String, dynamic> json) =>
      _$PlaybackResolutionFromJson(json);
}

@freezed
abstract class PlaybackSessionDto with _$PlaybackSessionDto {
  const factory PlaybackSessionDto({
    required String id,
    required String songSeokey,
    required PlaybackState state,
    @Default(0) int progressSeconds,
    int? durationSeconds,
    @Default(Quality.auto) Quality quality,

    /// Queue in its original (unshuffled) order.
    @Default(<String>[]) List<String> queue,

    /// Index into [queue] of the current song.
    int? queueIndex,

    /// Upcoming seokeys in play order (respects shuffle), at most 20.
    @Default(<String>[]) List<String> upNext,
    @Default(0) int upNextTotal,
    @Default(false) bool shuffle,
    @Default(RepeatMode.off) RepeatMode repeatMode,
    PlaybackContext? context,
    String? deviceId,
    required DateTime startedAt,
    required DateTime updatedAt,
  }) = _PlaybackSessionDto;

  factory PlaybackSessionDto.fromJson(Map<String, dynamic> json) =>
      _$PlaybackSessionDtoFromJson(json);
}

@freezed
abstract class PlaybackSessionView with _$PlaybackSessionView {
  const factory PlaybackSessionView({
    required PlaybackSessionDto session,
    Song? currentSong,
    required PlaybackResolution playback,

    /// True when the queue finished (repeat off) after this request.
    @Default(false) bool queueEnded,
  }) = _PlaybackSessionView;

  factory PlaybackSessionView.fromJson(Map<String, dynamic> json) =>
      _$PlaybackSessionViewFromJson(json);
}

@freezed
abstract class PlaybackProgressResponse with _$PlaybackProgressResponse {
  const factory PlaybackProgressResponse({
    required String sessionId,
    required int progressSeconds,
    required PlaybackState state,
    required DateTime updatedAt,
  }) = _PlaybackProgressResponse;

  factory PlaybackProgressResponse.fromJson(Map<String, dynamic> json) =>
      _$PlaybackProgressResponseFromJson(json);
}
