import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/debouncer.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import '../../domain/entities/playback.dart';
import '../../domain/usecases/catalog_usecases.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/search_field.dart';
import '../../shared/widgets/song_tile.dart';
import '../../shared/widgets/states.dart';
import '../discovery/discovery_models.dart';
import '../discovery/discovery_providers.dart';
import '../library/library_controllers.dart';
import '../player/application/player_providers.dart';
import 'search_controller.dart';

const _pageSize = 20;
const _maxLimit = 50;

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _debouncer = Debouncer(AppConstants.searchDebounce);
  late final TabController _tabs = TabController(length: 5, vsync: this);

  /// The query being searched (normalized), or null while idle.
  String? _query;
  bool _invalid = false;
  final Map<SearchType, int> _limits = {};

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    _focus.dispose();
    _tabs.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    setState(() {}); // Refresh suggestions immediately.
    _debouncer(() => _apply(text));
  }

  void _apply(String text) {
    if (!mounted) return;
    final normalized = normalizeSearchQuery(text);
    setState(() {
      _invalid = text.trim().isNotEmpty && normalized == null;
      if (normalized != _query) _limits.clear();
      _query = normalized;
    });
  }

  void _submit(String text) {
    _debouncer.cancel();
    _apply(text);
    _remember();
    _focus.unfocus();
  }

  void _useSuggestion(String query) {
    _controller
      ..text = query
      ..selection = TextSelection.collapsed(offset: query.length);
    _submit(query);
  }

  /// Saves the current query; called on submit and when a result is used.
  void _remember() {
    final query = _query;
    if (query != null) ref.read(searchHistoryProvider.notifier).add(query);
  }

  int _limitFor(SearchType type) => _limits[type] ?? _pageSize;

  void _showMore(SearchType type) => setState(() => _limits[type] = _maxLimit);

  @override
  Widget build(BuildContext context) {
    final query = _query;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Search',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    ResonanceSearchBar(
                      controller: _controller,
                      focusNode: _focus,
                      onChanged: _onChanged,
                      onSubmitted: _submit,
                      onClear: () {
                        _debouncer.cancel();
                        _apply('');
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: OfflineBanner()),
            if (query != null)
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabsHeader(
                  TabBar(
                    controller: _tabs,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: const [
                      Tab(text: 'All'),
                      Tab(text: 'Songs'),
                      Tab(text: 'Albums'),
                      Tab(text: 'Artists'),
                      Tab(text: 'Your playlists'),
                    ],
                  ),
                  Theme.of(context).colorScheme.surface,
                ),
              ),
          ],
          body: _invalid
              ? const EmptyState(
                  icon: Icons.translate_rounded,
                  title: 'Try Latin letters or digits',
                  message:
                      'The catalogue only indexes titles written in the Latin '
                      'alphabet, for example "Tum Hi Ho".',
                )
              : query == null
              ? _IdleView(input: _controller.text, onSelect: _useSuggestion)
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _AllResults(
                      query: query,
                      onUsed: _remember,
                      onSeeAll: (index) => _tabs.animateTo(index),
                    ),
                    _SongResults(
                      request: SearchRequest(
                        query,
                        SearchType.songs,
                        _limitFor(SearchType.songs),
                      ),
                      onUsed: _remember,
                      onShowMore: () => _showMore(SearchType.songs),
                    ),
                    _GridResults(
                      request: SearchRequest(
                        query,
                        SearchType.albums,
                        _limitFor(SearchType.albums),
                      ),
                      onUsed: _remember,
                      onShowMore: () => _showMore(SearchType.albums),
                    ),
                    _GridResults(
                      request: SearchRequest(
                        query,
                        SearchType.artists,
                        _limitFor(SearchType.artists),
                      ),
                      onUsed: _remember,
                      onShowMore: () => _showMore(SearchType.artists),
                    ),
                    _PlaylistResults(query: query),
                  ],
                ),
        ),
      ),
    );
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader(this.tabBar, this.color);
  final TabBar tabBar;
  final Color color;

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      ColoredBox(color: color, child: tabBar);

  @override
  bool shouldRebuild(_TabsHeader oldDelegate) =>
      oldDelegate.tabBar != tabBar || oldDelegate.color != color;
}

