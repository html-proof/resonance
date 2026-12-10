// Pure domain rules shared by several screens. Kept free of Flutter and
// I/O so they are unit-tested directly.

import '../entities/library.dart';
import '../entities/music.dart';

/// Mirrors the backend's `sanitize_search_query`: collapses whitespace and
/// requires at least one ASCII letter or digit (the catalogue provider only
/// indexes Latin script). Returns `null` when the query cannot be sent.
String? normalizeSearchQuery(String raw) {
  final collapsed = raw.trim().split(RegExp(r'\s+')).join(' ');
  if (collapsed.isEmpty) return null;
  if (!RegExp('[A-Za-z0-9]').hasMatch(collapsed)) return null;
  return collapsed.length > 200 ? collapsed.substring(0, 200) : collapsed;
}

/// Adds [query] to the front of [history] without duplicates (case
/// insensitive), keeping at most [max] entries.
List<String> pushSearchHistory(
  List<String> history,
  String query, {
  int max = 20,
}) {
  final lower = query.toLowerCase();
  return [
    query,
    ...history.where((h) => h.toLowerCase() != lower),
  ].take(max).toList(growable: false);
}

/// History entries that start with (or contain) [prefix], best first.
List<String> searchSuggestions(List<String> history, String prefix) {
  final p = prefix.trim().toLowerCase();
  if (p.isEmpty) return history;
  final starts = history.where((h) => h.toLowerCase().startsWith(p));
  final contains = history.where(
    (h) => !h.toLowerCase().startsWith(p) && h.toLowerCase().contains(p),
  );
  return [...starts, ...contains];
}

/// An album an artist appears on, derived from their tracks. The provider
/// has no artist-albums endpoint, so the artist page builds this from the
/// albums referenced by the tracks it already has.
class AppearsOnAlbum {
  const AppearsOnAlbum({
    required this.album,
    required this.artwork,
    required this.trackCount,
  });

  final AlbumRef album;
  final Artwork artwork;

  /// How many of the artist's loaded tracks are on this album.
  final int trackCount;
}

List<AppearsOnAlbum> albumsFromTracks(List<Song> tracks) {
  final order = <String>[];
  final refs = <String, AlbumRef>{};
  final art = <String, Artwork>{};
  final counts = <String, int>{};
  for (final song in tracks) {
    final album = song.album;
    if (album == null) continue;
    if (!refs.containsKey(album.seokey)) {
      order.add(album.seokey);
      refs[album.seokey] = album;
      art[album.seokey] = song.artwork;
    }
    counts[album.seokey] = (counts[album.seokey] ?? 0) + 1;
  }
  final result = [
    for (final key in order)
      AppearsOnAlbum(
        album: refs[key]!,
        artwork: art[key]!,
        trackCount: counts[key]!,
      ),
  ];
  // Stable sort: albums with more of the artist's tracks first.
  final indexed = result.asMap().entries.toList()
    ..sort((a, b) {
      final byCount = b.value.trackCount.compareTo(a.value.trackCount);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  return [for (final e in indexed) e.value];
}

enum PlaylistSort {
  recent('Recently updated'),
  alphabetical('Alphabetical'),
  trackCount('Most tracks');

  const PlaylistSort(this.label);
  final String label;
}

List<Playlist> sortPlaylists(List<Playlist> playlists, PlaylistSort sort) {
  final sorted = [...playlists];
  switch (sort) {
    case PlaylistSort.recent:
      sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    case PlaylistSort.alphabetical:
      sorted.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    case PlaylistSort.trackCount:
      sorted.sort((a, b) => b.trackCount.compareTo(a.trackCount));
  }
  return sorted;
}

/// Filters playlists by name or description (the API has no playlist
/// search, so the Playlists search tab filters the user's own playlists).
List<Playlist> filterPlaylists(List<Playlist> playlists, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return playlists;
  return [
    for (final p in playlists)
      if (p.name.toLowerCase().contains(q) ||
          (p.description?.toLowerCase().contains(q) ?? false))
        p,
  ];
}

/// The unique songs of [entries], keeping the first (newest) occurrence.
List<Song> uniqueSongs(Iterable<Song?> entries) {
  final seen = <String>{};
  return [
    for (final song in entries)
      if (song != null && seen.add(song.seokey)) song,
  ];
}
