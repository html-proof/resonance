// Test doubles shared by unit, widget and flow tests.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:resonance/core/auth/google_identity.dart';
import 'package:resonance/data/models/requests.dart';
import 'package:resonance/domain/entities/music.dart';
import 'package:resonance/domain/entities/playback.dart';
import 'package:resonance/domain/repositories/repositories.dart';
import 'package:resonance/features/player/application/playback_engine.dart';
import 'package:resonance/features/player/audio/audio_backend.dart';
import 'package:resonance/features/player/audio/media_session.dart';

// -----------------------------------------------------------------------------
// Catalogue fixtures

Song testSong(
  String seokey, {
  String artist = 'artist-a',
  String? album,
  int duration = 180,
}) => Song(
  seokey: seokey,
  title: 'Song ${seokey.toUpperCase()}',
  artistNames: 'Artist ${artist.toUpperCase()}',
  artists: [ArtistRef(seokey: artist, name: 'Artist ${artist.toUpperCase()}')],
  album: album == null ? null : AlbumRef(seokey: album, title: 'Album $album'),
  durationSeconds: duration,
  language: 'English',
);

List<Song> testSongs(int count, {String prefix = 'song'}) => [
  for (var i = 0; i < count; i++) testSong('$prefix-$i'),
];

// -----------------------------------------------------------------------------
// HTTP

class FakeRequest {
  FakeRequest({
    required this.method,
    required this.path,
    required this.query,
    required this.headers,
    required this.body,
    required this.params,
  });

  final String method;

  /// Path below the API base URL, e.g. `/auth/login`.
  final String path;
  final Map<String, String> query;
  final Map<String, dynamic> headers;
  final Object? body;
  final Map<String, String> params;

  Map<String, dynamic> get json =>
      (body as Map?)?.cast<String, dynamic>() ?? const {};

  String? get bearer {
    final value = headers['Authorization'] ?? headers['authorization'];
    return value is String && value.startsWith('Bearer ')
        ? value.substring(7)
        : null;
  }
}

class FakeResponse {
  const FakeResponse(this.status, this.body, {this.headers = const {}});
  final int status;
  final Object? body;
  final Map<String, String> headers;
}

FakeResponse ok(Object? data, {Map<String, Object?>? meta, int status = 200}) =>
    FakeResponse(status, {'success': true, 'data': data, 'meta': ?meta});

FakeResponse apiError(
  int status,
  String code,
  String message, {
  Map<String, Object?>? details,
  Map<String, String> headers = const {},
}) => FakeResponse(status, {
  'success': false,
  'error': {'code': code, 'message': message, 'details': ?details},
}, headers: headers);

typedef FakeHandler = FutureOr<FakeResponse> Function(FakeRequest request);

