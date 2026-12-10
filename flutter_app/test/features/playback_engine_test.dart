import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/errors/app_exception.dart';
import 'package:resonance/domain/entities/music.dart';
import 'package:resonance/domain/entities/playback.dart';
import 'package:resonance/features/player/application/playback_engine.dart';
import 'package:resonance/features/player/application/player_state.dart';
import 'package:resonance/features/player/audio/audio_backend.dart';

import '../support/fakes.dart';

void main() {
  late FakeCatalog catalog;
  late FakePlaybackServer server;
  late FakeAudioBackend audio;
  late RecordingMediaSession media;
  late FakePlaybackPreferences prefs;
  late PlaybackEngine engine;
  late List<String> notices;
  List<Song> autoplaySongs = const [];

  PlaybackEngine build() {
    final e = PlaybackEngine(
      playback: server,
      catalog: catalog,
      audio: audio,
      media: media,
      preferences: prefs,
      autoplay: (last, exclude) async => autoplaySongs,
      clock: () => server.now,
      progressInterval: const Duration(hours: 1),
      isWeb: false,
    );
    e.notices.listen(notices.add);
    return e;
  }

  /// Lets queued commands and stream events settle.
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await engine.idle();
      await pumpEventQueue();
    }
  }

  setUp(() {
    catalog = FakeCatalog();
    server = FakePlaybackServer(catalog);
    audio = FakeAudioBackend();
    media = RecordingMediaSession();
    prefs = FakePlaybackPreferences();
    notices = [];
    autoplaySongs = const [];
    engine = build();
  });

  tearDown(() => engine.dispose());

  group('starting playback', () {
    test('creates a session, loads the current source and plays', () async {
      final songs = testSongs(3);
      await engine.playSongs(songs, index: 1);
      await settle();

      final s = engine.state;
      expect(s.sessionId, 'session-1');
      expect(s.queue, songs.map((x) => x.seokey).toList());
      expect(s.currentIndex, 1);
      expect(s.currentSeokey, 'song-1');
      expect(s.playing, isTrue);
      expect(audio.loads.single, startsWith('https://media.test/song-1.mp3'));
      expect(server.eventNames(), ['play']);
      expect(media.nowPlaying?.seokey, 'song-1');
    });

    test('caps the queue at 500 songs around the start index', () async {
      final songs = testSongs(700);
      await engine.playSongs(songs, index: 650);
      await settle();
      final s = engine.state;
      expect(s.queue.length, 500);
      expect(s.queue[s.currentIndex!], 'song-650');
    });

    test('retires the previous session when a new queue starts', () async {
      await engine.playSongs(testSongs(2));
      await settle();
      await engine.playSongs(testSongs(2, prefix: 'other'));
      await settle();
      expect(engine.state.sessionId, 'session-2');
      expect(server.ended, ['session-1']);
      expect(
        server.events.any((e) => e.event == PlaybackEventType.stop),
        isTrue,
      );
    });

    test('an unavailable song is not loaded and play explains why', () async {
      server.unavailable.add('song-0');
      await engine.playSongs(testSongs(1));
      await settle();
      expect(engine.state.status, PlayerStatus.unavailable);
      expect(engine.state.canPlay, isFalse);
      expect(audio.loads, isEmpty);

      await engine.play();
      await settle();
      expect(notices.last, 'Not licensed in your region.');
      expect(audio.loads, isEmpty);
    });

    test('an API failure surfaces as an error state', () async {
      server.failNext = const ApiException(
        kind: ApiErrorKind.provider,
        message: 'Catalogue is down',
      );
      await engine.playSongs(testSongs(1));
      await settle();
      expect(engine.state.status, PlayerStatus.error);
      expect(engine.state.errorMessage, 'Catalogue is down');
      expect(notices, contains('Catalogue is down'));
    });
  });

  group('transport', () {
    setUp(() async {
      await engine.playSongs(testSongs(3));
      await settle();
    });

    test('pause and resume report events without reloading', () async {
      await engine.pause();
      await settle();
      expect(engine.state.playing, isFalse);
      await engine.play();
      await settle();
      expect(engine.state.playing, isTrue);
      expect(audio.loads, hasLength(1));
      expect(server.eventNames(), ['play', 'pause', 'resume']);
    });

    test('next skips to the following song', () async {
      await engine.next();
      await settle();
      expect(engine.state.currentSeokey, 'song-1');
      expect(engine.state.currentIndex, 1);
      expect(audio.loads.last, contains('song-1'));
      expect(server.eventNames(), containsAllInOrder(['play', 'skip', 'play']));
    });

    test('previous within 3 s asks the server for the previous song', () async {
      await engine.jumpTo(2);
      await settle();
      audio.position = const Duration(seconds: 2);
      await engine.previous();
      await settle();
      expect(engine.state.currentSeokey, 'song-1');
      expect(server.updates.last.action, QueueAction.previous);
    });

    test('previous after 3 s restarts the song locally', () async {
      audio.position = const Duration(seconds: 40);
      final updatesBefore = server.updates.length;
      await engine.previous();
      await settle();
      expect(engine.state.currentSeokey, 'song-0');
      expect(audio.seeks.last, Duration.zero);
      expect(server.updates.length, updatesBefore);
    });

    test('seek is clamped to the duration and reported', () async {
      await engine.seek(const Duration(minutes: 10));
      await settle();
      expect(audio.seeks.last, const Duration(minutes: 3));
      expect(server.eventNames().last, 'seek');
    });

    test(
      'an OS pause (headphones unplugged) is mirrored and reported',
      () async {
        audio.externalPlaying(false);
        await settle();
        expect(engine.state.playing, isFalse);
        expect(server.eventNames().last, 'pause');
      },
    );

    test('quality change reloads at the same position', () async {
      audio.position = const Duration(seconds: 75);
      await engine.setQuality(Quality.low);
      await settle();
      expect(engine.state.quality, Quality.low);
      expect(audio.loads, hasLength(2));
      expect(audio.loadPositions.last, const Duration(seconds: 75));
      expect(engine.state.playing, isTrue);
    });
  });

  group('completion and repeat', () {
    test('completion advances to the next song', () async {
      await engine.playSongs(testSongs(2));
      await settle();
      audio.complete();
      await settle();
      expect(engine.state.currentSeokey, 'song-1');
      expect(server.eventNames(), containsAllInOrder(['play', 'complete']));
      expect(engine.state.playing, isTrue);
    });

    test('queue end with repeat off and autoplay off stops', () async {
      await engine.playSongs(testSongs(1));
      await settle();
      audio.complete();
      await settle();
      expect(engine.state.status, PlayerStatus.completed);
      expect(engine.state.playing, isFalse);
      expect(server.calls.where((c) => c == 'start'), hasLength(1));
    });

    test('repeat one replays the same song without reloading', () async {
      await engine.playSongs(testSongs(2));
      await settle();
      await engine.setRepeat(RepeatMode.one);
      await settle();
      expect(engine.state.repeatMode, RepeatMode.one);
      final loads = audio.loads.length;
      audio.complete();
      await settle();
      expect(engine.state.currentSeokey, 'song-0');
      expect(audio.loads.length, loads);
      expect(audio.seeks.last, Duration.zero);
      expect(engine.state.playing, isTrue);
    });

    test('repeat all wraps to the first song', () async {
      await engine.playSongs(testSongs(2), index: 1);
      await settle();
      await engine.cycleRepeat(); // off -> all
      await settle();
      expect(engine.state.repeatMode, RepeatMode.all);
      audio.complete();
      await settle();
      expect(engine.state.currentSeokey, 'song-0');
    });

    test('autoplay continues with suggested songs at the queue end', () async {
      prefs.autoplayEnabled = true;
      autoplaySongs = testSongs(2, prefix: 'more');
      await engine.playSongs(testSongs(1));
      await settle();
      audio.complete();
      await settle();
      expect(engine.state.currentSeokey, 'more-0');
      expect(engine.state.sessionId, 'session-2');
      expect(notices.any((n) => n.startsWith('Autoplay')), isTrue);
    });
  });

  group('shuffle', () {
    test('toggling shuffle updates the session', () async {
      await engine.playSongs(testSongs(3));
      await settle();
      await engine.toggleShuffle();
      await settle();
      expect(engine.state.shuffle, isTrue);
      expect(server.updates.last.shuffle, isTrue);
    });

    test('a rejected change is rolled back', () async {
      await engine.playSongs(testSongs(3));
      await settle();
      server.failNext = const ApiException(
        kind: ApiErrorKind.server,
        message: 'Try again',
      );
      await engine.setShuffle(true);
      await settle();
      expect(engine.state.shuffle, isFalse);
      expect(notices.last, 'Try again');
    });

    test('shuffle play starts the session shuffled', () async {
      await engine.playSongs(testSongs(3), shuffle: true);
      await settle();
      expect(engine.state.shuffle, isTrue);
    });
  });

  group('queue editing', () {
    setUp(() async {
      await engine.playSongs(testSongs(3));
      await settle();
    });

    test('add to queue appends', () async {
      await engine.addToQueue([testSong('extra')]);
      await settle();
      expect(engine.state.queue, ['song-0', 'song-1', 'song-2', 'extra']);
      expect(server.session('session-1').queue.last, 'extra');
      expect(notices.last, 'Added to queue');
      // Editing the queue does not interrupt playback.
      expect(audio.loads, hasLength(1));
      expect(engine.state.playing, isTrue);
    });

    test('play next inserts after the current song', () async {
      await engine.playNext([testSong('next')]);
      await settle();
      expect(engine.state.queue, ['song-0', 'next', 'song-1', 'song-2']);
    });

    test('remove keeps the current song', () async {
      await engine.removeFromQueue(0);
      await settle();
      expect(notices.last, "The song that's playing can't be removed");
      await engine.removeFromQueue(2);
      await settle();
      expect(engine.state.queue, ['song-0', 'song-1']);
    });

    test('move tracks the current index', () async {
      await engine.moveInQueue(0, 2);
      await settle();
      expect(engine.state.queue, ['song-1', 'song-2', 'song-0']);
      expect(engine.state.currentIndex, 2);
      expect(engine.state.currentSeokey, 'song-0');
    });

    test('clear leaves only the current song', () async {
      await engine.clearQueue();
      await settle();
      expect(engine.state.queue, ['song-0']);
      expect(engine.state.hasNext, isFalse);
    });

    test('a failed edit restores the previous queue', () async {
      server.failNext = const ApiException(
        kind: ApiErrorKind.network,
        message: 'No connection',
      );
      await engine.addToQueue([testSong('extra')]);
      await settle();
      expect(engine.state.queue, ['song-0', 'song-1', 'song-2']);
      expect(engine.state.busy, isFalse);
    });

    test('jump to a queue entry plays it', () async {
      await engine.jumpTo(2);
      await settle();
      expect(engine.state.currentSeokey, 'song-2');
      expect(audio.loads.last, contains('song-2'));
    });
  });

  group('recovery', () {
    test(
      'an expired link is refreshed and resumed at the same position',
      () async {
        await engine.playSongs(testSongs(2));
        await settle();
        audio.position = const Duration(seconds: 42);
        audio.fail(AudioFailure.expired);
        await settle();
        expect(server.calls, contains('refresh'));
        expect(audio.loads, hasLength(2));
        expect(audio.loads.last, isNot(audio.loads.first));
        expect(audio.loadPositions.last, const Duration(seconds: 42));
        expect(engine.state.playing, isTrue);
      },
    );

    test('gives up after two attempts and reports the error', () async {
      await engine.playSongs(testSongs(1));
      await settle();
      audio.loadErrors.addAll(const [
        AudioBackendError(AudioFailure.network),
        AudioBackendError(AudioFailure.network),
      ]);
      audio.fail(AudioFailure.network);
      await settle();
      expect(engine.state.status, PlayerStatus.error);
      expect(engine.state.errorMessage, contains('network problem'));
      final error = server.events.lastWhere(
        (e) => e.event == PlaybackEventType.error,
      );
      expect(error.errorCode, 'network');
    });

    test(
      'a browser autoplay block waits for the user, keeping the song',
      () async {
        final notices = <String>[];
        final sub = engine.notices.listen(notices.add);
        addTearDown(sub.cancel);
        await engine.playSongs(testSongs(1));
        await settle();
        audio.fail(AudioFailure.blocked);
        await settle();
        expect(engine.state.playing, isFalse);
        expect(engine.state.status, PlayerStatus.ready);
        expect(notices.single, contains('Press play'));
        expect(server.calls.where((c) => c == 'refresh'), isEmpty);
        expect(
          server.events.where((e) => e.event == PlaybackEventType.error),
          isEmpty,
        );

        await engine.togglePlayPause();
        await settle();
        expect(engine.state.playing, isTrue);
        expect(audio.loads, hasLength(1));
      },
    );

    test('unsupported formats are not retried', () async {
      audio.loadErrors.add(
        const AudioBackendError(AudioFailure.unsupportedFormat),
      );
      await engine.playSongs(testSongs(1));
      await settle();
      expect(server.calls.where((c) => c == 'refresh'), isEmpty);
      expect(engine.state.status, PlayerStatus.error);
    });

    test('reconnecting retries a song that failed on the network', () async {
      await engine.playSongs(testSongs(1));
      await settle();
      audio.loadErrors.addAll(const [
        AudioBackendError(AudioFailure.network),
        AudioBackendError(AudioFailure.network),
      ]);
      audio.fail(AudioFailure.network);
      await settle();
      expect(engine.state.status, PlayerStatus.error);

      await engine.onConnectivityRestored();
      await settle();
      expect(engine.state.status, isNot(PlayerStatus.error));
      expect(engine.state.playing, isTrue);
    });
  });

  group('restore and reset', () {
    test('restore shows the last session paused and loads on play', () async {
      final songs = testSongs(2);
      catalog.rememberSongs(songs);
      // A cached session (offline restore) has no signed source.
      server.latestView = PlaybackSessionView(
        session: PlaybackSessionDto(
          id: 'restored',
          songSeokey: 'song-1',
          state: PlaybackState.paused,
          progressSeconds: 30,
          queue: const ['song-0', 'song-1'],
          queueIndex: 1,
          startedAt: server.now,
          updatedAt: server.now,
        ),
        currentSong: songs[1],
        playback: const PlaybackResolution(
          availability: PlaybackAvailability(available: true),
        ),
      );
      await engine.restore();
      await settle();
      expect(engine.state.sessionId, 'restored');
      expect(engine.state.currentSeokey, 'song-1');
      expect(engine.state.playing, isFalse);
      expect(audio.loads, isEmpty);
      expect(engine.position, const Duration(seconds: 30));

      await engine.play();
      await settle();
      expect(server.calls, contains('refresh'));
      expect(audio.loads.single, contains('song-1'));
      expect(audio.loadPositions.single, const Duration(seconds: 30));
      expect(engine.state.playing, isTrue);
    });

    test('reset forgets the session and ignores late responses', () async {
      server.startGate = Completer<void>();
      final pending = engine.playSongs(testSongs(1));
      await pumpEventQueue();
      await engine.reset();
      server.startGate!.complete();
      await pending;
      await settle();
      expect(engine.state.sessionId, isNull);
      expect(engine.state.hasTrack, isFalse);
      expect(audio.loads, isEmpty);
    });
  });

  test('remote commands from the media session reach the engine', () async {
    await engine.playSongs(testSongs(2));
    await settle();
    await media.handler!.pause();
    await settle();
    expect(engine.state.playing, isFalse);
    await media.handler!.next();
    await settle();
    expect(engine.state.currentSeokey, 'song-1');
  });

  test('volume and speed are clamped and saved', () async {
    await engine.setVolume(1.7);
    await engine.setSpeed(0.1);
    expect(audio.volume, 1.0);
    expect(audio.speed, 0.5);
    expect(prefs.speed, 0.5);
    expect(engine.state.speed, 0.5);
  });
}
