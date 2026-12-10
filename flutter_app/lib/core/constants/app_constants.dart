/// App-wide constants.
abstract final class AppConstants {
  static const appName = 'Resonance';
  static const appVersion = '1.0.0';

  /// Deep link scheme registered on Android and iOS
  /// (`resonance://app/album/<seokey>`).
  static const deepLinkScheme = 'resonance';
  static const deepLinkHost = 'app';

  // Languages, artists and genres are never listed here: they come from the
  // server (`GET /api/v1/discovery/*`, see features/discovery/).

  /// Matches `MAX_QUEUE_LEN` in the backend.
  static const maxQueueLength = 500;

  /// Matches `MAX_TRACKS_PER_REQUEST` for `POST /playlists/{id}/tracks`.
  static const maxTracksPerRequest = 50;

  /// Progress is reported at most this often while playing.
  static const progressSyncInterval = Duration(seconds: 15);

  /// Search keystrokes are debounced by this delay.
  static const searchDebounce = Duration(milliseconds: 350);

  static const maxSearchHistory = 20;

  /// Pressing "previous" later than this restarts the track (backend rule).
  static const previousRestartThreshold = Duration(seconds: 3);
}
