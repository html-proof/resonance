import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight device-local settings (SharedPreferences). Account-level
/// settings live on the server (`/users/me/settings`).
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  static Future<AppPreferences> load() async =>
      AppPreferences(await SharedPreferences.getInstance());

  static const _themeMode = 'theme_mode';
  static const _accent = 'accent_color';
  static const _artworkAccent = 'artwork_accent';
  static const _searchHistory = 'search_history';
  static const _volume = 'player_volume';
  static const _speed = 'player_speed';
  static const _dataSaver = 'data_saver_on_cellular';
  static const _notificationArtwork = 'notification_artwork';
  static const _homeLanguage = 'home_language';

  ThemeMode get themeMode => ThemeMode.values.firstWhere(
    (m) => m.name == _prefs.getString(_themeMode),
    orElse: () => ThemeMode.dark,
  );
  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeMode, mode.name);

  int? get accentColor => _prefs.getInt(_accent);
  Future<void> setAccentColor(int value) => _prefs.setInt(_accent, value);

  /// Tint the player with colours taken from the current artwork.
  bool get artworkAccent => _prefs.getBool(_artworkAccent) ?? true;
  Future<void> setArtworkAccent(bool value) =>
      _prefs.setBool(_artworkAccent, value);

  List<String> get searchHistory =>
      _prefs.getStringList(_searchHistory) ?? const [];
  Future<void> setSearchHistory(List<String> value) =>
      _prefs.setStringList(_searchHistory, value);

  double get volume => _prefs.getDouble(_volume) ?? 1.0;
  Future<void> setVolume(double value) => _prefs.setDouble(_volume, value);

  double get speed => _prefs.getDouble(_speed) ?? 1.0;
  Future<void> setSpeed(double value) => _prefs.setDouble(_speed, value);

  /// Request low quality while on mobile data.
  bool get dataSaverOnCellular => _prefs.getBool(_dataSaver) ?? false;
  Future<void> setDataSaverOnCellular(bool value) =>
      _prefs.setBool(_dataSaver, value);

  /// Show artwork on the lock screen and in the media notification.
  bool get notificationArtwork => _prefs.getBool(_notificationArtwork) ?? true;
  Future<void> setNotificationArtwork(bool value) =>
      _prefs.setBool(_notificationArtwork, value);

  /// Language chosen on the home screen; `null` uses the account preference.
  String? get homeLanguage => _prefs.getString(_homeLanguage);
  Future<void> setHomeLanguage(String? value) => value == null
      ? _prefs.remove(_homeLanguage)
      : _prefs.setString(_homeLanguage, value);
}