/// An in-memory HTTP server for Dio. Routes use `:name` path parameters.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter({this.basePath = '/api/v1'});

  final String basePath;
  final _routes = <(String, List<String>, FakeHandler)>[];
  final requests = <FakeRequest>[];

  /// Throws a connection error for every request while true.
  bool offline = false;

  void on(String method, String path, FakeHandler handler) {
    _routes.insert(0, (method, _segments(path), handler));
  }

  int count(String method, String path) => requests
      .where(
        (r) => r.method == method && _match(_segments(path), r.path) != null,
      )
      .length;

  static List<String> _segments(String path) =>
      path.split('/').where((s) => s.isNotEmpty).toList();

  static Map<String, String>? _match(List<String> pattern, String path) {
    final parts = _segments(path);
    if (parts.length != pattern.length) return null;
    final params = <String, String>{};
    for (var i = 0; i < parts.length; i++) {
      final p = pattern[i];
      if (p.startsWith(':')) {
        params[p.substring(1)] = Uri.decodeComponent(parts[i]);
      } else if (p != parts[i]) {
        return null;
      }
    }
    return params;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline (fake)',
      );
    }
    Object? body;
    if (requestStream != null) {
      final bytes = await requestStream.fold<List<int>>(
        <int>[],
        (all, chunk) => all..addAll(chunk),
      );
      if (bytes.isNotEmpty) body = jsonDecode(utf8.decode(bytes));
    }
    var path = options.uri.path;
    if (path.startsWith(basePath)) path = path.substring(basePath.length);

    for (final (method, pattern, handler) in _routes) {
      if (method != options.method) continue;
      final params = _match(pattern, path);
      if (params == null) continue;
      final request = FakeRequest(
        method: options.method,
        path: path,
        query: options.uri.queryParameters,
        headers: options.headers,
        body: body,
        params: params,
      );
      requests.add(request);
      final response = await handler(request);
      return ResponseBody.fromString(
        response.body == null ? '' : jsonEncode(response.body),
        response.status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
          for (final e in response.headers.entries) e.key: [e.value],
        },
      );
    }
    requests.add(
      FakeRequest(
        method: options.method,
        path: path,
        query: options.uri.queryParameters,
        headers: options.headers,
        body: body,
        params: const {},
      ),
    );
    return ResponseBody.fromString(
      jsonEncode({
        'success': false,
        'error': {'code': 'not_found', 'message': 'No fake route for $path'},
      }),
      404,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

// -----------------------------------------------------------------------------
// Audio

/// Mirrors just_audio's observable behaviour closely enough for the engine:
/// `playing` survives loads and completion, and errors arrive on a stream.
class FakeAudioBackend implements AudioBackend {
  final _snapshots = StreamController<AudioSnapshot>.broadcast();
  final _positions = StreamController<Duration>.broadcast();
  final _buffered = StreamController<Duration>.broadcast();
  final _errors = StreamController<AudioBackendError>.broadcast();

  AudioSnapshot _snapshot = const AudioSnapshot();
  Duration _position = Duration.zero;

  final loads = <String>[];
  final loadPositions = <Duration>[];
  final seeks = <Duration>[];

  /// Errors thrown by the next [load] calls, in order.
  final loadErrors = <AudioBackendError>[];

  /// Delays [load] until completed (to test in-flight behaviour).
  Completer<void>? loadGate;

  Duration loadDuration = const Duration(minutes: 3);
  double volume = 1;
  double speed = 1;
  bool disposed = false;

  void _set(AudioSnapshot next) {
    _snapshot = next;
    _snapshots.add(next);
  }

  /// Moves the playhead (as if time passed).
  set position(Duration value) {
    _position = value;
    _positions.add(value);
  }

  /// The source played to the end.
  void complete() => _set(
    AudioSnapshot(
      playing: _snapshot.playing,
      processing: AudioProcessing.completed,
      duration: _snapshot.duration,
    ),
  );

  /// A failure while playing.
  void fail(AudioFailure failure) => _errors.add(AudioBackendError(failure));

  /// The OS paused or resumed playback (call, headphones unplugged).
  void externalPlaying(bool playing) => _set(
    AudioSnapshot(
      playing: playing,
      processing: _snapshot.processing,
      duration: _snapshot.duration,
    ),
  );

  @override
  Stream<AudioSnapshot> get snapshots => _snapshots.stream;
  @override
  AudioSnapshot get snapshot => _snapshot;
  @override
  Stream<Duration> get positionStream => _positions.stream;
  @override
  Stream<Duration> get bufferedStream => _buffered.stream;
  @override
  Duration get position => _position;
  @override
  Duration get bufferedPosition => _position;
  @override
  Stream<AudioBackendError> get errors => _errors.stream;

  @override
  Future<Duration?> load(
    String url, {
    required String mimeType,
    Duration initialPosition = Duration.zero,
  }) async {
    loads.add(url);
    loadPositions.add(initialPosition);
    _set(
      AudioSnapshot(
        playing: _snapshot.playing,
        processing: AudioProcessing.loading,
      ),
    );
    final gate = loadGate;
    if (gate != null) await gate.future;
    if (loadErrors.isNotEmpty) {
      _set(AudioSnapshot(playing: _snapshot.playing));
      throw loadErrors.removeAt(0);
    }
    _position = initialPosition;
    _set(
      AudioSnapshot(
        playing: _snapshot.playing,
        processing: AudioProcessing.ready,
        duration: loadDuration,
      ),
    );
    return loadDuration;
  }

  @override
  Future<void> play() async => _set(
    AudioSnapshot(
      playing: true,
      processing: _snapshot.processing == AudioProcessing.completed
          ? AudioProcessing.ready
          : _snapshot.processing,
      duration: _snapshot.duration,
    ),
  );

  @override
  Future<void> pause() async => _set(
    AudioSnapshot(
      processing: _snapshot.processing,
      duration: _snapshot.duration,
    ),
  );

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    _position = position;
    if (_snapshot.processing == AudioProcessing.completed) {
      _set(
        AudioSnapshot(
          playing: _snapshot.playing,
          processing: AudioProcessing.ready,
          duration: _snapshot.duration,
        ),
      );
    }
  }

  @override
  Future<void> stop() async => _set(const AudioSnapshot());

  @override
  Future<void> setVolume(double volume) async => this.volume = volume;

  @override
  Future<void> setSpeed(double speed) async => this.speed = speed;

  @override
  Future<void> dispose() async {
    disposed = true;
    await _snapshots.close();
    await _positions.close();
    await _buffered.close();
    await _errors.close();
  }
}

class RecordingMediaSession implements MediaSessionBridge {
  RemoteCommandHandler? handler;
  Song? nowPlaying;
  bool playing = false;
  List<Song> queue = const [];

