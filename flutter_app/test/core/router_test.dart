import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/router/app_router.dart';
import 'package:resonance/features/auth/auth_controller.dart';

void main() {
  late ValueNotifier<String?> pending;

  setUp(() => pending = ValueNotifier(null));

  String? redirect(
    AuthStatus status,
    String location, [
    String? full,
    bool needsOnboarding = false,
  ]) => authRedirect(
    status: status,
    location: location,
    fullLocation: full ?? location,
    pending: pending,
    needsOnboarding: needsOnboarding,
  );

  test('waits on the splash screen while the session is restored', () {
    expect(redirect(AuthStatus.unknown, '/splash'), isNull);
    expect(redirect(AuthStatus.unknown, '/home'), '/splash');
  });

  test('signed-out users only reach the auth pages', () {
    expect(redirect(AuthStatus.signedOut, '/home'), '/welcome');
    expect(redirect(AuthStatus.signedOut, '/player'), '/welcome');
    expect(redirect(AuthStatus.signedOut, '/welcome'), isNull);
    expect(redirect(AuthStatus.signedOut, '/onboarding'), '/welcome');
  });

  test('signed-in users skip the auth pages', () {
    expect(redirect(AuthStatus.signedIn, '/welcome'), '/home');
    expect(redirect(AuthStatus.signedIn, '/splash'), '/home');
    expect(redirect(AuthStatus.signedIn, '/library/favorites'), isNull);
    expect(redirect(AuthStatus.signedIn, '/'), '/home');
  });

  test('a deep link opened at startup survives sign-in', () {
    expect(
      redirect(AuthStatus.unknown, '/home/album/x', '/home/album/x?ref=share'),
      '/splash',
    );
    expect(redirect(AuthStatus.signedOut, '/splash'), '/welcome');
    expect(
      redirect(AuthStatus.signedIn, '/welcome'),
      '/home/album/x?ref=share',
    );
    // Used once.
    expect(redirect(AuthStatus.signedIn, '/welcome'), '/home');
  });

  test('new accounts stay on onboarding until it is finished or skipped', () {
    expect(
      redirect(AuthStatus.signedIn, '/welcome', null, true),
      '/onboarding',
    );
    expect(redirect(AuthStatus.signedIn, '/home', null, true), '/onboarding');
    expect(redirect(AuthStatus.signedIn, '/onboarding', null, true), isNull);
    // Done: onboarding is never shown again.
    expect(redirect(AuthStatus.signedIn, '/onboarding'), '/home');
  });

  test('a deep link waits for onboarding to finish', () {
    expect(
      redirect(AuthStatus.unknown, '/home/song/s', '/home/song/s'),
      '/splash',
    );
    expect(redirect(AuthStatus.signedIn, '/splash', null, true), '/onboarding');
    expect(redirect(AuthStatus.signedIn, '/onboarding'), '/home/song/s');
  });

  test('signing out does not remember the page for the next sign-in', () {
    expect(redirect(AuthStatus.signedOut, '/settings'), '/welcome');
    expect(redirect(AuthStatus.signedIn, '/welcome'), '/home');
  });
}
