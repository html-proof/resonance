import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/providers.dart';
import '../../core/storage/local_cache.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/playback.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../auth/auth_controller.dart';
import '../discovery/discovery_providers.dart';
import '../home/home_providers.dart';
import '../search/search_controller.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = ref.watch(localSettingsProvider);
    final account = ref.watch(accountSettingsProvider);
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    Future<void> saveAccount(UserSettings Function(UserSettings) change) async {
      final current = ref.read(accountSettingsProvider).value;
      if (current == null) return;
      try {
        await ref.read(accountSettingsProvider.notifier).save(change(current));
      } on Object catch (error) {
        if (context.mounted) context.showMessage(describeError(error));
      }
    }

    final settings = account.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              if (user != null)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(user.shownName.characters.first.toUpperCase()),
                  ),
                  title: Text(user.shownName),
                  subtitle: Text(user.email),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/profile'),
                ),
              const _Header('Appearance'),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto_rounded),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_rounded),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_rounded),
                    ),
                  ],
                  selected: {local.themeMode},
                  onSelectionChanged: (s) => ref
                      .read(localSettingsProvider.notifier)
                      .setThemeMode(s.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text('Accent colour', style: theme.textTheme.bodyMedium),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Wrap(
                  children: [
                    for (final preset in accentPresets)
                      Padding(
                        padding: const EdgeInsets.all(4),
                        child: Tooltip(
                          message: preset.name,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => ref
                                .read(localSettingsProvider.notifier)
                                .setAccent(preset.color),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: preset.color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  width: 3,
                                  color:
                                      local.accent.toARGB32() ==
                                          preset.color.toARGB32()
                                      ? theme.colorScheme.onSurface
                                      : Colors.transparent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SwitchListTile(
                title: const Text('Match the player to the artwork'),
                subtitle: const Text(
                  'Tint the full-screen player with colours from the cover',
                ),
                value: local.artworkAccent,
                onChanged: ref
                    .read(localSettingsProvider.notifier)
                    .setArtworkAccent,
              ),
              const _Header('Playback'),
              if (account.isLoading && settings == null)
                const LinearProgressIndicator(),
              if (account.hasError && settings == null)
                ListTile(
                  leading: const Icon(Icons.cloud_off_rounded),
                  title: const Text('Account settings could not be loaded'),
                  trailing: TextButton(
                    onPressed: () => ref.invalidate(accountSettingsProvider),
                    child: const Text('Retry'),
                  ),
                ),
              if (settings != null) ...[
                ListTile(
                  leading: const Icon(Icons.high_quality_outlined),
                  title: const Text('Streaming quality'),
                  subtitle: Text(
                    '${settings.audioQuality.label}. Songs offer only the '
                    'qualities the provider reports.',
                  ),
                  trailing: DropdownButton<Quality>(
                    value: settings.audioQuality,
                    underline: const SizedBox.shrink(),
                    onChanged: (q) => q == null
                        ? null
                        : saveAccount((s) => s.copyWith(audioQuality: q)),
                    items: [
                      for (final q in Quality.values)
                        DropdownMenuItem(value: q, child: Text(q.label)),
                    ],
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.all_inclusive_rounded),
                  title: const Text('Autoplay'),
                  subtitle: const Text(
                    'Keep playing similar songs when the queue ends',
                  ),
                  value: settings.autoplay,
                  onChanged: (v) => saveAccount((s) => s.copyWith(autoplay: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.explicit_outlined),
                  title: const Text('Allow explicit content'),
                  value: settings.explicitContent,
                  onChanged: (v) =>
                      saveAccount((s) => s.copyWith(explicitContent: v)),
                ),
                ListTile(
                  leading: const Icon(Icons.compare_arrows_rounded),
                  title: Text(
                    settings.crossfadeSeconds == 0
                        ? 'Crossfade: off'
                        : 'Crossfade: ${settings.crossfadeSeconds} s',
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Slider(
                        value: settings.crossfadeSeconds.toDouble(),
                        max: 12,
                        divisions: 12,
                        label: '${settings.crossfadeSeconds} s',
                        onChanged: (v) => saveAccount(
                          (s) => s.copyWith(crossfadeSeconds: v.round()),
                        ),
                      ),
                      const Text(
                        'Saved to your account. This player opens one stream '
                        'at a time, so it does not crossfade yet.',
                      ),
                    ],
                  ),
                ),
                _PreferredLanguageTile(
                  current: settings.preferredLanguage,
                  onChanged: (v) =>
                      saveAccount((s) => s.copyWith(preferredLanguage: v)),
                ),
              ],
              const ListTile(
                enabled: false,
                leading: Icon(Icons.linear_scale_rounded),
                title: Text('Gapless playback'),
                subtitle: Text(
                  'Not supported: the server authorizes one stream at a time.',
                ),
              ),
              const ListTile(
                enabled: false,
                leading: Icon(Icons.equalizer_rounded),
                title: Text('Normalize volume'),
                subtitle: Text(
                  'Not supported: the catalogue reports no loudness data.',
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.signal_cellular_alt_rounded),
                title: const Text('Data saver on mobile data'),
                subtitle: const Text(
                  'Request low quality on cellular networks',
                ),
                value: local.dataSaverOnCellular,
                onChanged: ref
                    .read(localSettingsProvider.notifier)
                    .setDataSaver,
              ),
              const _Header('Notifications'),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_outlined),
                title: const Text('Artwork in media controls'),
                subtitle: const Text(
                  'Show the cover on the lock screen and in the playback '
                  'notification',
                ),
                value: local.notificationArtwork,
                onChanged: ref
                    .read(localSettingsProvider.notifier)
                    .setNotificationArtwork,
              ),
              if (user != null) ...[
                const _Header('Recommendations'),
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: const Text('Music preferences'),
                  subtitle: const Text(
                    'Languages, artists and genres you like',
                  ),
                  onTap: () => context.push('/preferences'),
                ),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: const Text('Reset recommendations'),
                  subtitle: const Text(
                    'Forget what Resonance learned from your listening',
                  ),
                  onTap: () => _resetRecommendations(context, ref),
                ),
              ],
              const _Header('Storage'),
              ListTile(
                leading: const Icon(Icons.manage_search_rounded),
                title: const Text('Clear search history'),
                onTap: () async {
                  await ref.read(searchHistoryProvider.notifier).clear();
                  if (context.mounted) {
                    context.showMessage('Search history cleared');
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.cleaning_services_outlined),
                title: const Text('Clear cache'),
                subtitle: const Text(
                  'Removes saved pages and artwork. Your library is not affected.',
                ),
                onTap: () => _clearCache(context, ref),
              ),
              const _Header('About'),
              ListTile(
                leading: const ResonanceLogo(size: 28),
                title: const Text(AppConstants.appName),
                subtitle: Text(
                  'Version ${AppConstants.appVersion} · '
                  '${ref.watch(appConfigProvider).apiBaseUrl}',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy'),
                onTap: () => context.push('/privacy'),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: AppConstants.appName,
                  applicationVersion: AppConstants.appVersion,
                ),
              ),
              if (user != null) ...[
                const Divider(height: 32),
                ListTile(
                  leading: Icon(
                    Icons.logout_rounded,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    'Sign out',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  onTap: () => confirmSignOut(context, ref),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _resetRecommendations(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset recommendations?'),
        content: const Text(
          'Resonance forgets the taste it learned from your plays, skips and '
          'likes. Your music preferences, playlists and liked songs stay.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(personalizationRepositoryProvider).resetTaste();
      ref.invalidate(personalHomeProvider);
      if (context.mounted) context.showMessage('Recommendations reset');
    } on Object catch (error) {
      if (context.mounted) context.showMessage(describeError(error));
    }
  }

  Future<void> _clearCache(BuildContext context, WidgetRef ref) async {
    final cache = ref.read(localCacheProvider);
    await cache.clear(CacheBox.catalog);
    try {
      await DefaultCacheManager().emptyCache();
    } on Object catch (error) {
      if (kDebugMode) debugPrint('image cache clear failed: $error');
    }
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    if (context.mounted) context.showMessage('Cache cleared');
  }
}

Future<void> confirmSignOut(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Sign out?'),
      content: const Text(
        'Playback stops and this device forgets your session.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Sign out'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  await ref.read(authControllerProvider.notifier).logout();
}

class _Header extends StatelessWidget {
  const _Header(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
    child: Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        letterSpacing: 1.1,
      ),
    ),
  );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const sections = <(String, String)>[
      (
        'What is stored on this device',
        'Your session tokens are kept in the platform keystore (Android '
            'Keystore, iOS Keychain). On the web the refresh token lives in '
            'an HttpOnly cookie that scripts cannot read. Your password is '
            'never stored. Pages you visited, artwork and your recent '
            'searches are cached locally and can be cleared in Settings.',
      ),
      (
        'What the server stores',
        'Your account (email, username and optional profile details), '
            'playlists, liked songs, followed artists, playback sessions and '
            'listening history. History can be cleared at any time from '
            'Listening history.',
      ),
      (
        'Audio',
        'Songs are streamed through short-lived links issued by the server '
            'for your session. Resonance does not download or keep copies of '
            'audio.',
      ),
      (
        'Devices',
        'Each signed-in device is listed in your profile, where you can '
            'sign it out remotely.',
      ),
      (
        'Diagnostics (Android)',
        'The Android app uses Google Firebase. Firebase Analytics records '
            'app usage events, such as app opens and screens viewed, with '
            'device information and an app instance ID. Release builds send '
            'crash reports (stack traces and device state) to Firebase '
            'Crashlytics. The app sends neither your password nor your session '
            'tokens to them.',
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final (title, body) in sections) ...[
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(body, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Account language picker. The choices are the languages the server offers
/// (`GET /discovery/languages`); the saved value is always shown.
class _PreferredLanguageTile extends ConsumerWidget {
  const _PreferredLanguageTile({
    required this.current,
    required this.onChanged,
  });

  final String current;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languages = ref.watch(discoveryLanguagesProvider);
    final offered = languages.value ?? const [];
    final known = offered.any((l) => l.id == current);
    return ListTile(
      leading: const Icon(Icons.language_rounded),
      title: const Text('Preferred music language'),
      subtitle: languages.hasError && offered.isEmpty
          ? const Text("Couldn't load languages")
          : null,
      trailing: languages.isLoading && offered.isEmpty
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : languages.hasError && offered.isEmpty
          ? IconButton(
              tooltip: 'Retry',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => ref.invalidate(discoveryLanguagesProvider),
            )
          : DropdownButton<String>(
              value: known ? current : null,
              hint: Text(current),
              underline: const SizedBox.shrink(),
              onChanged: (v) => v == null ? null : onChanged(v),
              items: [
                for (final l in offered)
                  DropdownMenuItem(value: l.id, child: Text(l.name)),
              ],
            ),
    );
  }
}
