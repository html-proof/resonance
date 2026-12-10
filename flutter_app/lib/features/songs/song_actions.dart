import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/entities/music.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../downloads/download_policy.dart';
import '../library/library_controllers.dart';
import '../player/application/player_providers.dart';
import '../playlists/add_to_playlist_sheet.dart';

/// Deep link to a song (`resonance://app/song/<seokey>`).
Uri songDeepLink(String seokey) => Uri(
  scheme: AppConstants.deepLinkScheme,
  host: AppConstants.deepLinkHost,
  path: '/song/$seokey',
);

/// Shares metadata, the Resonance deep link and (when the provider gave
/// one) the provider attribution link.
Future<void> shareSong(Song song) => SharePlus.instance.share(
  ShareParams(
    subject: song.title,
    text: [
      '${song.title} — ${song.artistLine}',
      songDeepLink(song.seokey).toString(),
      ?song.providerUrl,
    ].join('\n'),
  ),
);

Future<void> toggleFavorite(
  BuildContext context,
  WidgetRef ref,
  Song song,
) async {
  try {
    final added = await ref.read(favoritesProvider.notifier).toggle(song);
    if (context.mounted) {
      context.showMessage(
        added ? 'Added to Liked songs' : 'Removed from Liked songs',
      );
    }
  } on Object catch (error) {
    if (context.mounted) context.showMessage(describeError(error));
  }
}

/// [reason] and [onNotInterested] are given for recommended songs: the
/// sheet explains the pick and offers "Not interested".
Future<void> showSongActions(
  BuildContext context,
  Song song, {
  VoidCallback? onRemove,
  String? playlistId,
  String? reason,
  VoidCallback? onNotInterested,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (_) => _SongActionsSheet(
    song: song,
    onRemove: onRemove,
    parentContext: context,
    reason: reason,
    onNotInterested: onNotInterested,
  ),
);

class _SongActionsSheet extends ConsumerWidget {
  const _SongActionsSheet({
    required this.song,
    required this.parentContext,
    this.onRemove,
    this.reason,
    this.onNotInterested,
  });

  final Song song;
  final BuildContext parentContext;
  final VoidCallback? onRemove;
  final String? reason;
  final VoidCallback? onNotInterested;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final favorite = ref.watch(isFavoriteProvider(song.seokey));
    final engine = ref.read(playbackEngineProvider);

    void close() => Navigator.of(context).pop();

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: ArtworkWidget(artwork: song.artwork, size: 52),
              title: Text(
                song.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(song.artistLine, maxLines: 1),
            ),
            if (reason case final why? when why.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        why,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(),
            _Action(
              icon: Icons.play_arrow_rounded,
              label: 'Play',
              onTap: () {
                close();
                engine.playSong(song);
              },
            ),
            _Action(
              icon: Icons.playlist_play_rounded,
              label: 'Play next',
              onTap: () {
                close();
                engine.playNext([song]);
              },
            ),
            _Action(
              icon: Icons.queue_music_rounded,
              label: 'Add to queue',
              onTap: () {
                close();
                engine.addToQueue([song]);
              },
            ),
            _Action(
              icon: favorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              label: favorite
                  ? 'Remove from Liked songs'
                  : 'Add to Liked songs',
              onTap: () {
                close();
                toggleFavorite(parentContext, ref, song);
              },
            ),
            _Action(
              icon: Icons.playlist_add_rounded,
              label: 'Add to playlist',
              onTap: () {
                close();
                showAddToPlaylistSheet(parentContext, [song]);
              },
            ),
            if (onNotInterested != null)
              _Action(
                icon: Icons.thumb_down_alt_outlined,
                label: 'Not interested',
                onTap: () {
                  close();
                  onNotInterested!();
                },
              ),
            if (onRemove != null)
              _Action(
                icon: Icons.remove_circle_outline_rounded,
                label: 'Remove from this playlist',
                onTap: () {
                  close();
                  onRemove!();
                },
              ),
            if (song.album != null)
              _Action(
                icon: Icons.album_rounded,
                label: 'Go to album',
                onTap: () {
                  close();
                  parentContext.openAlbum(song.album!.seokey);
                },
              ),
            for (final artist in song.artists.take(3))
              _Action(
                icon: Icons.person_rounded,
                label: 'Go to ${artist.name}',
                onTap: () {
                  close();
                  parentContext.openArtist(artist.seokey);
                },
              ),
            _Action(
              icon: Icons.info_outline_rounded,
              label: 'Song details',
              onTap: () {
                close();
                parentContext.openSong(song.seokey);
              },
            ),
            _Action(
              icon: Icons.ios_share_rounded,
              label: 'Share',
              onTap: () {
                close();
                shareSong(song);
              },
            ),
            const Tooltip(
              message: downloadsDisabledReason,
              child: ListTile(
                enabled: false,
                leading: Icon(Icons.download_for_offline_outlined),
                title: Text('Download'),
                subtitle: Text('Not permitted for this catalogue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      ListTile(leading: Icon(icon), title: Text(label), onTap: onTap);
}
