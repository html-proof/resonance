import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/library.dart';
import '../../domain/usecases/catalog_usecases.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../../shared/widgets/states.dart';
import '../playlists/playlist_dialogs.dart';
import 'library_controllers.dart';

enum LibraryFilter { all, playlists, artists }

final libraryFilterProvider =
    NotifierProvider<_ValueController<LibraryFilter>, LibraryFilter>(
      () => _ValueController(LibraryFilter.all),
    );

final playlistSortProvider =
    NotifierProvider<_ValueController<PlaylistSort>, PlaylistSort>(
      () => _ValueController(PlaylistSort.recent),
    );

class _ValueController<T> extends Notifier<T> {
  _ValueController(this._initial);
  final T _initial;

  @override
  T build() => _initial;

  void set(T value) => state = value;
}

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(libraryFilterProvider);
    final sort = ref.watch(playlistSortProvider);
    final playlists = ref.watch(playlistsProvider);
    final artists = ref.watch(followedArtistsProvider);
    final favorites = ref.watch(favoritesProvider);
    final theme = Theme.of(context);

    final showPlaylists =
        filter == LibraryFilter.all || filter == LibraryFilter.playlists;
    final showArtists =
        filter == LibraryFilter.all || filter == LibraryFilter.artists;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'create-playlist',
        onPressed: () async {
          final created = await showCreatePlaylistDialog(context, ref);
          if (created != null && context.mounted) {
            context.openPlaylist(created.id);
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New playlist'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(playlistsProvider)
            ..invalidate(followedArtistsProvider)
            ..invalidate(favoritesProvider);
          await ref
              .read(playlistsProvider.future)
              .catchError((Object _) => const <Playlist>[]);
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              title: Text('Your library', style: theme.textTheme.headlineSmall),
              actions: [
                IconButton(
                  tooltip: 'Search your playlists',
                  onPressed: () => context.go('/search'),
                  icon: const Icon(Icons.search_rounded),
                ),
                PopupMenuButton<PlaylistSort>(
                  tooltip: 'Sort playlists',
                  icon: const Icon(Icons.sort_rounded),
                  initialValue: sort,
                  onSelected: ref.read(playlistSortProvider.notifier).set,
                  itemBuilder: (_) => [
                    for (final s in PlaylistSort.values)
                      PopupMenuItem(value: s, child: Text(s.label)),
                  ],
                ),
              ],
            ),
            const SliverToBoxAdapter(child: OfflineBanner()),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    for (final f in LibraryFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(switch (f) {
                            LibraryFilter.all => 'All',
                            LibraryFilter.playlists => 'Playlists',
                            LibraryFilter.artists => 'Artists',
                          }),
                          selected: filter == f,
                          onSelected: (_) =>
                              ref.read(libraryFilterProvider.notifier).set(f),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverList.list(
              children: [
                _PinnedTile(
                  icon: Icons.favorite_rounded,
                  title: 'Liked songs',
                  subtitle: favorites.when(
                    data: (f) => pluralize(f.length, 'song'),
                    loading: () => 'Loading…',
                    error: (_, _) => 'Tap to retry',
                  ),
                  gradient: [
                    theme.colorScheme.primary,
                    theme.colorScheme.tertiary,
                  ],
                  onTap: () => context.go('/library/favorites'),
                ),
                _PinnedTile(
                  icon: Icons.history_rounded,
                  title: 'Listening history',
                  subtitle: 'Everything you played',
                  gradient: [
                    theme.colorScheme.secondary,
                    theme.colorScheme.secondaryContainer,
                  ],
                  onTap: () => context.go('/library/history'),
                ),
                _PinnedTile(
                  icon: Icons.download_for_offline_outlined,
                  title: 'Downloads',
                  subtitle: 'Not offered by this server',
                  gradient: [
                    theme.colorScheme.surfaceContainerHighest,
                    theme.colorScheme.surfaceContainerHigh,
                  ],
                  onTap: () => context.go('/library/downloads'),
                ),
              ],
            ),
            if (showPlaylists) ...[
              SliverToBoxAdapter(
                child: SectionHeader(title: 'Playlists', subtitle: sort.label),
              ),
              ...playlists.when(
                loading: () => [
                  const SliverToBoxAdapter(
                    child: LoadingSkeleton.list(count: 4),
                  ),
                ],
                error: (error, _) => [
                  SliverToBoxAdapter(
                    child: ErrorState(
                      error: error,
                      compact: true,
                      onRetry: () => ref.invalidate(playlistsProvider),
                    ),
                  ),
                ],
                data: (list) {
                  if (list.isEmpty) {
                    return [
                      const SliverToBoxAdapter(
                        child: EmptyState(
                          icon: Icons.queue_music_rounded,
                          title: 'No playlists yet',
                          message: 'Create one to collect songs you love.',
                          compact: true,
                        ),
                      ),
                    ];
                  }
                  final sorted = sortPlaylists(list, sort);
                  return [
                    SliverList.builder(
                      itemCount: sorted.length,
                      itemBuilder: (context, i) =>
                          _PlaylistRow(playlist: sorted[i]),
                    ),
                  ];
                },
              ),
            ],
            if (showArtists) ...[
              const SliverToBoxAdapter(
                child: SectionHeader(title: 'Followed artists'),
              ),
              ...artists.when(
                loading: () => [
                  const SliverToBoxAdapter(
                    child: LoadingSkeleton.list(count: 3),
                  ),
                ],
                error: (error, _) => [
                  SliverToBoxAdapter(
                    child: ErrorState(
                      error: error,
                      compact: true,
                      onRetry: () => ref.invalidate(followedArtistsProvider),
                    ),
                  ),
                ],
                data: (list) => list.isEmpty
                    ? [
                        const SliverToBoxAdapter(
                          child: EmptyState(
                            icon: Icons.person_add_alt_rounded,
                            title: 'Follow artists to see them here',
                            compact: true,
                          ),
                        ),
                      ]
                    : [
                        SliverList.builder(
                          itemCount: list.length,
                          itemBuilder: (context, i) =>
                              _ArtistRow(entry: list[i]),
                        ),
                      ],
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
      ),
    );
  }
}

class _PinnedTile extends StatelessWidget {
  const _PinnedTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(colors: gradient),
      ),
      child: Icon(icon, color: Colors.white),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle),
  );
}

class _PlaylistRow extends StatelessWidget {
  const _PlaylistRow({required this.playlist});
  final Playlist playlist;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () => context.openPlaylist(playlist.id),
    leading: ArtworkWidget(
      url: playlist.coverImage,
      size: 52,
      radius: 10,
      icon: Icons.queue_music_rounded,
    ),
    title: Text(
      playlist.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
    subtitle: Text(
      [
        pluralize(playlist.trackCount, 'song'),
        if (!playlist.isOwner) 'by ${playlist.owner.username}',
        if (playlist.isPublic) 'Public',
      ].join(' • '),
    ),
    trailing: playlist.isPublic
        ? const Icon(Icons.public_rounded, size: 18)
        : const Icon(Icons.lock_outline_rounded, size: 18),
  );
}

class _ArtistRow extends ConsumerWidget {
  const _ArtistRow({required this.entry});
  final FollowedArtist entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artist = entry.artist;
    return ListTile(
      onTap: () => context.openArtist(entry.artistSeokey),
      leading: ArtworkWidget(
        artwork: artist?.artwork,
        size: 52,
        circle: true,
        icon: Icons.person_rounded,
      ),
      title: Text(artist?.name ?? entry.artistSeokey),
      subtitle: Text('Followed · ${formatRelative(entry.followedAt)}'),
    );
  }
}
