// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlaybackContext _$PlaybackContextFromJson(Map<String, dynamic> json) =>
    _PlaybackContext(
      kind: $enumDecode(_$ContextTypeEnumMap, json['type']),
      id: json['id'] as String?,
    );

Map<String, dynamic> _$PlaybackContextToJson(_PlaybackContext instance) =>
    <String, dynamic>{
      'type': _$ContextTypeEnumMap[instance.kind]!,
      'id': ?instance.id,
    };

const _$ContextTypeEnumMap = {
  ContextType.album: 'album',
  ContextType.artist: 'artist',
  ContextType.playlist: 'playlist',
  ContextType.chart: 'chart',
  ContextType.search: 'search',
  ContextType.library: 'library',
  ContextType.recommendation: 'recommendation',
};

_PlaybackAvailability _$PlaybackAvailabilityFromJson(
  Map<String, dynamic> json,
) => _PlaybackAvailability(
  available: json['available'] as bool,
  reason: json['reason'] as String?,
  message: json['message'] as String?,
  qualities:
      (json['qualities'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$QualityEnumMap, e))
          .toList() ??
      const <Quality>[],
);

Map<String, dynamic> _$PlaybackAvailabilityToJson(
  _PlaybackAvailability instance,
) => <String, dynamic>{
  'available': instance.available,
  'reason': ?instance.reason,
  'message': ?instance.message,
  'qualities': instance.qualities.map((e) => _$QualityEnumMap[e]!).toList(),
};

const _$QualityEnumMap = {
  Quality.auto: 'auto',
  Quality.low: 'low',
  Quality.medium: 'medium',
  Quality.high: 'high',
  Quality.veryHigh: 'very_high',
};

_PlaybackSource _$PlaybackSourceFromJson(Map<String, dynamic> json) =>
    _PlaybackSource(
      url: json['url'] as String,
      format: $enumDecode(_$StreamFormatEnumMap, json['format']),
      mimeType: json['mime_type'] as String,
      quality: $enumDecode(_$QualityEnumMap, json['quality']),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      provider: json['provider'] as String,
    );

Map<String, dynamic> _$PlaybackSourceToJson(_PlaybackSource instance) =>
    <String, dynamic>{
      'url': instance.url,
      'format': _$StreamFormatEnumMap[instance.format]!,
      'mime_type': instance.mimeType,
      'quality': _$QualityEnumMap[instance.quality]!,
      'expires_at': instance.expiresAt.toIso8601String(),
      'provider': instance.provider,
    };

const _$StreamFormatEnumMap = {
  StreamFormat.hls: 'hls',
  StreamFormat.progressive: 'progressive',
};

_PlaybackResolution _$PlaybackResolutionFromJson(Map<String, dynamic> json) =>
    _PlaybackResolution(
      availability: PlaybackAvailability.fromJson(
        json['availability'] as Map<String, dynamic>,
      ),
      source: json['source'] == null
          ? null
          : PlaybackSource.fromJson(json['source'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PlaybackResolutionToJson(_PlaybackResolution instance) =>
    <String, dynamic>{
      'availability': instance.availability.toJson(),
      'source': ?instance.source?.toJson(),
    };

_PlaybackSessionDto _$PlaybackSessionDtoFromJson(
  Map<String, dynamic> json,
) => _PlaybackSessionDto(
  id: json['id'] as String,
  songSeokey: json['song_seokey'] as String,
  state: $enumDecode(_$PlaybackStateEnumMap, json['state']),
  progressSeconds: (json['progress_seconds'] as num?)?.toInt() ?? 0,
  durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
  quality:
      $enumDecodeNullable(_$QualityEnumMap, json['quality']) ?? Quality.auto,
  queue:
      (json['queue'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  queueIndex: (json['queue_index'] as num?)?.toInt(),
  upNext:
      (json['up_next'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  upNextTotal: (json['up_next_total'] as num?)?.toInt() ?? 0,
  shuffle: json['shuffle'] as bool? ?? false,
  repeatMode:
      $enumDecodeNullable(_$RepeatModeEnumMap, json['repeat_mode']) ??
      RepeatMode.off,
  context: json['context'] == null
      ? null
      : PlaybackContext.fromJson(json['context'] as Map<String, dynamic>),
  deviceId: json['device_id'] as String?,
  startedAt: DateTime.parse(json['started_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$PlaybackSessionDtoToJson(_PlaybackSessionDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'song_seokey': instance.songSeokey,
      'state': _$PlaybackStateEnumMap[instance.state]!,
      'progress_seconds': instance.progressSeconds,
      'duration_seconds': ?instance.durationSeconds,
      'quality': _$QualityEnumMap[instance.quality]!,
      'queue': instance.queue,
      'queue_index': ?instance.queueIndex,
      'up_next': instance.upNext,
      'up_next_total': instance.upNextTotal,
      'shuffle': instance.shuffle,
      'repeat_mode': _$RepeatModeEnumMap[instance.repeatMode]!,
      'context': ?instance.context?.toJson(),
      'device_id': ?instance.deviceId,
      'started_at': instance.startedAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

const _$PlaybackStateEnumMap = {
  PlaybackState.playing: 'playing',
  PlaybackState.paused: 'paused',
  PlaybackState.stopped: 'stopped',
  PlaybackState.completed: 'completed',
  PlaybackState.error: 'error',
};

const _$RepeatModeEnumMap = {
  RepeatMode.off: 'off',
  RepeatMode.one: 'one',
  RepeatMode.all: 'all',
};

_PlaybackSessionView _$PlaybackSessionViewFromJson(Map<String, dynamic> json) =>
    _PlaybackSessionView(
      session: PlaybackSessionDto.fromJson(
        json['session'] as Map<String, dynamic>,
      ),
      currentSong: json['current_song'] == null
          ? null
          : Song.fromJson(json['current_song'] as Map<String, dynamic>),
      playback: PlaybackResolution.fromJson(
        json['playback'] as Map<String, dynamic>,
      ),
      queueEnded: json['queue_ended'] as bool? ?? false,
    );

Map<String, dynamic> _$PlaybackSessionViewToJson(
  _PlaybackSessionView instance,
) => <String, dynamic>{
  'session': instance.session.toJson(),
  'current_song': ?instance.currentSong?.toJson(),
  'playback': instance.playback.toJson(),
  'queue_ended': instance.queueEnded,
};

_PlaybackProgressResponse _$PlaybackProgressResponseFromJson(
  Map<String, dynamic> json,
) => _PlaybackProgressResponse(
  sessionId: json['session_id'] as String,
  progressSeconds: (json['progress_seconds'] as num).toInt(),
  state: $enumDecode(_$PlaybackStateEnumMap, json['state']),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$PlaybackProgressResponseToJson(
  _PlaybackProgressResponse instance,
) => <String, dynamic>{
  'session_id': instance.sessionId,
  'progress_seconds': instance.progressSeconds,
  'state': _$PlaybackStateEnumMap[instance.state]!,
  'updated_at': instance.updatedAt.toIso8601String(),
};
