import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/errors/app_exception.dart';
import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/library.dart';
import '../../domain/usecases/catalog_usecases.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/paged.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../library/library_controllers.dart';
import '../player/application/player_providers.dart';

/// `GET /library/history`, newest first, loaded page by page as the user
/// scrolls. Plays are recorded by the server from playback events, so the
/// client never posts history itself.
class HistoryController extends PagedController<HistoryEntry> {
  @override
  Future<PageResult<HistoryEntry>> fetchPage(int page) async {
    final result = await ref
        .read(libraryRepositoryProvider)
        .history(page: page);
    return (
      items: result.items,
      hasMore: result.meta.hasMore,
      total: result.meta.total,
    );
  }

  Future<void> clear() async {
    await ref.read(libraryRepositoryProvider).clearHistory();
    if (!ref.mounted) return;
    replaceItems(const [], hasMore: false);
    ref.invalidate(recentlyPlayedProvider);
  }
}

final historyProvider =
    AsyncNotifierProvider.autoDispose<
      HistoryController,
      PagedItems<HistoryEntry>
    >(HistoryController.new);

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear listening history?'),
        content: const Text(
          'Your play history and recently played items are deleted on all '
          'devices. Recommendations start fresh.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(historyProvider.notifier).clear();
      if (context.mounted) context.showMessage('History cleared');
    } on Object catch (error) {
      if (context.mounted) context.showMessage(describeError(error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final hasItems = history.value?.items.isNotEmpty ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Listening history'),
        actions: [
          if (hasItems)
            IconButton(
              tooltip: 'Clear history',
              onPressed: () => _confirmClear(context, ref),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: history.when(
        skipLoadingOnRefresh: true,
        loading: () => const LoadingSkeleton.list(),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(historyProvider),
        ),
        data: (paged) {
          if (paged.items.isEmpty) {
            return const EmptyState(
              icon: Icons.history_toggle_off_rounded,
              title: 'Nothing played yet',
              message: 'Songs you listen to for a few seconds appear here.',
            );
          }
          final rows = _withDayHeaders(paged.items);
          final songs = uniqueSongs(paged.items.map((e) => e.song));
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(historyProvider),
            child: ListView.builder(
              itemCount: rows.length + 1,
              itemBuilder: (context, i) {
                if (i == rows.length) {
                  return PagedFooter(
                    state: paged,
                    onLoadMore: () =>
                        ref.read(historyProvider.notifier).loadMore(),
                  );
                }
                final row = rows[i];
                if (row is String) {
                  return SectionHeader(
                    title: row,
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                  );
                }
                final entry = row as HistoryEntry;
                final song = entry.song;
                if (song == null) {
                  return ListTile(
                    leading: const Icon(Icons.music_off_rounded),
                    title: const Text('Song no longer available'),
                    subtitle: Text(formatRelative(entry.playedAt)),
                  );
                }
                return SongTile(
                  song: song,
                  subtitle: [
                    song.artistLine,
                    DateFormat.jm().format(entry.playedAt.toLocal()),
                    if (!entry.completed && entry.durationSeconds != null)
                      '${formatDuration(Duration(seconds: entry.progressSeconds))} played',
                  ].join(' • '),
                  onTap: () => ref
                      .read(playbackEngineProvider)
                      .playSongs(songs, index: songs.indexOf(song)),
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Interleaves "Today", "Yesterday" and date headers.
  static List<Object> _withDayHeaders(List<HistoryEntry> entries) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    String label(DateTime t) {
      final local = t.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      final diff = today.difference(day).inDays;
      if (diff == 0) return 'Today';
      if (diff == 1) return 'Yesterday';
      return DateFormat.yMMMMEEEEd().format(day);
    }

    final rows = <Object>[];
    String? last;
    for (final e in entries) {
      final l = label(e.playedAt);
      if (l != last) {
        rows.add(l);
        last = l;
      }
      rows.add(e);
    }
    return rows;
  }
}
