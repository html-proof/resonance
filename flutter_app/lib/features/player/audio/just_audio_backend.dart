import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'audio_backend.dart';

/// [AudioBackend] on top of just_audio (ExoPlayer on Android, AVPlayer on
/// iOS, an HTML5 audio element on the web).
///
/// just_audio already pauses on audio interruptions (calls, other apps) and
/// when headphones are unplugged ("becoming noisy"); the engine notices those
/// pauses through [snapshots] and reports them to the server.
class JustAudioBackend implements AudioBackend {
  JustAudioBackend([AudioPlayer? player])
    : _player = player ?? AudioPlayer(maxSkipsOnError: 0) {
    _subscriptions
      ..add(
        _player.playerStateStream.listen((state) {
          _emit(
            AudioSnapshot(
              playing: state.playing,
              processing: _map(state.processingState),
              duration: _player.duration,
            ),
          );
        }),
      )
      ..add(
        _player.durationStream.listen((duration) {
          _emit(
            AudioSnapshot(
              playing: _snapshot.playing,
              processing: _snapshot.processing,
              duration: duration,
            ),
          );
        }),
      )
      ..add(
        _player.errorStream.listen((error) {
          _errors.add(_classify(error));
        }),
      );
  }

  /// Configures the shared audio session for music playback.
  static Future<void> configureSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } on Object catch (error) {
      debugPrint('[audio] could not configure audio session: $error');
    }
  }

  final AudioPlayer _player;
  final _snapshots = StreamController<AudioSnapshot>.broadcast();
  final _errors = StreamController<AudioBackendError>.broadcast();
  final _subscriptions = <StreamSubscription<Object?>>[];
  AudioSnapshot _snapshot = const AudioSnapshot();

  /// Exposed for the audio_service handler (position for the notification).
  AudioPlayer get player => _player;

  void _emit(AudioSnapshot next) {
    if (next == _snapshot) return;
    _snapshot = next;
    _snapshots.add(next);
  }

  static AudioProcessing _map(ProcessingState state) => switch (state) {
    ProcessingState.idle => AudioProcessing.idle,
    ProcessingState.loading => AudioProcessing.loading,
    ProcessingState.buffering => AudioProcessing.buffering,
    ProcessingState.ready => AudioProcessing.ready,
    ProcessingState.completed => AudioProcessing.completed,
  };

  static AudioBackendError _classify(Object error) {
    // Browsers reject play() with a DOMException named NotAllowedError when
    // autoplay is not allowed yet.
    if (error.toString().contains('NotAllowedError')) {
      return AudioBackendError(AudioFailure.blocked, error.toString());
    }
    if (error is PlayerException) {
      final message = error.message ?? '';
      final lower = message.toLowerCase();
      if (lower.contains('403') ||
          lower.contains('401') ||
          lower.contains('410') ||
          lower.contains('forbidden') ||
          lower.contains('expired')) {
        return AudioBackendError(AudioFailure.expired, message);
      }
      if (lower.contains('format') ||
          lower.contains('unsupported') ||
          lower.contains('decoder') ||
          lower.contains('mime')) {
        return AudioBackendError(AudioFailure.unsupportedFormat, message);
      }
      if (lower.contains('network') ||
          lower.contains('connect') ||
          lower.contains('timeout') ||
          lower.contains('unable to resolve') ||
          lower.contains('source error')) {
        return AudioBackendError(AudioFailure.network, message);
      }
      return AudioBackendError(AudioFailure.unknown, message);
    }
    if (error is PlayerInterruptedException) {
      return AudioBackendError(AudioFailure.unknown, error.message);
    }
    return AudioBackendError(AudioFailure.unknown, error.toString());
  }

  @override
  Stream<AudioSnapshot> get snapshots => _snapshots.stream;

  @override
  AudioSnapshot get snapshot => _snapshot;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration> get bufferedStream => _player.bufferedPositionStream;

  @override
  Duration get position => _player.position;

  @override
  Duration get bufferedPosition => _player.bufferedPosition;

  @override
  Stream<AudioBackendError> get errors => _errors.stream;

  @override
  Future<Duration?> load(
    String url, {
    required String mimeType,
    Duration initialPosition = Duration.zero,
  }) async {
    try {
      final uri = Uri.parse(url);
      final AudioSource source = mimeType.contains('mpegurl')
          ? HlsAudioSource(uri)
          : ProgressiveAudioSource(uri);
      return await _player.setAudioSource(
        source,
        initialPosition: initialPosition,
      );
    } on PlayerInterruptedException {
      // A newer load replaced this one.
      return null;
    } on Object catch (error) {
      throw _classify(error);
    }
  }

  @override
  Future<void> play() async {
    // just_audio's play() completes only when playback stops again, so it
    // must not be awaited by callers that serialize commands.
    unawaited(
      _player.play().catchError((Object error) {
        _errors.add(_classify(error));
      }),
    );
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _snapshots.close();
    await _errors.close();
    await _player.dispose();
  }
}
