import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/library.dart';
import '../config/app_config.dart';
import '../errors/app_exception.dart';
import 'auth_interceptor.dart';
import 'session_manager.dart';

typedef JsonMap = Map<String, dynamic>;
typedef Parser<T> = T Function(Object? json);

/// Thin typed layer over Dio that unwraps the backend envelope
/// `{"success": true, "data": ..., "meta": ...}` and converts failures into
/// [ApiException]s.
///
/// Identical concurrent GET requests share one network call.
class ApiClient {
  ApiClient({
    required AppConfig config,
    required this.session,
    HttpClientAdapter? adapter,
  }) : dio = Dio(_options(config)) {
    final retryDio = Dio(_options(config));
    if (adapter != null) {
      dio.httpClientAdapter = adapter;
      retryDio.httpClientAdapter = adapter;
    }
    dio.interceptors.add(AuthInterceptor(session, retryDio));
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          responseHeader: false,
          requestBody: false,
          responseBody: false,
          logPrint: (line) => debugPrint('[api] $line'),
        ),
      );
    }
  }

  static BaseOptions _options(AppConfig config) => BaseOptions(
    baseUrl: config.apiBaseUrl,
    connectTimeout: config.connectTimeout,
    receiveTimeout: config.receiveTimeout,
    contentType: Headers.jsonContentType,
    responseType: ResponseType.json,
    // Browsers must send the HttpOnly refresh cookie (see AppConfig).
    extra: {'withCredentials': config.usesCookieSession},
  );

  final Dio dio;
  final SessionManager session;
  final Map<String, Future<Response<dynamic>>> _inFlight = {};

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? query,
    required Parser<T> parse,
  }) async {
    final response = await _dedupedGet(path, query);
    return parse(_data(response));
  }

  Future<Paged<T>> getPaged<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(JsonMap json) parseItem,
  }) async {
    final response = await _dedupedGet(path, query);
    final body = response.data as JsonMap;
    final items = (body['data'] as List)
        .map((e) => parseItem((e as Map).cast<String, dynamic>()))
        .toList(growable: false);
    final meta = body['meta'] is Map
        ? PageMeta.fromJson((body['meta'] as Map).cast<String, dynamic>())
        : PageMeta(
            page: 1,
            perPage: items.length,
            total: items.length,
            totalPages: 1,
          );
    return Paged(items, meta);
  }

  /// GET returning the data together with its pagination metadata.
  Future<(T, PageMeta)> getWithMeta<T>(
    String path, {
    Map<String, dynamic>? query,
    required Parser<T> parse,
  }) async {
    final response = await _dedupedGet(path, query);
    final body = response.data as JsonMap;
    return (
      parse(body['data']),
      PageMeta.fromJson((body['meta'] as Map).cast<String, dynamic>()),
    );
  }

  Future<T> post<T>(
    String path, {
    Object? body,
    required Parser<T> parse,
    bool skipAuth = false,
    Map<String, dynamic>? headers,
  }) async {
    final response = await _send(
      () => dio.post<dynamic>(
        path,
        data: body ?? const <String, dynamic>{},
        options: _opts(skipAuth: skipAuth, headers: headers),
      ),
    );
    return parse(_data(response));
  }

  Future<T> patch<T>(
    String path, {
    Object? body,
    required Parser<T> parse,
  }) async {
    final response = await _send(() => dio.patch<dynamic>(path, data: body));
    return parse(_data(response));
  }

  Future<T> put<T>(
    String path, {
    Object? body,
    required Parser<T> parse,
  }) async {
    final response = await _send(() => dio.put<dynamic>(path, data: body));
    return parse(_data(response));
  }

  /// DELETE; most endpoints answer 204 with no body.
  Future<void> delete(
    String path, {
    Map<String, dynamic>? query,
    Object? body,
  }) async {
    await _send(
      () => dio.delete<dynamic>(path, queryParameters: query, data: body),
    );
  }

  Options _opts({bool skipAuth = false, Map<String, dynamic>? headers}) =>
      Options(extra: {if (skipAuth) skipAuthKey: true}, headers: headers);

  Future<Response<dynamic>> _dedupedGet(
    String path,
    Map<String, dynamic>? query,
  ) {
    final cleaned = {
      for (final e in (query ?? const {}).entries)
        if (e.value != null) e.key: e.value,
    };
    final key =
        '$path?${Uri(queryParameters: cleaned.map((k, v) => MapEntry(k, '$v'))).query}';
    final existing = _inFlight[key];
    if (existing != null) return existing;
    // The block body matters: `whenComplete` waits for a returned future,
    // and `remove` would return this very future.
    final future = _send(() => dio.get<dynamic>(path, queryParameters: cleaned))
        .whenComplete(() {
          _inFlight.remove(key);
        });
    _inFlight[key] = future;
    return future;
  }

  Future<Response<dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static Object? _data(Response<dynamic> response) {
    final body = response.data;
    if (body is Map && body.containsKey('data')) return body['data'];
    return body;
  }

  void close() => dio.close(force: true);
}

/// Parses a JSON object with [fromJson].
Parser<T> objectParser<T>(T Function(JsonMap json) fromJson) =>
    (json) => fromJson((json! as Map).cast<String, dynamic>());

/// Parses a JSON array of objects with [fromJson].
Parser<List<T>> listParser<T>(T Function(JsonMap json) fromJson) =>
    (json) => (json! as List)
        .map((e) => fromJson((e as Map).cast<String, dynamic>()))
        .toList(growable: false);

void ignoreBody(Object? _) {}
