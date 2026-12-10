import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../flows/app_flows.dart';
import '../support/fakes.dart';

void main() {
  testWidgets('a disabled account is told why it cannot sign in', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.launch();
    app.backend.http.on(
      'POST',
      '/auth/google',
      (_) => apiError(403, 'forbidden', 'This account has been disabled'),
    );
    await app.tap(find.text('Continue with Google'));
    expect(find.text('This account has been disabled'), findsOneWidget);
    expect(app.google.signedIn, isFalse);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('closing the Google account picker shows no error', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.launch();
    app.google.cancel = true;
    await app.tap(find.text('Continue with Google'));
    expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
    expect(app.backend.http.count('POST', '/auth/google'), 0);
  });

  testWidgets('music preferences can be edited later', (tester) async {
    final app = AppHarness(tester);
    await app.launch();
    await app.signIn();
    await app.tap(find.byTooltip('Profile'));
    await app.tap(find.text('Music preferences'));
    // Saved choices are preselected: Hindi is the first language.
    expect(find.text('1 selected'), findsOneWidget);
    await app.tap(find.text('English'));
    await app.tap(find.text('Next'));
    await app.tap(find.text('Next'));
    await app.tap(find.text('Save'));
    await app.settle(const Duration(seconds: 2));
    expect(app.backend.preferences.languages, ['Hindi', 'English']);
    expect(
      find.text('Saved. Your home will reflect your choices.'),
      findsOneWidget,
    );
  });

  testWidgets('song details list only server-reported qualities, no download', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.launch();
    await app.signIn();
    await app.search('perfect');
    await app.tap(find.byTooltip('More options').first);
    await app.tap(find.text('Song details'));

    expect(find.text('Available to stream'), findsOneWidget);
    expect(find.text('Qualities: Low, High'), findsOneWidget);
    expect(find.textContaining('Very high'), findsNothing);
    final download = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.download_for_offline_outlined),
        matching: find.byType(IconButton),
      ),
    );
    expect(download.onPressed, isNull);
  });

  testWidgets('the mini player stays hidden until something plays', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.launch();
    await app.signIn();
    expect(find.byTooltip('Next'), findsNothing);
    expect(find.byIcon(Icons.pause_rounded), findsNothing);
  });

  testWidgets('offline: cached favourites still show', (tester) async {
    final app = AppHarness(tester);
    await app.launch();
    await app.signIn();
    await app.search('kesariya');
    await app.tap(find.byTooltip('More options').first);
    await app.tap(find.text('Add to Liked songs'));
    expect(app.backend.favorites, hasLength(1));

    app.backend.http.offline = true;
    await app.tap(find.text('Library').last);
    await app.tap(find.text('Liked songs').first);
    expect(find.text('Song KESARIYA'), findsWidgets);
  });
}
