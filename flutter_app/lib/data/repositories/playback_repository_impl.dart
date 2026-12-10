import '../../core/errors/app_exception.dart';
import '../../core/storage/local_cache.dart';
import '../../domain/entities/playback.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/remote_api.dart';
import '../models/requests.dart';

class PlaybackRepositoryImpl implements PlaybackRepository {
  PlaybackRepositoryImpl(this._api, this._cache, this._catalog);

  final PlaybackApi _api;
  final LocalCache _cache;
  final CatalogRepository _catalog;

  static const _lastViewKey = 'last_session';

  /// Remembers the latest view so the mini player can show the last song
  /// while offline. Signed sources are stripped: they are short-lived and
  /// must never be persisted.
  Future<PlaybackSessionView> _keep(PlaybackSessionView view) async {
    final song = view.currentSong;
    if (song != null) _catalog.rememberSongs([song]);
    final stripped = view.copyWith(
      playback: view.playback.copyWith(source: null),
    );
    await _cache.put(CacheBox.player, _lastViewKey, stripped.toJson());
    return view;
  }

  @override
  Future<PlaybackSessionView> start(
    CreatePlaybackSessionRequest request,
  ) async => _keep(await _api.create(request));

  @override
  Future<PlaybackSessionView?> latest() async {
    try {
      return await _keep(await _api.latest());
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.notFound) return null;
      if (error.isOffline) {
        return _cache.read(
          CacheBox.player,
          _lastViewKey,
          (json) => PlaybackSessionView.fromJson(
            (json! as Map).cast<String, dynamic>(),
          ),
        );
      }
      rethrow;
    }
  }

  @override
  Future<PlaybackSessionView> refresh(String sessionId) async =>
      _keep(await _api.get(sessionId));

  @override
  Future<PlaybackSessionView> update(
    String sessionId,
    UpdatePlaybackSessionRequest request,
  ) async => _keep(await _api.update(sessionId, request));

  @override
  Future<void> end(String sessionId) => _api.end(sessionId);

  @override
  Future<PlaybackSessionView> event(PlaybackEventRequest request) async =>
      _keep(await _api.event(request));

  @override
  Future<void> progress(PlaybackProgressRequest request) =>
      _api.progress(request);
}
