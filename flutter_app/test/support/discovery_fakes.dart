// In-memory discovery data for widget and flow tests. Override
// `discoveryRepositoryProvider` with a [FakeDiscoveryRepository].

import 'package:resonance/domain/entities/library.dart';
import 'package:resonance/domain/entities/music.dart';
import 'package:resonance/features/discovery/discovery_models.dart';
import 'package:resonance/features/discovery/discovery_repository.dart';

class FakeDiscoveryRepository implements DiscoveryRepository {
  FakeDiscoveryRepository({
    List<DiscoveryLanguage>? languages,
    List<DiscoveryArtist>? artists,
    List<DiscoveryGenre>? genres,
    List<Song>? trending,
  }) : languageList = languages ?? sampleLanguages,
       artistList = artists ?? sampleArtists,
       genreList = genres ?? sampleGenres,
       trendingList = trending ?? const [];

  List<DiscoveryLanguage> languageList;
  List<DiscoveryArtist> artistList;
  List<DiscoveryGenre> genreList;
  List<Song> trendingList;

  /// When set, every call throws it (to exercise error states).
  Object? error;
  int calls = 0;

  Future<T> _answer<T>(T Function() value) async {
    calls++;
    final failure = error;
    if (failure != null) throw failure;
    return value();
  }

  static bool _inLanguages(DiscoveryArtist artist, Iterable<String> ids) {
    if (ids.isEmpty) return true;
    final wanted = ids.map((id) => id.toLowerCase()).toSet();
    return artist.languages.any((l) => wanted.contains(l.id.toLowerCase()));
  }

  @override
  Future<List<DiscoveryLanguage>> languages() => _answer(() => languageList);

  @override
  Future<Paged<DiscoveryArtist>> artists(
    ArtistQuery query, {
    int page = 1,
    Iterable<String> exclude = const [],
  }) => _answer(() {
    final search = query.search?.toLowerCase();
    final matching = artistList
        .where((a) => _inLanguages(a, query.languages))
        .where(
          (a) =>
              query.genres.isEmpty ||
              a.genres.any((g) => query.genres.contains(g.id)),
        )
        .where((a) => search == null || a.name.toLowerCase().contains(search))
        .where((a) => !query.trendingOnly || a.isTrending)
        .where((a) => !exclude.contains(a.id))
        .toList();
    final start = (page - 1) * query.perPage;
    final items = matching.skip(start).take(query.perPage).toList();
    final totalPages = (matching.length / query.perPage).ceil();
    return Paged(
      items,
      PageMeta(
        page: page,
        perPage: query.perPage,
        total: matching.length,
        totalPages: totalPages,
      ),
    );
  });

  @override
  Future<List<DiscoveryGenre>> genres({
    Iterable<String> languages = const [],
  }) => _answer(() => genreList);

  @override
  Future<List<Song>> trending({Iterable<String> languages = const []}) =>
      _answer(() => trendingList);

  @override
  Future<DiscoverySearchResults> search(
    String query, {
    DiscoverySearchType type = DiscoverySearchType.all,
    Iterable<String> languages = const [],
  }) => _answer(() {
    final q = query.toLowerCase();
    return DiscoverySearchResults(
      query: query,
      artists: type == DiscoverySearchType.tracks
          ? const []
          : artistList
                .where((a) => a.name.toLowerCase().contains(q))
                .where((a) => _inLanguages(a, languages))
                .toList(),
      tracks: type == DiscoverySearchType.artists
          ? const []
          : trendingList
                .where((s) => s.title.toLowerCase().contains(q))
                .toList(),
    );
  });
}

const sampleLanguages = [
  DiscoveryLanguage(
    id: 'Hindi',
    slug: 'hindi',
    name: 'Hindi',
    availableTracks: 120,
    availableArtists: 40,
  ),
  DiscoveryLanguage(
    id: 'Malayalam',
    slug: 'malayalam',
    name: 'Malayalam',
    nativeName: 'മലയാളം',
    availableTracks: 60,
    availableArtists: 18,
  ),
];

const sampleArtists = [
  DiscoveryArtist(
    id: 'arijit-singh',
    name: 'Arijit Singh',
    languages: [DiscoveryLabel(id: 'Hindi', name: 'Hindi')],
    genres: [DiscoveryLabel(id: 'romantic', name: 'Romantic')],
    availableSongs: 300,
    isTrending: true,
  ),
  DiscoveryArtist(
    id: 'vijay-yesudas',
    name: 'Vijay Yesudas',
    languages: [DiscoveryLabel(id: 'Malayalam', name: 'Malayalam')],
    genres: [DiscoveryLabel(id: 'melodic', name: 'Melodic')],
    availableSongs: 90,
  ),
];

const sampleGenres = [
  DiscoveryGenre(id: 'romantic', name: 'Romantic', availableTracks: 50),
  DiscoveryGenre(id: 'melodic', name: 'Melodic', availableTracks: 20),
];
