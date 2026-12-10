import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/music.dart';
import '../../domain/entities/playback.dart';
import '../../domain/usecases/catalog_usecases.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/collection_header.dart';
import '../../shared/widgets/paged.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../albums/album_screen.dart';
import '../library/library_controllers.dart';
import '../player/application/player_providers.dart';

final artistProvider = FutureProvider.autoDispose.family<Artist, String>(
  (ref, seokey) =>
      ref.watch(catalogRepositoryProvider).artist(seokey, limit: 30),
);

final similarArtistsProvider = FutureProvider.autoDispose
    .family<List<Artist>, String>(
      (ref, seokey) =>
          ref.watch(catalogRepositoryProvider).similarArtists(seokey),
    );

class ArtistScreen extends ConsumerWidget {
  const ArtistScreen({super.key, required this.seokey});
  final String seokey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artist = ref.watch(artistProvider(seokey));
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          if (artist.value case final a?)
            IconButton(
              tooltip: 'Share',
              onPressed: () => SharePlus.instance.share(
                ShareParams(
                  subject: a.name,
                  text: [
                    a.name,
                    'resonance://app/artist/${a.seokey}',
                    ?a.providerUrl,
                  ].join('\n'),
                ),
              ),
              icon: const Icon(Icons.ios_share_rounded),
            ),
        ],
      ),
      body: artist.when(
        loading: () => const DetailSkeleton(),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(artistProvider(seokey)),
        ),
        data: (artist) => _ArtistBody(artist: artist),
      ),
    );
  }
}

class _ArtistBody extends ConsumerWidget {
  const _ArtistBody({required this.artist});
  final Artist artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = artist.topTracks ?? const <Song>[];
    final engine = ref.read(playbackEngineProvider);
    final playContext = PlaybackContext(
      kind: ContextType.artist,
      id: artist.seokey,
    );
    final following = ref.watch(isFollowingProvider(artist.seokey));
    final appearsOn = albumsFromTracks(tracks);
    final meta = [
      if (artist.songCount != null) pluralize(artist.songCount!, 'song'),
      if (artist.albumCount != null) pluralize(artist.albumCount!, 'album'),
      if (artist.favoriteCount != null)
        '${compactCount(artist.favoriteCount!)} fans',
    ].join(' • ');
    final popular = tracks.take(10).toList();

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(artistProvider(artist.seokey)),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: CollectionHeader(
              eyebrow: 'Artist',
              title: artist.name,
              meta: meta,
              artwork: artist.artwork,
              circle: true,
              icon: Icons.person_rounded,
              onPlay: tracks.isEmpty
                  ? null
                  : () => engine.playSongs(tracks, context: playContext),
              onShuffle: tracks.isEmpty
                  ? null
                  : () => engine.playSongs(
                      tracks,
                      context: playContext,
                      shuffle: true,
                    ),
              actions: [
                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      final now = await ref
                          .read(followedArtistsProvider.notifier)
                          .toggle(artist);
                      if (context.mounted) {
                        context.showMessage(
                          now
                              ? 'Following ${artist.name}'
                              : 'Unfollowed ${artist.name}',
                        );
                      }
                    } on Object {
                      if (context.mounted) {
                        context.showMessage('Could not update. Try again.');
                      }
                    }
                  },
                  icon: Icon(
                    following ? Icons.check_rounded : Icons.person_add_rounded,
                  ),
                  label: Text(following ? 'Following' : 'Follow'),
                ),
              ],
            ),
          ),
          if (popular.isNotEmpty) ...[
            const SliverToBoxAdapter(child: SectionHeader(title: 'Popular')),
            SliverList.builder(
              itemCount: popular.length,
              itemBuilder: (context, i) => SongTile(
                song: popular[i],
                onTap: () =>
                    engine.playSongs(tracks, index: i, context: playContext),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => context.openArtistTracks(artist.seokey),
                    child: Text(
                      artist.totalTracks == null
                          ? 'See all songs'
                          : 'See all ${artist.totalTracks} songs',
                    ),
                  ),
                ),
              ),
            ),
          ] else
            const SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.music_off_rounded,
                title: 'No songs listed',
                compact: true,
              ),
            ),
          if (appearsOn.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Appears on',
                    subtitle: 'Albums with these songs',
                  ),
                  Shelf(
                    itemCount: appearsOn.length,
                    itemBuilder: (context, i) {
                      final entry = appearsOn[i];
                      return MediaCard(
                        title: entry.album.title,
                        subtitle: pluralize(entry.trackCount, 'song'),
                        artwork: entry.artwork,
                        icon: Icons.album_rounded,
                        onTap: () => context.openAlbum(entry.album.seokey),
                      );
                    },
                  ),
                ],
              ),
            ),
          SliverToBoxAdapter(child: _RelatedArtists(seokey: artist.seokey)),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _RelatedArtists extends ConsumerWidget {
  const _RelatedArtists({required this.seokey});
  final String seokey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(similarArtistsProvider(seokey));
    return related.maybeWhen(
      data: (artists) => artists.isEmpty
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Fans also like'),
                Shelf(
                  height: 190,
                  itemCount: artists.length,
                  itemBuilder: (context, i) => ArtistCard(
                    name: artists[i].name,
                    artwork: artists[i].artwork,
                    onTap: () => context.openArtist(artists[i].seokey),
                  ),
                ),
              ],
            ),
      orElse: () => const SizedBox.shrink(),
    );
  }
}

