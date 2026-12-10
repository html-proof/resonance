// Repository contracts used by the presentation layer. Implementations live
// in `lib/data/repositories`.

import '../../data/models/requests.dart';
import '../entities/library.dart';
import '../entities/music.dart';
import '../entities/personalization.dart';
import '../entities/playback.dart';

/// Result of a Google sign-in accepted by the server.
typedef SignInResult = ({User user, bool isNewUser});

abstract interface class AuthRepository {
  /// Restores a stored session. Returns the user, a cached user when the
  /// server is unreachable, or `null` when signed out.
  Future<User?> restore();

  /// Exchanges a Firebase ID token (Google sign-in) for a Resonance session.
  Future<SignInResult> signInWithGoogle(String idToken);
  Future<void> logout();
  Future<User> me();

  /// Deletes the account on the server, then forgets it locally.
  /// [idToken] must come from a sign-in made moments ago.
  Future<void> deleteAccount(String idToken);

  /// Emits when refresh fails and the user must sign in again.
  Stream<void> get sessionExpired;
}

abstract interface class UserRepository {
  Future<User> updateProfile(UpdateProfileRequest request);
  Future<UserSettings> settings();
  Future<UserSettings> saveSettings(UserSettings settings);
  Future<List<Device>> devices();
  Future<void> removeDevice(String id);
}

abstract interface class PersonalizationRepository {
  Future<List<LanguageOption>> languages();
  Future<List<GenreOption>> genres();
  Future<OnboardingArtistPage> onboardingArtists({
    List<String> languages,
    String? query,
    int page,
  });
  Future<MusicPreferences> preferences();
  Future<MusicPreferences> savePreferences(UpdatePreferencesRequest request);

  /// The personalised home; the last one seen when offline.
  Future<PersonalHome> home({bool refresh});

  /// "Not interested" (or undo) for a recommended song.
  Future<void> feedback(String seokey, FeedbackAction action);
  Future<TasteProfile> tasteProfile();

  /// Forgets everything learned from listening (preferences stay).
  Future<void> resetTaste();
}

abstract interface class CatalogRepository {
  Future<SearchResults> search(String query, {SearchType type, int? limit});
  Future<HomeFeed> home({String? language});
  Future<Recommendations> recommendations();
  Future<SongDetail> song(String seokey);
  Future<Album> album(String seokey);
  Future<List<Album>> similarAlbums(String seokey);
  Future<Artist> artist(String seokey, {int limit, int page});
  Future<ArtistTracks> artistTracks(String seokey, {int limit, int page});
  Future<List<Artist>> similarArtists(String seokey);
  Future<ProviderPlaylist> chartPlaylist(String seokey);
  Future<List<Song>> trending({String? language, int? limit});
  Future<NewReleases> releases({String? language, int? limit});
  Future<List<Chart>> charts({int? limit});

  /// Song metadata already seen in any response, without a network call.
  Song? knownSong(String seokey);
  void rememberSongs(Iterable<Song> songs);
}

abstract interface class LibraryRepository {
  Future<Paged<FavoriteEntry>> favorites({int page});

  /// Every favourite seokey (walks the pages).
  Future<List<FavoriteEntry>> allFavorites();
  Future<bool> addFavorite(String seokey);
  Future<void> removeFavorite(String seokey);
  Future<Paged<HistoryEntry>> history({int page});
  Future<void> clearHistory();
  Future<List<RecentlyPlayed>> recentlyPlayed({int limit, String? type});
  Future<List<FollowedArtist>> followedArtists();
  Future<void> followArtist(String seokey);
  Future<void> unfollowArtist(String seokey);
}

abstract interface class PlaylistRepository {
  Future<List<Playlist>> playlists();
  Future<Playlist> create(CreatePlaylistRequest request);
  Future<PlaylistDetail> detail(String id);
  Future<Playlist> update(String id, UpdatePlaylistRequest request);
  Future<void> delete(String id);
  Future<AddTracksResponse> addTracks(String id, List<String> seokeys);
  Future<void> removeTrack(String id, String seokey);
  Future<List<String>> moveTrack(String id, int from, int to);
}

abstract interface class PlaybackRepository {
  Future<PlaybackSessionView> start(CreatePlaybackSessionRequest request);
  Future<PlaybackSessionView?> latest();
  Future<PlaybackSessionView> refresh(String sessionId);
  Future<PlaybackSessionView> update(
    String sessionId,
    UpdatePlaybackSessionRequest request,
  );
  Future<void> end(String sessionId);
  Future<PlaybackSessionView> event(PlaybackEventRequest request);
  Future<void> progress(PlaybackProgressRequest request);
}
