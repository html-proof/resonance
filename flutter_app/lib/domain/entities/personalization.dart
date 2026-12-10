// Onboarding choices, saved preferences and the personalised home, mirroring
// `backend/src/models/personalization.rs` and the onboarding taxonomy.

import 'package:flutter/painting.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'music.dart';

part 'personalization.freezed.dart';
part 'personalization.g.dart';

Color _hex(String value, Color fallback) {
  final digits = value.replaceFirst('#', '');
  final parsed = int.tryParse(digits, radix: 16);
  if (parsed == null || digits.length != 6) return fallback;
  return Color(0xFF000000 | parsed);
}

/// A language offered at onboarding (`GET /onboarding/languages`).
@freezed
abstract class LanguageOption with _$LanguageOption {
  const LanguageOption._();

  const factory LanguageOption({
    /// Provider language name; this is the value saved in preferences.
    required String name,

    /// Name in the language's own script.
    required String nativeName,

    /// A representative letter for the card.
    required String glyph,

    /// `#RRGGBB` accent.
    required String color,
  }) = _LanguageOption;

  factory LanguageOption.fromJson(Map<String, dynamic> json) =>
      _$LanguageOptionFromJson(json);

  Color get accent => _hex(color, const Color(0xFF7C5CFF));
}

/// A genre offered at onboarding (`GET /onboarding/genres`).
@freezed
abstract class GenreOption with _$GenreOption {
  const GenreOption._();

  const factory GenreOption({
    required String id,
    required String label,
    @Default('') String description,
    required String color,
  }) = _GenreOption;

  factory GenreOption.fromJson(Map<String, dynamic> json) =>
      _$GenreOptionFromJson(json);

  Color get accent => _hex(color, const Color(0xFF7C5CFF));
}

/// An artist from the catalogue offered at onboarding.
@freezed
abstract class OnboardingArtist with _$OnboardingArtist {
  const factory OnboardingArtist({
    required String seokey,
    required String name,
    String? image,

    /// Language the artist was found through.
    String? language,
  }) = _OnboardingArtist;

  factory OnboardingArtist.fromJson(Map<String, dynamic> json) =>
      _$OnboardingArtistFromJson(json);
}

@freezed
abstract class OnboardingArtistPage with _$OnboardingArtistPage {
  const factory OnboardingArtistPage({
    @Default(<OnboardingArtist>[]) List<OnboardingArtist> artists,
    @Default(1) int page,
    @Default(false) bool hasMore,
  }) = _OnboardingArtistPage;

  factory OnboardingArtistPage.fromJson(Map<String, dynamic> json) =>
      _$OnboardingArtistPageFromJson(json);
}

/// `GET/PUT /users/me/preferences`.
@freezed
abstract class MusicPreferences with _$MusicPreferences {
  const factory MusicPreferences({
    @Default(<String>[]) List<String> languages,
    @Default(<String>[]) List<String> genres,

    /// Followed artist seokeys, newest first.
    @Default(<String>[]) List<String> favoriteArtists,
    @Default(false) bool onboardingCompleted,
    DateTime? onboardingCompletedAt,
    DateTime? updatedAt,
  }) = _MusicPreferences;

  factory MusicPreferences.fromJson(Map<String, dynamic> json) =>
      _$MusicPreferencesFromJson(json);
}

@JsonEnum(fieldRename: FieldRename.snake)
enum SectionKind { songs, artists, albums, mixes }

@JsonEnum(fieldRename: FieldRename.snake)
enum Daypart { morning, afternoon, evening, night }

@freezed
abstract class RecommendedSong with _$RecommendedSong {
  const factory RecommendedSong({
    required Song song,

    /// Why it was picked, e.g. "Because you like Arijit Singh".
    required String reason,
    @Default(0) double score,
  }) = _RecommendedSong;

  factory RecommendedSong.fromJson(Map<String, dynamic> json) =>
      _$RecommendedSongFromJson(json);
}

