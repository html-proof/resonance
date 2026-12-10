import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/library.dart';
import '../auth/auth_controller.dart';

@immutable
class LocalSettings {
  const LocalSettings({
    required this.themeMode,
    required this.accent,
    required this.artworkAccent,
    required this.dataSaverOnCellular,
    required this.notificationArtwork,
  });

  final ThemeMode themeMode;
  final Color accent;
  final bool artworkAccent;
  final bool dataSaverOnCellular;
  final bool notificationArtwork;

  LocalSettings copyWith({
    ThemeMode? themeMode,
    Color? accent,
    bool? artworkAccent,
    bool? dataSaverOnCellular,
    bool? notificationArtwork,
  }) => LocalSettings(
    themeMode: themeMode ?? this.themeMode,
    accent: accent ?? this.accent,
    artworkAccent: artworkAccent ?? this.artworkAccent,
    dataSaverOnCellular: dataSaverOnCellular ?? this.dataSaverOnCellular,
    notificationArtwork: notificationArtwork ?? this.notificationArtwork,
  );
}

/// Device-local appearance and playback preferences.
class LocalSettingsController extends Notifier<LocalSettings> {
  @override
  LocalSettings build() {
    final prefs = ref.watch(preferencesProvider);
    return LocalSettings(
      themeMode: prefs.themeMode,
      accent: Color(prefs.accentColor ?? accentPresets.first.color.toARGB32()),
      artworkAccent: prefs.artworkAccent,
      dataSaverOnCellular: prefs.dataSaverOnCellular,
      notificationArtwork: prefs.notificationArtwork,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(preferencesProvider).setThemeMode(mode);
  }

  Future<void> setAccent(Color color) async {
    state = state.copyWith(accent: color);
    await ref.read(preferencesProvider).setAccentColor(color.toARGB32());
  }

  Future<void> setArtworkAccent(bool value) async {
    state = state.copyWith(artworkAccent: value);
    await ref.read(preferencesProvider).setArtworkAccent(value);
  }

  Future<void> setDataSaver(bool value) async {
    state = state.copyWith(dataSaverOnCellular: value);
    await ref.read(preferencesProvider).setDataSaverOnCellular(value);
  }

  Future<void> setNotificationArtwork(bool value) async {
    state = state.copyWith(notificationArtwork: value);
    await ref.read(preferencesProvider).setNotificationArtwork(value);
  }
}

final localSettingsProvider =
    NotifierProvider<LocalSettingsController, LocalSettings>(
      LocalSettingsController.new,
    );

/// Account settings synced with `GET/PUT /users/me/settings`.
class AccountSettingsController extends AsyncNotifier<UserSettings> {
  @override
  Future<UserSettings> build() async {
    final signedIn = ref.watch(
      authControllerProvider.select((s) => s.isSignedIn),
    );
    if (!signedIn) return const UserSettings();
    return ref.read(userRepositoryProvider).settings();
  }

  /// Optimistic update; reverts and rethrows when the server rejects it.
  Future<void> save(UserSettings next) async {
    final previous = state.value ?? const UserSettings();
    state = AsyncData(next);
    try {
      state = AsyncData(
        await ref.read(userRepositoryProvider).saveSettings(next),
      );
    } on Object {
      state = AsyncData(previous);
      rethrow;
    }
  }
}

final accountSettingsProvider =
    AsyncNotifierProvider<AccountSettingsController, UserSettings>(
      AccountSettingsController.new,
    );
