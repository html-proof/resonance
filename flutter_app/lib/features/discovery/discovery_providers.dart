// Riverpod wiring for server-driven discovery. Screens watch these providers
// and render their loading / error / empty states; `ref.invalidate` on a
// provider is the retry.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import 'discovery_api.dart';
import 'discovery_models.dart';
import 'discovery_repository.dart';

final discoveryApiProvider = Provider<DiscoveryApi>(
  (ref) => DiscoveryApi(ref.watch(apiClientProvider)),
);

final discoveryRepositoryProvider = Provider<DiscoveryRepository>(
  (ref) => DiscoveryRepositoryImpl(
    ref.watch(discoveryApiProvider),
    ref.watch(localCacheProvider),
  ),
);

/// Every language the server currently offers, in the server's order.
final discoveryLanguagesProvider = FutureProvider<List<DiscoveryLanguage>>(
  (ref) => ref.watch(discoveryRepositoryProvider).languages(),
);

/// First page of artists for a filter. Use [DiscoveryArtistPager] to load
/// further pages.
final discoveryArtistsProvider =
    FutureProvider.family<Paged<DiscoveryArtist>, ArtistQuery>(
      (ref, query) => ref.watch(discoveryRepositoryProvider).artists(query),
    );

/// Genres in the given languages. The key is a comma separated, sorted list
/// of language ids (empty for every language); see [languageKey].
final discoveryGenresProvider =
    FutureProvider.family<List<DiscoveryGenre>, String>(
      (ref, languages) => ref
          .watch(discoveryRepositoryProvider)
          .genres(languages: _split(languages)),
    );

/// Trending tracks in the given languages (same key as genres).
final discoveryTrendingProvider = FutureProvider.family<List<Song>, String>(
  (ref, languages) => ref
      .watch(discoveryRepositoryProvider)
      .trending(languages: _split(languages)),
);

/// Family key for a set of language ids: order and duplicates do not matter.
String languageKey(Iterable<String> languages) =>
    (languages.toSet().toList()..sort()).join(',');

List<String> _split(String key) => key.isEmpty ? const [] : key.split(',');

/// Accumulates artist pages for infinite scrolling. Not a provider: a screen
/// owns one per filter and drops it when the filter changes.
class DiscoveryArtistPager {
  DiscoveryArtistPager(this._repository, this.query);

  final DiscoveryRepository _repository;
  final ArtistQuery query;

  final List<DiscoveryArtist> _items = [];
  PageMeta? _meta;
  Future<void>? _loading;

  List<DiscoveryArtist> get items => List.unmodifiable(_items);
  bool get hasMore => _meta?.hasMore ?? true;
  bool get isLoading => _loading != null;

  /// Loads the next page; concurrent calls share one request.
  Future<void> loadMore() {
    if (!hasMore) return Future.value();
    return _loading ??= _load().whenComplete(() => _loading = null);
  }

  Future<void> _load() async {
    final page = await _repository.artists(query, page: (_meta?.page ?? 0) + 1);
    final seen = {for (final a in _items) a.id};
    _items.addAll(page.items.where((a) => !seen.contains(a.id)));
    _meta = page.meta;
  }
}
