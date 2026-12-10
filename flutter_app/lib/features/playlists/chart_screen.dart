import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/providers.dart';
import '../../domain/entities/music.dart';
import '../../domain/entities/playback.dart';
import '../../shared/widgets/collection_header.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../albums/album_screen.dart';
import '../player/application/player_providers.dart';
import 'add_to_playlist_sheet.dart';

final chartPlaylistProvider = FutureProvider.autoDispose
    .family<ProviderPlaylist, String>(
      (ref, seokey) =>
          ref.watch(catalogRepositoryProvider).chartPlaylist(seokey),
    );

/// A catalogue chart or editorial playlist (`/music/playlists/{seokey}`).
class ChartScreen extends ConsumerWidget {
  const ChartScreen({super.key, required this.seokey});
  final String seokey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlist = ref.watch(chartPlaylistProvider(seokey));
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: playlist.when(
        loading: () => const DetailSkeleton(),
        error: (error, _) => Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + kToolbarHeight,
          ),
          child: error is ApiException && error.kind == ApiErrorKind.notFound
              ? const EmptyState(
                  icon: Icons.leaderboard_outlined,
                  title: 'This chart is not available',
                  message:
                      'The catalogue provider did not return its tracks. '
                      'Charts are sometimes withdrawn or region-locked.',
                )
              : ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(chartPlaylistProvider(seokey)),
                ),
        ),
        data: (playlist) => _ChartBody(playlist: playlist),
      ),
    );
  }
}

class _ChartBody extends ConsumerWidget {
  const _ChartBody({required this.playlist});
  final ProviderPlaylist playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = playlist.tracks;
    final chart = playlist.chart;
    final engine = ref.read(playbackEngineProvider);
    final playContext = PlaybackContext(
      kind: ContextType.chart,
      id: playlist.seokey,
    );
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: CollectionHeader(
            eyebrow: 'Chart',
            title: chart?.title ?? 'Chart',
            meta: [
              ?chart?.language,
              '${tracks.length} songs',
              if (chart?.playCount != null) '${chart!.playCount} plays',
            ].join(' • '),
            artwork: chart?.artwork,
            icon: Icons.leaderboard_rounded,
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
              if (tracks.isNotEmpty)
                IconButton.outlined(
                  tooltip: 'Add all to a playlist',
                  onPressed: () => showAddToPlaylistSheet(context, tracks),
                  icon: const Icon(Icons.playlist_add_rounded),
                ),
            ],
          ),
        ),
        if (tracks.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.music_off_rounded,
              title: 'No tracks in this chart',
            ),
          )
        else
          SliverList.builder(
            itemCount: tracks.length,
            itemBuilder: (context, i) => SongTile(
              song: tracks[i],
              onTap: () =>
                  engine.playSongs(tracks, index: i, context: playContext),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}