/// Recent searches (filtered by what is typed) and languages to browse.
class _IdleView extends ConsumerWidget {
  const _IdleView({required this.input, required this.onSelect});
  final String input;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(searchHistoryProvider);
    final suggestions = searchSuggestions(history, input);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (suggestions.isNotEmpty) ...[
          SectionHeader(
            title: input.trim().isEmpty ? 'Recent searches' : 'Suggestions',
            actionLabel: input.trim().isEmpty ? 'Clear' : null,
            onAction: () => ref.read(searchHistoryProvider.notifier).clear(),
          ),
          for (final q in suggestions.take(10))
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: Text(q),
              onTap: () => onSelect(q),
              trailing: IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () =>
                    ref.read(searchHistoryProvider.notifier).remove(q),
              ),
            ),
        ],
        const SectionHeader(title: 'Browse by language'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          // Languages come from the server (`GET /discovery/languages`).
          child: ref
              .watch(discoveryLanguagesProvider)
              .when(
                skipLoadingOnRefresh: true,
                loading: () => _LanguageGrid(
                  children: [
                    for (var i = 0; i < 6; i++) const SkeletonBox(radius: 14),
                  ],
                ),
                error: (error, _) => ErrorState(
                  error: error,
                  compact: true,
                  onRetry: () => ref.invalidate(discoveryLanguagesProvider),
                ),
                data: (languages) => languages.isEmpty
                    ? const EmptyState(
                        icon: Icons.language_rounded,
                        title: 'No languages yet',
                        message: 'Languages appear here as music is added.',
                        compact: true,
                      )
                    : _LanguageGrid(
                        children: [
                          for (final (i, language) in languages.indexed)
                            _LanguageTile(
                              language: language,
                              color: HSLColor.fromAHSL(
                                1,
                                (i * 47.0) % 360,
                                0.45,
                                theme.brightness == Brightness.dark
                                    ? 0.32
                                    : 0.62,
                              ).toColor(),
                            ),
                        ],
                      ),
              ),
        ),
      ],
    );
  }
}

