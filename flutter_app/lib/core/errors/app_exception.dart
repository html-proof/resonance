import 'package:dio/dio.dart';

import '../auth/google_identity.dart';

/// Categories of failures the UI distinguishes.
enum ApiErrorKind {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  conflict,
  rateLimited,

  /// The catalogue provider (GaanaPy) failed or is unavailable.
  provider,
  server,
  cancelled,
  unknown,
}

/// A failed API call, decoded from the backend's error envelope
/// `{"success": false, "error": {"code", "message", "details"}}`.
class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.code,
    this.details,
    this.retryAfter,
  });

  factory ApiException.fromDio(DioException error) {
    if (error.error is ApiException) return error.error! as ApiException;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          kind: ApiErrorKind.timeout,
          message: 'The server took too long to respond.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          kind: ApiErrorKind.network,
          message: "Can't reach Resonance. Check your connection.",
        );
      case DioExceptionType.cancel:
        return const ApiException(
          kind: ApiErrorKind.cancelled,
          message: 'Request cancelled.',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          kind: ApiErrorKind.network,
          message: 'The server certificate is not trusted.',
        );
      case DioExceptionType.badResponse:
        return ApiException.fromResponse(error.response);
      case DioExceptionType.unknown:
        if (error.response != null) {
          return ApiException.fromResponse(error.response);
        }
        return ApiException(
          kind: ApiErrorKind.network,
          message: "Can't reach Resonance. Check your connection.",
          details: {'cause': error.error?.toString() ?? error.message},
        );
    }
  }

  factory ApiException.fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    String? code;
    String? message;
    Map<String, dynamic>? details;
    final body = response?.data;
    if (body is Map && body['error'] is Map) {
      final err = (body['error'] as Map).cast<String, dynamic>();
      code = err['code'] as String?;
      message = err['message'] as String?;
      if (err['details'] is Map) {
        details = (err['details'] as Map).cast<String, dynamic>();
      }
    }
    Duration? retryAfter;
    final header = response?.headers.value('retry-after');
    final seconds =
        int.tryParse(header ?? '') ??
        (details?['retry_after_seconds'] as num?)?.toInt();
    if (seconds != null) retryAfter = Duration(seconds: seconds);

    final kind = _kindFor(status, code);
    return ApiException(
      kind: kind,
      message: message ?? _defaultMessage(kind),
      statusCode: status,
      code: code,
      details: details,
      retryAfter: retryAfter,
    );
  }

  final ApiErrorKind kind;
  final String message;
  final int? statusCode;

  /// Stable backend error code such as `validation_error`.
  final String? code;
  final Map<String, dynamic>? details;
  final Duration? retryAfter;

  bool get isOffline =>
      kind == ApiErrorKind.network || kind == ApiErrorKind.timeout;

  /// Per-field validation messages (`details` of `validation_error`).
  Map<String, String> get fieldErrors => {
    if (kind == ApiErrorKind.validation && details != null)
      for (final entry in details!.entries)
        if (entry.value is String) entry.key: entry.value as String,
  };

  static ApiErrorKind _kindFor(int? status, String? code) {
    switch (code) {
      case 'validation_error':
      case 'bad_request':
        return ApiErrorKind.validation;
      case 'unauthorized':
        return ApiErrorKind.unauthorized;
      case 'forbidden':
        return ApiErrorKind.forbidden;
      case 'not_found':
        return ApiErrorKind.notFound;
      case 'conflict':
        return ApiErrorKind.conflict;
      case 'rate_limited':
        return ApiErrorKind.rateLimited;
      case 'provider_unavailable':
      case 'provider_error':
        return ApiErrorKind.provider;
      case 'service_unavailable':
      case 'internal_error':
        return ApiErrorKind.server;
    }
    return switch (status) {
      400 || 422 => ApiErrorKind.validation,
      401 => ApiErrorKind.unauthorized,
      403 => ApiErrorKind.forbidden,
      404 => ApiErrorKind.notFound,
      409 => ApiErrorKind.conflict,
      429 => ApiErrorKind.rateLimited,
      502 || 503 => ApiErrorKind.provider,
      final s? when s >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.unknown,
    };
  }

  static String _defaultMessage(ApiErrorKind kind) => switch (kind) {
    ApiErrorKind.network => "Can't reach Resonance. Check your connection.",
    ApiErrorKind.timeout => 'The server took too long to respond.',
    ApiErrorKind.unauthorized => 'Please sign in again.',
    ApiErrorKind.forbidden => "You don't have access to this.",
    ApiErrorKind.notFound => "We couldn't find that.",
    ApiErrorKind.validation => 'Some details are not valid.',
    ApiErrorKind.conflict => 'That already exists.',
    ApiErrorKind.rateLimited => 'Too many requests. Try again shortly.',
    ApiErrorKind.provider => 'The music catalogue is temporarily unavailable.',
    ApiErrorKind.server => 'Something went wrong on our side.',
    ApiErrorKind.cancelled => 'Request cancelled.',
    ApiErrorKind.unknown => 'Something went wrong.',
  };

  @override
  String toString() => 'ApiException($kind, $statusCode, $code): $message';
}

/// User-facing message for any error.
String describeError(Object error) {
  if (error is ApiException) return error.message;
  if (error is GoogleSignInFailure) return error.message;
  if (error is DioException) return ApiException.fromDio(error).message;
  return 'Something went wrong.';
}
