// Remote data sources: one class per backend route group. Paths, query
// parameters and bodies follow `backend/src/routes/*.rs` exactly.

import '../../core/network/api_client.dart';
import '../../core/network/session_manager.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import '../../domain/entities/personalization.dart';
import '../../domain/entities/playback.dart';
import '../models/requests.dart';

class AuthApi {
  AuthApi(this._client);
  final ApiClient _client;

  /// Exchanges a Firebase ID token from Google sign-in for a Resonance
  /// session. The first sign-in for a Firebase UID creates the account.
  Future<AuthSession> google(GoogleSignInRequest request) => _client.post(
    '/auth/google',
    body: request.toJson(),
    skipAuth: true,
    parse: objectParser(AuthSession.fromJson),
  );

  /// Sends the refresh token (mobile) or relies on the cookie plus CSRF
  /// header (web) so the server revokes the session.
  Future<void> logout({String? refreshToken, String? csrfToken}) =>
      _client.post(
        '/auth/logout',
        body: {'refresh_token': ?refreshToken},
        headers: {
          if (refreshToken == null && csrfToken != null) csrfHeader: csrfToken,
        },
        parse: ignoreBody,
      );

  Future<User> me() =>
      _client.get('/auth/me', parse: objectParser(User.fromJson));
}

class UserApi {
  UserApi(this._client);
  final ApiClient _client;

  Future<User> updateProfile(UpdateProfileRequest request) => _client.patch(
    '/users/me',
    body: request.toJson(),
    parse: objectParser(User.fromJson),
  );

  Future<UserSettings> settings() => _client.get(
    '/users/me/settings',
    parse: objectParser(UserSettings.fromJson),
  );

  Future<UserSettings> putSettings(UserSettings settings) => _client.put(
    '/users/me/settings',
    body: settings.toJson(),
    parse: objectParser(UserSettings.fromJson),
  );

  Future<List<Device>> devices() =>
      _client.get('/users/me/devices', parse: listParser(Device.fromJson));

  Future<void> removeDevice(String id) =>
      _client.delete('/users/me/devices/$id');

  /// Deletes the account and everything stored for it. [idToken] must come
  /// from a sign-in made moments ago with the same Google account.
  Future<void> deleteAccount(String idToken) =>
      _client.delete('/users/me', body: {'id_token': idToken});

  Future<MusicPreferences> preferences() => _client.get(
    '/users/me/preferences',
    parse: objectParser(MusicPreferences.fromJson),
  );

  Future<MusicPreferences> putPreferences(UpdatePreferencesRequest request) =>
      _client.put(
        '/users/me/preferences',
        body: request.toJson(),
        parse: objectParser(MusicPreferences.fromJson),
      );
}

/// Onboarding choices and the personalised home.
class PersonalizationApi {
  PersonalizationApi(this._client);
  final ApiClient _client;

  Future<List<LanguageOption>> languages() => _client.get(
    '/onboarding/languages',
    parse: listParser(LanguageOption.fromJson),
  );

  Future<List<GenreOption>> genres() => _client.get(
    '/onboarding/genres',
    parse: listParser(GenreOption.fromJson),
  );

  Future<OnboardingArtistPage> artists({
    List<String> languages = const [],
    String? query,
    int page = 1,
    int limit = 30,
  }) => _client.get(
    '/onboarding/artists',
    query: {
      if (languages.isNotEmpty) 'languages': languages.join(','),
      'q': query,
      'page': page,
      'limit': limit,
    },
    parse: objectParser(OnboardingArtistPage.fromJson),
  );

  Future<PersonalHome> home({int? utcOffsetMinutes, bool refresh = false}) =>
      _client.get(
        '/recommendations/home',
        query: {
          'utc_offset_minutes': utcOffsetMinutes,
          if (refresh) 'refresh': true,
        },
        parse: objectParser(PersonalHome.fromJson),
      );

  Future<void> feedback(String seokey, FeedbackAction action) => _client.post(
    '/recommendations/feedback',
    body: {'song_seokey': seokey, 'action': action.name},
    parse: ignoreBody,
  );

