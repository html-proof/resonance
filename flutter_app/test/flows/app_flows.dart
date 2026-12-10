// End-to-end user journeys through the real app: router, screens,
// controllers, repositories, Dio client and playback engine. Only the edges
// are replaced: the HTTP transport (an in-memory Resonance API), secure
// storage, the cache, connectivity and the audio player.
//
// Shared by `test/flows/app_flows_test.dart` (headless) and
// `integration_test/app_test.dart` (on a device or desktop).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/app.dart';
import 'package:resonance/core/auth/google_identity.dart';

import '../support/backend.dart';
import '../support/fakes.dart';

class AppHarness {
  AppHarness(this.tester);

  final WidgetTester tester;
  final backend = FakeBackend();
  final audio = FakeAudioBackend();
  final google = FakeGoogleIdentity();

  Future<void> launch({Size size = const Size(390, 844)}) async {
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final overrides = await backend.overrides(audio: audio, google: google);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        retry: (_, _) => null,
        child: const ResonanceApp(),
      ),
    );
    await settle();
  }

  /// Pumps frames for [duration]. `pumpAndSettle` cannot be used: skeletons
  /// and the now-playing bars animate forever.
  Future<void> settle([Duration duration = const Duration(seconds: 1)]) async {
    const step = Duration(milliseconds: 50);
    for (var t = Duration.zero; t < duration; t += step) {
      await tester.pump(step);
    }
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle();
  }

  Future<void> signIn() async {
    expect(find.text('Continue with Google'), findsOneWidget);
    await tap(find.text('Continue with Google'));
    await settle(const Duration(seconds: 2));
  }

  Future<void> search(String query) async {
    await tap(find.text('Search').last);
    await tester.enterText(find.byKey(const Key('search-field')), query);
    await settle(const Duration(seconds: 2));
  }
}

