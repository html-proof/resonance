// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personalization.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LanguageOption _$LanguageOptionFromJson(Map<String, dynamic> json) =>
    _LanguageOption(
      name: json['name'] as String,
      nativeName: json['native_name'] as String,
      glyph: json['glyph'] as String,
      color: json['color'] as String,
    );

Map<String, dynamic> _$LanguageOptionToJson(_LanguageOption instance) =>
    <String, dynamic>{
      'name': instance.name,
      'native_name': instance.nativeName,
      'glyph': instance.glyph,
      'color': instance.color,
    };

_GenreOption _$GenreOptionFromJson(Map<String, dynamic> json) => _GenreOption(
  id: json['id'] as String,
  label: json['label'] as String,
  description: json['description'] as String? ?? '',
  color: json['color'] as String,
);

Map<String, dynamic> _$GenreOptionToJson(_GenreOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'label': instance.label,
      'description': instance.description,
      'color': instance.color,
    };

_OnboardingArtist _$OnboardingArtistFromJson(Map<String, dynamic> json) =>
    _OnboardingArtist(
      seokey: json['seokey'] as String,
      name: json['name'] as String,
      image: json['image'] as String?,
      language: json['language'] as String?,
    );

Map<String, dynamic> _$OnboardingArtistToJson(_OnboardingArtist instance) =>
    <String, dynamic>{
      'seokey': instance.seokey,
      'name': instance.name,
      'image': ?instance.image,
      'language': ?instance.language,
    };

