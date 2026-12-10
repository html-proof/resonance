import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/entities/library.dart';

enum AuthStatus { unknown, signedOut, signedIn }

@immutable
class AuthState {
  const AuthState._(this.status, this.user, {this.expired = false});

  const AuthState.unknown() : this._(AuthStatus.unknown, null);
  const AuthState.signedOut({bool expired = false})
    : this._(AuthStatus.signedOut, null, expired: expired);
  const AuthState.signedIn(User user) : this._(AuthStatus.signedIn, user);

  final AuthStatus status;
  final User? user;

  /// Signed out because the session could not be refreshed.
  final bool expired;

  bool get isSignedIn => status == AuthStatus.signedIn;

  /// Signed in but the first-run onboarding is not finished or skipped.
  bool get needsOnboarding =>
      isSignedIn && !(user?.onboardingCompleted ?? true);
}

/// Owns the signed-in state. Restores the session at startup and reacts to
/// refresh failures from the network layer.
class AuthController extends Notifier<AuthState> {
  StreamSubscription<void>? _expired;

  @override
  AuthState build() {
    final repo = ref.watch(authRepositoryProvider);
    _expired = repo.sessionExpired.listen((_) {
      state = const AuthState.signedOut(expired: true);
    });
    ref.onDispose(() => _expired?.cancel());
    Future.microtask(_restore);
    return const AuthState.unknown();
  }

  Future<void> _restore() async {
    try {
      final user = await ref.read(authRepositoryProvider).restore();
      state = user == null
          ? const AuthState.signedOut()
          : AuthState.signedIn(user);
    } on Object {
      // Offline with nothing cached: ask the user to sign in.
      state = const AuthState.signedOut();
    }
  }

  /// Google sign-in. New accounts go to onboarding, returning ones to
  /// Home (the router decides from [User.onboardingCompleted]). Returns
  /// `false` when the user closed the account picker.
  ///
  /// Throws [GoogleSignInFailure] or [ApiException].
  Future<bool> signInWithGoogle() async {
    final google = ref.read(googleIdentityProvider);
    final idToken = await google.signIn();
    if (idToken == null) return false;
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .signInWithGoogle(idToken);
      state = AuthState.signedIn(result.user);
      return true;
    } on Object {
      // The server refused (disabled account, outage): do not leave a
      // Firebase session behind that the app does not use.
      await google.signOut();
      rethrow;
    }
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    await ref.read(googleIdentityProvider).signOut();
    state = const AuthState.signedOut();
  }

  /// Deletes the account after the user signs in with Google again.
  /// Returns `false` when they backed out of the account picker.
  Future<bool> deleteAccount() async {
    final google = ref.read(googleIdentityProvider);
    final idToken = await google.reauthenticate();
    if (idToken == null) return false;
    await ref.read(authRepositoryProvider).deleteAccount(idToken);
    await google.signOut();
    state = const AuthState.signedOut();
    return true;
  }

  /// Onboarding was finished or skipped; the router moves on to Home.
  void completeOnboarding() {
    final user = state.user;
    if (user == null || user.onboardingCompleted) return;
    state = AuthState.signedIn(user.copyWith(onboardingCompleted: true));
  }

  /// Replaces the user after a profile edit.
  void updateUser(User user) {
    if (state.isSignedIn) state = AuthState.signedIn(user);
  }

  Future<void> refreshUser() async {
    final user = await ref.read(authRepositoryProvider).me();
    updateUser(user);
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

final currentUserProvider = Provider<User?>(
  (ref) => ref.watch(authControllerProvider).user,
);
