// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'requests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$GoogleSignInRequestToJson(
  _GoogleSignInRequest instance,
) => <String, dynamic>{
  'id_token': instance.idToken,
  'platform': instance.platform,
  'device_name': ?instance.deviceName,
};

Map<String, dynamic> _$UpdatePreferencesRequestToJson(
  _UpdatePreferencesRequest instance,
) => <String, dynamic>{
  'languages': ?instance.languages,
  'genres': ?instance.genres,
  'artist_seokeys': instance.artistSeokeys,
  'complete_onboarding': instance.completeOnboarding,
};

Map<String, dynamic> _$UpdateProfileRequestToJson(
  _UpdateProfileRequest instance,
) => <String, dynamic>{
  'username': ?instance.username,
  'display_name': ?instance.displayName,
  'bio': ?instance.bio,
  'avatar_url': ?instance.avatarUrl,
  'country': ?instance.country,
};

Map<String, dynamic> _$CreatePlaylistRequestToJson(
  _CreatePlaylistRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'description': ?instance.description,
  'cover_image': ?instance.coverImage,
  'is_public': instance.isPublic,
};

Map<String, dynamic> _$UpdatePlaylistRequestToJson(
  _UpdatePlaylistRequest instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'description': ?instance.description,
  'cover_image': ?instance.coverImage,
  'is_public': ?instance.isPublic,
};

Map<String, dynamic> _$AddTracksRequestToJson(_AddTracksRequest instance) =>
    <String, dynamic>{
      'song_seokeys': instance.songSeokeys,
      'position': ?instance.position,
    };

Map<String, dynamic> _$ReorderTracksRequestToJson(
  _ReorderTracksRequest instance,
) => <String, dynamic>{
  'song_seokeys': ?instance.songSeokeys,
  'from_position': ?instance.fromPosition,
  'to_position': ?instance.toPosition,
};

Map<String, dynamic> _$CreatePlaybackSessionRequestToJson(
  _CreatePlaybackSessionRequest instance,
) => <String, dynamic>{
  'song_seokey': instance.songSeokey,
  'queue': ?instance.queue,
  'queue_index': ?instance.queueIndex,
  'quality': ?_$QualityEnumMap[instance.quality],
  'shuffle': instance.shuffle,
  'repeat_mode': _$RepeatModeEnumMap[instance.repeatMode]!,
  'context': ?instance.context?.toJson(),
  'progress_seconds': instance.progressSeconds,
};

const _$QualityEnumMap = {
  Quality.auto: 'auto',
  Quality.low: 'low',
  Quality.medium: 'medium',
  Quality.high: 'high',
  Quality.veryHigh: 'very_high',
};

const _$RepeatModeEnumMap = {
  RepeatMode.off: 'off',
  RepeatMode.one: 'one',
  RepeatMode.all: 'all',
};

Map<String, dynamic> _$UpdatePlaybackSessionRequestToJson(
  _UpdatePlaybackSessionRequest instance,
) => <String, dynamic>{
  'state': ?_$PlaybackStateEnumMap[instance.state],
  'progress_seconds': ?instance.progressSeconds,
  'duration_seconds': ?instance.durationSeconds,
  'quality': ?_$QualityEnumMap[instance.quality],
  'shuffle': ?instance.shuffle,
  'repeat_mode': ?_$RepeatModeEnumMap[instance.repeatMode],
  'queue': ?instance.queue,
  'queue_index': ?instance.queueIndex,
  'action': ?_$QueueActionEnumMap[instance.action],
};

const _$PlaybackStateEnumMap = {
  PlaybackState.playing: 'playing',
  PlaybackState.paused: 'paused',
  PlaybackState.stopped: 'stopped',
  PlaybackState.completed: 'completed',
  PlaybackState.error: 'error',
};

const _$QueueActionEnumMap = {
  QueueAction.next: 'next',
  QueueAction.previous: 'previous',
};

Map<String, dynamic> _$PlaybackEventRequestToJson(
  _PlaybackEventRequest instance,
) => <String, dynamic>{
  'session_id': instance.sessionId,
  'event': _$PlaybackEventTypeEnumMap[instance.event]!,
  'position_seconds': instance.positionSeconds,
  'duration_seconds': ?instance.durationSeconds,
  'error_code': ?instance.errorCode,
};

const _$PlaybackEventTypeEnumMap = {
  PlaybackEventType.play: 'play',
  PlaybackEventType.pause: 'pause',
  PlaybackEventType.resume: 'resume',
  PlaybackEventType.seek: 'seek',
  PlaybackEventType.stop: 'stop',
  PlaybackEventType.skip: 'skip',
  PlaybackEventType.complete: 'complete',
  PlaybackEventType.error: 'error',
};

Map<String, dynamic> _$PlaybackProgressRequestToJson(
  _PlaybackProgressRequest instance,
) => <String, dynamic>{
  'session_id': instance.sessionId,
  'position_seconds': instance.positionSeconds,
  'duration_seconds': ?instance.durationSeconds,
  'state': ?_$PlaybackStateEnumMap[instance.state],
};
