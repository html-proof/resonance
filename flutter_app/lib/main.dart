import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/auth/google_identity.dart';
import 'core/config/firebase_config.dart';
import 'core/providers.dart';
import 'core/storage/local_cache.dart';
import 'core/storage/preferences.dart';
import 'features/player/application/player_providers.dart';
import 'features/player/audio/just_audio_backend.dart';
import 'features/player/audio/media_session.dart';

/// Initializes Firebase where this build has a configuration. Returns
/// whether Google sign-in can be offered.
Future<bool> _initFirebase() async {
  if (!FirebaseConfig.supportsAuth) return false;
  final options = FirebaseConfig.currentPlatform;
  if (kIsWeb && options == null) {
    debugPrint(
      '[firebase] no web options; pass FIREBASE_API_KEY and FIREBASE_APP_ID '
      'with --dart-define to enable Google sign-in',
    );
    return false;
  }
  try {
    // Android (google-services.json) and iOS (GoogleService-Info.plist)
    // read native config files when no options are given.
    await Firebase.initializeApp(options: options);
  } on Object catch (error) {
    debugPrint('[firebase] not configured for this platform: $error');
    return false;
  }

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    // Debug crashes stay on the console; profile and release builds report.
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );
    // Framework errors (build, layout, paint) and uncaught async errors.
    // Both handlers still print to the console in debug builds.
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }
  return true;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseReady = await _initFirebase();

  final preferences = await AppPreferences.load();

  LocalCache cache;
  try {
    cache = await HiveLocalCache.open();
  } on Object catch (error) {
    // Private browsing or a locked store: run with an in-memory cache.
    debugPrint('[cache] persistent cache unavailable: $error');
    cache = MemoryLocalCache();
  }

  // Audio focus, interruptions (calls, other apps) and ducking.
  await JustAudioBackend.configureSession();
  final audio = JustAudioBackend();

  // Media notification, lock screen and media buttons. Falls back to a
  // no-op bridge where the platform has no implementation.
  final media = await ResonanceAudioHandler.start();

  if (kDebugMode) debugPrint('[app] media session: ${media.runtimeType}');

  runApp(
    ProviderScope(
      // Errors are shown with a retry button; providers do not retry on
      // their own.
      retry: (_, _) => null,
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        localCacheProvider.overrideWithValue(cache),
        audioBackendProvider.overrideWithValue(audio),
        mediaSessionProvider.overrideWithValue(media),
        if (firebaseReady)
          googleIdentityProvider.overrideWithValue(
            FirebaseGoogleIdentity(
              clientId: FirebaseConfig.googleClientId,
              serverClientId: FirebaseConfig.googleServerClientId,
            ),
          ),
      ],
      child: const ResonanceApp(),
    ),
  );
}
