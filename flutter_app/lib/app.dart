import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/player/application/player_providers.dart';
import 'features/settings/settings_controller.dart';

class ResonanceApp extends ConsumerStatefulWidget {
  const ResonanceApp({super.key});

  @override
  ConsumerState<ResonanceApp> createState() => _ResonanceAppState();
}

class _ResonanceAppState extends ConsumerState<ResonanceApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Save the position when the app goes to the background so another
    // device (or a restart) resumes from the right place.
    _lifecycle = AppLifecycleListener(
      onHide: _flushProgress,
      onPause: _flushProgress,
      onDetach: _flushProgress,
    );
  }

  void _flushProgress() => ref.read(playbackEngineProvider).reportProgressNow();

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(localSettingsProvider);
    final router = ref.watch(routerProvider);
    // Keep the player alive from the first frame.
    ref.watch(playbackEngineProvider);
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(settings.accent),
      darkTheme: AppTheme.dark(settings.accent),
      themeMode: settings.themeMode,
      routerConfig: router,
    );
  }
}
