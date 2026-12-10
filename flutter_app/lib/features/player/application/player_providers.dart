import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../domain/entities/music.dart';
import '../../../domain/entities/playback.dart';
import '../../auth/auth_controller.dart';
import '../../settings/settings_controller.dart';
import '../audio/audio_backend.dart';
import '../audio/just_audio_backend.dart';
import '../audio/media_session.dart';
import 'playback_engine.dart';
import 'player_state.dart';

/// Overridden in `main()` with the backend shared with audio_service.
final audioBackendProvider = Provider<AudioBackend>((ref) {
  final backend = JustAudioBackend();
  ref.onDispose(backend.dispose);
  return backend;
});

/// Overridden in `main()` with the started audio_service handler.
final mediaSessionProvider = Provider<MediaSessionBridge>(
  (ref) => NoopMediaSession(),
);

class _Preferences implements PlaybackPreferences {
  _Preferences(this._ref);
  final Ref _ref;

  @override
  Quality get preferredQuality {
    final local = _ref.read(localSettingsProvider);
    if (local.dataSaverOnCellular && _ref.read(isOnCellularProvider)) {
      return Quality.low;
    }
    return _ref.read(accountSettingsProvider).value?.audioQuality ??
        Quality.auto;
  }

  @override
  bool get autoplayEnabled =>
      _ref.read(accountSettingsProvider).value?.autoplay ?? true;

  @override
  bool get showArtworkInNotification =>
      _ref.read(localSettingsProvider).notificationArtwork;

  @override
  double get volume => _ref.read(preferencesProvider).volume;

  @override
  double get speed => _ref.read(preferencesProvider).speed;

  @override
  Future<void> saveVolume(double volume) =>
      _ref.read(preferencesProvider).setVolume(volume);

  @override
  Future<void> saveSpeed(double speed) =>
      _ref.read(preferencesProvider).setSpeed(speed);
}

/// Songs to continue with when the queue ends: more from the last song's
/// lead artist, otherwise trending songs.
AutoplaySource autoplaySourceFor(Ref ref) => (lastSong, exclude) async {
  final catalog = ref.read(catalogRepositoryProvider);
  final artist = lastSong?.artists.isEmpty ?? true
      ? null
      : lastSong!.artists.first.seokey;
  var candidates = <Song>[];
  if (artist != null) {
    try {
      candidates = (await catalog.artistTracks(artist, limit: 30)).tracks;
    } on Object {
      candidates = [];
    }
  }
  if (candidates.where((s) => !exclude.contains(s.seokey)).length < 5) {
    try {
      candidates = [
        ...candidates,
        ...await catalog.trending(language: lastSong?.language, limit: 30),
      ];
    } on Object {
      // Keep what we have.
    }
  }
  final seen = <String>{...exclude};
  return [
    for (final song in candidates)
      if (seen.add(song.seokey)) song,
  ].take(25).toList();
};

/// The global player. Lives for the whole app so playback continues across
/// navigation.
final playbackEngineProvider = Provider<PlaybackEngine>((ref) {
  final engine = PlaybackEngine(
    playback: ref.watch(playbackRepositoryProvider),
    catalog: ref.watch(catalogRepositoryProvider),
    audio: ref.watch(audioBackendProvider),
    media: ref.watch(mediaSessionProvider),
    preferences: _Preferences(ref),
    autoplay: autoplaySourceFor(ref),
  );

  // Restore the last session after sign-in; forget it on sign-out.
  ref.listen(authControllerProvider.select((s) => s.status), (previous, next) {
    if (next == AuthStatus.signedIn && previous != AuthStatus.signedIn) {
      unawaited(engine.restore());
    } else if (next == AuthStatus.signedOut &&
        previous == AuthStatus.signedIn) {
      unawaited(engine.reset());
    }
  }, fireImmediately: true);

  ref.listen(isOnlineProvider, (previous, online) {
    if (online && previous == false) unawaited(engine.onConnectivityRestored());
  });

  ref.onDispose(engine.dispose);
  return engine;
});

class PlayerStateNotifier extends Notifier<PlayerState> {
  @override
  PlayerState build() {
    final engine = ref.watch(playbackEngineProvider);
    final subscription = engine.states.listen((next) => state = next);
    ref.onDispose(subscription.cancel);
    return engine.state;
  }
}

final playerStateProvider = NotifierProvider<PlayerStateNotifier, PlayerState>(
  PlayerStateNotifier.new,
);

final positionProvider = StreamProvider.autoDispose<PositionData>(
  (ref) => ref.watch(playbackEngineProvider).positions,
);

/// Metadata for a queue entry, from the catalogue cache.
final queueSongProvider = Provider.family<Song?, String>((ref, seokey) {
  ref.watch(playerStateProvider.select((s) => s.queue));
  return ref.read(catalogRepositoryProvider).knownSong(seokey);
});

/// Loads metadata for queue entries the client has not seen (e.g. after a
/// session is restored on a new device).
final queueSongLoaderProvider = FutureProvider.family<Song?, String>((
  ref,
  seokey,
) async {
  final known = ref.read(catalogRepositoryProvider).knownSong(seokey);
  if (known != null) return known;
  try {
    return (await ref.read(catalogRepositoryProvider).song(seokey)).song;
  } on Object {
    return null;
  }
});
