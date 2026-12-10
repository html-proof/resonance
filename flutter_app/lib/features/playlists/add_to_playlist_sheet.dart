import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../../shared/widgets/states.dart';
import '../library/library_controllers.dart';
import 'playlist_dialogs.dart';

Future<void> showAddToPlaylistSheet(BuildContext context, List<Song> songs) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _AddToPlaylistSheet(songs: songs, parentContext: context),
    );

class _AddToPlaylistSheet extends ConsumerWidget {
  const _AddToPlaylistSheet({required this.songs, required this.parentContext});
  final List<Song> songs;
  final BuildContext parentContext;

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
  ) async {
    Navigator.of(context).pop();
    try {
      final result = await ref
          .read(playlistsProvider.notifier)
          .addSongs(playlist.id, songs);
      if (!parentContext.mounted) return;
      final message = result.added.isEmpty
          ? 'Already in ${playlist.name}'
          : result.skippedDuplicates.isEmpty
          ? 'Added to ${playlist.name}'
          : 'Added ${result.added.length}, skipped ${result.skippedDuplicates.length} already in ${playlist.name}';
      parentContext.showMessage(message);
    } on Object catch (error) {
      if (parentContext.mounted) {
        parentContext.showMessage(describeError(error));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);
    final height = MediaQuery.sizeOf(context).height * 0.6;
    return SafeArea(
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      songs.length == 1
                          ? 'Add to playlist'
                          : 'Add ${songs.length} songs to playlist',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.add_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              title: const Text('New playlist'),
              onTap: () async {
                final created = await showCreatePlaylistDialog(context, ref);
                if (created != null && context.mounted) {
                  await _add(context, ref, created);
                }
              },
            ),
            Expanded(
              child: playlists.when(
                loading: () => const LoadingSkeleton.list(count: 4),
                error: (e, _) => ErrorState(
                  error: e,
                  compact: true,
                  onRetry: () => ref.invalidate(playlistsProvider),
                ),
                data: (items) {
                  final own = items.where((p) => p.isOwner).toList();
                  if (own.isEmpty) {
                    return const EmptyState(
                      icon: Icons.queue_music_rounded,
                      title: 'No playlists yet',
                      message: 'Create one to start collecting songs.',
                      compact: true,
                    );
                  }
                  return ListView.builder(
                    itemCount: own.length,
                    itemBuilder: (context, i) {
                      final p = own[i];
                      return ListTile(
                        leading: ArtworkWidget(
                          url: p.coverImage,
                          size: 48,
                          radius: 8,
                          icon: Icons.queue_music_rounded,
                        ),
                        title: Text(p.name, maxLines: 1),
                        subtitle: Text('${p.trackCount} songs'),
                        onTap: () => _add(context, ref, p),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
