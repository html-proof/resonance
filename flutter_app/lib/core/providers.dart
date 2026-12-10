// Composition root: every service is exposed as a Riverpod provider so
// tests can override any layer.

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/remote_api.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/catalog_repository_impl.dart';
import '../data/repositories/library_repository_impl.dart';
import '../data/repositories/personalization_repository_impl.dart';
import '../data/repositories/playback_repository_impl.dart';
import '../domain/repositories/repositories.dart';
import 'auth/google_identity.dart';
import 'config/app_config.dart';
import 'network/api_client.dart';
import 'network/session_manager.dart';
import 'network/token_store.dart';
import 'storage/local_cache.dart';
import 'storage/preferences.dart';

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

/// Overridden in `main()` once SharedPreferences has loaded.
final preferencesProvider = Provider<AppPreferences>(
  (ref) => throw UnimplementedError('preferencesProvider must be overridden'),
);

/// Overridden in `main()` once Hive has opened.
final localCacheProvider = Provider<LocalCache>((ref) => MemoryLocalCache());

final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

/// Google sign-in through Firebase. `main()` overrides it when Firebase is
/// configured for the platform; tests override it with a fake.
final googleIdentityProvider = Provider<GoogleIdentity>(
  (ref) => const UnavailableGoogleIdentity(),
);

/// Transport for every API call. `null` uses Dio's platform adapter; tests
/// override it with an in-memory server.
final httpAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

final sessionManagerProvider = Provider<SessionManager>((ref) {
  final config = ref.watch(appConfigProvider);
  final adapter = ref.watch(httpAdapterProvider);
  final manager = SessionManager(
    store: ref.watch(tokenStoreProvider),
    config: config,
    refreshClient: adapter == null
        ? null
        : (SessionManager.defaultClient(config)..httpClientAdapter = adapter),
  );
  ref.onDispose(manager.dispose);
  return manager;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(
    config: ref.watch(appConfigProvider),
    session: ref.watch(sessionManagerProvider),
    adapter: ref.watch(httpAdapterProvider),
  );
  ref.onDispose(client.close);
  return client;
});

final authApiProvider = Provider(
  (ref) => AuthApi(ref.watch(apiClientProvider)),
);
final userApiProvider = Provider(
  (ref) => UserApi(ref.watch(apiClientProvider)),
);
final musicApiProvider = Provider(
  (ref) => MusicApi(ref.watch(apiClientProvider)),
);
final playlistApiProvider = Provider(
  (ref) => PlaylistApi(ref.watch(apiClientProvider)),
);
final libraryApiProvider = Provider(
  (ref) => LibraryApi(ref.watch(apiClientProvider)),
);
final playbackApiProvider = Provider(
  (ref) => PlaybackApi(ref.watch(apiClientProvider)),
);
final personalizationApiProvider = Provider(
  (ref) => PersonalizationApi(ref.watch(apiClientProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    api: ref.watch(authApiProvider),
    users: ref.watch(userApiProvider),
    session: ref.watch(sessionManagerProvider),
    cache: ref.watch(localCacheProvider),
    config: ref.watch(appConfigProvider),
  ),
);

final personalizationRepositoryProvider = Provider<PersonalizationRepository>(
  (ref) => PersonalizationRepositoryImpl(
    ref.watch(personalizationApiProvider),
    ref.watch(userApiProvider),
    ref.watch(localCacheProvider),
    ref.watch(catalogRepositoryProvider),
  ),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepositoryImpl(
    ref.watch(userApiProvider),
    ref.watch(localCacheProvider),
  ),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepositoryImpl(
    ref.watch(musicApiProvider),
    ref.watch(localCacheProvider),
  ),
);

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => LibraryRepositoryImpl(
    ref.watch(libraryApiProvider),
    ref.watch(localCacheProvider),
    ref.watch(catalogRepositoryProvider),
  ),
);

final playlistRepositoryProvider = Provider<PlaylistRepository>(
  (ref) => PlaylistRepositoryImpl(
    ref.watch(playlistApiProvider),
    ref.watch(localCacheProvider),
    ref.watch(catalogRepositoryProvider),
  ),
);

final playbackRepositoryProvider = Provider<PlaybackRepository>(
  (ref) => PlaybackRepositoryImpl(
    ref.watch(playbackApiProvider),
    ref.watch(localCacheProvider),
    ref.watch(catalogRepositoryProvider),
  ),
);

/// Network types the device is currently connected through.
final connectivityProvider = StreamProvider<List<ConnectivityResult>>((
  ref,
) async* {
  final connectivity = Connectivity();
  try {
    yield await connectivity.checkConnectivity();
  } on Object {
    yield const [ConnectivityResult.other];
  }
  yield* connectivity.onConnectivityChanged;
});

/// `false` only when the OS reports no network at all. A connected network
/// can still fail to reach the API; requests handle that separately.
final isOnlineProvider = Provider<bool>((ref) {
  final results = ref.watch(connectivityProvider).value;
  if (results == null) return true;
  return results.any((r) => r != ConnectivityResult.none);
});

final isOnCellularProvider = Provider<bool>((ref) {
  final results = ref.watch(connectivityProvider).value ?? const [];
  return results.contains(ConnectivityResult.mobile) &&
      !results.contains(ConnectivityResult.wifi) &&
      !results.contains(ConnectivityResult.ethernet);
});
