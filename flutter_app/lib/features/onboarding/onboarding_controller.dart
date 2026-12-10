import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models/requests.dart';
import '../../domain/entities/personalization.dart';
import '../auth/auth_controller.dart';
import '../home/home_providers.dart';
import '../library/library_controllers.dart';

final onboardingLanguagesProvider = FutureProvider<List<LanguageOption>>(
  (ref) => ref.watch(personalizationRepositoryProvider).languages(),
);

final onboardingGenresProvider = FutureProvider<List<GenreOption>>(
  (ref) => ref.watch(personalizationRepositoryProvider).genres(),
);

/// Saved choices, for editing them later.
final musicPreferencesProvider = FutureProvider.autoDispose<MusicPreferences>(
  (ref) => ref.watch(personalizationRepositoryProvider).preferences(),
);

@immutable
class OnboardingDraft {
  const OnboardingDraft({
    this.languages = const [],
    this.genres = const {},
    this.artists = const {},
    this.artistNames = const {},
  });

  /// In the order picked: the first is the main language.
  final List<String> languages;
  final Set<String> genres;

  /// Selected artist seokeys.
  final Set<String> artists;

  /// Names of selected artists, for the summary.
  final Map<String, String> artistNames;

  OnboardingDraft copyWith({
    List<String>? languages,
    Set<String>? genres,
    Set<String>? artists,
    Map<String, String>? artistNames,
  }) => OnboardingDraft(
    languages: languages ?? this.languages,
    genres: genres ?? this.genres,
    artists: artists ?? this.artists,
    artistNames: artistNames ?? this.artistNames,
  );
}

/// The choices being made. Nothing is sent until [OnboardingController.save].
class OnboardingController extends Notifier<OnboardingDraft> {
  static const maxLanguages = 10;
  static const maxGenres = 19;
  static const maxArtists = 50;

  /// Artists already followed when editing; unselecting one unfollows it.
  Set<String> _initialArtists = const {};

  @override
  OnboardingDraft build() => const OnboardingDraft();

  /// Starts from saved preferences (editing them later).
  void load(MusicPreferences saved) {
    _initialArtists = saved.favoriteArtists.toSet();
    state = OnboardingDraft(
      languages: saved.languages,
      genres: saved.genres.toSet(),
      artists: _initialArtists,
    );
  }

  void toggleLanguage(String name) {
    final current = state.languages;
    if (current.contains(name)) {
      state = state.copyWith(
        languages: current.where((l) => l != name).toList(),
      );
    } else if (current.length < maxLanguages) {
      state = state.copyWith(languages: [...current, name]);
    }
  }

  void toggleGenre(String id) {
    final current = state.genres;
    if (current.contains(id)) {
      state = state.copyWith(genres: {...current}..remove(id));
    } else if (current.length < maxGenres) {
      state = state.copyWith(genres: {...current, id});
    }
  }

  /// Returns `false` when the limit is reached.
  bool toggleArtist(OnboardingArtist artist) {
    final current = state.artists;
    if (current.contains(artist.seokey)) {
      state = state.copyWith(
        artists: {...current}..remove(artist.seokey),
        artistNames: {...state.artistNames}..remove(artist.seokey),
      );
      return true;
    }
    if (current.length >= maxArtists) return false;
    state = state.copyWith(
      artists: {...current, artist.seokey},
      artistNames: {...state.artistNames, artist.seokey: artist.name},
    );
    return true;
  }

  /// Saves the choices and marks onboarding done. Skipped steps are simply
  /// empty; the recommender then learns from listening alone.
  Future<MusicPreferences> save() async {
    final draft = state;
    final added = draft.artists.difference(_initialArtists).toList();
    final removed = _initialArtists.difference(draft.artists);
    final saved = await ref
        .read(personalizationRepositoryProvider)
        .savePreferences(
          UpdatePreferencesRequest(
            languages: draft.languages,
            genres: draft.genres.toList(),
            artistSeokeys: added,
            completeOnboarding: true,
          ),
        );
    final library = ref.read(libraryRepositoryProvider);
    for (final seokey in removed) {
      await library.unfollowArtist(seokey);
    }
    _initialArtists = draft.artists;
    ref
      ..invalidate(personalHomeProvider)
      ..invalidate(followedArtistsProvider)
      ..invalidate(musicPreferencesProvider);
    ref.read(authControllerProvider.notifier).completeOnboarding();
    return saved;
  }
}

final onboardingControllerProvider =
    NotifierProvider.autoDispose<OnboardingController, OnboardingDraft>(
      OnboardingController.new,
    );

@immutable
class ArtistBrowserState {
  const ArtistBrowserState({
    this.artists = const [],
    this.page = 0,
    this.hasMore = false,
    this.loading = false,
    this.error,
    this.query = '',
  });

  final List<OnboardingArtist> artists;
  final int page;
  final bool hasMore;
  final bool loading;
  final Object? error;
  final String query;

  bool get isEmpty => artists.isEmpty && !loading && error == null;
}

/// Artists to choose from: popular in the chosen languages, or matching a
/// search, a page at a time ("Discover more").
class ArtistBrowser extends Notifier<ArtistBrowserState> {
  List<String> _languages = const [];
  int _generation = 0;

  @override
  ArtistBrowserState build() => const ArtistBrowserState();

  /// Starts over for [languages] and [query] (empty for suggestions).
  Future<void> load(List<String> languages, {String query = ''}) {
    _languages = languages;
    state = ArtistBrowserState(loading: true, query: query.trim());
    return _fetch(1);
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    state = ArtistBrowserState(
      artists: state.artists,
      page: state.page,
      hasMore: state.hasMore,
      loading: true,
      query: state.query,
    );
    await _fetch(state.page + 1);
  }

  Future<void> _fetch(int page) async {
    final generation = ++_generation;
    final query = state.query;
    try {
      final result = await ref
          .read(personalizationRepositoryProvider)
          .onboardingArtists(
            languages: _languages,
            query: query.isEmpty ? null : query,
            page: page,
          );
      // A newer search started meanwhile: drop this answer.
      if (!ref.mounted || generation != _generation) return;
      final seen = {for (final a in state.artists) a.seokey};
      state = ArtistBrowserState(
        artists: [
          ...state.artists,
          for (final artist in result.artists)
            if (seen.add(artist.seokey)) artist,
        ],
        page: page,
        hasMore: result.hasMore,
        query: query,
      );
    } on Object catch (error) {
      if (!ref.mounted || generation != _generation) return;
      state = ArtistBrowserState(
        artists: state.artists,
        page: state.page,
        hasMore: state.hasMore,
        error: error,
        query: query,
      );
    }
  }
}

final artistBrowserProvider =
    NotifierProvider.autoDispose<ArtistBrowser, ArtistBrowserState>(
      ArtistBrowser.new,
    );
