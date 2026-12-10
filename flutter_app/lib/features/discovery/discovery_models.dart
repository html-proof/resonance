// Discovery data served by `GET /api/v1/discovery/*`. Everything here comes
// from the server's catalogue; the app ships no language, artist or genre
// lists of its own.

import 'package:flutter/foundation.dart';

import '../../core/network/api_client.dart' show JsonMap;
import '../../domain/entities/music.dart';

JsonMap _map(Object? json) => (json! as Map).cast<String, dynamic>();

List<T> _list<T>(Object? json, T Function(JsonMap) parse) => json is List
    ? json.map((e) => parse(_map(e))).toList(growable: false)
    : const [];

int _int(Object? value) => value is num ? value.toInt() : 0;

/// A language with music in the catalogue.
@immutable
class DiscoveryLanguage {
  const DiscoveryLanguage({
    required this.id,
    required this.slug,
    required this.name,
    this.nativeName,
    this.imageUrl,
    this.availableTracks = 0,
    this.availableArtists = 0,
  });

  factory DiscoveryLanguage.fromJson(JsonMap json) => DiscoveryLanguage(
    id: json['id'] as String,
    slug: json['slug'] as String? ?? json['id'] as String,
    name: json['name'] as String,
    nativeName: json['native_name'] as String?,
    imageUrl: json['image_url'] as String?,
    availableTracks: _int(json['available_tracks']),
    availableArtists: _int(json['available_artists']),
  );

  /// The provider's name for the language (e.g. `Malayalam`). This is the
  /// value stored in user preferences and accepted by every filter.
  final String id;

  /// URL-safe form of [id] (e.g. `malayalam`); filters accept either.
  final String slug;
  final String name;
  final String? nativeName;

  /// Server-chosen artwork; `null` means the UI shows its placeholder.
  final String? imageUrl;
  final int availableTracks;
  final int availableArtists;

  JsonMap toJson() => {
    'id': id,
    'slug': slug,
    'name': name,
    'native_name': nativeName,
    'image_url': imageUrl,
    'available_tracks': availableTracks,
    'available_artists': availableArtists,
  };

  @override
  bool operator ==(Object other) =>
      other is DiscoveryLanguage &&
      other.id == id &&
      other.slug == slug &&
      other.name == name &&
      other.nativeName == nativeName &&
      other.imageUrl == imageUrl &&
      other.availableTracks == availableTracks &&
      other.availableArtists == availableArtists;

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    name,
    nativeName,
    imageUrl,
    availableTracks,
    availableArtists,
  );
}

/// An id and display name (an artist's languages or genres).
@immutable
class DiscoveryLabel {
  const DiscoveryLabel({required this.id, required this.name});

