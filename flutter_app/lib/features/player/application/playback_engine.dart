import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/models/requests.dart';
import '../../../domain/entities/music.dart';
import '../../../domain/entities/playback.dart';
import '../../../domain/repositories/repositories.dart';
import '../audio/audio_backend.dart';
import '../audio/media_session.dart';
import 'player_state.dart';

/// Device and account preferences the engine needs.
abstract interface class PlaybackPreferences {
  /// Quality to request for new sessions (account default, lowered by the
  /// data saver on mobile data).
  Quality get preferredQuality;
  bool get autoplayEnabled;
  bool get showArtworkInNotification;
  double get volume;
  double get speed;
  Future<void> saveVolume(double volume);
  Future<void> saveSpeed(double speed);
}

/// Supplies songs to continue with when the queue ends and autoplay is on.
typedef AutoplaySource = Future<List<Song>> Function(
  Song? lastSong,
  Set<String> exclude,
);

/// The global player.
///
/// The Resonance backend owns playback state: the queue, shuffle order,
/// repeat mode, progress and history live in a server playback session, and
/// every session response carries a freshly signed source for the current
/// song only. The engine mirrors that session, plays the current source
/// locally, and turns local events (completion, skips, pauses, errors) into
/// session calls.
///
/// Server calls are serialized so responses are applied in order. Local
/// audio reacts immediately (pause, seek) and the server is told afterwards.
class PlaybackEngine implements RemoteCommandHandler {
  PlaybackEngine({
    required PlaybackRepository playback,
    required CatalogRepository catalog,
    required AudioBackend audio,
    required MediaSessionBridge media,
    required PlaybackPreferences preferences,
    AutoplaySource? autoplay,
    DateTime Function()? clock,
    Duration progressInterval = AppConstants.progressSyncInterval,
    bool isWeb = kIsWeb,
  }) : _playback = playback,
       _catalog = catalog,
       _audio = audio,
       _media = media,
       _prefs = preferences,
       _autoplay = autoplay,
       _clock = clock ?? DateTime.now,
       _isWeb = isWeb {
    _states = BehaviorSubject.seeded(
      PlayerState(volume: preferences.volume, speed: preferences.speed),
    );
    _media.attach(this);
    _subscriptions
      ..add(_audio.snapshots.listen(_onSnapshot))
      ..add(_audio.errors.listen((e) => _serial(() => _recover(e))));
    _progressTimer = Timer.periodic(progressInterval, (_) => _syncProgress());
    unawaited(_audio.setVolume(preferences.volume));
    unawaited(_audio.setSpeed(preferences.speed));
  }

  final PlaybackRepository _playback;
  final CatalogRepository _catalog;
  final AudioBackend _audio;
  final MediaSessionBridge _media;
  final PlaybackPreferences _prefs;
  final AutoplaySource? _autoplay;
  final DateTime Function() _clock;
  final bool _isWeb;

  late final BehaviorSubject<PlayerState> _states;
  final _positionOverride = BehaviorSubject<Duration?>.seeded(null);
  final _notices = StreamController<String>.broadcast();
  final _subscriptions = <StreamSubscription<Object?>>[];
  Timer? _progressTimer;
  Future<void> _chain = Future.value();
  bool _disposed = false;

  /// Incremented on reset so stale in-flight responses are ignored.
  int _epoch = 0;

  // What is loaded into the local player.
  String? _loadedSessionId;
  String? _loadedSeokey;
  Quality? _loadedQuality;
  DateTime? _loadedExpiresAt;
  bool _loaded = false;

  /// The play/pause state the engine asked for; a difference with the
  /// backend means the OS paused or resumed us (calls, headphones).
  bool _expectPlaying = false;

  /// The local player's `playing` flag from the last snapshot.
  bool _audioPlaying = false;
  bool _startedCurrent = false;
  bool _completing = false;
  int _recoveryAttempts = 0;

  /// Song the recovery attempts count against (reset when it changes).
  String? _recoverySeokey;
  AudioFailure? _lastFailure;
  bool _resumeAfterRecovery = false;

  static const _maxRecoveryAttempts = 2;
  static const _infoTimeout = Duration(seconds: 6);

  Stream<PlayerState> get states => _states.stream;
  PlayerState get state => _states.value;