void defineAppFlows() {
  testWidgets('a returning listener signs in with Google and lands home', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.launch();
    // Only Google sign-in is offered.
    expect(find.text('Sign in'), findsNothing);
    expect(find.byType(TextField), findsNothing);

    // A failed attempt explains itself and can be retried.
    app.google.failure = const GoogleSignInFailure(
      'No connection. Check your internet and try again.',
    );
    await app.tap(find.text('Continue with Google'));
    expect(find.textContaining('No connection'), findsOneWidget);
    expect(app.backend.accessToken, isNull);

    await app.signIn();
    expect(find.text('Made for you'), findsOneWidget);
    expect(find.text('Song TUM-HI-HO'), findsWidgets);
    expect(app.backend.http.count('GET', '/recommendations/home'), 1);
    expect(find.text('Which languages do you listen to?'), findsNothing);
  });

  testWidgets('a new listener is onboarded once, then gets a personal home', (
    tester,
  ) async {
    final app = AppHarness(tester);
    app.backend.forgetAccount();
    await app.launch();
    await app.signIn();

    // Step 1: languages.
    expect(find.text('Which languages do you listen to?'), findsOneWidget);
    await app.tap(find.text('Tamil'));
    await app.tap(find.text('Hindi'));
    expect(find.text('2 selected'), findsOneWidget);
    await app.tap(find.text('Continue'));

    // Step 2: artists, from the catalogue, with search and "Discover more".
    expect(find.text('Choose artists you like'), findsOneWidget);
    expect(find.text('Arijit Singh'), findsOneWidget);
    await app.tap(find.text('Discover more'));
    expect(find.text('Dua Lipa'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'anirudh');
    await app.settle();
    await app.tap(find.text('Anirudh Ravichander'));
    expect(find.text('1 selected'), findsOneWidget);
    await app.tap(find.text('Continue'));

    // Step 3: genres, then done.
    expect(find.text('What moods and genres?'), findsOneWidget);
    await app.tap(find.text('Lo-fi'));
    await app.tap(find.text('Start listening'));
    await app.settle(const Duration(seconds: 2));

    expect(app.backend.preferences.languages, ['Tamil', 'Hindi']);
    expect(app.backend.preferences.favoriteArtists, ['anirudh']);
    expect(app.backend.preferences.genres, ['lofi']);
    expect(find.text('Made for you'), findsOneWidget);
    expect(find.text('Your favourite artists'), findsOneWidget);

    // Playing from a shelf tells the server it came from a recommendation.
    await app.tap(find.text('Song TUM-HI-HO').first);
    await app.settle(const Duration(seconds: 2));
    final start = app.backend.http.requests.lastWhere(
      (r) => r.method == 'POST' && r.path == '/playback/sessions',
    );
    expect(start.json['context'], {
      'type': 'recommendation',
      'id': 'made-for-you',
    });
  });

  testWidgets('onboarding can be skipped entirely', (tester) async {
    final app = AppHarness(tester);
    app.backend.forgetAccount();
    await app.launch();
    await app.signIn();
    await app.tap(find.text('Skip'));
    await app.tap(find.text('Skip'));
    await app.tap(find.text('Skip'));
    await app.settle(const Duration(seconds: 2));
    expect(app.backend.preferences.onboardingCompleted, isTrue);
    expect(find.text('Made for you'), findsOneWidget);
  });

  testWidgets('"Not interested" removes a recommendation', (tester) async {
    final app = AppHarness(tester);
    await app.launch();
    await app.signIn();
    // The song is on the "Made for you" shelf and in the mix; the browse
    // section further down shows it too.
    final before = find.text('Song TUM-HI-HO').evaluate().length;
    await tester.longPress(find.text('Song TUM-HI-HO').first);
    await app.settle();
    expect(find.text('Because you like Artist ARIJIT-SINGH'), findsOneWidget);
    await app.tap(find.text('Not interested'));
    expect(app.backend.dislikes, {'tum-hi-ho'});
    expect(
      find.text('Song TUM-HI-HO').evaluate().length,
      lessThan(before),
      reason: 'gone from the recommendations at once',
    );
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('deleting the account needs confirmation and Google', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.launch();
    await app.signIn();
    await app.tap(find.byTooltip('Profile'));
    await tester.scrollUntilVisible(
      find.text('Delete account'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await app.tap(find.text('Delete account'));
    final delete = find.widgetWithText(FilledButton, 'Delete');
    expect(tester.widget<FilledButton>(delete).onPressed, isNull);
    await app.tap(find.text('I understand this is permanent'));
    await app.tap(delete);
    await app.settle(const Duration(seconds: 2));

    expect(app.google.reauthentications, 1);
    expect(app.backend.accountUid, isNull);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('search, play, like, and add to a new playlist', (tester) async {
    final app = AppHarness(tester);
    await app.launch();
    await app.signIn();

    // Search ----------------------------------------------------------------
    await app.search('perfect');
    final searches = app.backend.http.requests.where(
      (r) => r.path == '/music/search',
    );
    expect(searches.last.query['q'], 'perfect');
    final result = find.text('Song PERFECT');
    expect(result, findsWidgets);

    // Play ------------------------------------------------------------------
    await app.tap(result.first);
    await app.settle(const Duration(seconds: 2));
    final start = app.backend.http.requests.lastWhere(
      (r) => r.method == 'POST' && r.path == '/playback/sessions',
    );
    expect(start.json['song_seokey'], 'perfect');
    expect(start.json['context'], {'type': 'search', 'id': 'perfect'});
    expect(app.audio.loads.last, contains('perfect'));
    expect(app.audio.snapshot.playing, isTrue);
    expect(app.backend.playback.eventNames(), contains('play'));
    // The mini player shows the song and a pause control.
    expect(find.byIcon(Icons.pause_rounded), findsWidgets);

    // Favourite from the mini player ------------------------------------------
    await app.tap(find.byTooltip('Add to Liked songs').first);
    expect(app.backend.favorites.map((f) => f.songSeokey), ['perfect']);
    expect(find.byTooltip('Remove from Liked songs'), findsWidgets);

    // Create a playlist and add the track ------------------------------------
    await app.tap(find.byTooltip('More options').first);
    await app.tap(find.text('Add to playlist'));
    await app.tap(find.text('New playlist').last);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Late night',
    );
    await app.tap(find.text('Create'));
    await app.settle(const Duration(seconds: 2));
    final playlist = app.backend.playlists.values.single;
    expect(playlist.name, 'Late night');
    expect(playlist.tracks.map((t) => t.songSeokey), ['perfect']);
    expect(find.text('Added to Late night'), findsOneWidget);

    // Library shows it; playback survives navigation --------------------------
    await app.tap(find.text('Library').last);
    await app.tap(find.text('Late night').first);
    expect(find.text('Song PERFECT'), findsWidgets);
    expect(app.audio.snapshot.playing, isTrue);
    expect(app.audio.loads, hasLength(1));
  });

  testWidgets('playback continues in the background and reports progress', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.launch();
    await app.signIn();
    await app.search('levitating');
    await app.tap(find.text('Song LEVITATING').first);
    await app.settle(const Duration(seconds: 2));
    expect(app.audio.snapshot.playing, isTrue);

    app.audio.position = const Duration(seconds: 42);
    final before = app.backend.http.count('POST', '/playback/progress');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await app.settle();

    // Going to the background does not pause the music, and the position is
    // saved so another device (or a restart) can resume from it.
    expect(app.audio.snapshot.playing, isTrue);
    expect(
      app.backend.http.count('POST', '/playback/progress'),
      greaterThan(before),
    );
    final report = app.backend.http.requests.lastWhere(
      (r) => r.path == '/playback/progress',
    );
    expect(report.json['position_seconds'], 42);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await app.settle();
    expect(app.audio.snapshot.playing, isTrue);
  });

  testWidgets('sign out returns to the welcome screen and stops playback', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.launch();
    await app.signIn();
    await app.search('kesariya');
    await app.tap(find.text('Song KESARIYA').first);
    await app.settle(const Duration(seconds: 2));
    expect(app.audio.snapshot.playing, isTrue);

    // Profile -> Sign out -> confirm.
    await app.tap(find.text('Home').last);
    await app.tap(find.byTooltip('Profile'));
    await app.tap(find.text('Sign out'));
    await app.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await app.settle(const Duration(seconds: 2));

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(app.google.signedIn, isFalse);
    expect(app.audio.snapshot.playing, isFalse);
    expect(app.backend.accessToken, isNull);
  });

  testWidgets('wide layout shows the sidebar and player bar', (tester) async {
    final app = AppHarness(tester);
    await app.launch(size: const Size(1280, 800));
    await app.signIn();
    expect(find.text('Liked songs'), findsWidgets);
    await app.search('blinding');
    await app.tap(find.text('Song BLINDING-LIGHTS').first);
    await app.settle(const Duration(seconds: 2));
    expect(find.byTooltip('Queue'), findsWidgets);
    expect(app.audio.snapshot.playing, isTrue);
  });
}
