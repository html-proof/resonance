import 'package:flutter/material.dart';

import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import 'artwork.dart';
import 'song_tile.dart';

/// Square artwork card with two lines of text, used in horizontal shelves.
class MediaCard extends StatelessWidget {
  const MediaCard({
    super.key,
    required this.title,
    this.subtitle,
    this.artwork,
    this.imageUrl,
    this.onTap,
    this.onLongPress,
    this.width = 148,
    this.circle = false,
    this.icon = Icons.music_note_rounded,
    this.explicit = false,
    this.badge,
  });

  final String title;
  final String? subtitle;
  final Artwork? artwork;
  final String? imageUrl;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double width;
  final bool circle;
  final IconData icon;
  final bool explicit;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            crossAxisAlignment: circle
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ArtworkWidget(
                    artwork: artwork,
                    url: imageUrl,
                    size: width - 8,
                    radius: 14,
                    circle: circle,
                    icon: icon,
                  ),
                  if (badge != null) Positioned(left: 8, top: 8, child: badge!),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: circle ? 2 : 1,
                textAlign: circle ? TextAlign.center : TextAlign.start,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: circle
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    if (explicit) const ExplicitBadge(),
                    Flexible(
                      child: Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SongCard extends StatelessWidget {
  const SongCard({super.key, required this.song, this.onTap, this.onLongPress});
  final Song song;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => MediaCard(
    title: song.title,
    subtitle: song.artistLine,
    artwork: song.artwork,
    explicit: song.isExplicit,
    onTap: onTap,
    onLongPress: onLongPress,
  );
}

class AlbumCard extends StatelessWidget {
  const AlbumCard({super.key, required this.album, this.onTap});
  final Album album;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MediaCard(
    title: album.title,
    subtitle: album.artistLine,
    artwork: album.artwork,
    explicit: album.isExplicit,
    icon: Icons.album_rounded,
    onTap: onTap,
  );
}

class ArtistCard extends StatelessWidget {
  const ArtistCard({
    super.key,
    required this.name,
    this.artwork,
    this.imageUrl,
    this.onTap,
    this.subtitle,
  });

  final String name;
  final Artwork? artwork;
  final String? imageUrl;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MediaCard(
    title: name,
    subtitle: subtitle,
    artwork: artwork,
    imageUrl: imageUrl,
    circle: true,
    width: 132,
    icon: Icons.person_rounded,
    onTap: onTap,
  );
}

class ChartCard extends StatelessWidget {
  const ChartCard({super.key, required this.chart, this.onTap});
  final Chart chart;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MediaCard(
    title: chart.title,
    subtitle: [chart.language, chart.playCount].nonNulls.join(' • '),
    artwork: chart.artwork,
    icon: Icons.leaderboard_rounded,
    onTap: onTap,
  );
}

class PlaylistCard extends StatelessWidget {
  const PlaylistCard({super.key, required this.playlist, this.onTap});
  final Playlist playlist;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MediaCard(
    title: playlist.name,
    subtitle: '${playlist.trackCount} songs',
    imageUrl: playlist.coverImage,
    icon: Icons.queue_music_rounded,
    onTap: onTap,
  );
}

/// Horizontally scrolling row of cards.
class Shelf extends StatelessWidget {
  const Shelf({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 210,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(width: 6),
      itemBuilder: itemBuilder,
    ),
  );
}