  factory DiscoveryLabel.fromJson(JsonMap json) =>
      DiscoveryLabel(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;

  JsonMap toJson() => {'id': id, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is DiscoveryLabel && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

@immutable
class DiscoveryArtist {
  const DiscoveryArtist({
    required this.id,
    required this.name,
    this.artwork = const Artwork(),
    this.languages = const [],
    this.genres = const [],
    this.popularity = 0,
    this.availableSongs = 0,
    this.isTrending = false,
    this.providerUrl,
  });

  factory DiscoveryArtist.fromJson(JsonMap json) => DiscoveryArtist(
    id: json['id'] as String,
    name: json['name'] as String,
    artwork: json['artwork'] is Map
        ? Artwork.fromJson(_map(json['artwork']))
        : const Artwork(),
    languages: _list(json['languages'], DiscoveryLabel.fromJson),
    genres: _list(json['genres'], DiscoveryLabel.fromJson),
    popularity: (json['popularity'] as num?)?.toDouble() ?? 0,
    availableSongs: _int(json['available_songs']),
    isTrending: json['is_trending'] as bool? ?? false,
    providerUrl: json['provider_url'] as String?,
  );

  /// The artist's seokey, usable with `/music/artists/{id}` and follows.
  final String id;
  final String name;

  /// Empty when the provider has no picture; the UI then shows a placeholder.
  final Artwork artwork;
  final List<DiscoveryLabel> languages;
  final List<DiscoveryLabel> genres;
  final double popularity;
  final int availableSongs;
  final bool isTrending;
  final String? providerUrl;

  JsonMap toJson() => {
    'id': id,
    'name': name,
    'artwork': artwork.toJson(),
    'languages': [for (final l in languages) l.toJson()],
    'genres': [for (final g in genres) g.toJson()],
    'popularity': popularity,
    'available_songs': availableSongs,
    'is_trending': isTrending,
    'provider_url': providerUrl,
  };

  @override
  bool operator ==(Object other) =>
      other is DiscoveryArtist &&
      other.id == id &&
      other.name == name &&
      other.artwork == artwork &&
      listEquals(other.languages, languages) &&
      listEquals(other.genres, genres) &&
      other.popularity == popularity &&
      other.availableSongs == availableSongs &&
      other.isTrending == isTrending &&
      other.providerUrl == providerUrl;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    artwork,
    Object.hashAll(languages),
    Object.hashAll(genres),
    popularity,
    availableSongs,
    isTrending,
    providerUrl,
  );
}

@immutable
class DiscoveryGenre {
  const DiscoveryGenre({
    required this.id,
    required this.name,
    this.availableTracks = 0,
    this.imageUrl,
  });

  factory DiscoveryGenre.fromJson(JsonMap json) => DiscoveryGenre(
    id: json['id'] as String,
    name: json['name'] as String,
    availableTracks: _int(json['available_tracks']),
    imageUrl: json['image_url'] as String?,
  );

  final String id;
  final String name;
  final int availableTracks;
  final String? imageUrl;

  JsonMap toJson() => {
    'id': id,
    'name': name,
    'available_tracks': availableTracks,
    'image_url': imageUrl,
  };

  @override
  bool operator ==(Object other) =>
      other is DiscoveryGenre &&
      other.id == id &&
      other.name == name &&
      other.availableTracks == availableTracks &&
      other.imageUrl == imageUrl;

  @override
  int get hashCode => Object.hash(id, name, availableTracks, imageUrl);
}

enum DiscoverySearchType {
  all,
  artists,
  tracks;

  String get wire => name;
}

@immutable
class DiscoverySearchResults {
  const DiscoverySearchResults({
    required this.query,
    this.artists = const [],
    this.tracks = const [],
  });

  factory DiscoverySearchResults.fromJson(JsonMap json) =>
      DiscoverySearchResults(
        query: json['query'] as String? ?? '',
        artists: _list(json['artists'], DiscoveryArtist.fromJson),
        tracks: _list(json['tracks'], Song.fromJson),
      );

  final String query;
  final List<DiscoveryArtist> artists;
  final List<Song> tracks;
}

/// Filter for [DiscoveryArtist] listings. Usable as a provider family key:
/// equal filters (same ids in any order) compare equal.
@immutable
class ArtistQuery {
  ArtistQuery({
    Iterable<String> languages = const [],
    Iterable<String> genres = const [],
    String? search,
    this.trendingOnly = false,
    this.perPage = 30,
  }) : languages = _sorted(languages),
       genres = _sorted(genres),
       search = (search?.trim().isEmpty ?? true) ? null : search!.trim();

  static List<String> _sorted(Iterable<String> ids) =>
      (ids.toSet().toList()..sort());

  final List<String> languages;
  final List<String> genres;
  final String? search;
  final bool trendingOnly;
  final int perPage;

  /// Stable text form, used as a cache key.
  String get key =>
      'l=${languages.join(',')}|g=${genres.join(',')}|q=${search ?? ''}|'
      't=$trendingOnly|n=$perPage';

  @override
  bool operator ==(Object other) => other is ArtistQuery && other.key == key;

  @override
  int get hashCode => key.hashCode;
}
