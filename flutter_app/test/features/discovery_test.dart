import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/errors/app_exception.dart';
import 'package:resonance/core/storage/local_cache.dart';
import 'package:resonance/domain/entities/library.dart';
import 'package:resonance/domain/entities/music.dart';
import 'package:resonance/features/discovery/discovery_api.dart';
import 'package:resonance/features/discovery/discovery_models.dart';
import 'package:resonance/features/discovery/discovery_providers.dart';
import 'package:resonance/features/discovery/discovery_repository.dart';

import '../support/discovery_fakes.dart';

/// Shapes exactly as `backend/src/models/discovery.rs` serialises them.
const _languageJson = {
  'id': 'Malayalam',
  'slug': 'malayalam',
  'name': 'Malayalam',
  'native_name': 'മലയാളം',
  'image_url': 'https://img.example/ml.jpg',
  'available_tracks': 42,
  'available_artists': 7,
};

const _artistJson = {
  'id': 'arijit-singh',
  'name': 'Arijit Singh',
  'artwork': {'small': null, 'medium': 'https://img.example/m.jpg'},
  'languages': [
    {'id': 'Hindi', 'name': 'Hindi'},
  ],
  'genres': [
    {'id': 'romantic', 'name': 'Romantic'},
  ],
  'popularity': 7.25,
  'available_songs': 322,
  'is_trending': true,
  'provider_url': null,
};

/// A [DiscoveryApi] driven by the test instead of HTTP.
class _ScriptedApi implements DiscoveryApi {
  Object? failWith;
  int languageCalls = 0;
  List<DiscoveryLanguage> languageList = [
    DiscoveryLanguage.fromJson(_languageJson),
  ];

  @override
  Future<List<DiscoveryLanguage>> languages() async {
    languageCalls++;
    if (failWith case final error?) throw error;
    return languageList;
  }

  @override
  Future<Paged<DiscoveryArtist>> artists(
    ArtistQuery query, {
    int page = 1,
    Iterable<String> exclude = const [],
  }) async {
    if (failWith case final error?) throw error;
    return Paged([
      DiscoveryArtist.fromJson(_artistJson),
    ], PageMeta(page: page, perPage: query.perPage, total: 1, totalPages: 1));
  }

  @override
  Future<List<DiscoveryGenre>> genres({
    Iterable<String> languages = const [],
    int? limit,
  }) async => const [];

  @override
  Future<List<Song>> trending({
    Iterable<String> languages = const [],
    int? limit,
  }) async => const [];

  @override
  Future<DiscoverySearchResults> search(
    String query, {
    DiscoverySearchType type = DiscoverySearchType.all,
    Iterable<String> languages = const [],
    int? limit,
  }) async => DiscoverySearchResults(query: query);
}

const _offline = ApiException(kind: ApiErrorKind.network, message: 'offline');

void main() {
  group('models', () {
    test('parse the backend payloads', () {
      final language = DiscoveryLanguage.fromJson(_languageJson);
      expect(language.id, 'Malayalam');
      expect(language.slug, 'malayalam');
      expect(language.nativeName, 'മലയാളം');
      expect(language.availableTracks, 42);
      expect(DiscoveryLanguage.fromJson(language.toJson()), language);

      final artist = DiscoveryArtist.fromJson(_artistJson);
      expect(artist.artwork.medium, 'https://img.example/m.jpg');
      expect(artist.artwork.small, isNull);
      expect(artist.languages.single.id, 'Hindi');
      expect(artist.genres.single.name, 'Romantic');
      expect(artist.isTrending, isTrue);
      expect(artist.availableSongs, 322);
      expect(DiscoveryArtist.fromJson(artist.toJson()), artist);
    });

    test('missing artwork stays empty so the UI can use its placeholder', () {
      final artist = DiscoveryArtist.fromJson({
        'id': 'x',
        'name': 'X',
        'artwork': {'small': null, 'medium': null, 'large': null},
      });
      expect(artist.artwork.isEmpty, isTrue);
      expect(artist.languages, isEmpty);
    });

    test('artist queries ignore id order and duplicates', () {
      final a = ArtistQuery(languages: ['tamil', 'hindi', 'tamil']);
      final b = ArtistQuery(languages: ['hindi', 'tamil'], search: '  ');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.languages, ['hindi', 'tamil']);
      expect(ArtistQuery(search: ' ar '), isNot(a));
      expect(languageKey(['tamil', 'hindi', 'hindi']), 'hindi,tamil');
    });
  });

  group('repository', () {
    test('serves the last answer when offline, fresh data otherwise', () async {
      final api = _ScriptedApi();
      final repository = DiscoveryRepositoryImpl(api, MemoryLocalCache());

      expect((await repository.languages()).single.id, 'Malayalam');

      api.failWith = _offline;
      expect((await repository.languages()).single.id, 'Malayalam');

      // A new server-side language reaches the app on the next fetch.
      api
        ..failWith = null
        ..languageList = [
          ...api.languageList,
          const DiscoveryLanguage(id: 'Tulu', slug: 'tulu', name: 'Tulu'),
        ];
      expect((await repository.languages()).map((l) => l.id), [
        'Malayalam',
        'Tulu',
      ]);
    });

    test('errors other than offline are not hidden by the cache', () async {
      final api = _ScriptedApi();
      final repository = DiscoveryRepositoryImpl(api, MemoryLocalCache());
      await repository.languages();
      api.failWith = const ApiException(
        kind: ApiErrorKind.unauthorized,
        message: 'signed out',
      );
      expect(repository.languages(), throwsA(isA<ApiException>()));
    });

    test('caches the first artist page per filter', () async {
      final api = _ScriptedApi();
      final repository = DiscoveryRepositoryImpl(api, MemoryLocalCache());
      final query = ArtistQuery(languages: ['hindi']);
      await repository.artists(query);
      api.failWith = _offline;
      final cached = await repository.artists(query);
      expect(cached.items.single.id, 'arijit-singh');
      expect(cached.meta.total, 1);
      expect(repository.artists(query, page: 2), throwsA(isA<ApiException>()));
    });
  });

  group('providers', () {
    test('languages come from the repository', () async {
      final fake = FakeDiscoveryRepository();
      final container = ProviderContainer(
        overrides: [discoveryRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      final languages = await container.read(discoveryLanguagesProvider.future);
      expect(languages.map((l) => l.id), ['Hindi', 'Malayalam']);
    });

    test('artists follow the selected languages', () async {
      final fake = FakeDiscoveryRepository();
      final container = ProviderContainer(
        overrides: [discoveryRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      final page = await container.read(
        discoveryArtistsProvider(ArtistQuery(languages: ['Malayalam'])).future,
      );
      expect(page.items.map((a) => a.id), ['vijay-yesudas']);
    });
  });

  group('pager', () {
    test('loads pages until the last one and skips duplicates', () async {
      final fake = FakeDiscoveryRepository(
        artists: [
          for (var i = 0; i < 5; i++)
            DiscoveryArtist(id: 'artist-$i', name: 'Artist $i'),
        ],
      );
      final pager = DiscoveryArtistPager(fake, ArtistQuery(perPage: 2));
      await Future.wait([pager.loadMore(), pager.loadMore()]);
      expect(pager.items.length, 2, reason: 'concurrent calls share a load');
      await pager.loadMore();
      await pager.loadMore();
      expect(pager.items.map((a) => a.id), [
        for (var i = 0; i < 5; i++) 'artist-$i',
      ]);
      expect(pager.hasMore, isFalse);
      await pager.loadMore();
      expect(fake.calls, 3);
    });
  });
}
