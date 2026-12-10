import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../domain/entities/music.dart';
import '../../../domain/entities/playback.dart';
import '../../library/library_controllers.dart';
import '../../songs/song_actions.dart';
import '../application/player_providers.dart';
import '../application/player_state.dart';

/// Seek bar with buffered progress and elapsed / total time.
class SeekBar extends ConsumerStatefulWidget {
  const SeekBar({super.key, this.compact = false});
  final bool compact;

  @override
  ConsumerState<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<SeekBar> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = ref.watch(positionProvider).value ?? PositionData.zero;
    final enabled = ref.watch(
      playerStateProvider.select((s) => s.canPlay && !s.busy),
    );
    final duration = data.duration ?? Duration.zero;
    final max = duration.inMilliseconds.toDouble();
    final position = data.position.inMilliseconds.toDouble().clamp(
      0.0,
      max <= 0 ? 0.0 : max,
    );
    final buffered = data.buffered.inMilliseconds.toDouble().clamp(
      0.0,
      max <= 0 ? 0.0 : max,
    );
    final value = _dragValue ?? position;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final slider = Stack(
      alignment: Alignment.center,
      children: [
        if (max > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: LinearProgressIndicator(
              value: buffered / max,
              minHeight: 3,
              borderRadius: BorderRadius.circular(2),
              backgroundColor: Colors.transparent,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.18),
            ),
          ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            inactiveTrackColor: theme.colorScheme.onSurface.withValues(
              alpha: 0.12,
            ),
          ),
          child: Slider(
            value: max <= 0 ? 0 : value.clamp(0, max),
            max: max <= 0 ? 1 : max,
            onChanged: enabled && max > 0
                ? (v) => setState(() => _dragValue = v)
                : null,
            onChangeEnd: enabled && max > 0
                ? (v) {
                    ref
                        .read(playbackEngineProvider)
                        .seek(Duration(milliseconds: v.round()));
                    setState(() => _dragValue = null);
                  }
                : null,
            semanticFormatterCallback: (v) =>
                formatDuration(Duration(milliseconds: v.round())),
          ),
        ),
      ],
    );

    if (widget.compact) return slider;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: slider,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(
              formatDuration(Duration(milliseconds: value.round())),
              style: labelStyle,
            ),
            const Spacer(),
            Text(
              data.duration == null ? '--:--' : formatDuration(duration),
              style: labelStyle,
            ),
          ],
        ),
      ],
    );
  }
}

class PlayPauseButton extends ConsumerWidget {
  const PlayPauseButton({super.key, this.size = 64, this.filled = true});
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final (playing, status, busy) = ref.watch(
      playerStateProvider.select((s) => (s.playing, s.status, s.busy)),
    );
    final loading =
        busy ||
        status == PlayerStatus.loading ||
        status == PlayerStatus.buffering;
    final engine = ref.read(playbackEngineProvider);
    final icon = playing ? Icons.pause_rounded : Icons.play_arrow_rounded;
    final child = loading && playing
        ? SizedBox.square(
            dimension: size * 0.4,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: filled ? scheme.surface : scheme.onSurface,
            ),
          )
        : Icon(
            icon,
            size: size * 0.55,
            color: filled ? scheme.surface : scheme.onSurface,
          );
    return Semantics(
      button: true,
      label: playing ? 'Pause' : 'Play',
      child: SizedBox.square(
        dimension: size,
        child: filled
            ? FilledButton(
                onPressed: engine.togglePlayPause,
                style: FilledButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: EdgeInsets.zero,
                  backgroundColor: scheme.onSurface,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: KeyedSubtree(key: ValueKey(icon), child: child),
                ),
              )
            : IconButton(
                onPressed: engine.togglePlayPause,
                icon: child,
                tooltip: playing ? 'Pause' : 'Play',
              ),
      ),
    );
  }
}

class ShuffleButton extends ConsumerWidget {
  const ShuffleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shuffle = ref.watch(playerStateProvider.select((s) => s.shuffle));
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: shuffle ? 'Shuffle on' : 'Shuffle off',
      isSelected: shuffle,
      onPressed: ref.read(playbackEngineProvider).toggleShuffle,
      icon: Icon(
        Icons.shuffle_rounded,
        color: shuffle ? scheme.primary : scheme.onSurfaceVariant,
      ),
    );
  }
}

class RepeatButton extends ConsumerWidget {
  const RepeatButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(playerStateProvider.select((s) => s.repeatMode));
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: switch (mode) {
        RepeatMode.off => 'Repeat off',
        RepeatMode.all => 'Repeat all',
        RepeatMode.one => 'Repeat one',
      },
      onPressed: ref.read(playbackEngineProvider).cycleRepeat,
      icon: Icon(
        mode == RepeatMode.one
            ? Icons.repeat_one_rounded
            : Icons.repeat_rounded,
        color: mode == RepeatMode.off
            ? scheme.onSurfaceVariant
            : scheme.primary,
      ),
    );
  }
}

/// Previous / play-pause / next with optional shuffle & repeat.
class TransportControls extends ConsumerWidget {
  const TransportControls({
    super.key,
    this.showModes = true,
    this.playSize = 68,
    this.iconSize = 36,
  });

  final bool showModes;
  final double playSize;
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.read(playbackEngineProvider);
    final (hasTrack, hasNext, busy) = ref.watch(
      playerStateProvider.select((s) => (s.hasTrack, s.hasNext, s.busy)),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (showModes) const ShuffleButton(),
        IconButton(
          tooltip: 'Previous',
          iconSize: iconSize,
          onPressed: hasTrack && !busy ? engine.previous : null,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        PlayPauseButton(size: playSize),
        IconButton(
          tooltip: 'Next',
          iconSize: iconSize,
          onPressed: hasTrack && hasNext && !busy ? engine.next : null,
          icon: const Icon(Icons.skip_next_rounded),
        ),
        if (showModes) const RepeatButton(),
      ],
    );
  }
}

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.song, this.size = 26});
  final Song song;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorite = ref.watch(isFavoriteProvider(song.seokey));
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: favorite ? 'Remove from Liked songs' : 'Add to Liked songs',
      iconSize: size,
      onPressed: () => toggleFavorite(context, ref, song),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Icon(
          favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(favorite),
          color: favorite ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Quality picker listing only the qualities the server reports for the
/// current song, plus Auto.
Future<void> showQualitySelector(BuildContext context, WidgetRef ref) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => const QualitySelector(),
    );

class QualitySelector extends ConsumerWidget {
  const QualitySelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playerStateProvider);
    final theme = Theme.of(context);
    final available = state.availableQualities;
    final options = <Quality>[
      Quality.auto,
      ...available.where((q) => q != Quality.auto),
    ];
    final playingQuality = state.source?.quality;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Text('Streaming quality', style: theme.textTheme.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              available.isEmpty
                  ? 'The server reports no selectable qualities for this song.'
                  : 'Qualities offered by the server for this song.'
                        '${playingQuality == null ? '' : ' Playing: ${playingQuality.label}.'}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          RadioGroup<Quality>(
            groupValue: state.quality,
            onChanged: (q) {
              if (q == null) return;
              Navigator.of(context).pop();
              ref.read(playbackEngineProvider).setQuality(q);
            },
            child: Column(
              children: [
                for (final q in options)
                  RadioListTile<Quality>(
                    value: q,
                    enabled:
                        state.sessionId != null &&
                        (q == Quality.auto || available.contains(q)),
                    title: Text(q.label),
                    subtitle: q == Quality.auto
                        ? const Text('Let the server choose')
                        : null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
