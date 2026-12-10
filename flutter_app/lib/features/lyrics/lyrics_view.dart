import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/widgets/states.dart';
import '../player/application/player_providers.dart';
import 'lyrics.dart';

/// Lyrics for the current song: synchronized line highlighting and
/// auto-scroll for timed lyrics, plain text otherwise.
class LyricsView extends ConsumerWidget {
  const LyricsView({super.key, this.fullScreen = false});
  final bool fullScreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playerStateProvider.select((s) => s.currentSong));
    if (song == null) {
      return const EmptyState(
        icon: Icons.lyrics_outlined,
        title: 'Nothing playing',
      );
    }
    final lyrics = ref.watch(lyricsProvider(song));
    return lyrics.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorState(
        error: e,
        onRetry: () => ref.invalidate(lyricsProvider(song)),
      ),
      data: (data) => switch (data) {
        LyricsUnavailable(:final reason) => EmptyState(
          icon: Icons.lyrics_outlined,
          title: 'Lyrics unavailable',
          message: reason,
        ),
        PlainLyrics(:final text) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(height: 1.6),
          ),
        ),
        TimedLyrics() => TimedLyricsList(lyrics: data, fullScreen: fullScreen),
      },
    );
  }
}

class TimedLyricsList extends ConsumerStatefulWidget {
  const TimedLyricsList({
    super.key,
    required this.lyrics,
    this.fullScreen = false,
  });
  final TimedLyrics lyrics;
  final bool fullScreen;

  @override
  ConsumerState<TimedLyricsList> createState() => _TimedLyricsListState();
}

class _TimedLyricsListState extends ConsumerState<TimedLyricsList> {
  final _keys = <int, GlobalKey>{};
  int _current = -1;
  bool _userScrolling = false;
  Timer? _resumeFollow;

  @override
  void dispose() {
    _resumeFollow?.cancel();
    super.dispose();
  }

  void _follow(int index) {
    if (index == _current) return;
    _current = index;
    if (_userScrolling || index < 0) return;
    final key = _keys[index];
    final ctx = key?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.4,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final position =
        ref.watch(positionProvider).value?.position ?? Duration.zero;
    final index = widget.lyrics.indexAt(position);
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow(index));
    final theme = Theme.of(context);
    final style =
        (widget.fullScreen
                ? theme.textTheme.headlineSmall
                : theme.textTheme.titleLarge)
            ?.copyWith(fontWeight: FontWeight.w800, height: 1.35);

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n is ScrollStartNotification && n.dragDetails != null) {
          _resumeFollow?.cancel();
          _userScrolling = true;
        } else if (n is ScrollEndNotification && _userScrolling) {
          // Follow the sung line again a moment after the user lets go.
          _resumeFollow?.cancel();
          _resumeFollow = Timer(
            const Duration(seconds: 3),
            () => _userScrolling = false,
          );
        }
        return false;
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < widget.lyrics.lines.length; i++)
              Padding(
                key: _keys.putIfAbsent(i, GlobalKey.new),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: GestureDetector(
                  onTap: () => ref
                      .read(playbackEngineProvider)
                      .seek(widget.lyrics.lines[i].time),
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: style!.copyWith(
                      color: i == index
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurface.withValues(
                              alpha: i < index ? 0.45 : 0.3,
                            ),
                    ),
                    child: Text(
                      widget.lyrics.lines[i].text.isEmpty
                          ? '♪'
                          : widget.lyrics.lines[i].text,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LyricsScreen extends ConsumerWidget {
  const LyricsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playerStateProvider.select((s) => s.currentSong));
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lyrics'),
            if (song != null)
              Text(
                '${song.title} • ${song.artistLine}',
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
      body: const LyricsView(fullScreen: true),
    );
  }
}
