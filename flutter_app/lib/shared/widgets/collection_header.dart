import 'package:flutter/material.dart';

import '../../domain/entities/music.dart';
import 'artwork.dart';

/// Header for album, chart, playlist and liked-songs pages: artwork, title,
/// metadata and the primary actions.
class CollectionHeader extends StatelessWidget {
  const CollectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.meta,
    this.artwork,
    this.imageUrl,
    this.icon = Icons.album_rounded,
    this.onPlay,
    this.onShuffle,
    this.actions = const [],
    this.onSubtitleTap,
    this.circle = false,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final String? meta;
  final Artwork? artwork;
  final String? imageUrl;
  final IconData icon;
  final VoidCallback? onPlay;
  final VoidCallback? onShuffle;
  final List<Widget> actions;
  final VoidCallback? onSubtitleTap;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final art = ArtworkWidget(
      artwork: artwork,
      url: imageUrl,
      size: wide ? 220 : 200,
      radius: 18,
      circle: circle,
      icon: icon,
    );
    final text = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (eyebrow != null)
          Text(
            eyebrow!.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              letterSpacing: 1.2,
              color: theme.colorScheme.primary,
            ),
          ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: wide ? TextAlign.start : TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 6),
          InkWell(
            onTap: onSubtitleTap,
            borderRadius: BorderRadius.circular(6),
            child: Text(
              subtitle!,
              textAlign: wide ? TextAlign.start : TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
        if (meta != null && meta!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            meta!,
            textAlign: wide ? TextAlign.start : TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (onPlay != null)
              FilledButton.icon(
                onPressed: onPlay,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Play'),
              ),
            if (onShuffle != null)
              FilledButton.tonalIcon(
                onPressed: onShuffle,
                icon: const Icon(Icons.shuffle_rounded),
                label: const Text('Shuffle'),
              ),
            ...actions,
          ],
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.22),
            theme.colorScheme.surface,
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + kToolbarHeight,
          20,
          12,
        ),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  art,
                  const SizedBox(width: 28),
                  Expanded(child: text),
                ],
              )
            : Column(children: [art, const SizedBox(height: 18), text]),
      ),
    );
  }
}
