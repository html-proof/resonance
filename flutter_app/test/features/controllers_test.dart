import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/errors/app_exception.dart';
import 'package:resonance/core/providers.dart';
import 'package:resonance/domain/entities/library.dart';
import 'package:resonance/domain/entities/music.dart';
import 'package:resonance/domain/entities/personalization.dart';
import 'package:resonance/domain/entities/playback.dart';
import 'package:resonance/core/auth/google_identity.dart';
import 'package:resonance/features/auth/auth_controller.dart';
import 'package:resonance/features/home/home_providers.dart';
import 'package:resonance/features/library/library_controllers.dart';
import 'package:resonance/features/onboarding/onboarding_controller.dart';
import 'package:resonance/features/settings/settings_controller.dart';

import '../support/backend.dart';
import '../support/fakes.dart';

void main() {
  late FakeBackend backend;
  late FakeGoogleIdentity google;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    google = FakeGoogleIdentity();
    container = ProviderContainer(
      overrides: await backend.overrides(google: google),
      retry: (_, _) => null,
    );
    await container.read(authControllerProvider.notifier).signInWithGoogle();
  });

  tearDown(() => container.dispose());

  Song song(String seokey) => backend.catalog.songs[seokey]!;

  group('favourites', () {
    test('toggle is optimistic and synced', () async {
      final notifier = container.read(favoritesProvider.notifier);
      await container.read(favoritesProvider.future);

      final pending = notifier.toggle(song('kesariya'));
      // Visible before the server answers.
      expect(container.read(isFavoriteProvider('kesariya')), isTrue);
      expect(await pending, isTrue);
      expect(backend.favorites.single.songSeokey, 'kesariya');

      expect(await notifier.toggle(song('kesariya')), isFalse);
      expect(container.read(isFavoriteProvider('kesariya')), isFalse);
      expect(backend.favorites, isEmpty);
    });

    test('a failed toggle rolls back', () async {
      final notifier = container.read(favoritesProvider.notifier);
      await container.read(favoritesProvider.future);
      backend.failures['POST /library/favorites'] = apiError(
        502,
        'provider_unavailable',
        'Down',
      );
      await expectLater(
        notifier.toggle(song('kesariya')),
        throwsA(isA<ApiException>()),
      );
      expect(container.read(isFavoriteProvider('kesariya')), isFalse);
    });
  });

  group('playlists', () {
    Future<String> createWithTracks(List<String> keys) async {
      final playlists = container.read(playlistsProvider.notifier);
      await container.read(playlistsProvider.future);
      final created = await playlists.create(name: 'Evening');
      await playlists.addSongs(created.id, [for (final k in keys) song(k)]);
      return created.id;
    }

    test('create and add songs updates the list', () async {
      final id = await createWithTracks(['tum-hi-ho', 'kesariya']);
      final list = container.read(playlistsProvider).value!;
      expect(list.single.id, id);
      expect(list.single.trackCount, 2);
    });

    test('removing a track rolls back when the server refuses', () async {
      final id = await createWithTracks(['tum-hi-ho', 'kesariya', 'perfect']);
      final sub = container.listen(playlistDetailProvider(id), (_, _) {});
      addTearDown(sub.close);
      await container.read(playlistDetailProvider(id).future);
      final detail = container.read(playlistDetailProvider(id).notifier);

      backend.failures['DELETE /playlists/$id/tracks/kesariya'] = apiError(
        403,
        'forbidden',
        'Not your playlist',
      );
      final attempt = detail.removeTrack('kesariya');
      expect(
        container.read(playlistDetailProvider(id)).value!.tracks.length,
        2,
      );
      await expectLater(attempt, throwsA(isA<ApiException>()));
      expect(
        container
            .read(playlistDetailProvider(id))
            .value!
            .tracks
            .map((t) => t.songSeokey),
        ['tum-hi-ho', 'kesariya', 'perfect'],
      );

      await detail.removeTrack('kesariya');
      expect(
        container
            .read(playlistDetailProvider(id))
            .value!
            .tracks
            .map((t) => t.songSeokey),
        ['tum-hi-ho', 'perfect'],
      );
      expect(container.read(playlistsProvider).value!.single.trackCount, 2);
    });

    test('moving a track keeps the server order, or rolls back', () async {
      final id = await createWithTracks(['tum-hi-ho', 'kesariya', 'perfect']);
      final sub = container.listen(playlistDetailProvider(id), (_, _) {});
      addTearDown(sub.close);
      await container.read(playlistDetailProvider(id).future);
      final detail = container.read(playlistDetailProvider(id).notifier);
      List<String> order() => [
        for (final t
            in container.read(playlistDetailProvider(id)).value!.tracks)
          t.songSeokey,
      ];

      await detail.moveTrack(2, 0);
      expect(order(), ['perfect', 'tum-hi-ho', 'kesariya']);
      expect(backend.playlists[id]!.tracks.map((t) => t.songSeokey), order());

      backend.failures['PUT /playlists/$id/tracks/reorder'] = apiError(
        422,
        'validation_error',
        'Invalid position',
      );
      await expectLater(detail.moveTrack(0, 1), throwsA(isA<ApiException>()));
      expect(order(), ['perfect', 'tum-hi-ho', 'kesariya']);
    });

    test('delete removes the playlist', () async {
      final id = await createWithTracks(['perfect']);
      await container.read(playlistsProvider.notifier).delete(id);
      expect(container.read(playlistsProvider).value, isEmpty);
      expect(backend.playlists, isEmpty);
    });
  });

  group('settings', () {
    test('account settings save optimistically and roll back', () async {
      final notifier = container.read(accountSettingsProvider.notifier);
      await container.read(accountSettingsProvider.future);

      await notifier.save(const UserSettings(audioQuality: Quality.high));
      expect(backend.settings.audioQuality, Quality.high);

      backend.failures['PUT /users/me/settings'] = apiError(
        422,
        'validation_error',
        'Invalid input',
      );
      await expectLater(
        notifier.save(const UserSettings(autoplay: false)),
        throwsA(isA<ApiException>()),
      );
      final current = container.read(accountSettingsProvider).value!;
      expect(current.audioQuality, Quality.high);
      expect(current.autoplay, isTrue);
    });

    test('local settings persist in preferences', () async {
      final notifier = container.read(localSettingsProvider.notifier);
      await notifier.setThemeMode(ThemeMode.light);
      await notifier.setAccent(const Color(0xFF34D399));
      final prefs = container.read(preferencesProvider);
      expect(prefs.themeMode, ThemeMode.light);
      expect(prefs.accentColor, 0xFF34D399);
      expect(container.read(localSettingsProvider).themeMode, ThemeMode.light);
    });
  });

  test('signing out clears signed-in state and library data', () async {
    await container.read(favoritesProvider.notifier).toggle(song('perfect'));
    await container.read(authControllerProvider.notifier).logout();
    expect(container.read(authControllerProvider).status, AuthStatus.signedOut);
    expect(await container.read(favoritesProvider.future), isEmpty);
    expect(backend.accessToken, isNull);
  });

  test('an expired session signs the user out with a notice', () async {
    backend
      ..accessToken = 'revoked'
      ..refreshToken = 'revoked';
    final done = Completer<void>();
    container.listen(authControllerProvider, (_, next) {
      if (next.status == AuthStatus.signedOut && !done.isCompleted) {
        done.complete();
      }
    });
    await expectLater(
      container.read(authControllerProvider.notifier).refreshUser(),
      throwsA(isA<ApiException>()),
    );
    await done.future.timeout(const Duration(seconds: 2));
    expect(container.read(authControllerProvider).expired, isTrue);
  });

  group('Google sign-in', () {
    Future<void> signOut() =>
        container.read(authControllerProvider.notifier).logout();

    test('a returning listener goes straight home', () {
      final auth = container.read(authControllerProvider);
      expect(auth.isSignedIn, isTrue);
      expect(auth.needsOnboarding, isFalse);
      expect(google.signedIn, isTrue);
    });

    test('a new Google account is sent to onboarding', () async {
      await signOut();
      expect(google.signedIn, isFalse, reason: 'logout signs out of Google');
      google.uid = 'brand-new';
      expect(
        await container
            .read(authControllerProvider.notifier)
            .signInWithGoogle(),
        isTrue,
      );
      final auth = container.read(authControllerProvider);
      expect(auth.needsOnboarding, isTrue);
      expect(auth.user!.id, 'user-brand-new');
    });

    test('closing the account picker changes nothing', () async {
      await signOut();
      google.cancel = true;
      expect(
        await container
            .read(authControllerProvider.notifier)
            .signInWithGoogle(),
        isFalse,
      );
      expect(
        container.read(authControllerProvider).status,
        AuthStatus.signedOut,
      );
      expect(backend.http.count('POST', '/auth/google'), 1);
    });

    test('a refused sign-in does not leave a Firebase session', () async {
      await signOut();
      backend.failures['POST /auth/google'] = apiError(
        403,
        'forbidden',
        'This account has been disabled',
      );
      backend.http.on('POST', '/auth/google', (req) {
        final forced = backend.failures.remove('POST /auth/google');
        return forced!;
      });
      await expectLater(
        container.read(authControllerProvider.notifier).signInWithGoogle(),
        throwsA(isA<ApiException>()),
      );
      expect(google.signedIn, isFalse);
      expect(container.read(authControllerProvider).isSignedIn, isFalse);
    });

    test('Google errors reach the user', () async {
      await signOut();
      google.failure = const GoogleSignInFailure('No connection.');
      await expectLater(
        container.read(authControllerProvider.notifier).signInWithGoogle(),
        throwsA(isA<GoogleSignInFailure>()),
      );
    });

    test('deleting the account re-authenticates, then signs out', () async {
      expect(
        await container.read(authControllerProvider.notifier).deleteAccount(),
        isTrue,
      );
      expect(google.reauthentications, 1);
      expect(backend.accountUid, isNull);
      expect(
        container.read(authControllerProvider).status,
        AuthStatus.signedOut,
      );

      // Signing in again later creates a fresh, empty account.
      await container.read(authControllerProvider.notifier).signInWithGoogle();
      expect(container.read(authControllerProvider).needsOnboarding, isTrue);
    });

    test('backing out of re-authentication keeps the account', () async {
      google.cancel = true;
      expect(
        await container.read(authControllerProvider.notifier).deleteAccount(),
        isFalse,
      );
      expect(backend.accountUid, FakeGoogleIdentity.defaultUid);
      expect(container.read(authControllerProvider).isSignedIn, isTrue);
    });
  });

  group('onboarding', () {
    setUp(() async {
      await container.read(authControllerProvider.notifier).logout();
      google.uid = 'newcomer';
      await container.read(authControllerProvider.notifier).signInWithGoogle();
    });

    test('choices are saved and onboarding is not shown again', () async {
      final keep = container.listen(onboardingControllerProvider, (_, _) {});
      addTearDown(keep.close);
      final draft = container.read(onboardingControllerProvider.notifier)
        ..toggleLanguage('Tamil')
        ..toggleLanguage('Hindi')
        ..toggleGenre('lofi')
        ..toggleArtist(
          const OnboardingArtist(
            seokey: 'anirudh',
            name: 'Anirudh Ravichander',
          ),
        );
      await draft.save();
      expect(backend.preferences.languages, ['Tamil', 'Hindi']);
      expect(backend.preferences.genres, ['lofi']);
      expect(backend.preferences.favoriteArtists, ['anirudh']);
      expect(container.read(authControllerProvider).needsOnboarding, isFalse);
      expect(
        (await container.read(authRepositoryProvider).me()).onboardingCompleted,
        isTrue,
      );
    });

    test('skipping everything still completes onboarding', () async {
      final keep = container.listen(onboardingControllerProvider, (_, _) {});
      addTearDown(keep.close);
      await container.read(onboardingControllerProvider.notifier).save();
      expect(backend.preferences.onboardingCompleted, isTrue);
      expect(backend.preferences.languages, isEmpty);
      expect(container.read(authControllerProvider).needsOnboarding, isFalse);
    });

    test('a language picked twice is removed again', () {
      final keep = container.listen(onboardingControllerProvider, (_, _) {});
      addTearDown(keep.close);
      container.read(onboardingControllerProvider.notifier)
        ..toggleLanguage('Hindi')
        ..toggleLanguage('Tamil')
        ..toggleLanguage('Hindi');
      expect(container.read(onboardingControllerProvider).languages, ['Tamil']);
    });

    test('artists load a page at a time and search replaces them', () async {
      final keep = container.listen(artistBrowserProvider, (_, _) {});
      addTearDown(keep.close);
      final browser = container.read(artistBrowserProvider.notifier);
      await browser.load(['Hindi']);
      expect(container.read(artistBrowserProvider).artists, hasLength(4));
      expect(container.read(artistBrowserProvider).hasMore, isTrue);
      await browser.loadMore();
      expect(container.read(artistBrowserProvider).artists, hasLength(6));
      expect(container.read(artistBrowserProvider).hasMore, isFalse);
      await browser.load(['Hindi'], query: 'shreya');
      expect(container.read(artistBrowserProvider).artists.map((a) => a.name), [
        'Shreya Ghoshal',
      ]);
    });
  });

  group('personalised home', () {
    test(
      '"Not interested" hides a song at once and tells the server',
      () async {
        final home = await container.read(personalHomeProvider.future);
        final target = home!.sections.first.songs.first.song;
        final pending = container
            .read(personalHomeProvider.notifier)
            .notInterested(target);
        final shown = container.read(personalHomeProvider).value!;
        expect(
          shown.sections.expand((s) => s.songs).map((i) => i.song.seokey),
          isNot(contains(target.seokey)),
        );
        expect(
          shown.sections
              .expand((s) => s.mixes)
              .expand((m) => m.songs)
              .map((s) => s.seokey),
          isNot(contains(target.seokey)),
        );
        await pending;
        expect(backend.dislikes, {target.seokey});
      },
    );

    test('a failed "Not interested" puts the song back', () async {
      final home = await container.read(personalHomeProvider.future);
      final target = home!.sections.first.songs.first.song;
      backend.failures['POST /recommendations/feedback'] = apiError(
        500,
        'internal',
        'Oops',
      );
      await expectLater(
        container.read(personalHomeProvider.notifier).notInterested(target),
        throwsA(isA<ApiException>()),
      );
      expect(container.read(personalHomeProvider).value, home);
    });

    test('a new account sees no home until onboarding is done', () async {
      await container.read(authControllerProvider.notifier).logout();
      google.uid = 'newcomer-2';
      await container.read(authControllerProvider.notifier).signInWithGoogle();
      expect(await container.read(personalHomeProvider.future), isNull);
      expect(backend.http.count('GET', '/recommendations/home'), 0);
    });
  });
}
