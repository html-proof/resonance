import '../../core/errors/app_exception.dart';
import '../../core/storage/local_cache.dart';

/// Network-first read with an offline fallback.
///
/// A successful response is written to [cache]; when the device is offline
/// (or the request times out) the last cached copy is returned instead.
/// Other errors (404, validation...) are never masked by stale data.
Future<T> networkFirst<T>({
  required LocalCache cache,
  required CacheBox box,
  required String key,
  required Future<T> Function() fetch,
  required Object? Function(T value) toJson,
  required T Function(Object? json) fromJson,
}) async {
  try {
    final value = await fetch();
    await cache.put(box, key, toJson(value));
    return value;
  } on ApiException catch (error) {
    if (error.isOffline || error.kind == ApiErrorKind.provider) {
      final cached = cache.read(box, key, fromJson);
      if (cached != null) return cached;
    }
    rethrow;
  }
}

List<Map<String, dynamic>> encodeList<T>(
  List<T> items,
  Map<String, dynamic> Function(T) toJson,
) => items.map(toJson).toList(growable: false);

List<T> decodeList<T>(
  Object? json,
  T Function(Map<String, dynamic>) fromJson,
) => (json! as List)
    .map((e) => fromJson((e as Map).cast<String, dynamic>()))
    .toList(growable: false);