@freezed
abstract class RecommendedArtist with _$RecommendedArtist {
  const factory RecommendedArtist({
    required String seokey,
    required String name,
    @Default(Artwork()) Artwork artwork,
    @Default('') String reason,
  }) = _RecommendedArtist;

  factory RecommendedArtist.fromJson(Map<String, dynamic> json) =>
      _$RecommendedArtistFromJson(json);
}

/// A personalised playlist ("Daily Mix 1").
@freezed
abstract class Mix with _$Mix {
  const factory Mix({
    required String id,
    required String title,
    @Default('') String subtitle,
    @Default(Artwork()) Artwork artwork,
    @Default(<Song>[]) List<Song> songs,
  }) = _Mix;

  factory Mix.fromJson(Map<String, dynamic> json) => _$MixFromJson(json);
}

@freezed
abstract class HomeSection with _$HomeSection {
  const HomeSection._();

  const factory HomeSection({
    /// Stable id, also the `recommendation` playback context id.
    required String id,
    @JsonKey(unknownEnumValue: SectionKind.songs) required SectionKind kind,
    required String title,
    String? subtitle,
    @Default(<RecommendedSong>[]) List<RecommendedSong> songs,
    @Default(<RecommendedArtist>[]) List<RecommendedArtist> artists,
    @Default(<Album>[]) List<Album> albums,
    @Default(<Mix>[]) List<Mix> mixes,
  }) = _HomeSection;

  factory HomeSection.fromJson(Map<String, dynamic> json) =>
      _$HomeSectionFromJson(json);

  bool get isEmpty => switch (kind) {
    SectionKind.songs => songs.isEmpty,
    SectionKind.artists => artists.isEmpty,
    SectionKind.albums => albums.isEmpty,
    SectionKind.mixes => mixes.isEmpty,
  };
}

@freezed
abstract class TasteSummary with _$TasteSummary {
  const factory TasteSummary({
    @Default(<String>[]) List<String> topArtists,
    @Default(<String>[]) List<String> topGenres,
    @Default(<String>[]) List<String> topLanguages,
  }) = _TasteSummary;

  factory TasteSummary.fromJson(Map<String, dynamic> json) =>
      _$TasteSummaryFromJson(json);
}

/// `GET /recommendations/home`.
@freezed
abstract class PersonalHome with _$PersonalHome {
  const factory PersonalHome({
    required DateTime generatedAt,
    @JsonKey(unknownEnumValue: Daypart.morning) required Daypart daypart,
    @Default(<String>[]) List<String> languages,

    /// True while nothing has been learned yet.
    @Default(false) bool coldStart,
    @Default(TasteSummary()) TasteSummary taste,
    @Default(<HomeSection>[]) List<HomeSection> sections,
  }) = _PersonalHome;

  factory PersonalHome.fromJson(Map<String, dynamic> json) =>
      _$PersonalHomeFromJson(json);
}

@JsonEnum(fieldRename: FieldRename.snake)
enum FeedbackAction { dislike, undislike }

/// One learned affinity (`GET /recommendations/profile`).
@freezed
abstract class TasteEntry with _$TasteEntry {
  const factory TasteEntry({
    required String key,
    required String label,
    required double score,
  }) = _TasteEntry;

  factory TasteEntry.fromJson(Map<String, dynamic> json) =>
      _$TasteEntryFromJson(json);
}

@freezed
abstract class TasteProfile with _$TasteProfile {
  const factory TasteProfile({
    @Default(<TasteEntry>[]) List<TasteEntry> artists,
    @Default(<TasteEntry>[]) List<TasteEntry> genres,
    @Default(<TasteEntry>[]) List<TasteEntry> languages,
  }) = _TasteProfile;

  factory TasteProfile.fromJson(Map<String, dynamic> json) =>
      _$TasteProfileFromJson(json);
}
