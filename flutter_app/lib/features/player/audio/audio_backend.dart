import 'dart:async';

/// Processing states of the local audio pipeline.
enum AudioProcessing { idle, loading, buffering, ready, completed }

/// Discrete state of the local player (position is streamed separately).
class AudioSnapshot {
  const AudioSnapshot({
    this.playing = false,
    this.processing = AudioProcessing.idle,
    this.duration,
  });

  final bool playing;
  final AudioProcessing processing;
  final Duration? duration;

  @override
  bool operator ==(Object other) =>
      other is AudioSnapshot &&
      other.playing == playing &&
      other.processing == processing &&
      other.duration == duration;

  @override
  int get hashCode => Object.hash(playing, processing, duration);
}

/// Why a source failed to play.
enum AudioFailure {
  /// HTTP 401/403/410: the signed URL is no longer valid.
  expired,
  network,
  unsupportedFormat,

  /// The browser refused to start playback without a user gesture
  /// (autoplay policy). The source is fine; the user has to press play.
  blocked,
  unknown;

  /// `error_code` reported through `POST /playback/events`.
  String get code => switch (this) {
    AudioFailure.expired => 'media_expired',
    AudioFailure.network => 'network',
    AudioFailure.unsupportedFormat => 'unsupported_format',
    AudioFailure.blocked => 'playback_blocked',
    AudioFailure.unknown => 'playback_failed',
  };
}

class AudioBackendError implements Exception {
  const AudioBackendError(this.failure, [this.message]);
  final AudioFailure failure;
  final String? message;

  @override
  String toString() => 'AudioBackendError($failure, $message)';
}

/// The local audio output. The production implementation wraps just_audio;
/// tests use a fake.
abstract interface class AudioBackend {
  Stream<AudioSnapshot> get snapshots;
  AudioSnapshot get snapshot;

  Stream<Duration> get positionStream;
  Stream<Duration> get bufferedStream;
  Duration get position;
  Duration get bufferedPosition;

  /// Errors raised while playing (not while loading; [load] throws).
  Stream<AudioBackendError> get errors;

  /// Loads [url] and prepares it at [initialPosition]. Throws
  /// [AudioBackendError] when the source cannot be opened.
  Future<Duration?> load(
    String url, {
    required String mimeType,
    Duration initialPosition = Duration.zero,
  });

  /// Starts playback and returns immediately.
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> stop();
  Future<void> setVolume(double volume);
  Future<void> setSpeed(double speed);
  Future<void> dispose();
}
