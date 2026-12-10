import 'package:flutter/foundation.dart';

import '../../domain/entities/library.dart';

/// Build-time configuration.
///
/// The API base URL is set per environment with
/// `--dart-define=API_BASE_URL=https://api.example.com/api/v1`. Without it,
/// local development defaults are used: the Android emulator reaches the
/// host machine through `10.0.2.2`; web and iOS simulators use `localhost`.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.platform,
    this.connectTimeout = const Duration(seconds: 10),
    this.receiveTimeout = const Duration(seconds: 30),
  });

  factory AppConfig.fromEnvironment() =>
      AppConfig(apiBaseUrl: _resolveBaseUrl(), platform: currentPlatform());

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  final String apiBaseUrl;
  final ClientPlatform platform;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Browsers get the refresh token as an HttpOnly cookie, so requests must
  /// carry credentials and refreshes use the CSRF header instead of a body.
  bool get usesCookieSession => platform == ClientPlatform.web;

  static String _resolveBaseUrl() {
    final defined = _definedBaseUrl.trim();
    if (defined.isNotEmpty) {
      return defined.endsWith('/')
          ? defined.substring(0, defined.length - 1)
          : defined;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api/v1';
    }
    return 'http://localhost:8080/api/v1';
  }

  static ClientPlatform currentPlatform() {
    if (kIsWeb) return ClientPlatform.web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => ClientPlatform.android,
      TargetPlatform.iOS => ClientPlatform.ios,
      _ => ClientPlatform.other,
    };
  }

  /// Human readable device name sent at sign-in (shown in the device list).
  String get deviceName => switch (platform) {
    ClientPlatform.web => 'Resonance Web',
    ClientPlatform.android => 'Resonance for Android',
    ClientPlatform.ios => 'Resonance for iOS',
    ClientPlatform.other => 'Resonance',
  };
}
