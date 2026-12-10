import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../core/network/session_manager.dart';
import '../../core/storage/local_cache.dart';
import '../../domain/entities/library.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/remote_api.dart';
import '../models/requests.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthApi api,
    required UserApi users,
    required SessionManager session,
    required LocalCache cache,
    required AppConfig config,
  }) : _api = api,
       _users = users,
       _session = session,
       _cache = cache,
       _config = config;

  final AuthApi _api;
  final UserApi _users;
  final SessionManager _session;
  final LocalCache _cache;
  final AppConfig _config;

  static const _userKey = 'current_user';

  @override
  Stream<void> get sessionExpired => _session.onSessionExpired;

  @override
  Future<User?> restore() async {
    final tokens = await _session.load();
    if (tokens == null) return null;
    try {
      return await me();
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.unauthorized) {
        await _signOutLocally();
        return null;
      }
      // Offline or server trouble: keep the session and show cached data.
      final cached = _cache.read(
        CacheBox.library,
        _userKey,
        (json) => User.fromJson((json! as Map).cast<String, dynamic>()),
      );
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<SignInResult> signInWithGoogle(String idToken) async {
    final session = await _api.google(
      GoogleSignInRequest(
        idToken: idToken,
        platform: _config.platform.name,
        deviceName: _config.deviceName,
      ),
    );
    final user = await _accept(session);
    return (user: user, isNewUser: session.isNewUser);
  }

  Future<User> _accept(AuthSession session) async {
    await _session.save(
      accessToken: session.accessToken,
      expiresIn: session.expiresIn,
      refreshToken: session.refreshToken,
      csrfToken: session.csrfToken,
      deviceId: session.deviceId,
    );
    await _cache.put(CacheBox.library, _userKey, session.user.toJson());
    return session.user;
  }

  @override
  Future<User> me() async {
    final user = await _api.me();
    await _cache.put(CacheBox.library, _userKey, user.toJson());
    return user;
  }

  @override
  Future<void> logout() async {
    final tokens = _session.tokens;
    try {
      if (tokens != null) {
        await _api.logout(
          refreshToken: tokens.refreshToken,
          csrfToken: tokens.csrfToken,
        );
      }
    } on ApiException {
      // Signing out locally must work offline too; the server session
      // expires on its own.
    } finally {
      await _signOutLocally();
    }
  }

  Future<void> _signOutLocally() async {
    await _session.clear();
    await _cache.clear();
  }

  @override
  Future<void> deleteAccount(String idToken) async {
    await _users.deleteAccount(idToken);
    // The server revoked every session; nothing is left to sign out of.
    await _signOutLocally();
  }
}

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._api, this._cache);

  final UserApi _api;
  final LocalCache _cache;

  static const _settingsKey = 'account_settings';

  @override
  Future<User> updateProfile(UpdateProfileRequest request) async {
    final user = await _api.updateProfile(request);
    await _cache.put(CacheBox.library, 'current_user', user.toJson());
    return user;
  }

  @override
  Future<UserSettings> settings() async {
    try {
      final settings = await _api.settings();
      await _cache.put(CacheBox.library, _settingsKey, settings.toJson());
      return settings;
    } on ApiException catch (error) {
      if (!error.isOffline) rethrow;
      return _cache.read(
            CacheBox.library,
            _settingsKey,
            (json) =>
                UserSettings.fromJson((json! as Map).cast<String, dynamic>()),
          ) ??
          const UserSettings();
    }
  }

  @override
  Future<UserSettings> saveSettings(UserSettings settings) async {
    final saved = await _api.putSettings(settings);
    await _cache.put(CacheBox.library, _settingsKey, saved.toJson());
    return saved;
  }

  @override
  Future<List<Device>> devices() => _api.devices();

  @override
  Future<void> removeDevice(String id) => _api.removeDevice(id);
}
