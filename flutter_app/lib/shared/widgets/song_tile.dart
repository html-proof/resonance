import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/music.dart';
import '../../features/library/library_controllers.dart';
import '../../features/player/application/player_providers.dart';
import '../../features/songs/song_actions.dart';
import 'artwork.dart';

class ExplicitBadge extends StatelessWidget {
  const ExplicitBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: scheme.onSurfaceVariant.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        'E',
        semanticsLabel: 'Explicit',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
    );
  }
}

/// Animated bars marking the song that is playing.
class NowPlayingBars extends StatefulWidget {
  const NowPlayingBars({super.key, required this.animate, this.size = 16});
  final bool animate;
  final double size;

  @override
  State<NowPlayingBars> createState() => _NowPlayingBarsState();
}

class _NowPlayingBarsState extends State<NowPlayingBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(NowPlayingBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!widget.animate && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final phase in const [0.0, 0.45, 0.8])
              Container(
                width: widget.size / 5,
                height: widget.size * (0.3 + 0.7 * ((_c.value + phase) % 1.0)),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A song row. Highlights the song that is playing and shows the
/// favourite state everywhere the song appears.
class SongTile extends ConsumerWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.index,
    this.showArtwork = true,
    this.trailing,
    this.subtitle,
    this.onRemove,
    this.playlistId,
  });

  final Song song;
  final VoidCallback onTap;

  /// Track number shown instead of artwork.
  final int? index;
  final bool showArtwork;
  final Widget? trailing;
  final String? subtitle;

  /// Adds "Remove from this playlist" to the action sheet.
  final VoidCallback? onRemove;
  final String? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isCurrent = ref.watch(
      playerStateProvider.select((s) => s.currentSeokey == song.seokey),
    );
    final isPlaying =
        isCurrent && ref.watch(playerStateProvider.select((s) => s.playing));
    final favorite = ref.watch(isFavoriteProvider(song.seokey));
    final titleColor = isCurrent ? theme.colorScheme.primary : null;

    Widget leading;
    if (showArtwork) {
      leading = Stack(
        alignment: Alignment.center,
        children: [
          ArtworkWidget(artwork: song.artwork, size: 48, radius: 8),
          if (isCurrent)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(child: NowPlayingBars(animate: isPlaying)),
            ),
        ],
      );
    } else {
      leading = SizedBox(
        width: 32,
        child: Center(
          child: isCurrent
              ? NowPlayingBars(animate: isPlaying)
              : Text(
                  '${index ?? ''}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
        ),
      );
    }

    return ListTile(
      onTap: onTap,
      onLongPress: () => showSongActions(
        context,
        song,
        onRemove: onRemove,
        playlistId: playlistId,
      ),
      leading: leading,
      minLeadingWidth: 32,
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: titleColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Row(
        children: [
          if (song.isExplicit) const ExplicitBadge(),
          if (favorite)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                Icons.favorite_rounded,
                size: 13,
                color: theme.colorScheme.primary,
              ),
            ),
          Expanded(
            child: Text(
              subtitle ?? song.artistLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      trailing:
          trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (song.durationSeconds != null)
                Text(
                  formatDuration(song.duration),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              IconButton(
                tooltip: 'More options',
                icon: const Icon(Icons.more_vert_rounded),
                onPressed: () => showSongActions(
                  context,
                  song,
                  onRemove: onRemove,
                  playlistId: playlistId,
                ),
              ),
            ],
          ),
    );
  }
}
