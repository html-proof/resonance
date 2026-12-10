import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/requests.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import '../../domain/entities/playback.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../../shared/widgets/collection_header.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../albums/album_screen.dart';
import '../library/library_controllers.dart';
import '../player/application/player_providers.dart';
import 'playlist_dialogs.dart';

/// A Resonance playlist. Owners can edit details, remove and reorder
/// tracks; every change is applied optimistically and rolled back if the
/// server rejects it.
class PlaylistScreen extends ConsumerStatefulWidget {
  const PlaylistScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends ConsumerState<PlaylistScreen> {
  bool _reordering = false;

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(playlistDetailProvider(widget.id));
    final playlist = detail.value;
    return Scaffold(
      extendBodyBehindAppBar: !_reordering,
      appBar: AppBar(
        backgroundColor: _reordering ? null : Colors.transparent,
        title: _reordering ? const Text('Reorder songs') : null,
        actions: [
          if (_reordering)
            TextButton(
              onPressed: () => setState(() => _reordering = false),
              child: const Text('Done'),
            )
          else if (playlist != null)
            _PlaylistMenu(
              playlist: playlist,
              onReorder: playlist.isOwner && playlist.tracks.length > 1
                  ? () => setState(() => _reordering = true)
                  : null,
            ),
        ],
      ),
      body: detail.when(
        skipLoadingOnRefresh: true,
        loading: () => const DetailSkeleton(),
        error: (error, _) => Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + kToolbarHeight,
          ),
          child: error is ApiException && error.kind == ApiErrorKind.notFound
              ? EmptyState(
                  icon: Icons.lock_outline_rounded,
                  title: 'Playlist not found',
                  message: 'It may have been deleted, or it is private to its owner.',
                  action: FilledButton(
                    onPressed: () => context.go('/library'),
                    child: const Text('Go to your library'),
                  ),
                )
              : ErrorState(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(playlistDetailProvider(widget.id)),
                ),
        ),
        data: (playlist) => _reordering
            ? _ReorderList(playlist: playlist)
            : _PlaylistBody(playlist: playlist),
      ),
    );
  }
}

class _PlaylistBody extends ConsumerWidget {
  const _PlaylistBody({required this.playlist});
  final PlaylistDetail playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = playlist.playableSongs;
    final engine = ref.read(playbackEngineProvider);
    final playContext = PlaybackContext(
      kind: ContextType.playlist,
      id: playlist.id,
    );
    final total = songs.fold<int>(0, (s, x) => s + (x.durationSeconds ?? 0));
    final meta = [
      playlist.isOwner ? 'By you' : 'By ${playlist.owner.username}',
      pluralize(playlist.trackCount, 'song'),
      if (total > 0) formatTotalDuration(total),
      playlist.isPublic ? 'Public' : 'Private',
    ].join(' • ');