  /// Short messages for snackbars ("Added to queue").
  Stream<String> get notices => _notices.stream;

  Stream<PositionData> get positions => Rx.combineLatest4(
    _audio.positionStream.startWith(_audio.position),
    _audio.bufferedStream.startWith(_audio.bufferedPosition),
    _positionOverride.stream,
    _states.stream.map((s) => s.duration).distinct(),
    (Duration position, Duration buffered, Duration? override, Duration? d) =>
        PositionData(override ?? position, override ?? buffered, d),
  );

  Duration get position => _positionOverride.value ?? _audio.position;

  // ---------------------------------------------------------------------------
  // Starting playback

  /// Replaces the queue with [songs] and plays `songs[index]`.
  Future<void> playSongs(
    List<Song> songs, {
    int index = 0,
    PlaybackContext? context,
    bool shuffle = false,
  }) => _serial(() async {
    if (songs.isEmpty) return;
    await _startSession(
      songs,
      index: index.clamp(0, songs.length - 1),
      context: context,
      shuffle: shuffle,
      autoplay: true,
    );
  });

  Future<void> playSong(Song song, {PlaybackContext? context}) =>
      playSongs([song], context: context);

  Future<void> _startSession(
    List<Song> songs, {
    required int index,
    PlaybackContext? context,
    bool shuffle = false,
    required bool autoplay,
  }) async {
    _catalog.rememberSongs(songs);
    // The server accepts at most 500 songs; keep a window around the start.
    const max = AppConstants.maxQueueLength;
    var start = 0;
    if (songs.length > max) {
      start = math.max(0, math.min(index - max ~/ 2, songs.length - max));
    }
    final window = songs.sublist(start, math.min(start + max, songs.length));
    final localIndex = index - start;
    final first = window[localIndex];

    final epoch = _epoch;
    final previous = state.sessionId;
    final previousPosition = _audio.position;
    _expectPlaying = false;
    await _audio.pause();
    _emit(
      state.copyWith(
        busy: true,
        status: PlayerStatus.loading,
        currentSeokey: first.seokey,
        currentSong: first,
        duration: first.duration,
        errorMessage: null,
      ),
    );
    try {
      final view = await _playback.start(
        CreatePlaybackSessionRequest(
          songSeokey: first.seokey,
          queue: window.map((s) => s.seokey).toList(),
          queueIndex: localIndex,
          quality: _prefs.preferredQuality,
          // Shuffle stays on across new queues, like the toggle suggests.
          shuffle: shuffle || state.shuffle,
          repeatMode: state.repeatMode,
          context: context,
        ),
      );
      if (previous != null && previous != view.session.id) {
        unawaited(_retire(previous, previousPosition));
      }
      await _apply(view, epoch: epoch, autoplay: autoplay, reload: true);
    } on ApiException catch (error) {
      _fail(error.message);
    }
  }

  /// Stops and deletes an old session; the stop event records the partial
  /// play with an accurate position first.
  Future<void> _retire(String sessionId, Duration position) async {
    try {
      await _playback
          .event(
            PlaybackEventRequest(
              sessionId: sessionId,
              event: PlaybackEventType.stop,
              positionSeconds: _seconds(position),
            ),
          )
          .timeout(_infoTimeout);
      await _playback.end(sessionId).timeout(_infoTimeout);
    } on Object catch (error) {
      debugPrint('[player] could not end session $sessionId: $error');
    }
  }

  /// Restores the most recent session, paused, without loading audio until
  /// the user presses play.
  Future<void> restore() => _serial(() async {
    if (state.sessionId != null) return;
    final epoch = _epoch;
    try {
      final view = await _playback.latest();
      if (view == null) return;
      await _apply(view, epoch: epoch, autoplay: false, deferLoad: true);
    } on ApiException catch (error) {
      debugPrint('[player] restore failed: ${error.message}');
    }
  });

  // ---------------------------------------------------------------------------
  // Transport