class _LanguageGrid extends StatelessWidget {
  const _LanguageGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / 170).floor().clamp(2, 6);
      return GridView.count(
        crossAxisCount: columns,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.2,
        children: children,
      );
    },
  );
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.language, required this.color});
  final DiscoveryLanguage language;

  /// Background when the server has no artwork for the language.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final image = language.imageUrl;
    final native = language.nativeName;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.openLanguage(language.id),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image != null) ...[
              CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCC000000), Color(0x33000000)],
                  ),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    language.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (native != null && native != language.name)
                    Text(
                      native,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _resultState(
  AsyncValue<SearchResults> results, {
  required WidgetRef ref,
  required SearchRequest request,
  required Widget Function(SearchResults) data,
}) => results.when(
  skipLoadingOnReload: true,
  loading: () => const LoadingSkeleton.list(),
  error: (error, _) => ErrorState(
    error: error,
    onRetry: () => ref.invalidate(searchResultsProvider(request)),
  ),
  data: (r) => r.isEmpty
      ? EmptyState(
          icon: Icons.search_off_rounded,
          title: 'No results for "${request.query}"',
          message: 'Check the spelling or try fewer words.',
        )
      : data(r),
);

class _AllResults extends ConsumerWidget {
  const _AllResults({
    required this.query,
    required this.onUsed,
    required this.onSeeAll,
  });

  final String query;
  final VoidCallback onUsed;
  final ValueChanged<int> onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = SearchRequest(query, SearchType.all, 10);
    final results = ref.watch(searchResultsProvider(request));
    final playlists = filterPlaylists(
      ref.watch(playlistsProvider).value ?? const <Playlist>[],
      query,
    );
    return _resultState(
      results,
      ref: ref,
      request: request,
      data: (r) {
        final songs = r.songs.take(5).toList();
        return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            if (songs.isNotEmpty) ...[
              SectionHeader(
                title: 'Songs',
                actionLabel: 'See all',
                onAction: () => onSeeAll(1),
              ),
              for (var i = 0; i < songs.length; i++)
                SongTile(
                  song: songs[i],
                  onTap: () {
                    onUsed();
                    ref
                        .read(playbackEngineProvider)
                        .playSongs(
                          r.songs,
                          index: i,
                          context: PlaybackContext(
                            kind: ContextType.search,
                            id: query,
                          ),
                        );
                  },
                ),
            ],
            if (r.artists.isNotEmpty) ...[
              SectionHeader(
                title: 'Artists',
                actionLabel: 'See all',
                onAction: () => onSeeAll(3),
              ),
              Shelf(
                height: 190,
                itemCount: r.artists.length,
                itemBuilder: (context, i) => ArtistCard(
                  name: r.artists[i].name,
                  artwork: r.artists[i].artwork,
                  onTap: () {
                    onUsed();
                    context.openArtist(r.artists[i].seokey);
                  },
                ),
              ),
            ],
            if (r.albums.isNotEmpty) ...[
              SectionHeader(
                title: 'Albums',
                actionLabel: 'See all',
                onAction: () => onSeeAll(2),
              ),
              Shelf(
                itemCount: r.albums.length,
                itemBuilder: (context, i) => AlbumCard(
                  album: r.albums[i],
                  onTap: () {
                    onUsed();
                    context.openAlbum(r.albums[i].seokey);
                  },
                ),
              ),
            ],
            if (playlists.isNotEmpty) ...[
              SectionHeader(
                title: 'Your playlists',
                actionLabel: 'See all',
                onAction: () => onSeeAll(4),
              ),
              Shelf(
                itemCount: playlists.length,
                itemBuilder: (context, i) => PlaylistCard(
                  playlist: playlists[i],
                  onTap: () => context.openPlaylist(playlists[i].id),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SongResults extends ConsumerWidget {
  const _SongResults({
    required this.request,
    required this.onUsed,
    required this.onShowMore,
  });

  final SearchRequest request;
  final VoidCallback onUsed;
  final VoidCallback onShowMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider(request));
    return _resultState(
      results,
      ref: ref,
      request: request,
      data: (r) {
        final canShowMore =
            r.songs.length >= request.limit && request.limit < _maxLimit;
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 32, top: 4),
          itemCount: r.songs.length + (canShowMore ? 1 : 0),
          itemBuilder: (context, i) {
            if (i == r.songs.length) {
              return _ShowMoreButton(onPressed: onShowMore);
            }
            return SongTile(
              song: r.songs[i],
              onTap: () {
                onUsed();
                ref
                    .read(playbackEngineProvider)
                    .playSongs(
                      r.songs,
                      index: i,
                      context: PlaybackContext(
                        kind: ContextType.search,
                        id: request.query,
                      ),
                    );
              },
            );
          },
        );
      },
    );
  }
}

class _GridResults extends ConsumerWidget {
  const _GridResults({
    required this.request,
    required this.onUsed,
    required this.onShowMore,
  });

  final SearchRequest request;
  final VoidCallback onUsed;
  final VoidCallback onShowMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider(request));
    final artists = request.type == SearchType.artists;
    return _resultState(
      results,
      ref: ref,
      request: request,
      data: (r) {
        final count = artists ? r.artists.length : r.albums.length;
        if (count == 0) {
          return EmptyState(
            icon: Icons.search_off_rounded,
            title: artists ? 'No artists found' : 'No albums found',
          );
        }
        final canShowMore = count >= request.limit && request.limit < _maxLimit;
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 180,
                  mainAxisExtent: 220,
                ),
                itemCount: count,
                itemBuilder: (context, i) {
                  if (artists) {
                    final artist = r.artists[i];
                    return ArtistCard(
                      name: artist.name,
                      artwork: artist.artwork,
                      onTap: () {
                        onUsed();
                        context.openArtist(artist.seokey);
                      },
                    );
                  }
                  final album = r.albums[i];
                  return AlbumCard(
                    album: album,
                    onTap: () {
                      onUsed();
                      context.openAlbum(album.seokey);
                    },
                  );
                },
              ),
            ),
            if (canShowMore)
              SliverToBoxAdapter(child: _ShowMoreButton(onPressed: onShowMore)),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        );
      },
    );
  }
}

/// The API has no playlist search; this filters the user's own playlists.
class _PlaylistResults extends ConsumerWidget {
  const _PlaylistResults({required this.query});
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);
    return playlists.when(
      loading: () => const LoadingSkeleton.list(),
      error: (error, _) => ErrorState(
        error: error,
        onRetry: () => ref.invalidate(playlistsProvider),
      ),
      data: (all) {
        final matches = filterPlaylists(all, query);
        if (matches.isEmpty) {
          return const EmptyState(
            icon: Icons.queue_music_rounded,
            title: 'No matching playlists',
            message: 'Only your own playlists are searched here.',
          );
        }
        return ListView.builder(
          itemCount: matches.length,
          itemBuilder: (context, i) {
            final p = matches[i];
            return ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.queue_music_rounded),
              ),
              title: Text(p.name),
              subtitle: Text(
                '${p.trackCount} ${p.trackCount == 1 ? 'song' : 'songs'}',
              ),
              onTap: () => context.openPlaylist(p.id),
            );
          },
        );
      },
    );
  }
}

class _ShowMoreButton extends StatelessWidget {
  const _ShowMoreButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: OutlinedButton(
        onPressed: onPressed,
        child: const Text('Show more results'),
      ),
    ),
  );
}
