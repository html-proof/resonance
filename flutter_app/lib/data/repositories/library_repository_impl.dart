import '../../core/storage/local_cache.dart';
import '../../domain/entities/library.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/remote_api.dart';
import '../models/requests.dart';
import 'cache_policy.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  LibraryRepositoryImpl(this._api, this._cache, this._catalog);

  final LibraryApi _api;
  final LocalCache _cache;
  final CatalogRepository _catalog;

  /// Upper bound when walking favourite pages (50 per page).
  static const _maxFavoritePages = 20;

  @override
  Future<Paged<FavoriteEntry>> favorites({int page = 1}) async {
    final result = await _api.favorites(page: page);
    _catalog.rememberSongs(result.items.map((e) => e.song).whereType());
    return result;
  }

  @override
  Future<List<FavoriteEntry>> allFavorites() => networkFirst(
    cache: _cache,
    box: CacheBox.library,
    key: 'favorites',
    fetch: () async {
      final all = <FavoriteEntry>[];
      for (var page = 1; page <= _maxFavoritePages; page++) {
        final result = await favorites(page: page);
        all.addAll(result.items);
        if (!result.meta.hasMore) break;
      }
      return all;
    },
    toJson: (v) => encodeList(v, (e) => e.toJson()),
    fromJson: (j) => decodeList(j, FavoriteEntry.fromJson),
  );

  @override
  Future<bool> addFavorite(String seokey) async =>
      (await _api.addFavorite(seokey)).created;

  @override
  Future<void> removeFavorite(String seokey) => _api.removeFavorite(seokey);

  @override
  Future<Paged<HistoryEntry>> history({int page = 1}) async {
    final result = await _api.history(page: page);
    _catalog.rememberSongs(result.items.map((e) => e.song).whereType());
    return result;
  }

  @override
  Future<void> clearHistory() async {
    await _api.clearHistory();
    await _cache.remove(CacheBox.library, 'recently_played:_all');
  }

  @override
  Future<List<RecentlyPlayed>> recentlyPlayed({
    int limit = 20,
    String? type,
  }) async {
    final items = await networkFirst(
      cache: _cache,
      box: CacheBox.library,
      key: 'recently_played:${type ?? '_all'}',
      fetch: () => _api.recentlyPlayed(limit: limit, type: type),
      toJson: (v) => encodeList(v, (e) => e.toJson()),
      fromJson: (j) => decodeList(j, RecentlyPlayed.fromJson),
    );
    _catalog.rememberSongs(items.map((e) => e.song).whereType());
    return items;
  }

  @override
  Future<List<FollowedArtist>> followedArtists() => networkFirst(
    cache: _cache,
    box: CacheBox.library,
    key: 'followed_artists',
    fetch: () async {
      final all = <FollowedArtist>[];
      for (var page = 1; page <= 10; page++) {
        final result = await _api.followedArtists(page: page);
        all.addAll(result.items);
        if (!result.meta.hasMore) break;
      }
      return all;
    },
    toJson: (v) => encodeList(v, (e) => e.toJson()),
    fromJson: (j) => decodeList(j, FollowedArtist.fromJson),
  );

  @override
  Future<void> followArtist(String seokey) => _api.followArtist(seokey);

  @override
  Future<void> unfollowArtist(String seokey) => _api.unfollowArtist(seokey);
}

class PlaylistRepositoryImpl implements PlaylistRepository {
  PlaylistRepositoryImpl(this._api, this._cache, this._catalog);

  final PlaylistApi _api;
  final LocalCache _cache;
  final CatalogRepository _catalog;

  @override
  Future<List<Playlist>> playlists() => networkFirst(
    cache: _cache,
    box: CacheBox.library,
    key: 'playlists',
    fetch: () async {
      final all = <Playlist>[];
      for (var page = 1; page <= 10; page++) {
        final result = await _api.list(page: page);
        all.addAll(result.items);
        if (!result.meta.hasMore) break;
      }
      return all;
    },
    toJson: (v) => encodeList(v, (e) => e.toJson()),
    fromJson: (j) => decodeList(j, Playlist.fromJson),
  );

  @override
  Future<Playlist> create(CreatePlaylistRequest request) =>
      _api.create(request);

  @override
  Future<PlaylistDetail> detail(String id) async {
    final detail = await networkFirst(
      cache: _cache,
      box: CacheBox.library,
      key: 'playlist:$id',
      fetch: () async {
        // Walk the track pages (1000 tracks max per playlist).
        final (first, meta) = await _api.detail(id);
        if (!meta.hasMore) return first;
        final tracks = [...first.tracks];
        for (var page = 2; page <= meta.totalPages; page++) {
          final (next, _) = await _api.detail(id, page: page);
          tracks.addAll(next.tracks);
        }
        return first.copyWith(tracks: tracks);
      },
      toJson: (v) => v.toJson(),
      fromJson: (j) =>
          PlaylistDetail.fromJson((j! as Map).cast<String, dynamic>()),
    );
    _catalog.rememberSongs(detail.playableSongs);
    return detail;
  }

  @override
  Future<Playlist> update(String id, UpdatePlaylistRequest request) =>
      _api.update(id, request);

  @override
  Future<void> delete(String id) async {
    await _api.delete(id);
    await _cache.remove(CacheBox.library, 'playlist:$id');
  }

  @override
  Future<AddTracksResponse> addTracks(String id, List<String> seokeys) async {
    AddTracksResponse? last;
    final added = <String>[];
    final skipped = <String>[];
    // The API accepts at most 50 seokeys per request.
    for (var i = 0; i < seokeys.length; i += 50) {
      final chunk = seokeys.sublist(
        i,
        i + 50 > seokeys.length ? seokeys.length : i + 50,
      );
      last = await _api.addTracks(id, AddTracksRequest(songSeokeys: chunk));
      added.addAll(last.added);
      skipped.addAll(last.skippedDuplicates);
    }
    return AddTracksResponse(
      added: added,
      skippedDuplicates: skipped,
      trackCount: last?.trackCount ?? 0,
    );
  }

  @override
  Future<void> removeTrack(String id, String seokey) =>
      _api.removeTrack(id, seokey);

  @override
  Future<List<String>> moveTrack(String id, int from, int to) => _api.reorder(
    id,
    ReorderTracksRequest(fromPosition: from, toPosition: to),
  );
}
