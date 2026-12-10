// Discovery reads with an offline fallback: every successful answer is kept
// in the catalogue cache, and the last copy is served when the device is
// offline or the music provider is down. Fresh data always wins when the
// server answers, so catalogue changes show up without an app release.

import '../../core/storage/local_cache.dart';
import '../../data/repositories/cache_policy.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import 'discovery_api.dart';
import 'discovery_models.dart';

abstract interface class DiscoveryRepository {
  Future<List<DiscoveryLanguage>> languages();

  /// One page of artists. Only the first page of each filter is cached;
  /// later pages need the network.
  Future<Paged<DiscoveryArtist>> artists(
    ArtistQuery query, {
    int page = 1,
    Iterable<String> exclude = const [],
  });

  Future<List<DiscoveryGenre>> genres({Iterable<String> languages = const []});

  Future<List<Song>> trending({Iterable<String> languages = const []});

  Future<DiscoverySearchResults> search(
    String query, {
    DiscoverySearchType type = DiscoverySearchType.all,
    Iterable<String> languages = const [],
  });
}

class DiscoveryRepositoryImpl implements DiscoveryRepository {
  DiscoveryRepositoryImpl(this._api, this._cache);

  final DiscoveryApi _api;
  final LocalCache _cache;

  static const _box = CacheBox.catalog;

  static String _key(String name, [Iterable<String> ids = const []]) {
    final sorted = ids.toSet().toList()..sort();
    return 'discovery:$name:${sorted.join(',')}';
  }

  @override
  Future<List<DiscoveryLanguage>> languages() => networkFirst(
    cache: _cache,
    box: _box,
    key: _key('languages'),
    fetch: _api.languages,
    toJson: (v) => encodeList(v, (l) => l.toJson()),
    fromJson: (j) => decodeList(j, DiscoveryLanguage.fromJson),
  );

  @override
  Future<Paged<DiscoveryArtist>> artists(
    ArtistQuery query, {
    int page = 1,
    Iterable<String> exclude = const [],
  }) {
    if (page != 1 || exclude.isNotEmpty) {
      return _api.artists(query, page: page, exclude: exclude);
    }
    return networkFirst(
      cache: _cache,
      box: _box,
      key: 'discovery:artists:${query.key}',
      fetch: () => _api.artists(query),
      toJson: (v) => {
        'items': encodeList(v.items, (a) => a.toJson()),
        'meta': {
          'page': v.meta.page,
          'per_page': v.meta.perPage,
          'total': v.meta.total,
          'total_pages': v.meta.totalPages,
        },
      },
      fromJson: (j) {
        final map = (j! as Map).cast<String, dynamic>();
        return Paged(
          decodeList(map['items'], DiscoveryArtist.fromJson),
          PageMeta.fromJson((map['meta'] as Map).cast<String, dynamic>()),
        );
      },
    );
  }

  @override
  Future<List<DiscoveryGenre>> genres({
    Iterable<String> languages = const [],
  }) => networkFirst(
    cache: _cache,
    box: _box,
    key: _key('genres', languages),
    fetch: () => _api.genres(languages: languages),
    toJson: (v) => encodeList(v, (g) => g.toJson()),
    fromJson: (j) => decodeList(j, DiscoveryGenre.fromJson),
  );

  @override
  Future<List<Song>> trending({Iterable<String> languages = const []}) =>
      networkFirst(
        cache: _cache,
        box: _box,
        key: _key('trending', languages),
        fetch: () => _api.trending(languages: languages),
        toJson: (v) => encodeList(v, (s) => s.toJson()),
        fromJson: (j) => decodeList(j, Song.fromJson),
      );

  /// Search is always live: results go stale quickly and the server adds
  /// newly found artists to the catalogue as part of answering.
  @override
  Future<DiscoverySearchResults> search(
    String query, {
    DiscoverySearchType type = DiscoverySearchType.all,
    Iterable<String> languages = const [],
  }) => _api.search(query, type: type, languages: languages);
}
