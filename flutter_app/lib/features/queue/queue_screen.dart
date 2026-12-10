import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/music.dart';
import '../../shared/widgets/artwork.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../player/application/player_providers.dart';
import '../player/presentation/player_widgets.dart';

/// The play queue, kept in sync with the server session.
///
/// With shuffle off the upcoming songs can be reordered and removed. With
/// shuffle on the server decides the order, so the shuffled preview is shown
/// and reordering is disabled (removal still works).
class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playerStateProvider);
    final engine = ref.read(playbackEngineProvider);
    final theme = Theme.of(context);
    final current = state.currentIndex ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Queue'),
        actions: [
          if (state.queue.length > 1)
            TextButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear queue?'),
                    content: const Text(
                      'Everything except the song that is playing is removed.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                );
                if (ok ?? false) await engine.clearQueue();
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: !state.hasTrack
          ? const EmptyState(
              icon: Icons.queue_music_rounded,
              title: 'Your queue is empty',
              message: 'Play an album, playlist or song to fill it.',
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'Now playing',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                if (state.currentSong != null)
                  SliverToBoxAdapter(
                    child: SongTile(
                      song: state.currentSong!,
                      onTap: engine.togglePlayPause,
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Up next',
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                state.shuffle
                                    ? 'Shuffled by the server — turn shuffle off to reorder'
                                    : '${state.upNextTotal} songs',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const ShuffleButton(),
                        const RepeatButton(),
                      ],
                    ),
                  ),
                ),
                if (state.shuffle)
                  SliverList.builder(
                    itemCount: state.upNext.length,
                    itemBuilder: (context, i) {
                      final seokey = state.upNext[i];
                      return _QueueEntry(
                        key: ValueKey('upnext-$i-$seokey'),
                        seokey: seokey,
                        onTap: () => engine.jumpToUpNext(i),
                        onRemove: () {
                          final index = state.queue.indexOf(
                            seokey,
                            current + 1,
                          );
                          final target = index >= 0
                              ? index
                              : state.queue.indexOf(seokey);
                          if (target >= 0) engine.removeFromQueue(target);
                        },
                      );
                    },
                  )
                else
                  SliverReorderableList(
                    itemCount: state.queue.length - current - 1 < 0
                        ? 0
                        : state.queue.length - current - 1,
                    // Indices are relative to the songs after the current
                    // one; onReorderItem already adjusts for the removal.
                    onReorderItem: (from, to) => engine.moveInQueue(
                      current + 1 + from,
                      current + 1 + to,
                    ),
                    itemBuilder: (context, i) {
                      final index = current + 1 + i;
                      final seokey = state.queue[index];
                      return _QueueEntry(
                        key: ValueKey('q-$index-$seokey'),
                        seokey: seokey,
                        reorderIndex: i,
                        onTap: () => engine.jumpTo(index),
                        onRemove: () => engine.removeFromQueue(index),
                      );
                    },
                  ),
                if (state.shuffle && state.upNextTotal > state.upNext.length)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'and ${state.upNextTotal - state.upNext.length} more',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ),
                if (!state.shuffle && current > 0) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
                      child: Text(
                        'Earlier in this queue',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ),
                  SliverList.builder(
                    itemCount: current,
                    itemBuilder: (context, i) => Opacity(
                      opacity: 0.6,
                      child: _QueueEntry(
                        key: ValueKey('h-$i'),
                        seokey: state.queue[i],
                        onTap: () => engine.jumpTo(i),
                        onRemove: () => engine.removeFromQueue(i),
                      ),
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
    );
  }
}

class _QueueEntry extends ConsumerWidget {
  const _QueueEntry({
    super.key,
    required this.seokey,
    required this.onTap,
    required this.onRemove,
    this.reorderIndex,
  });

  final String seokey;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final int? reorderIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final known = ref.watch(queueSongProvider(seokey));
    final Song? song =
        known ?? ref.watch(queueSongLoaderProvider(seokey)).value;
    final tile = ListTile(
      onTap: onTap,
      leading: ArtworkWidget(artwork: song?.artwork, size: 44, radius: 6),
      title: Text(
        song?.title ?? seokey,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(song?.artistLine ?? '', maxLines: 1),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Remove from queue',
            onPressed: onRemove,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          if (reorderIndex != null)
            ReorderableDragStartListener(
              index: reorderIndex!,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.drag_handle_rounded),
              ),
            ),
        ],
      ),
    );
    return Dismissible(
      key: ValueKey('dismiss-${key.toString()}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Theme.of(context).colorScheme.errorContainer,
        child: const Icon(Icons.delete_outline_rounded),
      ),
      onDismissed: (_) => onRemove(),
      child: Material(type: MaterialType.transparency, child: tile),
    );
  }
}