  @override
  Future<void> play() async {
    final s = state;
    if (!s.hasTrack) return;
    if (s.status == PlayerStatus.unavailable) {
      _notice(s.unavailableMessage!);
      return;
    }
    if (s.busy) return;
    final expired =
        _loadedExpiresAt != null && !_clock().isBefore(_loadedExpiresAt!);
    if (!_loaded || s.status == PlayerStatus.error || (expired && !s.playing)) {
      await _serial(() => _reloadCurrent(autoplay: true));
      return;
    }
    if (s.status == PlayerStatus.completed) {
      await _audio.seek(Duration.zero);
    }
    await _startPlayback();
  }

  @override
  Future<void> pause() async {
    if (!state.playing && !_expectPlaying) return;
    _expectPlaying = false;
    await _audio.pause();
    _emit(state.copyWith(playing: false));
    _reportEvent(PlaybackEventType.pause);
  }

  Future<void> togglePlayPause() => state.playing ? pause() : play();

  @override
  Future<void> seek(Duration position) async {
    final duration = state.duration;
    var target = position.isNegative ? Duration.zero : position;
    if (duration != null && target > duration) target = duration;
    if (!_loaded) {
      _positionOverride.add(target);
    } else {
      await _audio.seek(target);
    }
    _syncMedia();
    _reportEvent(PlaybackEventType.seek, position: target);
  }

  @override
  Future<void> next() => _serial(() async {
    final id = state.sessionId;
    if (id == null) return;
    final epoch = _epoch;
    _emit(state.copyWith(busy: true));
    try {
      final view = await _playback.event(
        PlaybackEventRequest(
          sessionId: id,
          event: PlaybackEventType.skip,
          positionSeconds: _seconds(position),
          durationSeconds: state.duration?.inSeconds,
        ),
      );
      await _afterAdvance(view, epoch: epoch);
    } on ApiException catch (error) {
      _fail(error.message, keepStatus: true);
    }
  });

  @override
  Future<void> previous() => _serial(() async {
    final id = state.sessionId;
    if (id == null) return;
    final current = position;
    if (current > AppConstants.previousRestartThreshold) {
      // The server would restart the track too; do it locally.
      await seek(Duration.zero);
      return;
    }
    final epoch = _epoch;
    final seokey = state.currentSeokey;
    _emit(state.copyWith(busy: true));
    try {
      final view = await _playback.update(
        id,
        UpdatePlaybackSessionRequest(
          action: QueueAction.previous,
          progressSeconds: _seconds(current),
        ),
      );
      await _apply(
        view,
        epoch: epoch,
        autoplay: true,
        restart: view.session.songSeokey == seokey,
      );
    } on ApiException catch (error) {
      _fail(error.message, keepStatus: true);
    }
  });

  /// Plays `queue[index]` (original order).
  Future<void> jumpTo(int index) => _serial(() async {
    final id = state.sessionId;
    if (id == null || index < 0 || index >= state.queue.length) return;
    final epoch = _epoch;
    _emit(state.copyWith(busy: true));
    try {
      final view = await _playback.update(
        id,
        UpdatePlaybackSessionRequest(
          queueIndex: index,
          progressSeconds: _seconds(position),
        ),
      );
      await _apply(view, epoch: epoch, autoplay: true, restart: true);
    } on ApiException catch (error) {
      _fail(error.message, keepStatus: true);
    }
  });

  /// Plays the song at [offset] in the shuffled-aware up-next list.
  Future<void> jumpToUpNext(int offset) async {
    if (offset < 0 || offset >= state.upNext.length) return;
    final seokey = state.upNext[offset];
    final current = state.currentIndex ?? 0;
    // Prefer the first occurrence after the current song.
    var index = state.queue.indexOf(seokey, current + 1);
    if (index < 0) index = state.queue.indexOf(seokey);
    if (index >= 0) await jumpTo(index);
  }

  @override
  Future<void> stop() => _serial(() async {
    _expectPlaying = false;
    await _audio.pause();
    _emit(state.copyWith(playing: false));
    final id = state.sessionId;
    if (id != null) {
      await _sendInfo(
        () => _playback.event(
          PlaybackEventRequest(
            sessionId: id,
            event: PlaybackEventType.stop,
            positionSeconds: _seconds(position),
          ),
        ),
      );
    }
  });

  // ---------------------------------------------------------------------------
  // Modes and quality

  @override
  Future<void> setShuffle(bool enabled) => _patch(
    UpdatePlaybackSessionRequest(shuffle: enabled),
    optimistic: state.copyWith(shuffle: enabled),
  );

