// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FavoriteEntry _$FavoriteEntryFromJson(Map<String, dynamic> json) =>
    _FavoriteEntry(
      songSeokey: json['song_seokey'] as String,
      addedAt: DateTime.parse(json['added_at'] as String),
      song: json['song'] == null
          ? null
          : Song.fromJson(json['song'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FavoriteEntryToJson(_FavoriteEntry instance) =>
    <String, dynamic>{
      'song_seokey': instance.songSeokey,
      'added_at': instance.addedAt.toIso8601String(),
      'song': ?instance.song?.toJson(),
    };

_AddFavoriteResponse _$AddFavoriteResponseFromJson(Map<String, dynamic> json) =>
    _AddFavoriteResponse(
      songSeokey: json['song_seokey'] as String,
      created: json['created'] as bool,
    );

Map<String, dynamic> _$AddFavoriteResponseToJson(
  _AddFavoriteResponse instance,
) => <String, dynamic>{
  'song_seokey': instance.songSeokey,
  'created': instance.created,
};

_HistoryEntry _$HistoryEntryFromJson(Map<String, dynamic> json) =>
    _HistoryEntry(
      id: json['id'] as String,
      songSeokey: json['song_seokey'] as String,
      playedAt: DateTime.parse(json['played_at'] as String),
      progressSeconds: (json['progress_seconds'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
      completed: json['completed'] as bool? ?? false,
      song: json['song'] == null
          ? null
          : Song.fromJson(json['song'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$HistoryEntryToJson(_HistoryEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'song_seokey': instance.songSeokey,
      'played_at': instance.playedAt.toIso8601String(),
      'progress_seconds': instance.progressSeconds,
      'duration_seconds': ?instance.durationSeconds,
      'completed': instance.completed,
      'song': ?instance.song?.toJson(),
    };

_PlaylistRef _$PlaylistRefFromJson(Map<String, dynamic> json) =>
    _PlaylistRef(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$PlaylistRefToJson(_PlaylistRef instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

_RecentlyPlayed _$RecentlyPlayedFromJson(Map<String, dynamic> json) =>
    _RecentlyPlayed(
      entityType: json['entity_type'] as String,
      entityId: json['entity_id'] as String,
      playCount: (json['play_count'] as num?)?.toInt() ?? 0,
      lastPlayedAt: DateTime.parse(json['last_played_at'] as String),
      song: json['song'] == null
          ? null
          : Song.fromJson(json['song'] as Map<String, dynamic>),
      album: json['album'] == null
          ? null
          : Album.fromJson(json['album'] as Map<String, dynamic>),
      artist: json['artist'] == null
          ? null
          : Artist.fromJson(json['artist'] as Map<String, dynamic>),
      playlist: json['playlist'] == null
          ? null
          : PlaylistRef.fromJson(json['playlist'] as Map<String, dynamic>),
      chart: json['chart'] == null
          ? null
          : Chart.fromJson(json['chart'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RecentlyPlayedToJson(_RecentlyPlayed instance) =>
    <String, dynamic>{
      'entity_type': instance.entityType,
      'entity_id': instance.entityId,
      'play_count': instance.playCount,
      'last_played_at': instance.lastPlayedAt.toIso8601String(),
      'song': ?instance.song?.toJson(),
      'album': ?instance.album?.toJson(),
      'artist': ?instance.artist?.toJson(),
      'playlist': ?instance.playlist?.toJson(),
      'chart': ?instance.chart?.toJson(),
    };

_FollowedArtist _$FollowedArtistFromJson(Map<String, dynamic> json) =>
    _FollowedArtist(
      artistSeokey: json['artist_seokey'] as String,
      followedAt: DateTime.parse(json['followed_at'] as String),
      artist: json['artist'] == null
          ? null
          : Artist.fromJson(json['artist'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FollowedArtistToJson(_FollowedArtist instance) =>
    <String, dynamic>{
      'artist_seokey': instance.artistSeokey,
      'followed_at': instance.followedAt.toIso8601String(),
      'artist': ?instance.artist?.toJson(),
    };

_PlaylistOwner _$PlaylistOwnerFromJson(Map<String, dynamic> json) =>
    _PlaylistOwner(
      id: json['id'] as String,
      username: json['username'] as String,
    );

Map<String, dynamic> _$PlaylistOwnerToJson(_PlaylistOwner instance) =>
    <String, dynamic>{'id': instance.id, 'username': instance.username};

_Playlist _$PlaylistFromJson(Map<String, dynamic> json) => _Playlist(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  coverImage: json['cover_image'] as String?,
  isPublic: json['is_public'] as bool? ?? false,
  trackCount: (json['track_count'] as num?)?.toInt() ?? 0,
  owner: PlaylistOwner.fromJson(json['owner'] as Map<String, dynamic>),
  isOwner: json['is_owner'] as bool? ?? false,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$PlaylistToJson(_Playlist instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': ?instance.description,
  'cover_image': ?instance.coverImage,
  'is_public': instance.isPublic,
  'track_count': instance.trackCount,
  'owner': instance.owner.toJson(),
  'is_owner': instance.isOwner,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

_PlaylistTrack _$PlaylistTrackFromJson(Map<String, dynamic> json) =>
    _PlaylistTrack(
      position: (json['position'] as num).toInt(),
      songSeokey: json['song_seokey'] as String,
      addedAt: DateTime.parse(json['added_at'] as String),
      song: json['song'] == null
          ? null
          : Song.fromJson(json['song'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PlaylistTrackToJson(_PlaylistTrack instance) =>
    <String, dynamic>{
      'position': instance.position,
      'song_seokey': instance.songSeokey,
      'added_at': instance.addedAt.toIso8601String(),
      'song': ?instance.song?.toJson(),
    };

_PlaylistDetail _$PlaylistDetailFromJson(Map<String, dynamic> json) =>
    _PlaylistDetail(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      coverImage: json['cover_image'] as String?,
      isPublic: json['is_public'] as bool? ?? false,
      trackCount: (json['track_count'] as num?)?.toInt() ?? 0,
      owner: PlaylistOwner.fromJson(json['owner'] as Map<String, dynamic>),
      isOwner: json['is_owner'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      artwork: json['artwork'] == null
          ? const Artwork()
          : Artwork.fromJson(json['artwork'] as Map<String, dynamic>),
      tracks:
          (json['tracks'] as List<dynamic>?)
              ?.map((e) => PlaylistTrack.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PlaylistTrack>[],
    );

Map<String, dynamic> _$PlaylistDetailToJson(_PlaylistDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': ?instance.description,
      'cover_image': ?instance.coverImage,
      'is_public': instance.isPublic,
      'track_count': instance.trackCount,
      'owner': instance.owner.toJson(),
      'is_owner': instance.isOwner,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'artwork': instance.artwork.toJson(),
      'tracks': instance.tracks.map((e) => e.toJson()).toList(),
    };

_AddTracksResponse _$AddTracksResponseFromJson(Map<String, dynamic> json) =>
    _AddTracksResponse(
      added:
          (json['added'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
      skippedDuplicates:
          (json['skipped_duplicates'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      trackCount: (json['track_count'] as num).toInt(),
    );

Map<String, dynamic> _$AddTracksResponseToJson(_AddTracksResponse instance) =>
    <String, dynamic>{
      'added': instance.added,
      'skipped_duplicates': instance.skippedDuplicates,
      'track_count': instance.trackCount,
    };

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  id: json['id'] as String,
  email: json['email'] as String,
  username: json['username'] as String,
  displayName: json['display_name'] as String?,
  bio: json['bio'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  country: json['country'] as String?,
  onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
  createdAt: DateTime.parse(json['created_at'] as String),
  lastLoginAt: json['last_login_at'] == null
      ? null
      : DateTime.parse(json['last_login_at'] as String),
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'username': instance.username,
  'display_name': ?instance.displayName,
  'bio': ?instance.bio,
  'avatar_url': ?instance.avatarUrl,
  'country': ?instance.country,
  'onboarding_completed': instance.onboardingCompleted,
  'created_at': instance.createdAt.toIso8601String(),
  'last_login_at': ?instance.lastLoginAt?.toIso8601String(),
};

_UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) =>
    _UserSettings(
      audioQuality:
          $enumDecodeNullable(_$QualityEnumMap, json['audio_quality']) ??
          Quality.auto,
      preferredLanguage: json['preferred_language'] as String? ?? 'English',
      explicitContent: json['explicit_content'] as bool? ?? true,
      autoplay: json['autoplay'] as bool? ?? true,
      crossfadeSeconds: (json['crossfade_seconds'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$UserSettingsToJson(_UserSettings instance) =>
    <String, dynamic>{
      'audio_quality': _$QualityEnumMap[instance.audioQuality]!,
      'preferred_language': instance.preferredLanguage,
      'explicit_content': instance.explicitContent,
      'autoplay': instance.autoplay,
      'crossfade_seconds': instance.crossfadeSeconds,
    };

const _$QualityEnumMap = {
  Quality.auto: 'auto',
  Quality.low: 'low',
  Quality.medium: 'medium',
  Quality.high: 'high',
  Quality.veryHigh: 'very_high',
};

_Device _$DeviceFromJson(Map<String, dynamic> json) => _Device(
  id: json['id'] as String,
  deviceName: json['device_name'] as String,
  platform: json['platform'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  lastSeenAt: DateTime.parse(json['last_seen_at'] as String),
  current: json['current'] as bool? ?? false,
);

Map<String, dynamic> _$DeviceToJson(_Device instance) => <String, dynamic>{
  'id': instance.id,
  'device_name': instance.deviceName,
  'platform': instance.platform,
  'created_at': instance.createdAt.toIso8601String(),
  'last_seen_at': instance.lastSeenAt.toIso8601String(),
  'current': instance.current,
};

_AuthSession _$AuthSessionFromJson(Map<String, dynamic> json) => _AuthSession(
  user: User.fromJson(json['user'] as Map<String, dynamic>),
  isNewUser: json['is_new_user'] as bool? ?? false,
  accessToken: json['access_token'] as String,
  tokenType: json['token_type'] as String? ?? 'Bearer',
  expiresIn: (json['expires_in'] as num).toInt(),
  refreshToken: json['refresh_token'] as String?,
  refreshExpiresIn: (json['refresh_expires_in'] as num).toInt(),
  csrfToken: json['csrf_token'] as String?,
  deviceId: json['device_id'] as String,
);

Map<String, dynamic> _$AuthSessionToJson(_AuthSession instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'is_new_user': instance.isNewUser,
      'access_token': instance.accessToken,
      'token_type': instance.tokenType,
      'expires_in': instance.expiresIn,
      'refresh_token': ?instance.refreshToken,
      'refresh_expires_in': instance.refreshExpiresIn,
      'csrf_token': ?instance.csrfToken,
      'device_id': instance.deviceId,
    };

_TokenPair _$TokenPairFromJson(Map<String, dynamic> json) => _TokenPair(
  accessToken: json['access_token'] as String,
  tokenType: json['token_type'] as String? ?? 'Bearer',
  expiresIn: (json['expires_in'] as num).toInt(),
  refreshToken: json['refresh_token'] as String?,
  refreshExpiresIn: (json['refresh_expires_in'] as num).toInt(),
  csrfToken: json['csrf_token'] as String?,
);

Map<String, dynamic> _$TokenPairToJson(_TokenPair instance) =>
    <String, dynamic>{
      'access_token': instance.accessToken,
      'token_type': instance.tokenType,
      'expires_in': instance.expiresIn,
      'refresh_token': ?instance.refreshToken,
      'refresh_expires_in': instance.refreshExpiresIn,
      'csrf_token': ?instance.csrfToken,
    };

_PageMeta _$PageMetaFromJson(Map<String, dynamic> json) => _PageMeta(
  page: (json['page'] as num).toInt(),
  perPage: (json['per_page'] as num).toInt(),
  total: (json['total'] as num).toInt(),
  totalPages: (json['total_pages'] as num).toInt(),
);

Map<String, dynamic> _$PageMetaToJson(_PageMeta instance) => <String, dynamic>{
  'page': instance.page,
  'per_page': instance.perPage,
  'total': instance.total,
  'total_pages': instance.totalPages,
};
