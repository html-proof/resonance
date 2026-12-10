import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/music.dart';
import '../../domain/entities/playback.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../albums/album_screen.dart';
import '../artists/artist_screen.dart';
import '../downloads/download_policy.dart';
import '../library/library_controllers.dart';
import '../player/application/player_providers.dart';
import '../playlists/add_to_playlist_sheet.dart';
import 'song_actions.dart';

final songDetailProvider = FutureProvider.autoDispose
    .family<SongDetail, String>(
      (ref, seokey) => ref.watch(catalogRepositoryProvider).song(seokey),
    );

/// Song metadata exactly as the catalogue reports it; rows without data
/// are omitted rather than guessed.
class SongDetailScreen extends ConsumerWidget {
  const SongDetailScreen({super.key, required this.seokey});
  final String seokey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(songDetailProvider(seokey));
    return Scaffold(
      appBar: AppBar(title: const Text('Song')),
      body: detail.when(
        loading: () => const DetailSkeleton(),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(songDetailProvider(seokey)),
        ),
        data: (detail) => _SongBody(detail: detail),
      ),
    );
  }
}

class _SongBody extends ConsumerWidget {
  const _SongBody({required this.detail});
  final SongDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = detail.song;
    final playback = detail.playback;
    final theme = Theme.of(context);
    final engine = ref.read(playbackEngineProvider);
    final favorite = ref.watch(isFavoriteProvider(song.seokey));
    final wide = MediaQuery.sizeOf(context).width >= 720;

    final rows = <(String, String)>[
      if (song.duration != null) ('Duration', formatDuration(song.duration)),
      if (song.album != null) ('Album', song.album!.title),
      if (formatReleaseDate(song.releaseDate).isNotEmpty)
        ('Released', formatReleaseDate(song.releaseDate)),
      if (song.language != null) ('Language', song.language!),
      if (song.genres.isNotEmpty) ('Genre', song.genres.join(', ')),
      if (song.label != null) ('Label', song.label!),
      if (song.playCount != null) ('Plays', song.playCount!),
      if (song.favoriteCount != null)
        ('Favourites', compactCount(song.favoriteCount!)),
      if (song.isExplicit) ('Content', 'Explicit'),
    ];

    final header = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          song.title,
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          children: [
            for (final (i, artist) in song.artists.indexed)
              ArtistChip(
                artist: artist,
                imageUrl: i == 0 ? song.artistImage : null,
              ),
            if (song.artists.isEmpty && song.artistLine.isNotEmpty)
              Chip(label: Text(song.artistLine)),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: playback.available
                  ? () => engine.playSong(song)
                  : null,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Play'),
            ),
            IconButton.outlined(
              tooltip: favorite ? 'Remove from Liked songs' : 'Like',
              onPressed: () => toggleFavorite(context, ref, song),
              icon: Icon(
                favorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: favorite ? theme.colorScheme.primary : null,
              ),
            ),
            IconButton.outlined(
              tooltip: 'Play next',
              onPressed: () async {
                await engine.playNext([song]);
                if (context.mounted) context.showMessage('Playing next');
              },
              icon: const Icon(Icons.playlist_play_rounded),
            ),
            IconButton.outlined(
              tooltip: 'Add to a playlist',
              onPressed: () => showAddToPlaylistSheet(context, [song]),
              icon: const Icon(Icons.playlist_add_rounded),
            ),
            IconButton.outlined(
              tooltip: 'Share',
              onPressed: () => shareSong(song),
              icon: const Icon(Icons.ios_share_rounded),
            ),
            const Tooltip(
              message: downloadsDisabledReason,
              child: IconButton.outlined(
                onPressed: null,
                icon: Icon(Icons.download_for_offline_outlined),
              ),
            ),
          ],
        ),
      ],
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: [
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ArtworkWidget(artwork: song.artwork, size: 240, radius: 20),
              const SizedBox(width: 28),
              Expanded(child: header),
            ],
          )
        else ...[
          Center(
            child: ArtworkWidget(artwork: song.artwork, size: 260, radius: 20),
          ),
          const SizedBox(height: 20),
          header,
        ],
        const SizedBox(height: 24),
        _AvailabilityCard(availability: playback),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              for (final (label, value) in rows)
                ListTile(
                  dense: true,
                  title: Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  trailing: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  onTap: label == 'Album' && song.album != null
                      ? () => context.openAlbum(song.album!.seokey)
                      : null,
                ),
            ],
          ),
        ),
        if (song.providerUrl != null) ...[
          const SizedBox(height: 12),
          Text(
            'Metadata from the catalogue provider.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (song.album != null) ...[
          const SizedBox(height: 8),
          _MoreFromAlbum(album: song.album!, current: song.seokey),
        ],
      ],
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({required this.availability});
  final PlaybackAvailability availability;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final available = availability.available;
    final qualities = availability.qualities.where((q) => q != Quality.auto);
    return Card(
      color: available
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.45)
          : theme.colorScheme.errorContainer.withValues(alpha: 0.45),
      child: ListTile(
        leading: Icon(
          available ? Icons.check_circle_rounded : Icons.block_rounded,
        ),
        title: Text(available ? 'Available to stream' : 'Not playable here'),
        subtitle: Text(
          available
              ? qualities.isEmpty
                    ? 'Quality is chosen by the server.'
                    : 'Qualities: ${qualities.map((q) => q.label).join(', ')}'
              : (availability.message ??
                    'The server reported no authorized source for this song.'),
        ),
      ),
    );
  }
}

class _MoreFromAlbum extends ConsumerWidget {
  const _MoreFromAlbum({required this.album, required this.current});
  final AlbumRef album;
  final String current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(albumProvider(album.seokey));
    return data.maybeWhen(
      data: (a) {
        final tracks = a.tracks ?? const <Song>[];
        final others = tracks.where((s) => s.seokey != current).take(5);
        if (others.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'More from ${a.title}',
              padding: const EdgeInsets.fromLTRB(0, 24, 0, 8),
              actionLabel: 'Album',
              onAction: () => context.openAlbum(a.seokey),
            ),
            for (final s in others)
              SongTile(
                song: s,
                onTap: () => ref
                    .read(playbackEngineProvider)
                    .playSongs(
                      tracks,
                      index: tracks.indexOf(s),
                      context: PlaybackContext(
                        kind: ContextType.album,
                        id: a.seokey,
                      ),
                    ),
              ),
          ],
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}