  @override
  void attach(RemoteCommandHandler handler) => this.handler = handler;

  @override
  void setNowPlaying(
    Song? song, {
    Duration? duration,
    bool showArtwork = true,
  }) => nowPlaying = song;

  @override
  void setPlaybackState({
    required bool playing,
    required AudioProcessing processing,
    required Duration position,
    required Duration bufferedPosition,
    required double speed,
    required bool shuffle,
    required RepeatMode repeatMode,
    required bool hasNext,
    required bool hasPrevious,
    String? errorMessage,
  }) => this.playing = playing;

  @override
  void setQueue(List<Song> songs) => queue = songs;
}

class FakePlaybackPreferences implements PlaybackPreferences {
  @override
  Quality preferredQuality = Quality.auto;
  @override
  bool autoplayEnabled = false;
  @override
  bool showArtworkInNotification = true;
  @override
  double volume = 1;
  @override
  double speed = 1;

  @override
  Future<void> saveVolume(double volume) async => this.volume = volume;
  @override
  Future<void> saveSpeed(double speed) async => this.speed = speed;
}

// -----------------------------------------------------------------------------
// Repositories

/// Catalogue with only the calls the player needs.
class FakeCatalog implements CatalogRepository {
  final songs = <String, Song>{};

  @override
  Song? knownSong(String seokey) => songs[seokey];

  @override
  void rememberSongs(Iterable<Song> list) {
    for (final s in list) {
      songs[s.seokey] = s;
    }
  }

  @override
  Future<SongDetail> song(String seokey) async => SongDetail(
    song: songs[seokey] ?? testSong(seokey),
    playback: const PlaybackAvailability(available: true),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('FakeCatalog: ${invocation.memberName}');
}

class _Session {
  _Session(
    this.id,
    this.queue,
    this.index,
    this.shuffle,
    this.repeat,
    this.quality,
  );
  final String id;
  List<String> queue;
  int index;
  bool shuffle;
  RepeatMode repeat;
  Quality quality;
  int progress = 0;
  PlaybackState state = PlaybackState.paused;
}

/// A playback session server with the backend's queue semantics.
class FakePlaybackServer implements PlaybackRepository {
  FakePlaybackServer(this.catalog);

  final FakeCatalog catalog;
  final _sessions = <String, _Session>{};
  final calls = <String>[];
  final events = <PlaybackEventRequest>[];
  final updates = <UpdatePlaybackSessionRequest>[];
  final progressReports = <PlaybackProgressRequest>[];
  final ended = <String>[];

  /// Songs the server reports as not playable.
  final unavailable = <String>{};

  /// Thrown by the next mutating call (update / start), once.
  Object? failNext;

  /// Delays [start] until completed.
  Completer<void>? startGate;

  /// Returned by [latest].
  PlaybackSessionView? latestView;

  int _ids = 0;
  int _signatures = 0;
  final DateTime now = DateTime.utc(2026, 1, 1, 12);

  String urlFor(String seokey, int signature) =>
      'https://media.test/$seokey.mp3?sig=$signature';

  // ignore: library_private_types_in_public_api
  _Session session(String id) => _sessions[id]!;

  PlaybackSessionView _view(_Session s, {bool ended = false}) {
    final seokey = s.queue[s.index];
    final available = !unavailable.contains(seokey);
    final upNext = s.queue.sublist(_min(s.index + 1, s.queue.length));
    return PlaybackSessionView(
      session: PlaybackSessionDto(
        id: s.id,
        songSeokey: seokey,
        state: s.state,
        progressSeconds: s.progress,
        quality: s.quality,
        queue: List.unmodifiable(s.queue),
        queueIndex: s.index,
        upNext: upNext.take(20).toList(),
        upNextTotal: upNext.length,
        shuffle: s.shuffle,
        repeatMode: s.repeat,
        startedAt: now,
        updatedAt: now,
      ),
      currentSong: catalog.songs[seokey],
      playback: PlaybackResolution(
        availability: PlaybackAvailability(
          available: available,
          reason: available ? null : 'not_licensed',
          message: available ? null : 'Not licensed in your region.',
          qualities: available
              ? const [Quality.low, Quality.high]
              : const <Quality>[],
        ),
        source: available
            ? PlaybackSource(
                url: urlFor(seokey, ++_signatures),
                format: StreamFormat.progressive,
                mimeType: 'audio/mpeg',
                quality: s.quality == Quality.auto ? Quality.high : s.quality,
                expiresAt: now.add(const Duration(minutes: 10)),
                provider: 'test',
              )
            : null,
      ),
      queueEnded: ended,
    );
  }

  void _maybeFail() {
    final error = failNext;
    if (error != null) {
      failNext = null;
      throw error;
    }
  }

