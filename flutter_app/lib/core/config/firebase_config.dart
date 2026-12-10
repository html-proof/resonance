import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase settings for the client. These are public client identifiers,
/// not secrets: Firebase Security Rules and the backend's token checks
/// protect data. Service-account credentials never ship in the app.
///
/// * Android reads `android/app/google-services.json` natively.
/// * iOS reads `ios/Runner/GoogleService-Info.plist` when it is added to the
///   Runner target, or takes the `FIREBASE_*` defines below.
/// * Web needs the defines, e.g.
///   `flutter run -d chrome --dart-define-from-file=firebase.web.json`.
///
/// `flutterfire configure` can generate the same values.
abstract final class FirebaseConfig {
  static const projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'music-app-a7a1c',
  );
  static const messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '715083988932',
  );
  static const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const authDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
    defaultValue: '$projectId.firebaseapp.com',
  );
  static const storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
    defaultValue: '$projectId.firebasestorage.app',
  );
  static const iosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
    defaultValue: 'com.resonance.app',
  );

  /// iOS OAuth client id (`CLIENT_ID` in GoogleService-Info.plist).
  static const iosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  /// Web OAuth client id the Google ID token is issued for. Optional on
  /// Android, where google-services.json provides it.
  static const serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static bool get _hasOptions => apiKey.isNotEmpty && appId.isNotEmpty;

  /// Explicit options for this platform, or `null` to use the native config
  /// file (Android, iOS with GoogleService-Info.plist).
  static FirebaseOptions? get currentPlatform {
    if (!_hasOptions) return null;
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        authDomain: authDomain,
        storageBucket: storageBucket,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        storageBucket: storageBucket,
        iosBundleId: iosBundleId,
        iosClientId: iosClientId.isEmpty ? null : iosClientId,
      );
    }
    return null;
  }

  /// Platforms with Firebase Authentication support in this app.
  static bool get supportsAuth =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  static String? get googleClientId => iosClientId.isEmpty ? null : iosClientId;

  static String? get googleServerClientId =>
      serverClientId.isEmpty ? null : serverClientId;
}