  Future<TasteProfile> profile() => _client.get(
    '/recommendations/profile',
    parse: objectParser(TasteProfile.fromJson),
  );

  Future<void> resetProfile() => _client.delete('/recommendations/profile');
}

class MusicApi {
  MusicApi(this._client);
  final ApiClient _client;

  Future<SearchResults> search(
    String query, {
    SearchType type = SearchType.all,
    int? limit,
  }) => _client.get(
    '/music/search',
    query: {'q': query, 'type': type.wire, 'limit': limit},
    parse: objectParser(SearchResults.fromJson),
  );

  Future<HomeFeed> home({String? language}) => _client.get(
    '/music/home',
    query: {'language': language},
    parse: objectParser(HomeFeed.fromJson),
  );

  Future<Recommendations> recommendations() => _client.get(
    '/music/recommendations',
    parse: objectParser(Recommendations.fromJson),
  );

  Future<SongDetail> song(String seokey) => _client.get(
    '/music/songs/$seokey',
    parse: objectParser(SongDetail.fromJson),
  );

  Future<Album> album(String seokey) =>
      _client.get('/music/albums/$seokey', parse: objectParser(Album.fromJson));

  Future<List<Album>> similarAlbums(String seokey, {int? limit}) => _client.get(
    '/music/albums/$seokey/similar',
    query: {'limit': limit},
    parse: listParser(Album.fromJson),
  );

  Future<Artist> artist(String seokey, {int? limit, int? page}) => _client.get(
    '/music/artists/$seokey',
    query: {'limit': limit, 'page': page},
    parse: objectParser(Artist.fromJson),
  );

  Future<ArtistTracks> artistTracks(String seokey, {int? limit, int? page}) =>
      _client.get(
        '/music/artists/$seokey/tracks',
        query: {'limit': limit, 'page': page},
        parse: objectParser(ArtistTracks.fromJson),
      );

  Future<List<Artist>> similarArtists(String seokey, {int? limit}) =>
      _client.get(
        '/music/artists/$seokey/similar',
        query: {'limit': limit},
        parse: listParser(Artist.fromJson),
      );

  Future<ProviderPlaylist> providerPlaylist(String seokey) => _client.get(
    '/music/playlists/$seokey',
    parse: objectParser(ProviderPlaylist.fromJson),
  );

  Future<List<Song>> trending({String? language, int? limit}) => _client.get(
    '/music/trending',
    query: {'language': language, 'limit': limit},
    parse: listParser(Song.fromJson),
  );

  Future<NewReleases> releases({String? language, int? limit}) => _client.get(
    '/music/releases',
    query: {'language': language, 'limit': limit},
    parse: objectParser(NewReleases.fromJson),
  );

  Future<List<Chart>> charts({int? limit}) => _client.get(
    '/music/charts',
    query: {'limit': limit},
    parse: listParser(Chart.fromJson),
  );
}

class PlaylistApi {
  PlaylistApi(this._client);
  final ApiClient _client;

  Future<Paged<Playlist>> list({int page = 1, int perPage = 50}) =>
      _client.getPaged(
        '/playlists',
        query: {'page': page, 'per_page': perPage},
        parseItem: Playlist.fromJson,
      );

  Future<Playlist> create(CreatePlaylistRequest request) => _client.post(
    '/playlists',
    body: request.toJson(),
    parse: objectParser(Playlist.fromJson),
  );

  /// Playlist with a page of tracks (100 per page by default).
  Future<(PlaylistDetail, PageMeta)> detail(
    String id, {
    int page = 1,
    int perPage = 100,
  }) => _client.getWithMeta(
    '/playlists/$id',
    query: {'page': page, 'per_page': perPage},
    parse: objectParser(PlaylistDetail.fromJson),
  );

  Future<Playlist> update(String id, UpdatePlaylistRequest request) =>
      _client.patch(
        '/playlists/$id',
        body: request.toJson(),
        parse: objectParser(Playlist.fromJson),
      );

  Future<void> delete(String id) => _client.delete('/playlists/$id');