_OnboardingArtistPage _$OnboardingArtistPageFromJson(
  Map<String, dynamic> json,
) => _OnboardingArtistPage(
  artists:
      (json['artists'] as List<dynamic>?)
          ?.map((e) => OnboardingArtist.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OnboardingArtist>[],
  page: (json['page'] as num?)?.toInt() ?? 1,
  hasMore: json['has_more'] as bool? ?? false,
);

Map<String, dynamic> _$OnboardingArtistPageToJson(
  _OnboardingArtistPage instance,
) => <String, dynamic>{
  'artists': instance.artists.map((e) => e.toJson()).toList(),
  'page': instance.page,
  'has_more': instance.hasMore,
};

_MusicPreferences _$MusicPreferencesFromJson(
  Map<String, dynamic> json,
) => _MusicPreferences(
  languages:
      (json['languages'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  genres:
      (json['genres'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  favoriteArtists:
      (json['favorite_artists'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
  onboardingCompletedAt: json['onboarding_completed_at'] == null
      ? null
      : DateTime.parse(json['onboarding_completed_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$MusicPreferencesToJson(
  _MusicPreferences instance,
) => <String, dynamic>{
  'languages': instance.languages,
  'genres': instance.genres,
  'favorite_artists': instance.favoriteArtists,
  'onboarding_completed': instance.onboardingCompleted,
  'onboarding_completed_at': ?instance.onboardingCompletedAt?.toIso8601String(),
  'updated_at': ?instance.updatedAt?.toIso8601String(),
};

_RecommendedSong _$RecommendedSongFromJson(Map<String, dynamic> json) =>
    _RecommendedSong(
      song: Song.fromJson(json['song'] as Map<String, dynamic>),
      reason: json['reason'] as String,
      score: (json['score'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$RecommendedSongToJson(_RecommendedSong instance) =>
    <String, dynamic>{
      'song': instance.song.toJson(),
      'reason': instance.reason,
      'score': instance.score,
    };

_RecommendedArtist _$RecommendedArtistFromJson(Map<String, dynamic> json) =>
    _RecommendedArtist(
      seokey: json['seokey'] as String,
      name: json['name'] as String,
      artwork: json['artwork'] == null
          ? const Artwork()
          : Artwork.fromJson(json['artwork'] as Map<String, dynamic>),
      reason: json['reason'] as String? ?? '',
    );

Map<String, dynamic> _$RecommendedArtistToJson(_RecommendedArtist instance) =>
    <String, dynamic>{
      'seokey': instance.seokey,
      'name': instance.name,
      'artwork': instance.artwork.toJson(),
      'reason': instance.reason,
    };

_Mix _$MixFromJson(Map<String, dynamic> json) => _Mix(
  id: json['id'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String? ?? '',
  artwork: json['artwork'] == null
      ? const Artwork()
      : Artwork.fromJson(json['artwork'] as Map<String, dynamic>),
  songs:
      (json['songs'] as List<dynamic>?)
          ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Song>[],
);

Map<String, dynamic> _$MixToJson(_Mix instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'artwork': instance.artwork.toJson(),
  'songs': instance.songs.map((e) => e.toJson()).toList(),
};

_HomeSection _$HomeSectionFromJson(Map<String, dynamic> json) => _HomeSection(
  id: json['id'] as String,
  kind: $enumDecode(
    _$SectionKindEnumMap,
    json['kind'],
    unknownValue: SectionKind.songs,
  ),
  title: json['title'] as String,
  subtitle: json['subtitle'] as String?,
  songs:
      (json['songs'] as List<dynamic>?)
          ?.map((e) => RecommendedSong.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <RecommendedSong>[],
  artists:
      (json['artists'] as List<dynamic>?)
          ?.map((e) => RecommendedArtist.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <RecommendedArtist>[],
  albums:
      (json['albums'] as List<dynamic>?)
          ?.map((e) => Album.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Album>[],
  mixes:
      (json['mixes'] as List<dynamic>?)
          ?.map((e) => Mix.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Mix>[],
);

Map<String, dynamic> _$HomeSectionToJson(_HomeSection instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$SectionKindEnumMap[instance.kind]!,
      'title': instance.title,
      'subtitle': ?instance.subtitle,
      'songs': instance.songs.map((e) => e.toJson()).toList(),
      'artists': instance.artists.map((e) => e.toJson()).toList(),
      'albums': instance.albums.map((e) => e.toJson()).toList(),
      'mixes': instance.mixes.map((e) => e.toJson()).toList(),
    };

const _$SectionKindEnumMap = {
  SectionKind.songs: 'songs',
  SectionKind.artists: 'artists',
  SectionKind.albums: 'albums',
  SectionKind.mixes: 'mixes',
};

_TasteSummary _$TasteSummaryFromJson(Map<String, dynamic> json) =>
    _TasteSummary(
      topArtists:
          (json['top_artists'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      topGenres:
          (json['top_genres'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      topLanguages:
          (json['top_languages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$TasteSummaryToJson(_TasteSummary instance) =>
    <String, dynamic>{
      'top_artists': instance.topArtists,
      'top_genres': instance.topGenres,
      'top_languages': instance.topLanguages,
    };

_PersonalHome _$PersonalHomeFromJson(Map<String, dynamic> json) =>
    _PersonalHome(
      generatedAt: DateTime.parse(json['generated_at'] as String),
      daypart: $enumDecode(
        _$DaypartEnumMap,
        json['daypart'],
        unknownValue: Daypart.morning,
      ),
      languages:
          (json['languages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      coldStart: json['cold_start'] as bool? ?? false,
      taste: json['taste'] == null
          ? const TasteSummary()
          : TasteSummary.fromJson(json['taste'] as Map<String, dynamic>),
      sections:
          (json['sections'] as List<dynamic>?)
              ?.map((e) => HomeSection.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <HomeSection>[],
    );

Map<String, dynamic> _$PersonalHomeToJson(_PersonalHome instance) =>
    <String, dynamic>{
      'generated_at': instance.generatedAt.toIso8601String(),
      'daypart': _$DaypartEnumMap[instance.daypart]!,
      'languages': instance.languages,
      'cold_start': instance.coldStart,
      'taste': instance.taste.toJson(),
      'sections': instance.sections.map((e) => e.toJson()).toList(),
    };

const _$DaypartEnumMap = {
  Daypart.morning: 'morning',
  Daypart.afternoon: 'afternoon',
  Daypart.evening: 'evening',
  Daypart.night: 'night',
};

_TasteEntry _$TasteEntryFromJson(Map<String, dynamic> json) => _TasteEntry(
  key: json['key'] as String,
  label: json['label'] as String,
  score: (json['score'] as num).toDouble(),
);

Map<String, dynamic> _$TasteEntryToJson(_TasteEntry instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'score': instance.score,
    };

_TasteProfile _$TasteProfileFromJson(Map<String, dynamic> json) =>
    _TasteProfile(
      artists:
          (json['artists'] as List<dynamic>?)
              ?.map((e) => TasteEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TasteEntry>[],
      genres:
          (json['genres'] as List<dynamic>?)
              ?.map((e) => TasteEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TasteEntry>[],
      languages:
          (json['languages'] as List<dynamic>?)
              ?.map((e) => TasteEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TasteEntry>[],
    );

Map<String, dynamic> _$TasteProfileToJson(_TasteProfile instance) =>
    <String, dynamic>{
      'artists': instance.artists.map((e) => e.toJson()).toList(),
      'genres': instance.genres.map((e) => e.toJson()).toList(),
      'languages': instance.languages.map((e) => e.toJson()).toList(),
    };
