import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/music.dart';
import '../../../shared/extensions/navigation.dart';
import '../../../shared/widgets/artwork.dart';
import '../../../shared/widgets/song_tile.dart';
import '../../lyrics/lyrics_view.dart';
import '../../playlists/add_to_playlist_sheet.dart';
import '../../settings/settings_controller.dart';
import '../../songs/song_actions.dart';
import '../application/player_providers.dart';
import '../application/player_state.dart';
import 'player_widgets.dart';

/// Colour scheme extracted from the current artwork.
final artworkSchemeProvider = FutureProvider.family<ColorScheme?, String>((
  ref,
  url,
) async {
  try {
    return await ColorScheme.fromImageProvider(
      provider: CachedNetworkImageProvider(url),
      brightness: Brightness.dark,
    );
  } on Object {
    return null;
  }
});

class FullPlayerScreen extends ConsumerWidget {
  const FullPlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playerStateProvider.select((s) => s.currentSong));
    if (song == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Nothing is playing')),
      );
    }
    final artUrl = song.artwork.bestFor(600);
    final useArtwork = ref.watch(
      localSettingsProvider.select((s) => s.artworkAccent),
    );
    final base = Theme.of(context);
    final extracted = useArtwork && artUrl != null
        ? ref.watch(artworkSchemeProvider(artUrl)).value
        : null;
    final scheme = extracted ?? base.colorScheme;
    final theme = base.copyWith(
      colorScheme: scheme.copyWith(surface: base.colorScheme.surface),
    );

    return Theme(
      data: theme,
      child: Scaffold(
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(scheme.primaryContainer, Colors.black, 0.35)!,
                base.colorScheme.surface,
              ],
              stops: const [0.0, 0.75],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final header = _Header(song: song);
                if (wide) {
                  return Column(
                    children: [
                      header,
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: _PlayerBody(song: song, maxArt: 420),
                            ),
                            const VerticalDivider(width: 1),
                            const Expanded(child: LyricsView()),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return Column(
                  children: [
                    header,
                    Expanded(
                      child: _PlayerBody(
                        song: song,
                        maxArt: constraints.maxWidth - 48,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.song});
  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contextLabel = ref.watch(
      playerStateProvider.select((s) => s.context?.kind.name),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'PLAYING FROM ${(contextLabel ?? 'your queue').toUpperCase()}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(letterSpacing: 1.2),
                ),
                if (song.album != null)
                  Text(
                    song.album!.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () => _showMore(context, ref, song),
          ),
        ],
      ),
    );
  }
}

class _PlayerBody extends ConsumerWidget {
  const _PlayerBody({required this.song, required this.maxArt});
  final Song song;
  final double maxArt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final status = ref.watch(playerStateProvider.select((s) => s.status));
    final unavailable = ref.watch(
      playerStateProvider.select((s) => s.unavailableMessage),
    );
    final error = ref.watch(
      playerStateProvider.select(
        (s) => s.status == PlayerStatus.error ? s.errorMessage : null,
      ),
    );
    final size = maxArt.clamp(160.0, 420.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final artSize = size.clamp(120.0, constraints.maxHeight * 0.48);
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const SizedBox(height: 12),
                GestureDetector(
                  onHorizontalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v < -300) ref.read(playbackEngineProvider).next();
                    if (v > 300) ref.read(playbackEngineProvider).previous();
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween(begin: 0.94, end: 1.0).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Container(
                      key: ValueKey(song.seokey),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.45),
                            blurRadius: 36,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: ArtworkWidget(
                        artwork: song.artwork,
                        size: artSize,
                        radius: 20,
                        heroTag: 'now-playing-art',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (song.isExplicit) const ExplicitBadge(),
                              Flexible(
                                child: GestureDetector(
                                  onTap: song.artists.isEmpty
                                      ? null
                                      : () => context.openArtist(
                                          song.artists.first.seokey,
                                        ),
                                  child: Text(
                                    song.artistLine,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    FavoriteButton(song: song, size: 30),
                  ],
                ),
                if (unavailable != null || error != null) ...[
                  const SizedBox(height: 14),
                  _Notice(
                    message: unavailable ?? error!,
                    isError: unavailable == null,
                    onRetry: status == PlayerStatus.error
                        ? ref.read(playbackEngineProvider).play
                        : null,
                  ),
                ],
                const SizedBox(height: 18),
                const SeekBar(),
                const SizedBox(height: 8),
                const TransportControls(),
                const SizedBox(height: 14),
                const _BottomActions(),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, required this.isError, this.onRetry});
  final String message;
  final bool isError;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color:
            (isError ? scheme.errorContainer : scheme.surfaceContainerHighest)
                .withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.info_outline_rounded,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _BottomActions extends ConsumerWidget {
  const _BottomActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quality = ref.watch(
      playerStateProvider.select((s) => s.source?.quality ?? s.quality),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: () => showQualitySelector(context, ref),
          icon: const Icon(Icons.high_quality_outlined, size: 20),
          label: Text(quality.label),
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Lyrics',
              onPressed: context.openLyrics,
              icon: const Icon(Icons.lyrics_outlined),
            ),
            IconButton(
              tooltip: 'Queue',
              onPressed: context.openQueue,
              icon: const Icon(Icons.queue_music_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

void _showMore(BuildContext context, WidgetRef ref, Song song) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        final state = ref.watch(playerStateProvider);
        final engine = ref.read(playbackEngineProvider);
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.volume_up_rounded),
                  title: const Text('Volume'),
                  subtitle: Slider(
                    value: state.volume,
                    onChanged: engine.setVolume,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.speed_rounded),
                  title: const Text('Playback speed'),
                  subtitle: Wrap(
                    spacing: 6,
                    children: [
                      for (final speed in const [0.75, 1.0, 1.25, 1.5, 2.0])
                        ChoiceChip(
                          label: Text('${speed}x'),
                          selected: state.speed == speed,
                          onSelected: (_) => engine.setSpeed(speed),
                        ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.playlist_add_rounded),
                  title: const Text('Add to playlist'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    showAddToPlaylistSheet(context, [song]);
                  },
                ),
                if (song.album != null)
                  ListTile(
                    leading: const Icon(Icons.album_rounded),
                    title: const Text('Go to album'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.openAlbum(song.album!.seokey);
                    },
                  ),
                for (final artist in song.artists.take(2))
                  ListTile(
                    leading: const Icon(Icons.person_rounded),
                    title: Text('Go to ${artist.name}'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.openArtist(artist.seokey);
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.ios_share_rounded),
                  title: const Text('Share'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    shareSong(song);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.stop_circle_outlined),
                  title: const Text('Stop playback'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    engine.stop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