  Future<AddTracksResponse> addTracks(String id, AddTracksRequest request) =>
      _client.post(
        '/playlists/$id/tracks',
        body: request.toJson(),
        parse: objectParser(AddTracksResponse.fromJson),
      );

  Future<void> removeTrack(String id, String seokey) =>
      _client.delete('/playlists/$id/tracks/$seokey');

  Future<List<String>> reorder(String id, ReorderTracksRequest request) =>
      _client.put(
        '/playlists/$id/tracks/reorder',
        body: request.toJson(),
        parse: (json) => (json! as List).cast<String>(),
      );
}

class LibraryApi {
  LibraryApi(this._client);
  final ApiClient _client;

  Future<Paged<FavoriteEntry>> favorites({int page = 1, int perPage = 50}) =>
      _client.getPaged(
        '/library/favorites',
        query: {'page': page, 'per_page': perPage},
        parseItem: FavoriteEntry.fromJson,
      );

  Future<AddFavoriteResponse> addFavorite(String seokey) => _client.post(
    '/library/favorites',
    body: {'song_seokey': seokey},
    parse: objectParser(AddFavoriteResponse.fromJson),
  );

  Future<void> removeFavorite(String seokey) =>
      _client.delete('/library/favorites/$seokey');

  /// Map of seokey to favourite flag (1-100 keys).
  Future<Map<String, bool>> favoriteStatus(List<String> seokeys) => _client.get(
    '/library/favorites/status',
    query: {'seokeys': seokeys.join(',')},
    parse: (json) => (json! as Map).cast<String, bool>(),
  );

  Future<Paged<HistoryEntry>> history({int page = 1, int perPage = 30}) =>
      _client.getPaged(
        '/library/history',
        query: {'page': page, 'per_page': perPage},
        parseItem: HistoryEntry.fromJson,
      );

  Future<void> clearHistory() => _client.delete('/library/history');

  Future<List<RecentlyPlayed>> recentlyPlayed({int? limit, String? type}) =>
      _client.get(
        '/library/recently-played',
        query: {'limit': limit, 'type': type},
        parse: listParser(RecentlyPlayed.fromJson),
      );

  Future<Paged<FollowedArtist>> followedArtists({
    int page = 1,
    int perPage = 50,
  }) => _client.getPaged(
    '/library/artists',
    query: {'page': page, 'per_page': perPage},
    parseItem: FollowedArtist.fromJson,
  );

  Future<void> followArtist(String seokey) => _client.post(
    '/library/artists',
    body: {'artist_seokey': seokey},
    parse: ignoreBody,
  );

  Future<void> unfollowArtist(String seokey) =>
      _client.delete('/library/artists/$seokey');
}

class PlaybackApi {
  PlaybackApi(this._client);
  final ApiClient _client;

  Future<PlaybackSessionView> create(CreatePlaybackSessionRequest request) =>
      _client.post(
        '/playback/sessions',
        body: request.toJson(),
        parse: objectParser(PlaybackSessionView.fromJson),
      );

  Future<PlaybackSessionView> latest() => _client.get(
    '/playback/sessions/latest',
    parse: objectParser(PlaybackSessionView.fromJson),
  );

  /// Returns the session with a freshly signed source (use after a URL
  /// expires).
  Future<PlaybackSessionView> get(String id) => _client.get(
    '/playback/sessions/$id',
    parse: objectParser(PlaybackSessionView.fromJson),
  );

  Future<PlaybackSessionView> update(
    String id,
    UpdatePlaybackSessionRequest request,
  ) => _client.patch(
    '/playback/sessions/$id',
    body: request.toJson(),
    parse: objectParser(PlaybackSessionView.fromJson),
  );

  Future<void> end(String id) => _client.delete('/playback/sessions/$id');

  Future<PlaybackSessionView> event(PlaybackEventRequest request) =>
      _client.post(
        '/playback/events',
        body: request.toJson(),
        parse: objectParser(PlaybackSessionView.fromJson),
      );

  Future<PlaybackProgressResponse> progress(PlaybackProgressRequest request) =>
      _client.post(
        '/playback/progress',
        body: request.toJson(),
        parse: objectParser(PlaybackProgressResponse.fromJson),
      );
}
