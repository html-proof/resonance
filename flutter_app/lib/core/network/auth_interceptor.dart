import 'package:dio/dio.dart';

import 'session_manager.dart';

/// Set on requests that must not carry or refresh credentials
/// (login, register, refresh).
const skipAuthKey = 'skipAuth';
const _retriedKey = 'authRetried';

/// Attaches the bearer token and transparently recovers from expired access
/// tokens.
///
/// It is a [QueuedInterceptor] so 401 handling is serialized; together with
/// [SessionManager]'s single-flight refresh this guarantees one refresh per
/// expiry even when many requests fail at once.
///
/// Retries go through [_retryDio], a client without this interceptor: the
/// error queue is strictly sequential, so retrying through the intercepted
/// client would deadlock whenever the retry itself failed.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._session, this._retryDio);

  final SessionManager _session;
  final Dio _retryDio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] == true) return handler.next(options);
    await _session.ensureFresh();
    final token = _session.accessToken;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final unauthorized = err.response?.statusCode == 401;
    if (!unauthorized ||
        options.extra[skipAuthKey] == true ||
        options.extra[_retriedKey] == true ||
        !_session.hasSession) {
      return handler.next(err);
    }

    final sent = (options.headers['Authorization'] as String?)?.replaceFirst(
      'Bearer ',
      '',
    );
    final outcome = await _session.refresh(failedAccessToken: sent);
    if (outcome != RefreshOutcome.refreshed) return handler.next(err);

    try {
      final retry = options.copyWith(
        headers: {
          ...options.headers,
          'Authorization': 'Bearer ${_session.accessToken}',
        },
        extra: {...options.extra, _retriedKey: true},
      );
      final response = await _retryDio.fetch<dynamic>(retry);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