  Future<void> toggleShuffle() => setShuffle(!state.shuffle);

  @override
  Future<void> setRepeat(RepeatMode mode) => _patch(
    UpdatePlaybackSessionRequest(repeatMode: mode),
    optimistic: state.copyWith(repeatMode: mode),
  );

  Future<void> cycleRepeat() => setRepeat(state.repeatMode.next);

  /// Switches quality, keeping the playback position.
  Future<void> setQuality(Quality quality) => _patch(
    UpdatePlaybackSessionRequest(
      quality: quality,
      progressSeconds: _seconds(position),
    ),
    optimistic: state.copyWith(quality: quality),
  );

  Future<void> setVolume(double volume) async {
    final v = volume.clamp(0.0, 1.0);
    await _audio.setVolume(v);
    _emit(state.copyWith(volume: v));
    await _prefs.saveVolume(v);
  }

  Future<void> setSpeed(double speed) async {
    final s = speed.clamp(0.5, 2.0);
    await _audio.setSpeed(s);
    _emit(state.copyWith(speed: s));
    await _prefs.saveSpeed(s);
    _syncMedia();
  }

  // ---------------------------------------------------------------------------
  // Queue editing. Edits are applied to the original-order queue and sent
  // as a full replacement; the server keeps the current song.

  Future<void> addToQueue(List<Song> songs) => _serial(() async {
    if (songs.isEmpty) return;
    if (state.sessionId == null) {
      await _startSession(songs, index: 0, autoplay: true);
      return;
    }
    _catalog.rememberSongs(songs);
    final queue = [...state.queue, ...songs.map((s) => s.seokey)];
    final added = await _replaceQueue(queue, state.currentIndex ?? 0);
    if (added) {
      _notice(
        songs.length == 1
            ? 'Added to queue'
            : 'Added ${songs.length} songs to queue',
      );
    }
  });

  Future<void> playNext(List<Song> songs) => _serial(() async {
    if (songs.isEmpty) return;
    if (state.sessionId == null) {
      await _startSession(songs, index: 0, autoplay: true);
      return;
    }
    _catalog.rememberSongs(songs);
    final current = state.currentIndex ?? 0;
    final queue = [...state.queue]
      ..insertAll(
        math.min(current + 1, state.queue.length),
        songs.map((s) => s.seokey),
      );
    final ok = await _replaceQueue(queue, current);
    if (ok) {
      _notice(
        state.shuffle ? 'Added to queue (shuffle is on)' : 'Playing next',
      );
    }
  });

  Future<void> removeFromQueue(int index) => _serial(() async {
    final current = state.currentIndex ?? 0;
    if (index < 0 || index >= state.queue.length) return;
    if (index == current) {
      _notice("The song that's playing can't be removed");
      return;
    }
    final queue = [...state.queue]..removeAt(index);
    await _replaceQueue(queue, index < current ? current - 1 : current);
  });

  /// Moves `queue[from]` to position [to] (original order).
  Future<void> moveInQueue(int from, int to) => _serial(() async {
    final length = state.queue.length;
    if (from == to || from < 0 || from >= length || to < 0 || to >= length) {
      return;
    }
    final current = state.currentIndex ?? 0;
    final queue = [...state.queue];
    final item = queue.removeAt(from);
    queue.insert(to, item);
    var newCurrent = current;
    if (from == current) {
      newCurrent = to;
    } else if (from < current && to >= current) {
      newCurrent = current - 1;
    } else if (from > current && to <= current) {
      newCurrent = current + 1;
    }
    await _replaceQueue(queue, newCurrent);
  });

  /// Removes everything except the current song.
  Future<void> clearQueue() => _serial(() async {
    final seokey = state.currentSeokey;
    if (seokey == null || state.queue.length <= 1) return;
    await _replaceQueue([seokey], 0);
    _notice('Queue cleared');
  });

