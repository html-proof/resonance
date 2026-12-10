import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/providers.dart';
import '../../domain/entities/music.dart';
import '../../domain/entities/personalization.dart';
import '../auth/auth_controller.dart';
import '../discovery/discovery_providers.dart';
import '../settings/settings_controller.dart';

/// Language the home feed is browsed in: the user's pick on this device,
/// else their account's preferred language, else the first language the
/// server offers. A pick the server no longer offers is dropped once the
/// server's list has loaded. `null` only while nothing is known yet.
class HomeLanguageController extends Notifier<String?> {
  @override
  String? build() {
    final offered = ref.watch(
      discoveryLanguagesProvider.select((s) => s.value),
    );
    bool isOffered(String language) =>
        offered == null ||
        offered.isEmpty ||
        offered.any((l) => l.id == language);

    final saved = ref.watch(preferencesProvider).homeLanguage;
    if (saved != null && isOffered(saved)) return saved;
    final account = ref.watch(
      accountSettingsProvider.select((s) => s.value?.preferredLanguage),
    );
    if (account != null && isOffered(account)) return account;
    return offered?.firstOrNull?.id ?? account;
  }

  Future<void> select(String language) async {
    state = language;
    await ref.read(preferencesProvider).setHomeLanguage(language);
  }
}

final homeLanguageProvider = NotifierProvider<HomeLanguageController, String?>(
  HomeLanguageController.new,
);

/// `GET /music/home` for a language. Each section of the response can be
/// missing (`unavailable_sections`); the screen renders the rest.
final homeFeedProvider = FutureProvider.family<HomeFeed, String>(
  (ref, language) =>
      ref.watch(catalogRepositoryProvider).home(language: language),
);

/// Trending songs for the language page.
final trendingProvider = FutureProvider.family<List<Song>, String>(
  (ref, language) => ref
      .watch(catalogRepositoryProvider)
      .trending(language: language, limit: 50),
);

final releasesProvider = FutureProvider.family<NewReleases, String>(
  (ref, language) => ref
      .watch(catalogRepositoryProvider)
      .releases(language: language, limit: 30),
);

final chartsProvider = FutureProvider<List<Chart>>(
  (ref) => ref.watch(catalogRepositoryProvider).charts(limit: 30),
);

/// The personalised home (`GET /recommendations/home`): sections built from
/// the listener's taste, cached by the server and rebuilt as they listen.
class PersonalHomeController extends AsyncNotifier<PersonalHome?> {
  @override
  Future<PersonalHome?> build() async {
    final signedIn = ref.watch(
      authControllerProvider.select((s) => s.isSignedIn && !s.needsOnboarding),
    );
    if (!signedIn) return null;
    return ref.read(personalizationRepositoryProvider).home();
  }

  /// Pull to refresh: asks the server to rebuild the home. Forced rebuilds
  /// are rate limited, so a refusal falls back to the regular (cached) home.
  Future<void> refresh() async {
    final repo = ref.read(personalizationRepositoryProvider);
    try {
      final home = await repo.home(refresh: true);
      if (ref.mounted) state = AsyncData(home);
    } on ApiException catch (error) {
      if (error.kind != ApiErrorKind.rateLimited) rethrow;
      final home = await repo.home();
      if (ref.mounted) state = AsyncData(home);
    }
  }

  /// "Not interested": the song disappears at once and the server stops
  /// recommending it. Restores the section and rethrows on failure.
  Future<void> notInterested(Song song) async {
    final before = state.value;
    if (before == null) return;
    state = AsyncData(_without(before, song.seokey));
    try {
      await ref
          .read(personalizationRepositoryProvider)
          .feedback(song.seokey, FeedbackAction.dislike);
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  /// Undo for [notInterested]; the song returns on the next rebuild.
  Future<void> undoNotInterested(Song song) => ref
      .read(personalizationRepositoryProvider)
      .feedback(song.seokey, FeedbackAction.undislike);

  static PersonalHome _without(PersonalHome home, String seokey) =>
      home.copyWith(
        sections: [
          for (final section in home.sections)
            section.copyWith(
              songs: [
                for (final item in section.songs)
                  if (item.song.seokey != seokey) item,
              ],
              mixes: [
                for (final mix in section.mixes)
                  mix.copyWith(
                    songs: [
                      for (final song in mix.songs)
                        if (song.seokey != seokey) song,
                    ],
                  ),
              ],
            ),
        ].where((s) => !s.isEmpty).toList(),
      );
}

final personalHomeProvider =
    AsyncNotifierProvider<PersonalHomeController, PersonalHome?>(
      PersonalHomeController.new,
    );
