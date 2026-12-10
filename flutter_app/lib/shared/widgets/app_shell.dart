import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../features/library/library_controllers.dart';
import '../../features/player/application/player_providers.dart';
import '../../features/player/presentation/mini_player.dart';
import '../../features/playlists/playlist_dialogs.dart';
import '../extensions/navigation.dart';
import 'artwork.dart';

const _branches = ['home', 'search', 'library'];

/// Layout breakpoints.
abstract final class Breakpoints {
  static const rail = 640.0;
  static const sidebar = 1100.0;
}

/// The signed-in frame: tab navigation that adapts to the window size and
/// the global player, which stays mounted while the tabs change.
///
/// * phones: bottom navigation bar with the mini player above it;
/// * tablets: navigation rail and a player bar along the bottom;
/// * wide windows and web: a sidebar with playlists and the player bar.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  StreamSubscription<String>? _notices;

  @override
  void initState() {
    super.initState();
    // Player messages (unavailable song, queue ended, network recovery).
    _notices = ref.read(playbackEngineProvider).notices.listen((message) {
      if (mounted) context.showMessage(message);
    });
  }

  @override
  void dispose() {
    _notices?.cancel();
    super.dispose();
  }

  void _select(int index) {
    final shell = widget.navigationShell;
    // Tapping the current tab returns it to its first page.
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;
    currentBranch.value = _branches[shell.currentIndex];
    final width = MediaQuery.sizeOf(context).width;

    if (width < Breakpoints.rail) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _select,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_rounded),
                  selectedIcon: Icon(Icons.manage_search_rounded),
                  label: 'Search',
                ),
                NavigationDestination(
                  icon: Icon(Icons.library_music_outlined),
                  selectedIcon: Icon(Icons.library_music_rounded),
                  label: 'Library',
                ),
              ],
            ),
          ],
        ),
      );
    }

    final wide = width >= Breakpoints.sidebar;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                if (wide)
                  _Sidebar(selected: shell.currentIndex, onSelect: _select)
                else
                  NavigationRail(
                    selectedIndex: shell.currentIndex,
                    onDestinationSelected: _select,
                    labelType: NavigationRailLabelType.all,
                    leading: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ResonanceLogo(size: 36),
                    ),
                    trailing: Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: IconButton(
                            tooltip: 'Settings',
                            onPressed: () => context.push('/settings'),
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ),
                      ),
                    ),
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: Text('Home'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.search_rounded),
                        label: Text('Search'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.library_music_outlined),
                        selectedIcon: Icon(Icons.library_music_rounded),
                        label: Text('Library'),
                      ),
                    ],
                  ),
                const VerticalDivider(width: 1),
                Expanded(child: shell),
              ],
            ),
          ),
          const PlayerBar(),
        ],
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final playlists = ref.watch(playlistsProvider).value ?? const [];
    Widget item(int index, IconData icon, IconData active, String label) {
      final isSelected = selected == index;
      return ListTile(
        selected: isSelected,
        leading: Icon(isSelected ? active : icon),
        title: Text(label),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () => onSelect(index),
      );
    }

    return SizedBox(
      width: 264,
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        child: SafeArea(
          right: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 20, 8, 20),
                  child: Row(
                    children: [
                      const ResonanceLogo(size: 32),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          AppConstants.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                ),
                item(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                item(
                  1,
                  Icons.search_rounded,
                  Icons.manage_search_rounded,
                  'Search',
                ),
                item(
                  2,
                  Icons.library_music_outlined,
                  Icons.library_music_rounded,
                  'Your library',
                ),
                const Divider(height: 28),
                ListTile(
                  leading: const Icon(Icons.favorite_rounded),
                  title: const Text('Liked songs'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () => context.go('/library/favorites'),
                ),
                ListTile(
                  leading: const Icon(Icons.add_box_outlined),
                  title: const Text('New playlist'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () async {
                    final created = await showCreatePlaylistDialog(
                      context,
                      ref,
                    );
                    if (created != null && context.mounted) {
                      context.go('/library/playlist/${created.id}');
                    }
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Text(
                    'PLAYLISTS',
                    style: theme.textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.2,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: playlists.length,
                    itemBuilder: (context, i) => ListTile(
                      dense: true,
                      title: Text(
                        playlists[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onTap: () =>
                          context.go('/library/playlist/${playlists[i].id}'),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Settings'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () => context.push('/settings'),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
