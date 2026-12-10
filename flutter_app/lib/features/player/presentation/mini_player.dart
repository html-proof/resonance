import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/extensions/navigation.dart';
import '../../../shared/widgets/artwork.dart';
import '../application/player_providers.dart';
import '../application/player_state.dart';
import 'player_widgets.dart';

/// Compact player above the bottom navigation. Tap to open the full player.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playerStateProvider.select((s) => s.currentSong));
    final (hasNext, unavailable) = ref.watch(
      playerStateProvider.select(
        (s) => (s.hasNext && !s.busy, s.status == PlayerStatus.unavailable),
      ),
    );
    if (song == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: Material(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: context.openPlayer,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 4, 6),
                child: Row(
                  children: [
                    ArtworkWidget(
                      artwork: song.artwork,
                      size: 44,
                      radius: 8,
                      heroTag: 'now-playing-art',
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            unavailable
                                ? 'Playback unavailable'
                                : song.artistLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: unavailable
                                  ? scheme.tertiary
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FavoriteButton(song: song, size: 22),
                    const PlayPauseButton(size: 44, filled: false),
                    IconButton(
                      tooltip: 'Next',
                      onPressed: hasNext
                          ? ref.read(playbackEngineProvider).next
                          : null,
                      icon: const Icon(Icons.skip_next_rounded),
                    ),
                  ],
                ),
              ),
              const _ProgressLine(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressLine extends ConsumerWidget {
  const _ProgressLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(positionProvider).value ?? PositionData.zero;
    final total = data.duration?.inMilliseconds ?? 0;
    final value = total <= 0 ? 0.0 : data.position.inMilliseconds / total;
    return LinearProgressIndicator(
      value: value.clamp(0.0, 1.0),
      minHeight: 2,
      backgroundColor: Colors.transparent,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }
}

/// Persistent desktop / tablet / web player bar.
class PlayerBar extends ConsumerWidget {
  const PlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playerStateProvider.select((s) => s.currentSong));
    if (song == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final volume = ref.watch(playerStateProvider.select((s) => s.volume));
    final unavailable = ref.watch(
      playerStateProvider.select((s) => s.unavailableMessage),
    );
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return Material(
      color: scheme.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: Container(
          height: 88,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: InkWell(
                  onTap: context.openPlayer,
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      ArtworkWidget(artwork: song.artwork, size: 56, radius: 8),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              unavailable ?? song.artistLine,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: unavailable != null
                                    ? scheme.tertiary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FavoriteButton(song: song, size: 20),
                    ],
                  ),
                ),
              ),
              const Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 44,
                      child: TransportControls(playSize: 40, iconSize: 26),
                    ),
                    SizedBox(height: 2),
                    SizedBox(height: 18, child: SeekBar(compact: true)),
                  ],
                ),
              ),
              if (wide)
                Expanded(
                  flex: 3,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'Quality',
                        onPressed: () => showQualitySelector(context, ref),
                        icon: const Icon(Icons.high_quality_outlined),
                      ),
                      IconButton(
                        tooltip: 'Queue',
                        onPressed: context.openQueue,
                        icon: const Icon(Icons.queue_music_rounded),
                      ),
                      Icon(
                        volume == 0
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                      SizedBox(
                        width: 120,
                        child: Slider(
                          value: volume,
                          onChanged: ref.read(playbackEngineProvider).setVolume,
                          semanticFormatterCallback: (v) =>
                              'Volume ${(v * 100).round()}%',
                        ),
                      ),
                    ],
                  ),
                )
              else
                IconButton(
                  tooltip: 'Queue',
                  onPressed: context.openQueue,
                  icon: const Icon(Icons.queue_music_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