// -----------------------------------------------------------------------------
// All songs, paginated.

const _tracksPageSize = 30;

class ArtistTracksController extends PagedController<Song> {
  ArtistTracksController(this.seokey);
  final String seokey;
  String? artistName;

  @override
  Future<PageResult<Song>> fetchPage(int page) async {
    final result = await ref
        .read(catalogRepositoryProvider)
        .artistTracks(seokey, limit: _tracksPageSize, page: page);
    artistName = result.artist.name;
    final loaded = (page - 1) * _tracksPageSize + result.tracks.length;
    final hasMore = result.total == null
        ? result.tracks.length >= _tracksPageSize
        : loaded < result.total!;
    return (items: result.tracks, hasMore: hasMore, total: result.total);
  }
}

final artistTracksProvider = AsyncNotifierProvider.autoDispose
    .family<ArtistTracksController, PagedItems<Song>, String>(
      ArtistTracksController.new,
    );

class ArtistTracksScreen extends ConsumerWidget {
  const ArtistTracksScreen({super.key, required this.seokey});
  final String seokey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = ref.watch(artistTracksProvider(seokey));
    final name = ref.watch(artistProvider(seokey)).value?.name;
    final engine = ref.read(playbackEngineProvider);
    final playContext = PlaybackContext(kind: ContextType.artist, id: seokey);
    return Scaffold(
      appBar: AppBar(title: Text(name == null ? 'Songs' : '$name · Songs')),
      body: tracks.when(
        loading: () => const LoadingSkeleton.list(),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(artistTracksProvider(seokey)),
        ),
        data: (paged) {
          if (paged.items.isEmpty) {
            return const EmptyState(
              icon: Icons.music_off_rounded,
              title: 'No songs listed',
            );
          }
          return ListView.builder(
            itemCount: paged.items.length + 2,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            engine.playSongs(paged.items, context: playContext),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Play'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.tonalIcon(
                        onPressed: () => engine.playSongs(
                          paged.items,
                          context: playContext,
                          shuffle: true,
                        ),
                        icon: const Icon(Icons.shuffle_rounded),
                        label: const Text('Shuffle'),
                      ),
                      const Spacer(),
                      if (paged.total != null)
                        Text(
                          pluralize(paged.total!, 'song'),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                );
              }
              if (i == paged.items.length + 1) {
                return PagedFooter(
                  state: paged,
                  onLoadMore: () => ref
                      .read(artistTracksProvider(seokey).notifier)
                      .loadMore(),
                );
              }
              final index = i - 1;
              return SongTile(
                song: paged.items[index],
                onTap: () => engine.playSongs(
                  paged.items,
                  index: index,
                  context: playContext,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Small round artist avatar with name, used in song details.
class ArtistChip extends StatelessWidget {
  const ArtistChip({super.key, required this.artist, this.imageUrl});
  final ArtistRef artist;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) => ActionChip(
    avatar: imageUrl == null
        ? const Icon(Icons.person_rounded, size: 18)
        : ArtworkWidget(url: imageUrl, size: 24, circle: true),
    label: Text(artist.name),
    onPressed: () => context.openArtist(artist.seokey),
  );
}
