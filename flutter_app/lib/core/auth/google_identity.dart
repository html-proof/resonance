// Google sign-in through Firebase Authentication.
//
// The app never trusts Google or Firebase on the device: it sends the
// Firebase ID token to the backend, which verifies it and issues its own
// session. The Firebase UID is the account's permanent identity.

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Google sign-in did not produce a token for a reason worth telling the
/// user. A closed account picker is not a failure: [GoogleIdentity.signIn]
/// returns `null` then.
class GoogleSignInFailure implements Exception {
  const GoogleSignInFailure(this.message, {this.misconfigured = false});

  final String message;

  /// The build or Firebase project is not set up for Google sign-in (for
  /// example a missing SHA-1 fingerprint or OAuth client).
  final bool misconfigured;

  @override
  String toString() => message;
}

abstract interface class GoogleIdentity {
  /// Whether this build can sign in with Google at all.
  bool get isAvailable;

  /// Shows the Google account picker and signs in to Firebase. Returns a
  /// fresh Firebase ID token, or `null` when the user backs out.
  Future<String?> signIn();

  /// Asks the user to sign in again with the same Google account and returns
  /// a fresh ID token, proving a recent sign-in (account deletion needs it).
  /// `null` when the user backs out.
  Future<String?> reauthenticate();

  /// Signs out of Firebase and forgets the chosen Google account, so the
  /// next sign-in shows the account picker.
  Future<void> signOut();
}

/// Used where Firebase is not configured (tests, desktop, a web build
/// without Firebase options).
class UnavailableGoogleIdentity implements GoogleIdentity {
  const UnavailableGoogleIdentity();

  static const _failure = GoogleSignInFailure(
    'Google sign-in is not set up for this build of Resonance.',
    misconfigured: true,
  );

  @override
  bool get isAvailable => false;

  @override
  Future<String?> signIn() => Future.error(_failure);

  @override
  Future<String?> reauthenticate() => Future.error(_failure);

  @override
  Future<void> signOut() async {}
}

class FirebaseGoogleIdentity implements GoogleIdentity {
  FirebaseGoogleIdentity({
    fb.FirebaseAuth? auth,
    GoogleSignIn? google,
    this.clientId,
    this.serverClientId,
  }) : _auth = auth ?? fb.FirebaseAuth.instance,
       _google = google ?? GoogleSignIn.instance;

  final fb.FirebaseAuth _auth;
  final GoogleSignIn _google;

  /// iOS OAuth client id, when GoogleService-Info.plist does not provide it.
  final String? clientId;

  /// Web OAuth client id that Google issues ID tokens for. On Android it is
  /// read from google-services.json (`default_web_client_id`) when null.
  final String? serverClientId;

  Future<void>? _initialized;

  @override
  bool get isAvailable => true;

  Future<void> _initialize() => _initialized ??= _google
      .initialize(clientId: clientId, serverClientId: serverClientId)
      .catchError((Object error) {
        _initialized = null;
        throw error;
      });

  fb.GoogleAuthProvider get _webProvider =>
      fb.GoogleAuthProvider()
        ..setCustomParameters(const {'prompt': 'select_account'});

  /// Google account picker on Android and iOS; `null` when cancelled.
  Future<fb.AuthCredential?> _pickAccount() async {
    await _initialize();
    final GoogleSignInAccount account;
    try {
      account = await _google.authenticate();
    } on GoogleSignInException catch (error) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          return null;
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          debugPrint('[auth] Google sign-in misconfigured: $error');
          throw const GoogleSignInFailure(
            'Google sign-in is not configured correctly for this app.',
            misconfigured: true,
          );
        case GoogleSignInExceptionCode.uiUnavailable:
          throw const GoogleSignInFailure(
            'Google sign-in could not be shown. Try again.',
          );
        case GoogleSignInExceptionCode.userMismatch:
        case GoogleSignInExceptionCode.unknownError:
          debugPrint('[auth] Google sign-in failed: $error');
          throw const GoogleSignInFailure(
            'Google sign-in failed. Check your connection and try again.',
          );
      }
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const GoogleSignInFailure(
        'Google did not return an ID token. The OAuth client is not set up.',
        misconfigured: true,
      );
    }
    return fb.GoogleAuthProvider.credential(idToken: idToken);
  }

  @override
  Future<String?> signIn() => _guard(() async {
    final fb.UserCredential result;
    if (kIsWeb) {
      result = await _auth.signInWithPopup(_webProvider);
    } else {
      final credential = await _pickAccount();
      if (credential == null) return null;
      result = await _auth.signInWithCredential(credential);
    }
    return result.user?.getIdToken(true);
  });

  @override
  Future<String?> reauthenticate() => _guard(() async {
    final user = _auth.currentUser;
    // The Firebase session can be gone (cleared app data, another device
    // signed out); a fresh sign-in proves the same thing, and the server
    // checks that the UID matches the account.
    if (user == null) return signIn();
    final fb.UserCredential result;
    if (kIsWeb) {
      result = await user.reauthenticateWithPopup(_webProvider);
    } else {
      final credential = await _pickAccount();
      if (credential == null) return null;
      result = await user.reauthenticateWithCredential(credential);
    }
    return result.user?.getIdToken(true);
  });

  @override
  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await _initialize();
        await _google.signOut();
      } on Object catch (error) {
        debugPrint('[auth] Google sign-out failed: $error');
      }
    }
    try {
      await _auth.signOut();
    } on Object catch (error) {
      debugPrint('[auth] Firebase sign-out failed: $error');
    }
  }

  Future<String?> _guard(Future<String?> Function() body) async {
    try {
      return await body();
    } on fb.FirebaseAuthException catch (error) {
      switch (error.code) {
        case 'popup-closed-by-user':
        case 'cancelled-popup-request':
        case 'web-context-canceled':
        case 'web-context-cancelled':
          return null;
        case 'network-request-failed':
          throw const GoogleSignInFailure(
            'No connection. Check your internet and try again.',
          );
        case 'user-disabled':
          throw const GoogleSignInFailure(
            'This Google account has been disabled.',
          );
        case 'user-mismatch':
          throw const GoogleSignInFailure(
            'Choose the Google account you signed in to Resonance with.',
          );
        case 'popup-blocked':
          throw const GoogleSignInFailure(
            'Your browser blocked the sign-in window. Allow pop-ups and try '
            'again.',
          );
        case 'operation-not-allowed':
        case 'unauthorized-domain':
        case 'invalid-api-key':
        case 'app-not-authorized':
          debugPrint('[auth] Firebase rejected the app: ${error.code}');
          throw const GoogleSignInFailure(
            'Google sign-in is not enabled for this app yet.',
            misconfigured: true,
          );
        default:
          debugPrint('[auth] Firebase sign-in failed: ${error.code}');
          throw GoogleSignInFailure(
            error.message ?? 'Google sign-in failed. Try again.',
          );
      }
    }
  }
}
