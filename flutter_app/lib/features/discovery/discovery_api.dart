// `GET /api/v1/discovery/*` (see backend/src/routes/discovery.rs).

import '../../core/network/api_client.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import 'discovery_models.dart';

String? _ids(Iterable<String> ids) => ids.isEmpty ? null : ids.join(',');

class DiscoveryApi {
  DiscoveryApi(this._client);
  final ApiClient _client;

  Future<List<DiscoveryLanguage>> languages() => _client.get(
    '/discovery/languages',
    parse: listParser(DiscoveryLanguage.fromJson),
  );

  Future<Paged<DiscoveryArtist>> artists(
    ArtistQuery query, {
    int page = 1,
    Iterable<String> exclude = const [],
  }) => _client.getPaged(
    '/discovery/artists',
    query: {
      'languages': _ids(query.languages),
      'genres': _ids(query.genres),
      'q': query.search,
      if (query.trendingOnly) 'trending': true,
      'exclude': _ids(exclude),
      'page': page,
      'per_page': query.perPage,
    },
    parseItem: DiscoveryArtist.fromJson,
  );

  Future<List<DiscoveryGenre>> genres({
    Iterable<String> languages = const [],
    int? limit,
  }) => _client.get(
    '/discovery/genres',
    query: {'languages': _ids(languages), 'limit': limit},
    parse: listParser(DiscoveryGenre.fromJson),
  );

  Future<List<Song>> trending({
    Iterable<String> languages = const [],
    int? limit,
  }) => _client.get(
    '/discovery/trending',
    query: {'languages': _ids(languages), 'limit': limit},
    parse: listParser(Song.fromJson),
  );

  Future<DiscoverySearchResults> search(
    String query, {
    DiscoverySearchType type = DiscoverySearchType.all,
    Iterable<String> languages = const [],
    int? limit,
  }) => _client.get(
    '/discovery/search',
    query: {
      'q': query,
      'type': type.wire,
      'languages': _ids(languages),
      'limit': limit,
    },
    parse: objectParser(DiscoverySearchResults.fromJson),
  );
}