  Future<bool> _replaceQueue(List<String> queue, int currentIndex) async {
    final id = state.sessionId;
    if (id == null) return false;
    if (queue.length > AppConstants.maxQueueLength) {
      _notice('The queue is full (${AppConstants.maxQueueLength} songs)');
      return false;
    }
    final epoch = _epoch;
    final optimistic = state.copyWith(
      queue: queue,
      currentIndex: currentIndex,
      busy: true,
    );
    final before = state;
    _emit(optimistic);
    try {
      final view = await _playback.update(
        id,
        UpdatePlaybackSessionRequest(
          queue: queue,
          queueIndex: currentIndex,
          progressSeconds: _seconds(position),
        ),
      );
      await _apply(view, epoch: epoch, autoplay: _expectPlaying);
      return true;
    } on ApiException catch (error) {
      _emit(before.copyWith(busy: false));
      _notice(error.message);
      return false;
    }
  }

  Future<void> _patch(
    UpdatePlaybackSessionRequest request, {
    required PlayerState optimistic,
  }) => _serial(() async {
    final id = state.sessionId;
    if (id == null) {
      _emit(optimistic);
      return;
    }
    final epoch = _epoch;
    final before = state;
    _emit(optimistic.copyWith(busy: true));
    try {
      final view = await _playback.update(id, request);
      await _apply(view, epoch: epoch, autoplay: _expectPlaying);
    } on ApiException catch (error) {
      _emit(before.copyWith(busy: false));
      _notice(error.message);
    }
  });

  // ---------------------------------------------------------------------------
  // Applying server state

  Future<void> _apply(
    PlaybackSessionView view, {
    required int epoch,
    required bool autoplay,
    bool reload = false,
    bool restart = false,
    bool deferLoad = false,
  }) async {
    if (epoch != _epoch || _disposed) return;
    final session = view.session;
    final songChanged =
        session.songSeokey != _loadedSeokey || session.id != _loadedSessionId;
    final song =
        view.currentSong ??
        _catalog.knownSong(session.songSeokey) ??
        (session.songSeokey == state.currentSeokey ? state.currentSong : null);
    if (view.currentSong != null) _catalog.rememberSongs([view.currentSong!]);
    final source = view.playback.source;
    final availability = view.playback.availability;

    _emit(
      state.copyWith(
        sessionId: session.id,
        queue: session.queue,
        currentIndex: session.queueIndex,
        upNext: session.upNext,
        upNextTotal: session.upNextTotal,
        shuffle: session.shuffle,
        repeatMode: session.repeatMode,
        quality: session.quality,
        context: session.context,
        currentSeokey: session.songSeokey,
        currentSong: song,
        availability: availability,
        source: source,
        duration: songChanged
            ? (song?.duration ??
                  (session.durationSeconds == null
                      ? null
                      : Duration(seconds: session.durationSeconds!)))
            : state.duration,
        busy: false,
        errorMessage: null,
      ),
    );
    if (songChanged) {
      _media.setNowPlaying(
        song,
        duration: song?.duration,
        showArtwork: _prefs.showArtworkInNotification,
      );
      _startedCurrent = false;
    }
    _syncQueueToMedia();

    if (source == null && availability.available && deferLoad) {
      // Restored from the offline cache, which never stores signed URLs:
      // a fresh source is requested when the user presses play.
      _expectPlaying = false;
      _loaded = false;
      _loadedSeokey = session.songSeokey;
      _loadedSessionId = session.id;
      _loadedExpiresAt = null;
      _positionOverride.add(Duration(seconds: session.progressSeconds));
      _emit(state.copyWith(status: PlayerStatus.ready, playing: false));
      _syncMedia();
      return;
    }

    if (source == null || !availability.available) {
      _expectPlaying = false;
      _loaded = false;
      _loadedSeokey = session.songSeokey;
      _loadedSessionId = session.id;
      _loadedExpiresAt = null;
      await _audio.stop();
      _positionOverride.add(Duration(seconds: session.progressSeconds));
      _emit(state.copyWith(status: PlayerStatus.unavailable, playing: false));
      _syncMedia();
      return;
    }

    final needsLoad =
        reload || songChanged || !_loaded || source.quality != _loadedQuality;
    if (needsLoad) {
      final initial = songChanged
          ? Duration(seconds: session.progressSeconds)
          : position;
      if (deferLoad) {
        _loaded = false;
        _loadedSeokey = session.songSeokey;
        _loadedSessionId = session.id;
        _positionOverride.add(initial);
        _emit(state.copyWith(status: PlayerStatus.ready, playing: false));
        _syncMedia();
        return;
      }
      _emit(state.copyWith(status: PlayerStatus.loading));
      try {
        final duration = await _audio.load(
          source.url,
          mimeType: source.mimeType,
          initialPosition: initial,
        );
        if (epoch != _epoch) return;
        _loaded = true;
        _loadedSeokey = session.songSeokey;
        _loadedSessionId = session.id;
        _loadedQuality = source.quality;
        _loadedExpiresAt = source.expiresAt;
        _positionOverride.add(null);
        _lastFailure = null;
        if (duration != null) _emit(state.copyWith(duration: duration));
      } on AudioBackendError catch (error) {
        _resumeAfterRecovery = autoplay;
        await _recover(error);
        return;
      }
    } else if (restart) {
      await _audio.seek(Duration.zero);
      _startedCurrent = false;
    }

    final alreadyPlaying = !needsLoad && !restart && _audio.snapshot.playing;
    if (autoplay && !alreadyPlaying) {
      await _startPlayback();
    } else if (!autoplay) {
      _emit(state.copyWith(status: _statusFrom(_audio.snapshot)));
    }
    _syncMedia();
  }

