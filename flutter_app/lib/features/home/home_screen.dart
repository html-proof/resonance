import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../auth/auth_controller.dart';
import '../discovery/discovery_providers.dart';
import '../library/library_controllers.dart';
import '../player/application/player_providers.dart';
import '../songs/song_actions.dart';
import 'home_providers.dart';
import 'personal_sections.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref, String? language) async {
    ref
      ..invalidate(discoveryLanguagesProvider)
      ..invalidate(recentlyPlayedProvider);
    if (language != null) ref.invalidate(homeFeedProvider(language));
    await Future.wait([
      ref.read(personalHomeProvider.notifier).refresh(),
      if (language != null)
        ref.read(homeFeedProvider(language).future).then<void>((_) {}),
      ref.read(recentlyPlayedProvider.future).then<void>((_) {}),
    ]).catchError((Object _) => <void>[]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(homeLanguageProvider);
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref, language),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              titleSpacing: 16,
              title: Text(
                greetingFor(DateTime.now()),
                style: theme.textTheme.headlineSmall,
              ),
              actions: [
                IconButton(
                  tooltip: 'Recently played',
                  onPressed: () => context.go('/library/history'),
                  icon: const Icon(Icons.history_rounded),
                ),
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(Icons.settings_outlined),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12, left: 4),
                  child: Tooltip(
                    message: 'Profile',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.push('/profile'),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: user?.avatarUrl == null
                            ? Text(
                                (user?.shownName ?? '?').characters.first
                                    .toUpperCase(),
                                style: TextStyle(
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              )
                            : ClipOval(
                                child: ArtworkWidget(
                                  url: user!.avatarUrl,
                                  size: 32,
                                  circle: true,
                                  icon: Icons.person_rounded,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SliverToBoxAdapter(child: OfflineBanner()),
            const SliverToBoxAdapter(child: _ContinueListening()),
            const PersonalSections(recentlyPlayed: _RecentlyPlayedSection()),
            const SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Explore',
                subtitle: 'Browse any language',
              ),
            ),
            SliverToBoxAdapter(child: _LanguageChips(selected: language)),
            _FeedSections(language: language),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

/// Languages the server offers (`GET /discovery/languages`).
class _LanguageChips extends ConsumerWidget {
  const _LanguageChips({required this.selected});
  final String? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languages = ref.watch(discoveryLanguagesProvider);
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 6);
    return SizedBox(
      height: 48,
      child: languages.when(
        skipLoadingOnRefresh: true,
        loading: () => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: padding,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 5,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, _) =>
              const SkeletonBox(width: 76, height: 36, radius: 18),
        ),
        error: (error, _) => Padding(
          padding: padding,
          child: Row(
            children: [
              Flexible(
                child: Text(
                  "Couldn't load languages",
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              TextButton.icon(
                onPressed: () => ref.invalidate(discoveryLanguagesProvider),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (languages) => languages.isEmpty
            ? const SizedBox.shrink()
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: padding,
                itemCount: languages.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final language = languages[i];
                  return ChoiceChip(
                    label: Text(language.name),
                    tooltip: language.nativeName,
                    selected: language.id == selected,
                    onSelected: (_) => ref
                        .read(homeLanguageProvider.notifier)
                        .select(language.id),
                  );
                },
              ),
      ),
    );
  }
}

/// The restored or paused session, one tap from resuming.
class _ContinueListening extends ConsumerWidget {
  const _ContinueListening();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playerStateProvider.select((s) => s.currentSong));
    final playing = ref.watch(playerStateProvider.select((s) => s.playing));
    if (song == null || playing) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Material(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            ref.read(playbackEngineProvider).play();
            context.openPlayer();
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ArtworkWidget(artwork: song.artwork, size: 64, radius: 12),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pick up where you left off',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        song.artistLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton.filled(
                  tooltip: 'Resume',
                  onPressed: () => ref.read(playbackEngineProvider).play(),
                  icon: const Icon(Icons.play_arrow_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentlyPlayedSection extends ConsumerWidget {
  const _RecentlyPlayedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentlyPlayedProvider);
    return recent.when(
      loading: () => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: 'Recently played'),
          LoadingSkeleton.shelf(),
        ],
      ),
      error: (error, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Recently played'),
          ErrorState(
            error: error,
            compact: true,
            onRetry: () => ref.invalidate(recentlyPlayedProvider),
          ),
        ],
      ),
      data: (items) {
        final visible = items.where(_isRenderable).toList();
        if (visible.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Recently played',
              actionLabel: 'History',
              onAction: () => context.go('/library/history'),
            ),
            Shelf(
              itemCount: visible.length,
              itemBuilder: (context, i) =>
                  _RecentCard(item: visible[i], recent: visible),
            ),
          ],
        );
      },
    );
  }

  static bool _isRenderable(RecentlyPlayed item) =>
      item.song != null ||
      item.album != null ||
      item.artist != null ||
      item.playlist != null ||
      item.chart != null;
}