  @override
  Future<PlaybackSessionView> start(CreatePlaybackSessionRequest r) async {
    calls.add('start');
    final gate = startGate;
    if (gate != null) await gate.future;
    _maybeFail();
    final s = _Session(
      'session-${++_ids}',
      [...?r.queue],
      r.queueIndex ?? 0,
      r.shuffle,
      r.repeatMode,
      r.quality ?? Quality.auto,
    );
    _sessions[s.id] = s;
    return _view(s);
  }

  @override
  Future<PlaybackSessionView?> latest() async {
    calls.add('latest');
    final view = latestView;
    if (view != null) {
      _sessions[view.session.id] = _Session(
        view.session.id,
        [...view.session.queue],
        view.session.queueIndex ?? 0,
        view.session.shuffle,
        view.session.repeatMode,
        view.session.quality,
      )..progress = view.session.progressSeconds;
    }
    return view;
  }

  @override
  Future<PlaybackSessionView> refresh(String sessionId) async {
    calls.add('refresh');
    return _view(session(sessionId));
  }

  @override
  Future<PlaybackSessionView> update(
    String sessionId,
    UpdatePlaybackSessionRequest r,
  ) async {
    calls.add('update');
    updates.add(r);
    _maybeFail();
    final s = session(sessionId);
    if (r.queue != null) s.queue = [...r.queue!];
    if (r.queueIndex != null) s.index = r.queueIndex!;
    if (r.shuffle != null) s.shuffle = r.shuffle!;
    if (r.repeatMode != null) s.repeat = r.repeatMode!;
    if (r.quality != null) s.quality = r.quality!;
    if (r.progressSeconds != null) s.progress = r.progressSeconds!;
    if (r.action == QueueAction.previous) {
      s.index = s.index > 0
          ? s.index - 1
          : (s.repeat == RepeatMode.all ? s.queue.length - 1 : 0);
      s.progress = 0;
    } else if (r.action == QueueAction.next) {
      return _advance(s);
    }
    return _view(s);
  }

  PlaybackSessionView _advance(_Session s, {bool completed = false}) {
    s.progress = 0;
    if (completed && s.repeat == RepeatMode.one) return _view(s);
    if (s.index + 1 < s.queue.length) {
      s.index++;
      return _view(s);
    }
    if (s.repeat == RepeatMode.all) {
      s.index = 0;
      return _view(s);
    }
    s.state = PlaybackState.completed;
    return _view(s, ended: true);
  }

  @override
  Future<void> end(String sessionId) async {
    calls.add('end');
    ended.add(sessionId);
    _sessions.remove(sessionId);
  }

  @override
  Future<PlaybackSessionView> event(PlaybackEventRequest r) async {
    calls.add('event:${r.event.name}');
    events.add(r);
    final s = session(r.sessionId);
    switch (r.event) {
      case PlaybackEventType.complete:
        return _advance(s, completed: true);
      case PlaybackEventType.skip:
        return _advance(s);
      case PlaybackEventType.play || PlaybackEventType.resume:
        s.state = PlaybackState.playing;
      case PlaybackEventType.pause || PlaybackEventType.stop:
        s.state = PlaybackState.paused;
      case PlaybackEventType.seek || PlaybackEventType.error:
        break;
    }
    s.progress = r.positionSeconds;
    return _view(s);
  }

  @override
  Future<void> progress(PlaybackProgressRequest r) async {
    calls.add('progress');
    progressReports.add(r);
  }

  List<String> eventNames() => [for (final e in events) e.event.name];
}

int _min(int a, int b) => a < b ? a : b;

/// Google sign-in without Firebase: "signs in" as [uid] and returns a token
/// the fake backend understands (`fake-google:<uid>`).
class FakeGoogleIdentity implements GoogleIdentity {
  FakeGoogleIdentity({this.uid = defaultUid});

  static const defaultUid = 'google-uid-1';
  static const _prefix = 'fake-google:';

  /// The Google account the next sign-in picks.
  String uid;

  /// The user closes the account picker.
  bool cancel = false;

  /// The next sign-in fails with this.
  Object? failure;

  bool signedIn = false;
  int signIns = 0;
  int reauthentications = 0;
  int signOuts = 0;

  static String tokenFor(String uid) => '$_prefix$uid';

  static String? uidOf(String? token) =>
      (token != null && token.startsWith(_prefix))
      ? token.substring(_prefix.length)
      : null;

  @override
  bool get isAvailable => true;

  Future<String?> _pick() async {
    if (failure case final error?) {
      failure = null;
      throw error;
    }
    if (cancel) return null;
    signedIn = true;
    return tokenFor(uid);
  }

  @override
  Future<String?> signIn() {
    signIns++;
    return _pick();
  }

  @override
  Future<String?> reauthenticate() {
    reauthentications++;
    return _pick();
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    signedIn = false;
  }
}
