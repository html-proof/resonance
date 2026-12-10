import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/entities/music.dart';
import '../../../domain/entities/playback.dart';

part 'player_state.freezed.dart';

enum PlayerStatus {
  /// Nothing queued.
  idle,

  /// Waiting for the server or for the source to open.
  loading,
  buffering,
  ready,

  /// The queue ended (repeat off).
  completed,

  /// The server has no authorized source for the current song.
  unavailable,
  error,
}

@freezed
abstract class PlayerState with _$PlayerState {
  const PlayerState._();

  const factory PlayerState({
    String? sessionId,

    /// Server queue in its original (unshuffled) order.
    @Default(<String>[]) List<String> queue,

    /// Index into [queue] of the current song.
    int? currentIndex,

    /// Upcoming seokeys in play order (shuffle-aware), at most 20.
    @Default(<String>[]) List<String> upNext,
    @Default(0) int upNextTotal,
    @Default(false) bool shuffle,
    @Default(RepeatMode.off) RepeatMode repeatMode,
    @Default(Quality.auto) Quality quality,
    String? currentSeokey,
    Song? currentSong,
    PlaybackAvailability? availability,
    PlaybackSource? source,
    PlaybackContext? context,
    @Default(PlayerStatus.idle) PlayerStatus status,
    @Default(false) bool playing,
    Duration? duration,
    @Default(1.0) double volume,
    @Default(1.0) double speed,
    String? errorMessage,

    /// A server command is in flight.
    @Default(false) bool busy,
  }) = _PlayerState;

  bool get hasTrack => currentSeokey != null;

  /// Qualities the server reports for the current song.
  List<Quality> get availableQualities => availability?.qualities ?? const [];

  bool get hasNext => upNextTotal > 0 || repeatMode != RepeatMode.off;

  bool get hasPrevious =>
      (currentIndex ?? 0) > 0 || repeatMode == RepeatMode.all;

  bool get canPlay =>
      hasTrack &&
      status != PlayerStatus.unavailable &&
      (availability?.available ?? true);

  String? get unavailableMessage => status == PlayerStatus.unavailable
      ? (availability?.message ?? 'This song cannot be played right now.')
      : null;
}

/// Position data for seek bars (streamed separately to avoid rebuilding
/// everything on every tick).
class PositionData {
  const PositionData(this.position, this.buffered, this.duration);

  final Duration position;
  final Duration buffered;
  final Duration? duration;

  static const zero = PositionData(Duration.zero, Duration.zero, null);
}