class _RecentCard extends ConsumerWidget {
  const _RecentCard({required this.item, required this.recent});
  final RecentlyPlayed item;
  final List<RecentlyPlayed> recent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (item.song case final song?) {
      return SongCard(
        song: song,
        onTap: () {
          final songs = [
            for (final r in recent)
              if (r.song != null) r.song!,
          ];
          ref
              .read(playbackEngineProvider)
              .playSongs(songs, index: songs.indexOf(song));
        },
        onLongPress: () => showSongActions(context, song),
      );
    }
    if (item.album case final album?) {
      return AlbumCard(
        album: album,
        onTap: () => context.openAlbum(album.seokey),
      );
    }
    if (item.artist case final artist?) {
      return ArtistCard(
        name: artist.name,
        artwork: artist.artwork,
        subtitle: 'Artist',
        onTap: () => context.openArtist(artist.seokey),
      );
    }
    if (item.chart case final chart?) {
      return ChartCard(
        chart: chart,
        onTap: () => context.openChart(chart.seokey),
      );
    }
    final playlist = item.playlist!;
    return MediaCard(
      title: playlist.name,
      subtitle: 'Playlist',
      icon: Icons.queue_music_rounded,
      onTap: () => context.openPlaylist(playlist.id),
    );
  }
}

/// The `/music/home` sections. Each renders on its own; a section listed in
/// `unavailable_sections` shows a short notice instead of disappearing.
class _FeedLoading extends StatelessWidget {
  const _FeedLoading();

  @override
  Widget build(BuildContext context) => const SliverToBoxAdapter(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Trending now'),
        LoadingSkeleton.list(count: 5),
        SectionHeader(title: 'New releases'),
        LoadingSkeleton.shelf(),
        SectionHeader(title: 'Top charts'),
        LoadingSkeleton.shelf(),
      ],
    ),
  );
}

class _FeedSections extends ConsumerWidget {
  const _FeedSections({required this.language});

  /// `null` until a language is known (the server's list is loading).
  final String? language;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = this.language;
    if (language == null) return const _FeedLoading();
    final feed = ref.watch(homeFeedProvider(language));
    return feed.when(
      skipLoadingOnRefresh: true,
      loading: () => const _FeedLoading(),
      error: (error, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 24),
          child: ErrorState(
            error: error,
            onRetry: () => ref.invalidate(homeFeedProvider(language)),
          ),
        ),
      ),
      data: (home) => SliverList.list(
        children: [
          _TrendingSection(home: home),
          _section(
            home,
            key: 'new_releases',
            title: 'New releases',
            isEmpty: home.newReleases.isEmpty,
            action: () => context.openLanguage(language),
            child: () => Shelf(
              itemCount: home.newReleases.length,
              itemBuilder: (context, i) {
                final album = home.newReleases[i];
                return AlbumCard(
                  album: album,
                  onTap: () => context.openAlbum(album.seokey),
                );
              },
            ),
          ),
          _section(
            home,
            key: 'new_tracks',
            title: 'Fresh tracks',
            isEmpty: home.newTracks.isEmpty,
            child: () => Shelf(
              itemCount: home.newTracks.length,
              itemBuilder: (context, i) => SongCard(
                song: home.newTracks[i],
                onTap: () => ref
                    .read(playbackEngineProvider)
                    .playSongs(home.newTracks, index: i),
                onLongPress: () => showSongActions(context, home.newTracks[i]),
              ),
            ),
          ),
          _section(
            home,
            key: 'charts',
            title: 'Top charts',
            isEmpty: home.charts.isEmpty,
            child: () => Shelf(
              itemCount: home.charts.length,
              itemBuilder: (context, i) => ChartCard(
                chart: home.charts[i],
                onTap: () => context.openChart(home.charts[i].seokey),
              ),
            ),
          ),
          _section(
            home,
            key: 'popular_artists',
            title: 'Popular artists',
            isEmpty: home.popularArtists.isEmpty,
            child: () => Shelf(
              height: 190,
              itemCount: home.popularArtists.length,
              itemBuilder: (context, i) {
                final artist = home.popularArtists[i];
                return ArtistCard(
                  name: artist.name,
                  imageUrl: artist.image,
                  onTap: () => context.openArtist(artist.seokey),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(
    HomeFeed home, {
    required String key,
    required String title,
    required bool isEmpty,
    required Widget Function() child,
    VoidCallback? action,
  }) {
    if (home.unavailableSections.contains(key)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title),
          const EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Not available right now',
            message: 'The catalogue did not return this section.',
            compact: true,
          ),
        ],
      );
    }
    if (isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          actionLabel: action == null ? null : 'See all',
          onAction: action,
        ),
        child(),
      ],
    );
  }
}

