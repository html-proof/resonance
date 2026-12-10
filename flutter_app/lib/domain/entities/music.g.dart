// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'music.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Artwork _$ArtworkFromJson(Map<String, dynamic> json) => _Artwork(
  small: json['small'] as String?,
  medium: json['medium'] as String?,
  large: json['large'] as String?,
);

Map<String, dynamic> _$ArtworkToJson(_Artwork instance) => <String, dynamic>{
  'small': ?instance.small,
  'medium': ?instance.medium,
  'large': ?instance.large,
};

_ArtistRef _$ArtistRefFromJson(Map<String, dynamic> json) => _ArtistRef(
  seokey: json['seokey'] as String,
  id: json['id'] as String?,
  name: json['name'] as String,
);

Map<String, dynamic> _$ArtistRefToJson(_ArtistRef instance) =>
    <String, dynamic>{
      'seokey': instance.seokey,
      'id': ?instance.id,
      'name': instance.name,
    };

_AlbumRef _$AlbumRefFromJson(Map<String, dynamic> json) => _AlbumRef(
  seokey: json['seokey'] as String,
  id: json['id'] as String?,
  title: json['title'] as String,
);

Map<String, dynamic> _$AlbumRefToJson(_AlbumRef instance) => <String, dynamic>{
  'seokey': instance.seokey,
  'id': ?instance.id,
  'title': instance.title,
};

