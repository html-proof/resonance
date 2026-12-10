// Contract smoke test against a running Resonance API. Skipped unless the
// API URL is given:
//
//   flutter test test/live --dart-define=RESONANCE_LIVE_API=http://127.0.0.1:8080/api/v1
//
// Sign-in needs a Firebase ID token from Google sign-in for the backend's
// Firebase project (for example from the Firebase Auth emulator, or
// `await FirebaseAuth.instance.currentUser!.getIdToken()` in a debug build):
//
//   --dart-define=RESONANCE_LIVE_ID_TOKEN=<token>
//
// It signs in, exercises the endpoints the app uses through the app's own
// repositories and parsers, and deletes what it created except the account.

@Tags(['live'])
library;

import 'package:dio/dio.dart' show Options;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/config/app_config.dart';
import 'package:resonance/core/errors/app_exception.dart';
import 'package:resonance/core/network/session_manager.dart';
import 'package:resonance/core/network/token_store.dart';
import 'package:resonance/core/providers.dart';
import 'package:resonance/core/storage/local_cache.dart';
import 'package:resonance/data/models/requests.dart';
import 'package:resonance/domain/entities/library.dart';
import 'package:resonance/domain/entities/music.dart';
import 'package:resonance/domain/entities/playback.dart';

const _api = String.fromEnvironment('RESONANCE_LIVE_API');
const _idToken = String.fromEnvironment('RESONANCE_LIVE_ID_TOKEN');

