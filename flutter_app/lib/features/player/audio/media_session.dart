import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/entities/music.dart';
import '../../../domain/entities/playback.dart' as api;
import 'audio_backend.dart';

/// Commands arriving from the OS (notification, lock screen, headset and
/// Bluetooth buttons, browser media keys).
abstract interface class RemoteCommandHandler {
  Future<void> play();
  Future<void> pause();
  Future<void> next();
  Future<void> previous();
  Future<void> seek(Duration position);
  Future<void> stop();
  Future<void> setShuffle(bool enabled);
  Future<void> setRepeat(api.RepeatMode mode);
}

/// What the OS media controls display.
abstract interface class MediaSessionBridge {
  void attach(RemoteCommandHandler handler);

  void setNowPlaying(Song? song, {Duration? duration, bool showArtwork});

  void setPlaybackState({
    required bool playing,
    required AudioProcessing processing,
    required Duration position,
    required Duration bufferedPosition,
    required double speed,
    required bool shuffle,
    required api.RepeatMode repeatMode,
    required bool hasNext,
    required bool hasPrevious,
    String? errorMessage,
  });

  void setQueue(List<Song> songs);
}

/// Used when no OS integration is available (tests, unsupported platforms).
class NoopMediaSession implements MediaSessionBridge {
  @override
  void attach(RemoteCommandHandler handler) {}
  @override
  void setNowPlaying(
    Song? song, {
    Duration? duration,
    bool showArtwork = true,
  }) {}
  @override
  void setPlaybackState({
    required bool playing,
    required AudioProcessing processing,
    required Duration position,
    required Duration bufferedPosition,
    required double speed,
    required bool shuffle,
    required api.RepeatMode repeatMode,
    required bool hasNext,
    required bool hasPrevious,
    String? errorMessage,
  }) {}
  @override
  void setQueue(List<Song> songs) {}
}

/// audio_service handler: owns the Android foreground media service, the
/// media notification, lock-screen / Now Playing metadata and media button
/// routing. Every command is forwarded to the playback engine.
class ResonanceAudioHandler extends BaseAudioHandler
    with SeekHandler
    implements MediaSessionBridge {
  RemoteCommandHandler? _commands;

  /// Starts the platform media service. Returns a no-op bridge when the
  /// platform has no audio_service implementation.
  static Future<MediaSessionBridge> start() async {
    try {
      return await AudioService.init<ResonanceAudioHandler>(
        builder: ResonanceAudioHandler.new,
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.resonance.app.playback',
          androidNotificationChannelName: 'Playback',
          androidNotificationChannelDescription:
              'Media controls for the song that is playing',
          androidNotificationOngoing: true,
          androidStopForegroundOnPause: true,
          androidNotificationIcon: 'drawable/ic_stat_resonance',
          preloadArtwork: true,
        ),
      );
    } on Object catch (error) {
      debugPrint('[audio] media service unavailable: $error');
      return NoopMediaSession();
    }
  }

  @override
  void attach(RemoteCommandHandler handler) => _commands = handler;

  @override
  void setNowPlaying(
    Song? song, {
    Duration? duration,
    bool showArtwork = true,
  }) {
    if (song == null) {
      mediaItem.add(null);
      return;
    }
    final art = showArtwork ? song.artwork.bestFor(512) : null;
    mediaItem.add(
      MediaItem(
        id: song.seokey,
        title: song.title,
        artist: song.artistLine,
        album: song.album?.title,
        genre: song.genres.isEmpty ? null : song.genres.first,
        duration: duration ?? song.duration,
        artUri: art == null ? null : Uri.tryParse(art),
      ),
    );
  }

  @override
  void setQueue(List<Song> songs) {
    queue.add([
      for (final song in songs)
        MediaItem(
          id: song.seokey,
          title: song.title,
          artist: song.artistLine,
          album: song.album?.title,
          duration: song.duration,
        ),
    ]);
  }

  @override
  void setPlaybackState({
    required bool playing,
    required AudioProcessing processing,
    required Duration position,
    required Duration bufferedPosition,
    required double speed,
    required bool shuffle,
    required api.RepeatMode repeatMode,
    required bool hasNext,
    required bool hasPrevious,
    String? errorMessage,
  }) {
    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
          MediaAction.setShuffleMode,
          MediaAction.setRepeatMode,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: errorMessage != null
            ? AudioProcessingState.error
            : switch (processing) {
                AudioProcessing.idle => AudioProcessingState.idle,
                AudioProcessing.loading => AudioProcessingState.loading,
                AudioProcessing.buffering => AudioProcessingState.buffering,
                AudioProcessing.ready => AudioProcessingState.ready,
                AudioProcessing.completed => AudioProcessingState.completed,
              },
        playing: playing,
        updatePosition: position,
        bufferedPosition: bufferedPosition,
        speed: speed,
        errorMessage: errorMessage,
        shuffleMode: shuffle
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
        repeatMode: switch (repeatMode) {
          api.RepeatMode.off => AudioServiceRepeatMode.none,
          api.RepeatMode.one => AudioServiceRepeatMode.one,
          api.RepeatMode.all => AudioServiceRepeatMode.all,
        },
      ),
    );
  }

  @override
  Future<void> play() async => _commands?.play();

  @override
  Future<void> pause() async => _commands?.pause();

  @override
  Future<void> skipToNext() async => _commands?.next();

  @override
  Future<void> skipToPrevious() async => _commands?.previous();

  @override
  Future<void> seek(Duration position) async => _commands?.seek(position);

  @override
  Future<void> stop() async {
    await _commands?.stop();
    await super.stop();
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async =>
      _commands?.setShuffle(shuffleMode != AudioServiceShuffleMode.none);

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async =>
      _commands?.setRepeat(switch (repeatMode) {
        AudioServiceRepeatMode.none => api.RepeatMode.off,
        AudioServiceRepeatMode.one => api.RepeatMode.one,
        AudioServiceRepeatMode.all ||
        AudioServiceRepeatMode.group => api.RepeatMode.all,
      });

  /// Android: the user swiped the app away while paused.
  @override
  Future<void> onTaskRemoved() async {
    if (!playbackState.value.playing) await stop();
  }
}
