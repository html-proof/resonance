import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/music.dart';
import '../../domain/entities/personalization.dart';
import '../../domain/entities/playback.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/states.dart';
import '../player/application/player_providers.dart';
import '../songs/song_actions.dart';
import 'home_providers.dart';

/// The personalised shelves, in the order the server ranked them.
///
/// [recentlyPlayed] replaces the server's song-only "Recently played" shelf
/// with the richer one (albums, artists, playlists and charts too).
class PersonalSections extends ConsumerWidget {
  const PersonalSections({super.key, required this.recentlyPlayed});

  final Widget recentlyPlayed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(personalHomeProvider);
    return home.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => const SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'Made for you'),
            LoadingSkeleton.shelf(),
            SectionHeader(title: 'Recommended for today'),
            LoadingSkeleton.shelf(),
          ],
        ),
      ),
      error: (error, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 16),
          child: ErrorState(
            error: error,
            compact: true,
            onRetry: () => ref.invalidate(personalHomeProvider),
          ),
        ),
      ),
      data: (home) {
        if (home == null) return const SliverToBoxAdapter();
        final sections = home.sections.where((s) => !s.isEmpty).toList();
        if (sections.isEmpty) {
          return SliverToBoxAdapter(
            child: Column(
              children: [
                recentlyPlayed,
                EmptyState(
                  icon: Icons.auto_awesome_rounded,
                  title: 'Your mixes are on their way',
                  message:
                      'Play a few songs or tell us what you like, and this '
                      'page fills with music picked for you.',
                  action: FilledButton.tonal(
                    onPressed: () => GoRouter.of(context).push('/preferences'),
                    child: const Text('Choose what you like'),
                  ),
                ),
              ],
            ),
          );
        }
        var shownRecent = false;
        return SliverList.builder(
          itemCount: sections.length + 1,
          itemBuilder: (context, i) {
            if (i == sections.length) {
              // The server leaves "Recently played" out until there is
              // history; the richer shelf may still have albums or charts.
              return shownRecent ? const SizedBox.shrink() : recentlyPlayed;
            }
            final section = sections[i];
            if (section.id == 'recently-played') {
              shownRecent = true;
              return _Appear(index: i, child: recentlyPlayed);
            }
            return _Appear(
              index: i,
              child: _SectionView(section: section, home: home),
            );
          },
        );
      },
    );
  }
}

/// Fades and lifts a shelf in the first time it is built.
class _Appear extends StatelessWidget {
  const _Appear({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 280 + 60 * index.clamp(0, 6)),
    curve: Curves.easeOutCubic,
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
    ),
    child: child,
  );
}

class _SectionView extends ConsumerWidget {
  const _SectionView({required this.section, required this.home});

  final HomeSection section;
  final PersonalHome home;

  PlaybackContext get _context =>
      PlaybackContext(kind: ContextType.recommendation, id: section.id);

  Future<void> _notInterested(
    BuildContext context,
    WidgetRef ref,
    Song song,
  ) async {
    final controller = ref.read(personalHomeProvider.notifier);
    try {
      await controller.notInterested(song);
      if (!context.mounted) return;
      context.showMessage(
        "Got it. We won't suggest “${song.title}” again.",
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            try {
              await controller.undoNotInterested(song);
              ref.invalidate(personalHomeProvider);
            } on Object catch (error) {
              if (context.mounted) context.showMessage(describeError(error));
            }
          },
        ),
      );
    } on Object catch (error) {
      if (context.mounted) context.showMessage(describeError(error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final header = SectionHeader(
      title: section.title,
      subtitle: section.subtitle,
    );
    final Widget shelf = switch (section.kind) {
      SectionKind.songs => Shelf(
        itemCount: section.songs.length,
        itemBuilder: (context, i) {
          final item = section.songs[i];
          return SongCard(
            song: item.song,
            onTap: () => ref
                .read(playbackEngineProvider)
                .playSongs(
                  [for (final s in section.songs) s.song],
                  index: i,
                  context: _context,
                ),
            onLongPress: () => showSongActions(
              context,
              item.song,
              reason: item.reason,
              onNotInterested: () => _notInterested(context, ref, item.song),
            ),
          );
        },
      ),
      SectionKind.artists => Shelf(
        height: 196,
        itemCount: section.artists.length,
        itemBuilder: (context, i) {
          final artist = section.artists[i];
          return ArtistCard(
            name: artist.name,
            artwork: artist.artwork,
            subtitle: artist.reason.isEmpty ? null : artist.reason,
            onTap: () => context.openArtist(artist.seokey),
          );
        },
      ),
      SectionKind.albums => Shelf(
        itemCount: section.albums.length,
        itemBuilder: (context, i) => AlbumCard(
          album: section.albums[i],
          onTap: () => context.openAlbum(section.albums[i].seokey),
        ),
      ),
      SectionKind.mixes => Shelf(
        height: 220,
        itemCount: section.mixes.length,
        itemBuilder: (context, i) => _MixCard(mix: section.mixes[i]),
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [header, shelf],
    );
  }
}

class _MixCard extends ConsumerWidget {
  const _MixCard({required this.mix});

  final Mix mix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return MediaCard(
      title: mix.title,
      subtitle: mix.subtitle,
      artwork: mix.artwork,
      width: 160,
      icon: Icons.graphic_eq_rounded,
      badge: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            Icons.play_arrow_rounded,
            size: 20,
            color: theme.colorScheme.onPrimary,
          ),
        ),
      ),
      onTap: () {
        ref
            .read(playbackEngineProvider)
            .playSongs(
              mix.songs,
              context: PlaybackContext(
                kind: ContextType.recommendation,
                id: mix.id,
              ),
            );
        context.openPlayer();
      },
    );
  }
}
