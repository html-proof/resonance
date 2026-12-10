import '../../core/storage/local_cache.dart';
import '../../domain/entities/personalization.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/remote_api.dart';
import '../models/requests.dart';
import 'cache_policy.dart';

class PersonalizationRepositoryImpl implements PersonalizationRepository {
  PersonalizationRepositoryImpl(
    this._api,
    this._users,
    this._cache,
    this._catalog, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final PersonalizationApi _api;
  final UserApi _users;
  final LocalCache _cache;
  final CatalogRepository _catalog;
  final DateTime Function() _clock;

  static const _homeKey = 'personal_home';

  @override
  Future<List<LanguageOption>> languages() => networkFirst(
    cache: _cache,
    box: CacheBox.catalog,
    key: 'onboarding:languages',
    fetch: _api.languages,
    toJson: (v) => encodeList(v, (l) => l.toJson()),
    fromJson: (json) => decodeList(json, LanguageOption.fromJson),
  );

  @override
  Future<List<GenreOption>> genres() => networkFirst(
    cache: _cache,
    box: CacheBox.catalog,
    key: 'onboarding:genres',
    fetch: _api.genres,
    toJson: (v) => encodeList(v, (g) => g.toJson()),
    fromJson: (json) => decodeList(json, GenreOption.fromJson),
  );

  @override
  Future<OnboardingArtistPage> onboardingArtists({
    List<String> languages = const [],
    String? query,
    int page = 1,
  }) {
    final q = query?.trim();
    return _api.artists(
      languages: languages,
      query: (q == null || q.isEmpty) ? null : q,
      page: page,
    );
  }

  @override
  Future<MusicPreferences> preferences() => _users.preferences();

  @override
  Future<MusicPreferences> savePreferences(
    UpdatePreferencesRequest request,
  ) async {
    final saved = await _users.putPreferences(request);
    // The next home is built around the new choices.
    await _cache.remove(CacheBox.library, _homeKey);
    return saved;
  }

  @override
  Future<PersonalHome> home({bool refresh = false}) async {
    final home = await networkFirst(
      cache: _cache,
      box: CacheBox.library,
      key: _homeKey,
      fetch: () => _api.home(
        utcOffsetMinutes: _clock().timeZoneOffset.inMinutes,
        refresh: refresh,
      ),
      toJson: (v) => v.toJson(),
      fromJson: (json) =>
          PersonalHome.fromJson((json! as Map).cast<String, dynamic>()),
    );
    _catalog.rememberSongs([
      for (final section in home.sections) ...[
        for (final item in section.songs) item.song,
        for (final mix in section.mixes) ...mix.songs,
      ],
    ]);
    return home;
  }

  @override
  Future<void> feedback(String seokey, FeedbackAction action) =>
      _api.feedback(seokey, action);

  @override
  Future<TasteProfile> tasteProfile() => _api.profile();

  @override
  Future<void> resetTaste() async {
    await _api.resetProfile();
    await _cache.remove(CacheBox.library, _homeKey);
  }
}