  Future<void> _afterAdvance(
    PlaybackSessionView view, {
    required int epoch,
  }) async {
    final previousSeokey = state.currentSeokey;
    final lastSong = state.currentSong;
    if (view.queueEnded) {
      _expectPlaying = false;
      await _audio.pause();
      await _apply(view, epoch: epoch, autoplay: false);
      _emit(state.copyWith(status: PlayerStatus.completed, playing: false));
      _syncMedia();
      await _continueWithAutoplay(lastSong);
      return;
    }
    await _apply(
      view,
      epoch: epoch,
      autoplay: true,
      restart: view.session.songSeokey == previousSeokey,
    );
  }

  Future<void> _continueWithAutoplay(Song? lastSong) async {
    final source = _autoplay;
    if (source == null || !_prefs.autoplayEnabled) return;
    try {
      final more = await source(lastSong, state.queue.toSet());
      if (more.isEmpty) return;
      _notice('Autoplay: more like ${lastSong?.title ?? 'this'}');
      await _startSession(more, index: 0, autoplay: true);
    } on Object catch (error) {
      debugPrint('[player] autoplay failed: $error');
    }
  }

  Future<void> _startPlayback() async {
    _expectPlaying = true;
    await _audio.play();
    _emit(state.copyWith(playing: true, status: _statusFrom(_audio.snapshot)));
    _reportEvent(
      _startedCurrent ? PlaybackEventType.resume : PlaybackEventType.play,
    );
    _startedCurrent = true;
    _syncMedia();
  }

  /// Fetches a fresh signed source for the current song and reloads it at
  /// the current position.
  Future<void> _reloadCurrent({required bool autoplay}) async {
    final id = state.sessionId;
    if (id == null) return;
    final epoch = _epoch;
    final restartFromEnd = state.status == PlayerStatus.completed;
    _emit(state.copyWith(busy: true, status: PlayerStatus.loading));
    try {
      final view = await _playback.refresh(id);
      if (restartFromEnd) _positionOverride.add(Duration.zero);
      await _apply(view, epoch: epoch, autoplay: autoplay, reload: true);
    } on ApiException catch (error) {
      _fail(error.message);
    }
  }

  // ---------------------------------------------------------------------------
  // Local player events

  void _onSnapshot(AudioSnapshot snapshot) {
    if (_disposed) return;
    final s = state;
    if (snapshot.duration != null &&
        snapshot.duration != s.duration &&
        _loaded) {
      _emit(s.copyWith(duration: snapshot.duration));
    }
    if (snapshot.processing == AudioProcessing.completed) {
      if (!_completing && s.hasTrack && _loaded) {
        _completing = true;
        _serial(_onTrackCompleted);
      }
      return;
    }
    final ownStatus =
        s.status == PlayerStatus.unavailable ||
        s.status == PlayerStatus.error ||
        s.status == PlayerStatus.completed;
    if (!ownStatus && _loaded) {
      _emit(
        state.copyWith(
          status: _statusFrom(snapshot),
          playing: snapshot.playing,
        ),
      );
    }
    // The OS paused or resumed playback (call, other app, headphones). Only
    // a change of the player's own flag counts: snapshots from loading a new
    // source can arrive after playback was requested and still say "not
    // playing".
    final changed = snapshot.playing != _audioPlaying;
    _audioPlaying = snapshot.playing;
    if (_loaded && changed && snapshot.playing != _expectPlaying) {
      _expectPlaying = snapshot.playing;
      _reportEvent(
        snapshot.playing ? PlaybackEventType.resume : PlaybackEventType.pause,
      );
    }
    _syncMedia();
  }

