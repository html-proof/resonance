import '../../core/storage/local_cache.dart';
import '../../domain/entities/music.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/remote_api.dart';
import 'cache_policy.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._api, this._cache);

  final MusicApi _api;
  final LocalCache _cache;

  /// Recently seen songs, so queues and history can show metadata without
  /// extra requests. Bounded to keep memory flat.
  final _songs = <String, Song>{};
  static const _maxKnownSongs = 2000;

  @override
  Song? knownSong(String seokey) =>
      _songs[seokey] ??
      _cache.read(
        CacheBox.catalog,
        'song:$seokey',
        (json) => Song.fromJson((json! as Map).cast<String, dynamic>()),
      );

  @override
  void rememberSongs(Iterable<Song> songs) {
    for (final song in songs) {
      _songs.remove(song.seokey);
      _songs[song.seokey] = song;
    }
    while (_songs.length > _maxKnownSongs) {
      _songs.remove(_songs.keys.first);
    }
  }

  T _remember<T>(T value, Iterable<Song> songs) {
    rememberSongs(songs);
    return value;
  }

  @override
  Future<SearchResults> search(
    String query, {
    SearchType type = SearchType.all,
    int? limit,
  }) async {
    final results = await _api.search(query, type: type, limit: limit);
    return _remember(results, results.songs);
  }

  @override
  Future<HomeFeed> home({String? language}) async {
    final feed = await networkFirst(
      cache: _cache,
      box: CacheBox.catalog,
      key: 'home:${language ?? '_default'}',
      fetch: () => _api.home(language: language),
      toJson: (v) => v.toJson(),
      fromJson: (j) => HomeFeed.fromJson((j! as Map).cast<String, dynamic>()),
    );
    return _remember(feed, [...feed.trending, ...feed.newTracks]);
  }

  @override
  Future<Recommendations> recommendations() async {
    final recs = await networkFirst(
      cache: _cache,
      box: CacheBox.catalog,
      key: 'recommendations',
      fetch: _api.recommendations,
      toJson: (v) => v.toJson(),
      fromJson: (j) =>
          Recommendations.fromJson((j! as Map).cast<String, dynamic>()),
    );
    return _remember(recs, [?recs.basedOn]);
  }

  @override
  Future<SongDetail> song(String seokey) async {
    final detail = await networkFirst(
      cache: _cache,
      box: CacheBox.catalog,
      key: 'song_detail:$seokey',
      fetch: () => _api.song(seokey),
      toJson: (v) => v.toJson(),
      fromJson: (j) => SongDetail.fromJson((j! as Map).cast<String, dynamic>()),
    );
    await _cache.put(CacheBox.catalog, 'song:$seokey', detail.song.toJson());
    return _remember(detail, [detail.song]);
  }

  @override
  Future<Album> album(String seokey) async {
    final album = await networkFirst(
      cache: _cache,
      box: CacheBox.catalog,
      key: 'album:$seokey',
      fetch: () => _api.album(seokey),
      toJson: (v) => v.toJson(),
      fromJson: (j) => Album.fromJson((j! as Map).cast<String, dynamic>()),
    );
    return _remember(album, album.tracks ?? const []);
  }

  @override
  Future<List<Album>> similarAlbums(String seokey) =>
      _api.similarAlbums(seokey, limit: 12);

  @override
  Future<Artist> artist(String seokey, {int limit = 20, int page = 1}) async {
    final artist = await networkFirst(
      cache: _cache,
      box: CacheBox.catalog,
      key: 'artist:$seokey:$page:$limit',
      fetch: () => _api.artist(seokey, limit: limit, page: page),
      toJson: (v) => v.toJson(),
      fromJson: (j) => Artist.fromJson((j! as Map).cast<String, dynamic>()),
    );
    return _remember(artist, artist.topTracks ?? const []);
  }

  @override
  Future<ArtistTracks> artistTracks(
    String seokey, {
    int limit = 20,
    int page = 1,
  }) async {
    final tracks = await _api.artistTracks(seokey, limit: limit, page: page);
    return _remember(tracks, tracks.tracks);
  }

  @override
  Future<List<Artist>> similarArtists(String seokey) =>
      _api.similarArtists(seokey, limit: 12);

  @override
  Future<ProviderPlaylist> chartPlaylist(String seokey) async {
    final playlist = await networkFirst(
      cache: _cache,
      box: CacheBox.catalog,
      key: 'chart:$seokey',
      fetch: () => _api.providerPlaylist(seokey),
      toJson: (v) => v.toJson(),
      fromJson: (j) =>
          ProviderPlaylist.fromJson((j! as Map).cast<String, dynamic>()),
    );
    return _remember(playlist, playlist.tracks);
  }

  @override
  Future<List<Song>> trending({String? language, int? limit}) async {
    final songs = await networkFirst(
      cache: _cache,
      box: CacheBox.catalog,
      key: 'trending:${language ?? '_default'}',
      fetch: () => _api.trending(language: language, limit: limit),
      toJson: (v) => encodeList(v, (s) => s.toJson()),
      fromJson: (j) => decodeList(j, Song.fromJson),
    );
    return _remember(songs, songs);
  }

  @override
  Future<NewReleases> releases({String? language, int? limit}) async {
    final releases = await networkFirst(
      cache: _cache,
      box: CacheBox.catalog,
      key: 'releases:${language ?? '_default'}',
      fetch: () => _api.releases(language: language, limit: limit),
      toJson: (v) => v.toJson(),
      fromJson: (j) =>
          NewReleases.fromJson((j! as Map).cast<String, dynamic>()),
    );
    return _remember(releases, releases.tracks);
  }

  @override
  Future<List<Chart>> charts({int? limit}) => networkFirst(
    cache: _cache,
    box: CacheBox.catalog,
    key: 'charts',
    fetch: () => _api.charts(limit: limit),
    toJson: (v) => encodeList(v, (c) => c.toJson()),
    fromJson: (j) => decodeList(j, Chart.fromJson),
  );
}