_Song _$SongFromJson(Map<String, dynamic> json) => _Song(
  seokey: json['seokey'] as String,
  trackId: json['track_id'] as String?,
  title: json['title'] as String,
  artistNames: json['artist_names'] as String? ?? '',
  artists:
      (json['artists'] as List<dynamic>?)
          ?.map((e) => ArtistRef.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ArtistRef>[],
  album: json['album'] == null
      ? null
      : AlbumRef.fromJson(json['album'] as Map<String, dynamic>),
  durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
  genres:
      (json['genres'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  language: json['language'] as String?,
  label: json['label'] as String?,
  releaseDate: json['release_date'] as String?,
  isExplicit: json['is_explicit'] as bool? ?? false,
  playCount: json['play_count'] as String?,
  favoriteCount: (json['favorite_count'] as num?)?.toInt(),
  artwork: json['artwork'] == null
      ? const Artwork()
      : Artwork.fromJson(json['artwork'] as Map<String, dynamic>),
  artistImage: json['artist_image'] as String?,
  providerUrl: json['provider_url'] as String?,
);

Map<String, dynamic> _$SongToJson(_Song instance) => <String, dynamic>{
  'seokey': instance.seokey,
  'track_id': ?instance.trackId,
  'title': instance.title,
  'artist_names': instance.artistNames,
  'artists': instance.artists.map((e) => e.toJson()).toList(),
  'album': ?instance.album?.toJson(),
  'duration_seconds': ?instance.durationSeconds,
  'genres': instance.genres,
  'language': ?instance.language,
  'label': ?instance.label,
  'release_date': ?instance.releaseDate,
  'is_explicit': instance.isExplicit,
  'play_count': ?instance.playCount,
  'favorite_count': ?instance.favoriteCount,
  'artwork': instance.artwork.toJson(),
  'artist_image': ?instance.artistImage,
  'provider_url': ?instance.providerUrl,
};

_Album _$AlbumFromJson(Map<String, dynamic> json) => _Album(
  seokey: json['seokey'] as String,
  albumId: json['album_id'] as String?,
  title: json['title'] as String,
  artistNames: json['artist_names'] as String? ?? '',
  artists:
      (json['artists'] as List<dynamic>?)
          ?.map((e) => ArtistRef.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ArtistRef>[],
  durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
  isExplicit: json['is_explicit'] as bool? ?? false,
  language: json['language'] as String?,
  label: json['label'] as String?,
  trackCount: (json['track_count'] as num?)?.toInt(),
  releaseDate: json['release_date'] as String?,
  playCount: json['play_count'] as String?,
  favoriteCount: (json['favorite_count'] as num?)?.toInt(),
  artwork: json['artwork'] == null
      ? const Artwork()
      : Artwork.fromJson(json['artwork'] as Map<String, dynamic>),
  providerUrl: json['provider_url'] as String?,
  tracks: (json['tracks'] as List<dynamic>?)
      ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AlbumToJson(_Album instance) => <String, dynamic>{
  'seokey': instance.seokey,
  'album_id': ?instance.albumId,
  'title': instance.title,
  'artist_names': instance.artistNames,
  'artists': instance.artists.map((e) => e.toJson()).toList(),
  'duration_seconds': ?instance.durationSeconds,
  'is_explicit': instance.isExplicit,
  'language': ?instance.language,
  'label': ?instance.label,
  'track_count': ?instance.trackCount,
  'release_date': ?instance.releaseDate,
  'play_count': ?instance.playCount,
  'favorite_count': ?instance.favoriteCount,
  'artwork': instance.artwork.toJson(),
  'provider_url': ?instance.providerUrl,
  'tracks': ?instance.tracks?.map((e) => e.toJson()).toList(),
};

_Artist _$ArtistFromJson(Map<String, dynamic> json) => _Artist(
  seokey: json['seokey'] as String,
  artistId: json['artist_id'] as String?,
  name: json['name'] as String,
  songCount: (json['song_count'] as num?)?.toInt(),
  albumCount: (json['album_count'] as num?)?.toInt(),
  favoriteCount: (json['favorite_count'] as num?)?.toInt(),
  artwork: json['artwork'] == null
      ? const Artwork()
      : Artwork.fromJson(json['artwork'] as Map<String, dynamic>),
  providerUrl: json['provider_url'] as String?,
  topTracks: (json['top_tracks'] as List<dynamic>?)
      ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
      .toList(),
  totalTracks: (json['total_tracks'] as num?)?.toInt(),
);

Map<String, dynamic> _$ArtistToJson(_Artist instance) => <String, dynamic>{
  'seokey': instance.seokey,
  'artist_id': ?instance.artistId,
  'name': instance.name,
  'song_count': ?instance.songCount,
  'album_count': ?instance.albumCount,
  'favorite_count': ?instance.favoriteCount,
  'artwork': instance.artwork.toJson(),
  'provider_url': ?instance.providerUrl,
  'top_tracks': ?instance.topTracks?.map((e) => e.toJson()).toList(),
  'total_tracks': ?instance.totalTracks,
};

_ArtistTracks _$ArtistTracksFromJson(Map<String, dynamic> json) =>
    _ArtistTracks(
      artist: ArtistRef.fromJson(json['artist'] as Map<String, dynamic>),
      tracks:
          (json['tracks'] as List<dynamic>?)
              ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Song>[],
      total: (json['total'] as num?)?.toInt(),
      page: (json['page'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
    );

Map<String, dynamic> _$ArtistTracksToJson(_ArtistTracks instance) =>
    <String, dynamic>{
      'artist': instance.artist.toJson(),
      'tracks': instance.tracks.map((e) => e.toJson()).toList(),
      'total': ?instance.total,
      'page': instance.page,
      'limit': instance.limit,
    };

_Chart _$ChartFromJson(Map<String, dynamic> json) => _Chart(
  seokey: json['seokey'] as String,
  playlistId: json['playlist_id'] as String?,
  title: json['title'] as String,
  language: json['language'] as String?,
  favoriteCount: (json['favorite_count'] as num?)?.toInt(),
  isExplicit: json['is_explicit'] as bool? ?? false,
  playCount: json['play_count'] as String?,
  artwork: json['artwork'] == null
      ? const Artwork()
      : Artwork.fromJson(json['artwork'] as Map<String, dynamic>),
  providerUrl: json['provider_url'] as String?,
);

Map<String, dynamic> _$ChartToJson(_Chart instance) => <String, dynamic>{
  'seokey': instance.seokey,
  'playlist_id': ?instance.playlistId,
  'title': instance.title,
  'language': ?instance.language,
  'favorite_count': ?instance.favoriteCount,
  'is_explicit': instance.isExplicit,
  'play_count': ?instance.playCount,
  'artwork': instance.artwork.toJson(),
  'provider_url': ?instance.providerUrl,
};

_NewReleases _$NewReleasesFromJson(Map<String, dynamic> json) => _NewReleases(
  language: json['language'] as String,
  tracks:
      (json['tracks'] as List<dynamic>?)
          ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Song>[],
  albums:
      (json['albums'] as List<dynamic>?)
          ?.map((e) => Album.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Album>[],
);

Map<String, dynamic> _$NewReleasesToJson(_NewReleases instance) =>
    <String, dynamic>{
      'language': instance.language,
      'tracks': instance.tracks.map((e) => e.toJson()).toList(),
      'albums': instance.albums.map((e) => e.toJson()).toList(),
    };

_ProviderPlaylist _$ProviderPlaylistFromJson(Map<String, dynamic> json) =>
    _ProviderPlaylist(
      seokey: json['seokey'] as String,
      chart: json['chart'] == null
          ? null
          : Chart.fromJson(json['chart'] as Map<String, dynamic>),
      tracks:
          (json['tracks'] as List<dynamic>?)
              ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Song>[],
    );

Map<String, dynamic> _$ProviderPlaylistToJson(_ProviderPlaylist instance) =>
    <String, dynamic>{
      'seokey': instance.seokey,
      'chart': ?instance.chart?.toJson(),
      'tracks': instance.tracks.map((e) => e.toJson()).toList(),
    };

_SearchResults _$SearchResultsFromJson(Map<String, dynamic> json) =>
    _SearchResults(
      query: json['query'] as String,
      songs:
          (json['songs'] as List<dynamic>?)
              ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Song>[],
      albums:
          (json['albums'] as List<dynamic>?)
              ?.map((e) => Album.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Album>[],
      artists:
          (json['artists'] as List<dynamic>?)
              ?.map((e) => Artist.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Artist>[],
    );

Map<String, dynamic> _$SearchResultsToJson(_SearchResults instance) =>
    <String, dynamic>{
      'query': instance.query,
      'songs': instance.songs.map((e) => e.toJson()).toList(),
      'albums': instance.albums.map((e) => e.toJson()).toList(),
      'artists': instance.artists.map((e) => e.toJson()).toList(),
    };

_PopularArtist _$PopularArtistFromJson(Map<String, dynamic> json) =>
    _PopularArtist(
      seokey: json['seokey'] as String,
      name: json['name'] as String,
      image: json['image'] as String?,
    );

Map<String, dynamic> _$PopularArtistToJson(_PopularArtist instance) =>
    <String, dynamic>{
      'seokey': instance.seokey,
      'name': instance.name,
      'image': ?instance.image,
    };

_HomeFeed _$HomeFeedFromJson(Map<String, dynamic> json) => _HomeFeed(
  language: json['language'] as String,
  trending:
      (json['trending'] as List<dynamic>?)
          ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Song>[],
  newReleases:
      (json['new_releases'] as List<dynamic>?)
          ?.map((e) => Album.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Album>[],
  newTracks:
      (json['new_tracks'] as List<dynamic>?)
          ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Song>[],
  charts:
      (json['charts'] as List<dynamic>?)
          ?.map((e) => Chart.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Chart>[],
  popularArtists:
      (json['popular_artists'] as List<dynamic>?)
          ?.map((e) => PopularArtist.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PopularArtist>[],
  unavailableSections:
      (json['unavailable_sections'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$HomeFeedToJson(_HomeFeed instance) => <String, dynamic>{
  'language': instance.language,
  'trending': instance.trending.map((e) => e.toJson()).toList(),
  'new_releases': instance.newReleases.map((e) => e.toJson()).toList(),
  'new_tracks': instance.newTracks.map((e) => e.toJson()).toList(),
  'charts': instance.charts.map((e) => e.toJson()).toList(),
  'popular_artists': instance.popularArtists.map((e) => e.toJson()).toList(),
  'unavailable_sections': instance.unavailableSections,
};

_Recommendations _$RecommendationsFromJson(Map<String, dynamic> json) =>
    _Recommendations(
      basedOn: json['based_on'] == null
          ? null
          : Song.fromJson(json['based_on'] as Map<String, dynamic>),
      albums:
          (json['albums'] as List<dynamic>?)
              ?.map((e) => Album.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Album>[],
      artists:
          (json['artists'] as List<dynamic>?)
              ?.map((e) => Artist.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Artist>[],
      charts:
          (json['charts'] as List<dynamic>?)
              ?.map((e) => Chart.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Chart>[],
    );

Map<String, dynamic> _$RecommendationsToJson(_Recommendations instance) =>
    <String, dynamic>{
      'based_on': ?instance.basedOn?.toJson(),
      'albums': instance.albums.map((e) => e.toJson()).toList(),
      'artists': instance.artists.map((e) => e.toJson()).toList(),
      'charts': instance.charts.map((e) => e.toJson()).toList(),
    };
