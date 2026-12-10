import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/playback.dart';
import '../../shared/widgets/collection_header.dart';
import '../../shared/widgets/search_field.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../library/library_controllers.dart';
import '../player/application/player_providers.dart';
import '../songs/song_actions.dart';

enum _FavoriteSort { recent, title, artist }

/// Liked songs. Cached locally, so the list (and the hearts) work offline.
class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  final _filter = TextEditingController();
  _FavoriteSort _sort = _FavoriteSort.recent;

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  List<FavoriteEntry> _visible(List<FavoriteEntry> all) {
    final q = _filter.text.trim().toLowerCase();
    final filtered = [
      for (final e in all)
        if (e.song != null &&
            (q.isEmpty ||
                e.song!.title.toLowerCase().contains(q) ||
                e.song!.artistLine.toLowerCase().contains(q)))
          e,
    ];
    switch (_sort) {
      case _FavoriteSort.recent:
        filtered.sort((a, b) => b.addedAt.compareTo(a.addedAt));
      case _FavoriteSort.title:
        filtered.sort(
          (a, b) => a.song!.title.toLowerCase().compareTo(
            b.song!.title.toLowerCase(),
          ),
        );
      case _FavoriteSort.artist:
        filtered.sort(
          (a, b) => a.song!.artistLine.toLowerCase().compareTo(
            b.song!.artistLine.toLowerCase(),
          ),
        );
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final favorites = ref.watch(favoritesProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          PopupMenuButton<_FavoriteSort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _FavoriteSort.recent,
                child: Text('Recently added'),
              ),
              PopupMenuItem(value: _FavoriteSort.title, child: Text('Title')),
              PopupMenuItem(value: _FavoriteSort.artist, child: Text('Artist')),
            ],
          ),
        ],
      ),
      body: favorites.when(
        skipLoadingOnRefresh: true,
        loading: () => ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + kToolbarHeight,
          ),
          children: const [LoadingSkeleton.header(), LoadingSkeleton.list()],
        ),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(favoritesProvider),
        ),
        data: (all) {
          final visible = _visible(all);
          final songs = [for (final e in visible) e.song!];
          final engine = ref.read(playbackEngineProvider);
          const playContext = PlaybackContext(kind: ContextType.library);
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(favoritesProvider),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: CollectionHeader(
                    eyebrow: 'Playlist',
                    title: 'Liked songs',
                    meta: pluralize(all.length, 'song'),
                    icon: Icons.favorite_rounded,
                    onPlay: songs.isEmpty
                        ? null
                        : () => engine.playSongs(songs, context: playContext),
                    onShuffle: songs.isEmpty
                        ? null
                        : () => engine.playSongs(
                            songs,
                            context: playContext,
                            shuffle: true,
                          ),
                  ),
                ),
                if (all.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: ResonanceSearchBar(
                        controller: _filter,
                        hintText: 'Filter liked songs',
                        onChanged: (_) => setState(() {}),
                        onClear: () => setState(() {}),
                      ),
                    ),
                  ),
                if (all.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: 'Songs you like appear here',
                      message: 'Tap the heart on any song to save it.',
                      action: FilledButton.tonal(
                        onPressed: () => context.go('/search'),
                        child: const Text('Find songs'),
                      ),
                    ),
                  )
                else if (visible.isEmpty)
                  const SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No liked songs match',
                      compact: true,
                    ),
                  )
                else
                  SliverList.builder(
                    itemCount: songs.length,
                    itemBuilder: (context, i) => SongTile(
                      song: songs[i],
                      subtitle: songs[i].artistLine,
                      trailing: IconButton(
                        tooltip: 'Remove from Liked songs',
                        onPressed: () => toggleFavorite(context, ref, songs[i]),
                        icon: Icon(
                          Icons.favorite_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      onTap: () => engine.playSongs(
                        songs,
                        index: i,
                        context: playContext,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          );
        },
      ),
    );
  }
}