    return RefreshIndicator(
      onRefresh: () async =>
          ref.invalidate(playlistDetailProvider(playlist.id)),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: CollectionHeader(
              eyebrow: 'Playlist',
              title: playlist.name,
              subtitle: playlist.description,
              meta: meta,
              artwork: playlist.coverImage == null ? playlist.artwork : null,
              imageUrl: playlist.coverImage,
              icon: Icons.queue_music_rounded,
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
              actions: [
                IconButton.outlined(
                  tooltip: 'Share',
                  onPressed: () => _share(context, playlist),
                  icon: const Icon(Icons.ios_share_rounded),
                ),
                if (playlist.isOwner)
                  IconButton.outlined(
                    tooltip: 'Edit details',
                    onPressed: () => showEditPlaylistDialog(context, playlist),
                    icon: const Icon(Icons.edit_outlined),
                  ),
              ],
            ),
          ),
          if (playlist.tracks.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.library_music_outlined,
                title: 'This playlist is empty',
                message: playlist.isOwner
                    ? 'Find songs in Search and choose "Add to playlist".'
                    : null,
                action: playlist.isOwner
                    ? FilledButton.tonal(
                        onPressed: () => context.go('/search'),
                        child: const Text('Find songs'),
                      )
                    : null,
              ),
            )
          else
            SliverList.builder(
              itemCount: playlist.tracks.length,
              itemBuilder: (context, i) {
                final track = playlist.tracks[i];
                final song = track.song;
                if (song == null) {
                  return ListTile(
                    leading: const ArtworkWidget(size: 48, radius: 8),
                    title: const Text('Unavailable song'),
                    subtitle: Text(track.songSeokey),
                    trailing: playlist.isOwner
                        ? IconButton(
                            tooltip: 'Remove',
                            onPressed: () =>
                                _remove(context, ref, playlist.id, track),
                            icon: const Icon(Icons.remove_circle_outline),
                          )
                        : null,
                  );
                }
                final tile = SongTile(
                  song: song,
                  playlistId: playlist.isOwner ? playlist.id : null,
                  onRemove: playlist.isOwner
                      ? () => _remove(context, ref, playlist.id, track)
                      : null,
                  onTap: () => engine.playSongs(
                    songs,
                    index: songs.indexOf(song),
                    context: playContext,
                  ),
                );
                if (!playlist.isOwner) return tile;
                return Dismissible(
                  key: ValueKey('pl-${track.songSeokey}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Theme.of(context).colorScheme.errorContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete_outline_rounded),
                  ),
                  onDismissed: (_) => _remove(context, ref, playlist.id, track),
                  child: tile,
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

Future<void> _remove(
  BuildContext context,
  WidgetRef ref,
  String id,
  PlaylistTrack track,
) async {
  try {
    await ref
        .read(playlistDetailProvider(id).notifier)
        .removeTrack(track.songSeokey);
    if (context.mounted) {
      context.showMessage('Removed ${track.song?.title ?? 'song'}');
    }
  } on Object catch (error) {
    if (context.mounted) context.showMessage(describeError(error));
  }
}

Future<void> _share(BuildContext context, PlaylistDetail playlist) async {
  if (!playlist.isPublic) {
    context.showMessage(
      'This playlist is private. Make it public so others can open the link.',
    );
  }
  await SharePlus.instance.share(
    ShareParams(
      subject: playlist.name,
      text: '${playlist.name}\nresonance://app/playlist/${playlist.id}',
    ),
  );
}

class _PlaylistMenu extends ConsumerWidget {
  const _PlaylistMenu({required this.playlist, required this.onReorder});
  final PlaylistDetail playlist;
  final VoidCallback? onReorder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'More',
      onSelected: (value) async {
        final engine = ref.read(playbackEngineProvider);
        switch (value) {
          case 'queue':
            await engine.addToQueue(playlist.playableSongs);
            if (context.mounted) context.showMessage('Added to queue');
          case 'reorder':
            onReorder?.call();
          case 'visibility':
            try {
              await ref
                  .read(playlistsProvider.notifier)
                  .edit(
                    playlist.id,
                    UpdatePlaylistRequest(isPublic: !playlist.isPublic),
                  );
              if (context.mounted) {
                context.showMessage(
                  playlist.isPublic
                      ? 'Playlist is now private'
                      : 'Playlist is now public',
                );
              }
            } on Object catch (error) {
              if (context.mounted) context.showMessage(describeError(error));
            }
          case 'delete':
            await _confirmDelete(context, ref);
        }
      },
      itemBuilder: (_) => [
        if (playlist.playableSongs.isNotEmpty)
          const PopupMenuItem(value: 'queue', child: Text('Add to queue')),
        if (onReorder != null)
          const PopupMenuItem(value: 'reorder', child: Text('Reorder songs')),
        if (playlist.isOwner) ...[
          PopupMenuItem(
            value: 'visibility',
            child: Text(playlist.isPublic ? 'Make private' : 'Make public'),
          ),
          const PopupMenuItem(value: 'delete', child: Text('Delete playlist')),
        ],
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete playlist?'),
        content: Text(
          '"${playlist.name}" will be deleted for good. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final router = GoRouter.of(context);
    try {
      await ref.read(playlistsProvider.notifier).delete(playlist.id);
      if (context.mounted) context.showMessage('Deleted "${playlist.name}"');
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/library');
      }
    } on Object catch (error) {
      if (context.mounted) context.showMessage(describeError(error));
    }
  }
}

class _ReorderList extends ConsumerWidget {
  const _ReorderList({required this.playlist});
  final PlaylistDetail playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = playlist.tracks;
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 32),
      itemCount: tracks.length,
      onReorderItem: (from, to) async {
        try {
          await ref
              .read(playlistDetailProvider(playlist.id).notifier)
              .moveTrack(from, to);
        } on Object catch (error) {
          if (context.mounted) context.showMessage(describeError(error));
        }
      },
      itemBuilder: (context, i) {
        final track = tracks[i];
        final Song? song = track.song;
        return ListTile(
          key: ValueKey('reorder-${track.songSeokey}'),
          leading: ArtworkWidget(artwork: song?.artwork, size: 44, radius: 8),
          title: Text(
            song?.title ?? 'Unavailable song',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            song?.artistLine ?? track.songSeokey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: ReorderableDragStartListener(
            index: i,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.drag_handle_rounded),
            ),
          ),
        );
      },
    );
  }
}