void main() {
  final skip = (_api.isEmpty || _idToken.isEmpty)
      ? 'Set --dart-define=RESONANCE_LIVE_API=<base url> and '
            'RESONANCE_LIVE_ID_TOKEN=<Firebase ID token> to run'
      : null;

  late ProviderContainer container;
  late MemoryTokenStore tokens;
  final stamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
  late Song song;
  late Song other;

  setUpAll(() {
    if (skip != null) return;
    tokens = MemoryTokenStore();
    container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(apiBaseUrl: _api, platform: ClientPlatform.android),
        ),
        tokenStoreProvider.overrideWithValue(tokens),
        localCacheProvider.overrideWithValue(MemoryLocalCache()),
      ],
      retry: (_, _) => null,
    );
  });

  tearDownAll(() {
    if (skip == null) container.dispose();
  });

  group('live API', skip: skip, () {
    test('Google sign-in, me and token refresh', () async {
      final auth = container.read(authRepositoryProvider);
      final result = await auth.signInWithGoogle(_idToken);
      final user = result.user;
      expect((await auth.me()).id, user.id);

      final before = (await tokens.read())!;
      expect(before.refreshToken, isNotNull);
      final outcome = await container.read(sessionManagerProvider).refresh();
      expect(outcome, RefreshOutcome.refreshed);
      final after = (await tokens.read())!;
      expect(after.refreshToken, isNot(before.refreshToken));
      expect((await auth.me()).id, user.id);
    });

    test('signing in again keeps the same account', () async {
      final auth = container.read(authRepositoryProvider);
      final first = (await auth.me()).id;
      final again = await auth.signInWithGoogle(_idToken);
      expect(again.isNewUser, isFalse);
      expect(again.user.id, first);
    });

    test('preferences and the personalised home', () async {
      final repo = container.read(personalizationRepositoryProvider);
      expect(await repo.languages(), isNotEmpty);
      expect(await repo.genres(), isNotEmpty);
      final prefs = await repo.preferences();
      final home = await repo.home();
      expect(home.languages, isNotEmpty);
      expect(prefs.languages, isA<List<String>>());
    });

    test('settings round-trip', () async {
      final users = container.read(userRepositoryProvider);
      final current = await users.settings();
      final saved = await users.saveSettings(
        current.copyWith(autoplay: !current.autoplay, crossfadeSeconds: 3),
      );
      expect(saved.autoplay, !current.autoplay);
      expect(saved.crossfadeSeconds, 3);
      expect(await users.devices(), isNotEmpty);
    });

    test('catalogue: search, song, album, artist, home', () async {
      final catalog = container.read(catalogRepositoryProvider);
      final results = await catalog.search('arijit singh', limit: 10);
      expect(results.songs, isNotEmpty);
      song = results.songs.first;
      other = results.songs.firstWhere(
        (s) => s.seokey != song.seokey,
        orElse: () => results.songs.first,
      );

      final detail = await catalog.song(song.seokey);
      expect(detail.song.seokey, song.seokey);
      // Only qualities the server reports.
      expect(detail.playback.qualities.every(Quality.values.contains), isTrue);

      if (song.album != null) {
        final album = await catalog.album(song.album!.seokey);
        expect(album.seokey, song.album!.seokey);
      }
      if (song.artists.isNotEmpty) {
        final artist = await catalog.artist(
          song.artists.first.seokey,
          limit: 5,
        );
        expect(artist.seokey, song.artists.first.seokey);
      }

      final home = await catalog.home(language: 'English');
      expect(home.language, isNotEmpty);
    });

    test('favourites', () async {
      final library = container.read(libraryRepositoryProvider);
      expect(await library.addFavorite(song.seokey), isTrue);
      expect(await library.addFavorite(song.seokey), isFalse);
      final all = await library.allFavorites();
      expect(all.map((f) => f.songSeokey), contains(song.seokey));
      await library.removeFavorite(song.seokey);
      expect(
        (await library.allFavorites()).map((f) => f.songSeokey),
        isNot(contains(song.seokey)),
      );
    });

    test('playlists: create, add, reorder, update, delete', () async {
      final repo = container.read(playlistRepositoryProvider);
      final created = await repo.create(
        CreatePlaylistRequest(name: 'Smoke $stamp', description: 'test'),
      );
      expect(created.isOwner, isTrue);
      expect(created.isPublic, isFalse);

      final keys = {song.seokey, other.seokey}.toList();
      final added = await repo.addTracks(created.id, keys);
      expect(added.added, keys);
      final again = await repo.addTracks(created.id, [song.seokey]);
      expect(again.skippedDuplicates, [song.seokey]);

      if (keys.length == 2) {
        final order = await repo.moveTrack(created.id, 1, 0);
        expect(order, keys.reversed.toList());
      }
      final detail = await repo.detail(created.id);
      expect(detail.tracks, hasLength(keys.length));

      final updated = await repo.update(
        created.id,
        const UpdatePlaylistRequest(isPublic: true),
      );
      expect(updated.isPublic, isTrue);

      await repo.removeTrack(created.id, song.seokey);
      await repo.delete(created.id);
      await expectLater(
        repo.detail(created.id),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.notFound,
          ),
        ),
      );
    });

    test('playback session lifecycle', () async {
      final playback = container.read(playbackRepositoryProvider);
      final view = await playback.start(
        CreatePlaybackSessionRequest(
          songSeokey: song.seokey,
          queue: {song.seokey, other.seokey}.toList(),
          queueIndex: 0,
          context: const PlaybackContext(
            kind: ContextType.search,
            id: 'arijit',
          ),
        ),
      );
      expect(view.session.songSeokey, song.seokey);
      // A source is present only when the server's playback mode allows it.
      if (view.playback.source == null) {
        expect(view.playback.availability.available, isFalse);
      }

      final shuffled = await playback.update(
        view.session.id,
        const UpdatePlaybackSessionRequest(
          shuffle: true,
          repeatMode: RepeatMode.all,
        ),
      );
      expect(shuffled.session.shuffle, isTrue);
      expect(shuffled.session.repeatMode, RepeatMode.all);

      await playback.progress(
        PlaybackProgressRequest(
          sessionId: view.session.id,
          positionSeconds: 12,
          state: PlaybackState.paused,
        ),
      );
      final latest = await playback.latest();
      expect(latest?.session.id, view.session.id);
      expect(latest?.session.progressSeconds, 12);

      await playback.end(view.session.id);
    });

    test('history and recently played parse', () async {
      final library = container.read(libraryRepositoryProvider);
      await library.history();
      await library.recentlyPlayed(limit: 10);
      await library.followedArtists();
    });

    test('logout revokes the refresh token', () async {
      final refresh = (await tokens.read())!.refreshToken;
      await container.read(authRepositoryProvider).logout();
      expect(await tokens.read(), isNull);
      final config = container.read(appConfigProvider);
      final dio = SessionManager.defaultClient(config);
      final response = await dio.post<dynamic>(
        '/auth/refresh',
        data: {'refresh_token': refresh},
        options: Options(validateStatus: (_) => true),
      );
      expect(response.statusCode, 401);
    });
  });
}
