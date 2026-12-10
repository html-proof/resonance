import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/errors/app_exception.dart';
import 'package:resonance/core/network/token_store.dart';
import 'package:resonance/core/providers.dart';
import 'package:resonance/core/storage/local_cache.dart';
import 'package:resonance/data/models/requests.dart';

import '../support/backend.dart';
import '../support/fakes.dart';

void main() {
  late FakeBackend backend;
  late MemoryTokenStore tokens;
  late MemoryLocalCache cache;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    tokens = MemoryTokenStore();
    cache = MemoryLocalCache();
    container = ProviderContainer(
      overrides: await backend.overrides(tokens: tokens, cache: cache),
      retry: (_, _) => null,
    );
  });

  tearDown(() => container.dispose());

  Future<void> signIn() => container
      .read(authRepositoryProvider)
      .signInWithGoogle(
        FakeGoogleIdentity.tokenFor(FakeGoogleIdentity.defaultUid),
      );

  group('auth', () {
    test(
      'Google sign-in stores the server session, never the ID token',
      () async {
        final idToken = FakeGoogleIdentity.tokenFor(
          FakeGoogleIdentity.defaultUid,
        );
        final result = await container
            .read(authRepositoryProvider)
            .signInWithGoogle(idToken);
        expect(result.user.username, 'listener');
        expect(result.isNewUser, isFalse);

        final stored = (await tokens.read())!;
        expect(stored.accessToken, backend.accessToken);
        expect(stored.refreshToken, backend.refreshToken);
        expect(stored.deviceId, 'device-1');
        expect(jsonEncode(stored.toJson()), isNot(contains(idToken)));

        final request = backend.http.requests.first;
        expect(request.path, '/auth/google');
        expect(request.json['id_token'], idToken);
        expect(request.json['platform'], 'android');
        expect(request.json['device_name'], 'Resonance for Android');
      },
    );

    test('the same Google account keeps the same Resonance account', () async {
      final repo = container.read(authRepositoryProvider);
      final first = await repo.signInWithGoogle(
        FakeGoogleIdentity.tokenFor('new-uid'),
      );
      expect(first.isNewUser, isTrue);
      expect(first.user.onboardingCompleted, isFalse);
      await repo.logout();
      final again = await repo.signInWithGoogle(
        FakeGoogleIdentity.tokenFor('new-uid'),
      );
      expect(again.isNewUser, isFalse);
      expect(again.user.id, first.user.id);
      expect(backend.accountsCreated, 1);
    });

    test('a rejected token is reported as unauthorized', () async {
      await expectLater(
        container.read(authRepositoryProvider).signInWithGoogle('forged'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.unauthorized,
          ),
        ),
      );
      expect(await tokens.read(), isNull);
    });

    test('deleting the account forgets it everywhere', () async {
      await signIn();
      await cache.put(CacheBox.library, 'x', 1);
      await container
          .read(authRepositoryProvider)
          .deleteAccount(
            FakeGoogleIdentity.tokenFor(FakeGoogleIdentity.defaultUid),
          );
      expect(backend.accountUid, isNull);
      expect(await tokens.read(), isNull);
      expect(cache.read(CacheBox.library, 'x', (j) => j), isNull);
    });

    test('deleting needs a sign-in with the same Google account', () async {
      await signIn();
      await expectLater(
        container
            .read(authRepositoryProvider)
            .deleteAccount(FakeGoogleIdentity.tokenFor('someone-else')),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.forbidden,
          ),
        ),
      );
      expect(backend.accountUid, FakeGoogleIdentity.defaultUid);
      expect(await tokens.read(), isNotNull);
    });

    test('restore uses the cached user when offline', () async {
      await signIn();
      backend.http.offline = true;
      final user = await container.read(authRepositoryProvider).restore();
      expect(user?.email, backend.user.email);
    });

    test('restore signs out when the server rejects the session', () async {
      await signIn();
      backend
        ..accessToken = 'revoked'
        ..refreshToken = 'revoked';
      final user = await container.read(authRepositoryProvider).restore();
      expect(user, isNull);
      expect(await tokens.read(), isNull);
    });

    test(
      'logout clears local data even when the server is unreachable',
      () async {
        await signIn();
        await cache.put(CacheBox.catalog, 'x', 1);
        backend.http.offline = true;
        await container.read(authRepositoryProvider).logout();
        expect(await tokens.read(), isNull);
        expect(cache.read(CacheBox.catalog, 'x', (j) => j), isNull);
      },
    );
  });

  group('offline cache', () {
    test('favourites fall back to the cached copy offline', () async {
      await signIn();
      await container.read(libraryRepositoryProvider).addFavorite('kesariya');
      final online = await container
          .read(libraryRepositoryProvider)
          .allFavorites();
      expect(online.single.songSeokey, 'kesariya');

      backend.http.offline = true;
      final offline = await container
          .read(libraryRepositoryProvider)
          .allFavorites();
      expect(offline.single.songSeokey, 'kesariya');
      expect(offline.single.song?.title, 'Song KESARIYA');
    });

    test('other errors are not masked by stale data', () async {
      await signIn();
      final repo = container.read(playlistRepositoryProvider);
      await repo.playlists();
      backend.failures['GET /playlists'] = apiError(404, 'not_found', 'Gone');
      await expectLater(repo.playlists(), throwsA(isA<ApiException>()));
    });

    test(
      'catalogue songs seen in responses are known without a call',
      () async {
        await signIn();
        final catalog = container.read(catalogRepositoryProvider);
        await catalog.search('perfect');
        expect(catalog.knownSong('perfect')?.title, 'Song PERFECT');
      },
    );
  });

  group('personalisation', () {
    test('saving preferences completes onboarding', () async {
      await container
          .read(authRepositoryProvider)
          .signInWithGoogle(FakeGoogleIdentity.tokenFor('fresh'));
      final repo = container.read(personalizationRepositoryProvider);
      final saved = await repo.savePreferences(
        const UpdatePreferencesRequest(
          languages: ['Tamil', 'Hindi'],
          genres: ['lofi'],
          artistSeokeys: ['anirudh'],
          completeOnboarding: true,
        ),
      );
      expect(saved.languages, ['Tamil', 'Hindi']);
      expect(saved.favoriteArtists, ['anirudh']);
      expect(saved.onboardingCompleted, isTrue);
      final body = backend.http.requests.last.json;
      expect(body, {
        'languages': ['Tamil', 'Hindi'],
        'genres': ['lofi'],
        'artist_seokeys': ['anirudh'],
        'complete_onboarding': true,
      });
      expect(
        (await container.read(authRepositoryProvider).me()).onboardingCompleted,
        isTrue,
      );
    });

    test(
      'the home sends the local time zone and is kept for offline use',
      () async {
        await signIn();
        final repo = container.read(personalizationRepositoryProvider);
        final home = await repo.home();
        expect(home.sections.first.id, 'made-for-you');
        final request = backend.http.requests.last;
        expect(request.query['utc_offset_minutes'], isNotNull);
        expect(
          container.read(catalogRepositoryProvider).knownSong('tum-hi-ho'),
          isNotNull,
        );

        backend.http.offline = true;
        final offline = await repo.home();
        expect(
          offline.sections.first.songs,
          hasLength(home.sections.first.songs.length),
        );
      },
    );

    test('onboarding artists page through the catalogue', () async {
      await signIn();
      final repo = container.read(personalizationRepositoryProvider);
      final first = await repo.onboardingArtists(languages: ['Hindi']);
      expect(first.artists, hasLength(4));
      expect(first.hasMore, isTrue);
      final second = await repo.onboardingArtists(
        languages: ['Hindi'],
        page: 2,
      );
      expect(second.hasMore, isFalse);
      expect(backend.http.requests.last.query['languages'], 'Hindi');
      final search = await repo.onboardingArtists(query: '  dua ');
      expect(search.artists.single.name, 'Dua Lipa');
      expect(backend.http.requests.last.query['q'], 'dua');
    });
  });

  group('playlists', () {
    test('adding many songs is sent in batches of 50', () async {
      await signIn();
      final repo = container.read(playlistRepositoryProvider);
      final playlist = await repo.create(
        const CreatePlaylistRequest(name: 'Mix'),
      );
      final keys = [for (var i = 0; i < 120; i++) 'track-$i'];
      final result = await repo.addTracks(playlist.id, keys);
      expect(result.added, hasLength(120));
      expect(result.trackCount, 120);
      expect(backend.http.count('POST', '/playlists/:id/tracks'), 3);
    });

    test('moving a track returns the server order', () async {
      await signIn();
      final repo = container.read(playlistRepositoryProvider);
      final playlist = await repo.create(
        const CreatePlaylistRequest(name: 'Mix'),
      );
      await repo.addTracks(playlist.id, ['tum-hi-ho', 'kesariya', 'perfect']);
      final order = await repo.moveTrack(playlist.id, 0, 2);
      expect(order, ['kesariya', 'perfect', 'tum-hi-ho']);
      final detail = await repo.detail(playlist.id);
      expect(detail.tracks.map((t) => t.songSeokey), order);
    });
  });
}
