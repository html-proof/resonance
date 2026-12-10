import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/domain/entities/library.dart';
import 'package:resonance/domain/usecases/catalog_usecases.dart';

import '../support/fakes.dart';

Playlist _playlist(String name, {int tracks = 0, int day = 1, String? desc}) =>
    Playlist(
      id: name,
      name: name,
      description: desc,
      trackCount: tracks,
      owner: const PlaylistOwner(id: 'u', username: 'me'),
      isOwner: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026, 1, day),
    );

void main() {
  group('normalizeSearchQuery', () {
    test('collapses whitespace', () {
      expect(normalizeSearchQuery('  tum   hi\tho '), 'tum hi ho');
    });

    test('rejects empty and non-Latin queries', () {
      expect(normalizeSearchQuery('   '), isNull);
      expect(normalizeSearchQuery('तुम ही हो'), isNull);
      expect(normalizeSearchQuery('!!!'), isNull);
    });

    test('caps the length at 200 characters', () {
      expect(normalizeSearchQuery('a' * 300)!.length, 200);
    });
  });

  group('search history', () {
    test('newest first, no case-insensitive duplicates, capped', () {
      var history = <String>[];
      for (final q in ['arijit', 'shreya', 'ARIJIT', 'kk']) {
        history = pushSearchHistory(history, q, max: 3);
      }
      expect(history, ['kk', 'ARIJIT', 'shreya']);
    });

    test('suggestions prefer prefix matches', () {
      final history = ['love songs', 'arijit love', 'lofi'];
      expect(searchSuggestions(history, 'lo'), [
        'love songs',
        'lofi',
        'arijit love',
      ]);
      expect(searchSuggestions(history, ''), history);
    });
  });

  test('albumsFromTracks groups by album, most tracks first', () {
    final tracks = [
      testSong('a', album: 'one'),
      testSong('b', album: 'two'),
      testSong('c', album: 'two'),
      testSong('d'),
      testSong('e', album: 'three'),
    ];
    final albums = albumsFromTracks(tracks);
    expect(albums.map((a) => a.album.seokey), ['two', 'one', 'three']);
    expect(albums.first.trackCount, 2);
  });

  group('playlists', () {
    final list = [
      _playlist('Chill', tracks: 3, day: 5),
      _playlist('anthems', tracks: 10, day: 1, desc: 'Big choruses'),
      _playlist('Road trip', tracks: 7, day: 9),
    ];

    test('sorts', () {
      expect(sortPlaylists(list, PlaylistSort.recent).map((p) => p.name), [
        'Road trip',
        'Chill',
        'anthems',
      ]);
      expect(
        sortPlaylists(list, PlaylistSort.alphabetical).map((p) => p.name),
        ['anthems', 'Chill', 'Road trip'],
      );
      expect(sortPlaylists(list, PlaylistSort.trackCount).map((p) => p.name), [
        'anthems',
        'Road trip',
        'Chill',
      ]);
    });

    test('filters by name and description', () {
      expect(filterPlaylists(list, 'chor').single.name, 'anthems');
      expect(filterPlaylists(list, 'TRIP').single.name, 'Road trip');
      expect(filterPlaylists(list, ' '), list);
    });
  });

  test('uniqueSongs keeps the first occurrence and skips nulls', () {
    final a = testSong('a');
    final b = testSong('b');
    expect(uniqueSongs([a, null, b, a]), [a, b]);
  });
}