  Future<void> _onTrackCompleted() async {
    try {
      final id = state.sessionId;
      if (id == null) return;
      final epoch = _epoch;
      final duration = state.duration ?? _audio.position;
      final view = await _playback.event(
        PlaybackEventRequest(
          sessionId: id,
          event: PlaybackEventType.complete,
          positionSeconds: _seconds(duration),
          durationSeconds: duration.inSeconds,
        ),
      );
      await _afterAdvance(view, epoch: epoch);
    } on ApiException catch (error) {
      _expectPlaying = false;
      _fail("Couldn't load the next song. ${error.message}");
    } finally {
      _completing = false;
    }
  }

  /// Expired signed URLs and transient network failures are fixed by asking
  /// the server for a fresh source and reloading at the same position.
  Future<void> _recover(AudioBackendError error) async {
    final id = state.sessionId;
    if (id == null || _disposed) return;
    if (error.failure == AudioFailure.blocked) {
      // Nothing is wrong with the source; wait for the user to press play.
      _expectPlaying = false;
      await _audio.pause();
      _emit(state.copyWith(playing: false, status: PlayerStatus.ready));
      _syncMedia();
      _notice(_failureMessage(error.failure));
      return;
    }
    if (state.currentSeokey != _recoverySeokey) {
      _recoverySeokey = state.currentSeokey;
      _recoveryAttempts = 0;
    }
    _lastFailure = error.failure;
    final wasPlaying = _expectPlaying || _resumeAfterRecovery;
    if (error.failure != AudioFailure.unsupportedFormat &&
        _recoveryAttempts < _maxRecoveryAttempts) {
      _recoveryAttempts++;
      final epoch = _epoch;
      try {
        final view = await _playback.refresh(id);
        _resumeAfterRecovery = false;
        await _apply(view, epoch: epoch, autoplay: wasPlaying, reload: true);
        return;
      } on ApiException catch (apiError) {
        if (!apiError.isOffline) {
          _fail(apiError.message);
          return;
        }
        // Offline: wait for connectivity (see onConnectivityRestored).
      }
    }
    _resumeAfterRecovery = wasPlaying;
    _expectPlaying = false;
    _loaded = false;
    _fail(_failureMessage(error.failure));
    await _sendInfo(
      () => _playback.event(
        PlaybackEventRequest(
          sessionId: id,
          event: PlaybackEventType.error,
          positionSeconds: _seconds(position),
          errorCode: error.failure.code,
        ),
      ),
    );
  }

  String _failureMessage(AudioFailure failure) => switch (failure) {
    AudioFailure.expired =>
      "The stream link expired and couldn't be renewed. Tap play to retry.",
    AudioFailure.network =>
      'Playback stopped because of a network problem. Tap play to retry.',
    AudioFailure.unsupportedFormat =>
      _isWeb && state.source?.format == StreamFormat.hls
          ? "This browser can't play HLS streams. Try Safari, or the mobile app."
          : "This audio format isn't supported on this device.",
    AudioFailure.blocked =>
      'Your browser blocked autoplay. Press play to start.',
    AudioFailure.unknown => "This song couldn't be played.",
  };

  /// Called when the network comes back.
  Future<void> onConnectivityRestored() async {
    if (state.status == PlayerStatus.error &&
        _lastFailure == AudioFailure.network &&
        state.sessionId != null) {
      _recoveryAttempts = 0;
      await _serial(() => _reloadCurrent(autoplay: _resumeAfterRecovery));
    }
  }

  // ---------------------------------------------------------------------------
  // Server reporting

