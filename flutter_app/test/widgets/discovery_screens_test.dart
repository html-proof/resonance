// Language lists come from the server (`GET /discovery/languages`), never
// from the app: a language the server adds shows up without an app release.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/features/discovery/discovery_models.dart';

import '../flows/app_flows.dart';
import '../support/fakes.dart';

const _malayalam = DiscoveryLanguage(
  id: 'Malayalam',
  slug: 'malayalam',
  name: 'Malayalam',
  nativeName: 'മലയാളം',
  availableTracks: 30,
  availableArtists: 8,
);

Finder _chip(String label) => find.widgetWithText(ChoiceChip, label);

/// Scrolls the screen's main (vertical) list until [finder] is built and
/// visible; lists below the fold are built lazily.
Future<void> _scrollTo(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );

void main() {
  testWidgets('home language chips follow the server, new languages included', (
    tester,
  ) async {
    final app = AppHarness(tester);
    app.backend.discoveryLanguages = [
      ...app.backend.discoveryLanguages,
      _malayalam,
    ];
    await app.launch();
    await app.signIn();

    await _scrollTo(tester, _chip('Tamil'));
    // The chip row scrolls sideways; the new language is at its end.
    await tester.scrollUntilVisible(
      _chip('Malayalam'),
      100,
      scrollable: find
          .ancestor(of: _chip('Tamil'), matching: find.byType(Scrollable))
          .first,
    );
    expect(
      find.widgetWithText(ChoiceChip, 'Punjabi', skipOffstage: false),
      findsNothing,
      reason: 'not offered by the server',
    );

    await app.tap(_chip('Malayalam'));
    await app.settle(const Duration(seconds: 2));
    expect(
      app.backend.http.requests.any(
        (r) => r.path == '/music/home' && r.query['language'] == 'Malayalam',
      ),
      isTrue,
    );
    expect(tester.widget<ChoiceChip>(_chip('Malayalam')).selected, isTrue);
  });

  testWidgets('a failed language list can be retried from home', (
    tester,
  ) async {
    final app = AppHarness(tester);
    var failing = true;
    app.backend.http.on(
      'GET',
      '/discovery/languages',
      (_) => failing
          ? apiError(503, 'provider_unavailable', 'Catalogue unavailable')
          : ok([for (final l in app.backend.discoveryLanguages) l.toJson()]),
    );
    await app.launch();
    await app.signIn();

    await _scrollTo(tester, find.text("Couldn't load languages"));
    expect(_chip('Hindi'), findsNothing);

    failing = false;
    await app.tap(find.text('Retry'));
    await app.settle(const Duration(seconds: 2));
    expect(find.text("Couldn't load languages"), findsNothing);
    expect(_chip('Hindi'), findsOneWidget);
  });

  testWidgets('search browses the languages the server offers', (tester) async {
    final app = AppHarness(tester);
    app.backend.discoveryLanguages = [_malayalam];
    await app.launch();
    await app.signIn();
    await app.tap(find.text('Search').last);

    await _scrollTo(tester, find.text('Malayalam'));
    expect(find.text('Malayalam'), findsOneWidget);
    expect(find.text('മലയാളം'), findsOneWidget);
    expect(find.text('Tamil'), findsNothing);
  });

  testWidgets('the preferred language is chosen from the server list', (
    tester,
  ) async {
    final app = AppHarness(tester);
    app.backend.discoveryLanguages = [
      ...app.backend.discoveryLanguages,
      _malayalam,
    ];
    await app.launch();
    await app.signIn();
    await app.tap(find.byTooltip('Settings'));

    final dropdown = find.byType(DropdownButton<String>);
    await _scrollTo(tester, dropdown);
    await app.tap(dropdown);
    await app.tap(find.text('Malayalam').last);
    await app.settle(const Duration(seconds: 2));
    expect(app.backend.settings.preferredLanguage, 'Malayalam');
  });
}