class _TrendingSection extends ConsumerWidget {
  const _TrendingSection({required this.home});
  final HomeFeed home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (home.unavailableSections.contains('trending')) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: 'Trending now'),
          EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Trending is unavailable right now',
            compact: true,
          ),
        ],
      );
    }
    if (home.trending.isEmpty) return const SizedBox.shrink();
    final songs = home.trending.take(6).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Trending now',
          subtitle: home.language,
          actionLabel: 'See all',
          onAction: () => context.openLanguage(home.language),
        ),
        for (var i = 0; i < songs.length; i++)
          SongTile(
            song: songs[i],
            index: i + 1,
            onTap: () => ref
                .read(playbackEngineProvider)
                .playSongs(home.trending, index: i),
          ),
      ],
    );
  }
}

/// Trending songs and new releases for one language.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key, required this.language});
  final String language;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(trendingProvider(language));
    final releases = ref.watch(releasesProvider(language));
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(trendingProvider(language))
            ..invalidate(releasesProvider(language));
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar.large(title: Text(language)),
            SliverToBoxAdapter(
              child: releases.when(
                loading: () => const LoadingSkeleton.shelf(),
                error: (error, _) => ErrorState(
                  error: error,
                  compact: true,
                  onRetry: () => ref.invalidate(releasesProvider(language)),
                ),
                data: (data) => data.albums.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(title: 'New releases'),
                          Shelf(
                            itemCount: data.albums.length,
                            itemBuilder: (context, i) => AlbumCard(
                              album: data.albums[i],
                              onTap: () =>
                                  context.openAlbum(data.albums[i].seokey),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SectionHeader(title: 'Trending songs'),
            ),
            ...trending.when(
              loading: () => [
                const SliverToBoxAdapter(child: LoadingSkeleton.list()),
              ],
              error: (error, _) => [
                SliverToBoxAdapter(
                  child: ErrorState(
                    error: error,
                    onRetry: () => ref.invalidate(trendingProvider(language)),
                  ),
                ),
              ],
              data: (songs) => [
                if (songs.isEmpty)
                  const SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.trending_up_rounded,
                      title: 'Nothing trending yet',
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(child: _PlayAllRow(songs: songs)),
                  SliverList.builder(
                    itemCount: songs.length,
                    itemBuilder: (context, i) => SongTile(
                      song: songs[i],
                      index: i + 1,
                      onTap: () => ref
                          .read(playbackEngineProvider)
                          .playSongs(songs, index: i),
                    ),
                  ),
                ],
              ],
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _PlayAllRow extends ConsumerWidget {
  const _PlayAllRow({required this.songs});
  final List<Song> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Row(
      children: [
        FilledButton.icon(
          onPressed: () => ref.read(playbackEngineProvider).playSongs(songs),
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Play all'),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: () =>
              ref.read(playbackEngineProvider).playSongs(songs, shuffle: true),
          icon: const Icon(Icons.shuffle_rounded),
          label: const Text('Shuffle'),
        ),
      ],
    ),
  );
}
