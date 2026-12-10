import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/music.dart';
import '../../domain/entities/playback.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/collection_header.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../player/application/player_providers.dart';
import '../playlists/add_to_playlist_sheet.dart';

final albumProvider = FutureProvider.autoDispose.family<Album, String>(
  (ref, seokey) => ref.watch(catalogRepositoryProvider).album(seokey),
);

final similarAlbumsProvider = FutureProvider.autoDispose
    .family<List<Album>, String>(
      (ref, seokey) =>
          ref.watch(catalogRepositoryProvider).similarAlbums(seokey),
    );

class AlbumScreen extends ConsumerWidget {
  const AlbumScreen({super.key, required this.seokey});
  final String seokey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = ref.watch(albumProvider(seokey));
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          if (album.value case final a?)
            IconButton(
              tooltip: 'Share',
              onPressed: () => SharePlus.instance.share(
                ShareParams(
                  subject: a.title,
                  text: [
                    '${a.title} — ${a.artistLine}',
                    'resonance://app/album/${a.seokey}',
                    ?a.providerUrl,
                  ].join('\n'),
                ),
              ),
              icon: const Icon(Icons.ios_share_rounded),
            ),
        ],
      ),
      body: album.when(
        loading: () => const DetailSkeleton(),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(albumProvider(seokey)),
        ),
        data: (album) => _AlbumBody(album: album),
      ),
    );
  }
}

class _AlbumBody extends ConsumerWidget {
  const _AlbumBody({required this.album});
  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = album.tracks ?? const <Song>[];
    final engine = ref.read(playbackEngineProvider);
    final context0 = PlaybackContext(kind: ContextType.album, id: album.seokey);
    final totalSeconds =
        album.durationSeconds ??
        tracks.fold<int>(0, (sum, s) => sum + (s.durationSeconds ?? 0));
    final meta = [
      if (formatReleaseDate(album.releaseDate).isNotEmpty)
        formatReleaseDate(album.releaseDate),
      pluralize(album.trackCount ?? tracks.length, 'song'),
      if (totalSeconds > 0) formatTotalDuration(totalSeconds),
      ?album.language,
    ].join(' • ');

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(albumProvider(album.seokey)),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: CollectionHeader(
              eyebrow: 'Album',
              title: album.title,
              subtitle: album.artistLine,
              onSubtitleTap: album.artists.isEmpty
                  ? null
                  : () => context.openArtist(album.artists.first.seokey),
              meta: meta,
              artwork: album.artwork,
              onPlay: tracks.isEmpty
                  ? null
                  : () => engine.playSongs(tracks, context: context0),
              onShuffle: tracks.isEmpty
                  ? null
                  : () => engine.playSongs(
                      tracks,
                      context: context0,
                      shuffle: true,
                    ),
              actions: [
                if (tracks.isNotEmpty)
                  IconButton.outlined(
                    tooltip: 'Add all to a playlist',
                    onPressed: () => showAddToPlaylistSheet(context, tracks),
                    icon: const Icon(Icons.playlist_add_rounded),
                  ),
                if (tracks.isNotEmpty)
                  IconButton.outlined(
                    tooltip: 'Add to queue',
                    onPressed: () async {
                      await engine.addToQueue(tracks);
                      if (context.mounted) {
                        context.showMessage(
                          'Added ${tracks.length} songs to the queue',
                        );
                      }
                    },
                    icon: const Icon(Icons.queue_rounded),
                  ),
              ],
            ),
          ),
          if (tracks.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.album_rounded,
                title: 'No tracks listed',
                message: 'The catalogue returned this album without tracks.',
              ),
            )
          else
            SliverList.builder(
              itemCount: tracks.length,
              itemBuilder: (context, i) => SongTile(
                song: tracks[i],
                index: i + 1,
                showArtwork: false,
                onTap: () =>
                    engine.playSongs(tracks, index: i, context: context0),
              ),
            ),
          if (album.label != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  album.label!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(child: _SimilarAlbums(seokey: album.seokey)),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _SimilarAlbums extends ConsumerWidget {
  const _SimilarAlbums({required this.seokey});
  final String seokey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final similar = ref.watch(similarAlbumsProvider(seokey));
    return similar.maybeWhen(
      data: (albums) => albums.isEmpty
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'You might also like'),
                Shelf(
                  itemCount: albums.length,
                  itemBuilder: (context, i) => AlbumCard(
                    album: albums[i],
                    onTap: () => context.openAlbum(albums[i].seokey),
                  ),
                ),
              ],
            ),
      // Similar albums are optional; failures are silent.
      orElse: () => const SizedBox.shrink(),
    );
  }
}

/// Loading placeholder for detail pages.
class DetailSkeleton extends StatelessWidget {
  const DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.only(
      top: MediaQuery.paddingOf(context).top + kToolbarHeight,
    ),
    children: const [LoadingSkeleton.header(), LoadingSkeleton.list()],
  );
}
