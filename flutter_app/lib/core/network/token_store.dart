import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Credentials kept between launches. Passwords are never stored.
class StoredTokens {
  const StoredTokens({
    required this.accessToken,
    required this.accessExpiresAt,
    this.refreshToken,
    this.csrfToken,
    this.deviceId,
  });

  factory StoredTokens.fromJson(Map<String, dynamic> json) => StoredTokens(
    accessToken: json['access_token'] as String,
    accessExpiresAt: DateTime.parse(json['access_expires_at'] as String),
    refreshToken: json['refresh_token'] as String?,
    csrfToken: json['csrf_token'] as String?,
    deviceId: json['device_id'] as String?,
  );

  final String accessToken;
  final DateTime accessExpiresAt;

  /// Mobile clients only; browsers hold it in an HttpOnly cookie.
  final String? refreshToken;

  /// Browser clients only (double-submit CSRF token).
  final String? csrfToken;
  final String? deviceId;

  /// Whether a refresh can be attempted.
  bool get canRefresh => refreshToken != null || csrfToken != null;

  bool isAccessExpired(
    DateTime now, {
    Duration skew = const Duration(seconds: 30),
  }) => !now.add(skew).isBefore(accessExpiresAt);

  StoredTokens copyWith({
    String? accessToken,
    DateTime? accessExpiresAt,
    String? refreshToken,
    String? csrfToken,
    String? deviceId,
  }) => StoredTokens(
    accessToken: accessToken ?? this.accessToken,
    accessExpiresAt: accessExpiresAt ?? this.accessExpiresAt,
    refreshToken: refreshToken ?? this.refreshToken,
    csrfToken: csrfToken ?? this.csrfToken,
    deviceId: deviceId ?? this.deviceId,
  );

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'access_expires_at': accessExpiresAt.toUtc().toIso8601String(),
    'refresh_token': ?refreshToken,
    'csrf_token': ?csrfToken,
    'device_id': ?deviceId,
  };
}

/// Persistence for [StoredTokens].
abstract interface class TokenStore {
  Future<StoredTokens?> read();
  Future<void> write(StoredTokens tokens);
  Future<void> clear();
}

/// Keychain (iOS) / encrypted storage (Android) / WebCrypto-backed storage
/// (web) via flutter_secure_storage.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'resonance.session.v1';
  final FlutterSecureStorage _storage;

  @override
  Future<StoredTokens?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      return StoredTokens.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // Corrupt or undecryptable (e.g. restored from a backup): start over.
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(StoredTokens tokens) =>
      _storage.write(key: _key, value: jsonEncode(tokens.toJson()));

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } on Object {
      // Nothing to clear.
    }
  }
}

/// In-memory store for tests.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._tokens]);

  StoredTokens? _tokens;

  @override
  Future<StoredTokens?> read() async => _tokens;

  @override
  Future<void> write(StoredTokens tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}
