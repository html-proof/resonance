import 'dart:convert';
import 'dart:io' show Directory;

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:path_provider/path_provider.dart';

/// Logical cache areas.
enum CacheBox { catalog, library, player }

/// JSON metadata cache used for offline browsing.
///
/// Only metadata is stored (songs, albums, playlists, favourites...). Audio
/// is never cached: playback URLs are short-lived and only valid for the
/// signed session that requested them.
abstract interface class LocalCache {
  Future<void> put(CacheBox box, String key, Object? json);
  T? read<T>(CacheBox box, String key, T Function(Object? json) parse);
  Future<void> remove(CacheBox box, String key);
  Future<void> clear([CacheBox? box]);
}

/// Hive-backed implementation. Values are stored as JSON strings so no type
/// adapters are needed and schema changes cannot corrupt the boxes.
class HiveLocalCache implements LocalCache {
  HiveLocalCache._(this._boxes);

  final Map<CacheBox, Box<String>> _boxes;

  static Future<HiveLocalCache> open() async {
    // Web stores boxes in IndexedDB and needs no directory.
    if (!kIsWeb) {
      final support = await getApplicationSupportDirectory();
      final dir = Directory('${support.path}/resonance_cache');
      await dir.create(recursive: true);
      Hive.init(dir.path);
    }
    final boxes = <CacheBox, Box<String>>{};
    for (final box in CacheBox.values) {
      boxes[box] = await Hive.openBox<String>('cache_${box.name}');
    }
    return HiveLocalCache._(boxes);
  }

  @override
  Future<void> put(CacheBox box, String key, Object? json) => _boxes[box]!.put(
    key,
    jsonEncode({'v': json, 't': DateTime.now().toIso8601String()}),
  );

  @override
  T? read<T>(CacheBox box, String key, T Function(Object? json) parse) {
    final raw = _boxes[box]!.get(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return parse(decoded['v']);
    } on Object {
      // Stale schema: drop the entry.
      _boxes[box]!.delete(key);
      return null;
    }
  }

  @override
  Future<void> remove(CacheBox box, String key) => _boxes[box]!.delete(key);

  @override
  Future<void> clear([CacheBox? box]) async {
    if (box != null) {
      await _boxes[box]!.clear();
      return;
    }
    for (final b in _boxes.values) {
      await b.clear();
    }
  }
}

/// In-memory implementation (tests, or when Hive cannot be opened).
class MemoryLocalCache implements LocalCache {
  final Map<CacheBox, Map<String, String>> _data = {
    for (final box in CacheBox.values) box: <String, String>{},
  };

  @override
  Future<void> put(CacheBox box, String key, Object? json) async =>
      _data[box]![key] = jsonEncode(json);

  @override
  T? read<T>(CacheBox box, String key, T Function(Object? json) parse) {
    final raw = _data[box]![key];
    if (raw == null) return null;
    try {
      return parse(jsonDecode(raw));
    } on Object {
      return null;
    }
  }

  @override
  Future<void> remove(CacheBox box, String key) async =>
      _data[box]!.remove(key);

  @override
  Future<void> clear([CacheBox? box]) async {
    if (box != null) {
      _data[box]!.clear();
    } else {
      for (final m in _data.values) {
        m.clear();
      }
    }
  }
}