  void _reportEvent(PlaybackEventType event, {Duration? position}) {
    final id = state.sessionId;
    if (id == null) return;
    final at = position ?? this.position;
    _serial(
      () => _sendInfo(
        () => _playback.event(
          PlaybackEventRequest(
            sessionId: id,
            event: event,
            positionSeconds: _seconds(at),
            durationSeconds: state.duration?.inSeconds,
          ),
        ),
      ),
    );
  }

  void _syncProgress() {
    if (!_audio.snapshot.playing) return;
    reportProgressNow();
  }

  /// Stores the position on the server (also used when the app goes to the
  /// background).
  void reportProgressNow() {
    final id = state.sessionId;
    if (id == null || !_loaded) return;
    final duration = state.duration?.inSeconds;
    var at = _seconds(position);
    if (duration != null) at = math.min(at, duration);
    _serial(
      () => _sendInfo(
        () => _playback.progress(
          PlaybackProgressRequest(
            sessionId: id,
            positionSeconds: at,
            durationSeconds: duration,
            state: state.playing ? PlaybackState.playing : PlaybackState.paused,
          ),
        ),
      ),
    );
  }

  /// Best-effort call that never blocks the command chain for long.
  Future<void> _sendInfo(Future<Object?> Function() call) async {
    try {
      await call().timeout(_infoTimeout);
    } on Object catch (error) {
      debugPrint('[player] sync failed: $error');
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers

  /// Signs out: stops audio and forgets the session locally.
  Future<void> reset() async {
    _epoch++;
    _expectPlaying = false;
    _loaded = false;
    _loadedSeokey = null;
    _loadedSessionId = null;
    _loadedExpiresAt = null;
    await _audio.stop();
    _positionOverride.add(null);
    _emit(PlayerState(volume: state.volume, speed: state.speed));
    _media.setNowPlaying(null);
    _media.setQueue(const []);
    _syncMedia();
  }

  PlayerStatus _statusFrom(AudioSnapshot snapshot) =>
      switch (snapshot.processing) {
        AudioProcessing.idle || AudioProcessing.ready => PlayerStatus.ready,
        AudioProcessing.loading => PlayerStatus.loading,
        AudioProcessing.buffering => PlayerStatus.buffering,
        AudioProcessing.completed => PlayerStatus.ready,
      };

  void _fail(String message, {bool keepStatus = false}) {
    _emit(
      state.copyWith(
        busy: false,
        errorMessage: message,
        status: keepStatus ? state.status : PlayerStatus.error,
        playing: keepStatus ? state.playing : false,
      ),
    );
    _notice(message);
    _syncMedia();
  }

  void _notice(String message) {
    if (!_notices.isClosed) _notices.add(message);
  }

  void _emit(PlayerState next) {
    if (_disposed || next == _states.value) return;
    _states.add(next);
  }

  int _seconds(Duration d) => d.isNegative ? 0 : math.min(d.inSeconds, 86400);

  void _syncMedia() {
    final s = state;
    _media.setPlaybackState(
      playing: s.playing,
      processing: _loaded ? _audio.snapshot.processing : AudioProcessing.ready,
      position: position,
      bufferedPosition: _loaded ? _audio.bufferedPosition : position,
      speed: s.speed,
      shuffle: s.shuffle,
      repeatMode: s.repeatMode,
      hasNext: s.hasNext,
      hasPrevious: s.hasPrevious,
      errorMessage: s.status == PlayerStatus.error ? s.errorMessage : null,
    );
  }

  void _syncQueueToMedia() {
    final songs = state.queue
        .map(_catalog.knownSong)
        .whereType<Song>()
        .toList(growable: false);
    _media.setQueue(songs);
  }

  Future<T?> _serial<T>(Future<T> Function() task) {
    final completer = Completer<T?>();
    _chain = _chain.then((_) async {
      if (_disposed) {
        completer.complete(null);
        return;
      }
      try {
        completer.complete(await task());
      } on Object catch (error, stack) {
        debugPrint('[player] command failed: $error\n$stack');
        completer.complete(null);
      }
    });
    return completer.future;
  }

  /// Waits for queued commands (tests).
  @visibleForTesting
  Future<void> idle() => _serial(() async {});

  Future<void> dispose() async {
    _disposed = true;
    _progressTimer?.cancel();
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _states.close();
    await _positionOverride.close();
    await _notices.close();
  }
}
