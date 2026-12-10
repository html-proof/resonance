import 'dart:async';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import 'token_store.dart';

/// Header the backend checks for cookie-authenticated refresh/logout.
const csrfHeader = 'X-CSRF-Token';

/// Outcome of a refresh attempt.
enum RefreshOutcome { refreshed, sessionExpired, failed }

/// Holds the current tokens and rotates them.
///
/// The backend rotates refresh tokens and revokes the whole session when an
/// already-rotated token is presented again. Refreshes are therefore
/// single-flight: concurrent callers share one in-flight request, and a
/// caller whose access token was already replaced just retries.
class SessionManager {
  SessionManager({
    required TokenStore store,
    required AppConfig config,
    Dio? refreshClient,
    DateTime Function()? clock,
  }) : _store = store,
       _config = config,
       _clock = clock ?? DateTime.now,
       _refreshDio = refreshClient ?? defaultClient(config);

  /// A Dio without interceptors for `/auth/refresh` (refreshing must not
  /// pass through the interceptor that waits for refreshes).
  static Dio defaultClient(AppConfig config) => Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      contentType: Headers.jsonContentType,
      extra: {'withCredentials': config.usesCookieSession},
    ),
  );

  final TokenStore _store;
  final AppConfig _config;
  final Dio _refreshDio;
  final DateTime Function() _clock;

  StoredTokens? _tokens;
  Future<RefreshOutcome>? _inFlight;
  final _expired = StreamController<void>.broadcast();

  /// Emits when the session can no longer be refreshed.
  Stream<void> get onSessionExpired => _expired.stream;

  StoredTokens? get tokens => _tokens;
  String? get accessToken => _tokens?.accessToken;
  bool get hasSession => _tokens != null;

  Future<StoredTokens?> load() async => _tokens = await _store.read();

  Future<void> save({
    required String accessToken,
    required int expiresIn,
    String? refreshToken,
    String? csrfToken,
    String? deviceId,
  }) async {
    final next = StoredTokens(
      accessToken: accessToken,
      accessExpiresAt: _clock().add(Duration(seconds: expiresIn)),
      refreshToken: refreshToken ?? _tokens?.refreshToken,
      csrfToken: csrfToken ?? _tokens?.csrfToken,
      deviceId: deviceId ?? _tokens?.deviceId,
    );
    _tokens = next;
    await _store.write(next);
  }

  Future<void> clear() async {
    _tokens = null;
    await _store.clear();
  }

  /// Refreshes when the access token is about to expire.
  Future<void> ensureFresh() async {
    final tokens = _tokens;
    if (tokens == null || !tokens.canRefresh) return;
    if (tokens.isAccessExpired(_clock())) await refresh();
  }

  /// Rotates the tokens. [failedAccessToken] is the token a request was
  /// rejected with; if it has already been replaced, no refresh is needed.
  Future<RefreshOutcome> refresh({String? failedAccessToken}) {
    final current = _tokens;
    if (current == null) return Future.value(RefreshOutcome.sessionExpired);
    if (failedAccessToken != null && failedAccessToken != current.accessToken) {
      return Future.value(RefreshOutcome.refreshed);
    }
    return _inFlight ??= _doRefresh(current)
        .whenComplete(() => _inFlight = null);
  }

  Future<RefreshOutcome> _doRefresh(StoredTokens current) async {
    if (!current.canRefresh) {
      await _expire();
      return RefreshOutcome.sessionExpired;
    }
    try {
      final cookieMode = current.refreshToken == null;
      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: cookieMode
            ? <String, dynamic>{}
            : {'refresh_token': current.refreshToken},
        options: Options(
          headers: {if (cookieMode) csrfHeader: current.csrfToken},
          extra: {'withCredentials': _config.usesCookieSession},
        ),
      );
      final data = (response.data!['data'] as Map).cast<String, dynamic>();
      await save(
        accessToken: data['access_token'] as String,
        expiresIn: (data['expires_in'] as num).toInt(),
        refreshToken: data['refresh_token'] as String?,
        csrfToken: data['csrf_token'] as String?,
      );
      return RefreshOutcome.refreshed;
    } on DioException catch (error) {
      final api = ApiException.fromDio(error);
      if (api.kind == ApiErrorKind.unauthorized ||
          api.kind == ApiErrorKind.forbidden) {
        await _expire();
        return RefreshOutcome.sessionExpired;
      }
      return RefreshOutcome.failed;
    }
  }

  Future<void> _expire() async {
    await clear();
    _expired.add(null);
  }

  void dispose() {
    _expired.close();
    _refreshDio.close();
  }
}
