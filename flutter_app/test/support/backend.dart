// An in-memory Resonance API for repository, controller and app-flow
// tests. Responses use the backend's envelope and field names (produced by
// the same entity serializers the app parses with).

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:resonance/core/config/app_config.dart';
import 'package:resonance/core/network/token_store.dart';
import 'package:resonance/core/providers.dart';
import 'package:resonance/core/storage/local_cache.dart';
import 'package:resonance/core/storage/preferences.dart';
import 'package:resonance/data/models/requests.dart';
import 'package:resonance/domain/entities/library.dart';
import 'package:resonance/domain/entities/music.dart';
import 'package:resonance/domain/entities/personalization.dart';
import 'package:resonance/domain/entities/playback.dart';
import 'package:resonance/features/discovery/discovery_models.dart';
import 'package:resonance/features/player/application/player_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

class FakeBackend {
  FakeBackend() {
    catalog.rememberSongs(songs);
    _routes();
  }

  final http = FakeHttpAdapter();
  final catalog = FakeCatalog();
  late final playback = FakePlaybackServer(catalog);

  final songs = [
    testSong('tum-hi-ho', artist: 'arijit-singh', album: 'aashiqui-2'),
    testSong('kesariya', artist: 'arijit-singh', album: 'brahmastra'),
    testSong('blinding-lights', artist: 'the-weeknd'),
    testSong('levitating', artist: 'dua-lipa'),
    testSong('shape-of-you', artist: 'ed-sheeran'),
    testSong('perfect', artist: 'ed-sheeran'),
  ];

  /// Firebase UID the account is bound to; `null` when no account exists
  /// (the next Google sign-in creates one).
  String? accountUid = FakeGoogleIdentity.defaultUid;
  User user = User(
    id: 'user-1',
    email: 'listener@example.com',
    username: 'listener',
    onboardingCompleted: true,
    createdAt: DateTime.utc(2025, 6, 1),
  );
  UserSettings settings = const UserSettings();
  MusicPreferences preferences = const MusicPreferences(
    languages: ['Hindi'],
    onboardingCompleted: true,
  );

  /// Songs marked "Not interested".
  final dislikes = <String>{};
  int accountsCreated = 0;

  /// Deletes the account so the next sign-in creates a new one.
  void forgetAccount() => accountUid = null;

  final favorites = <FavoriteEntry>[];
  final playlists = <String, PlaylistDetail>{};

  /// Forces the next call of `METHOD /path` (exact path) to fail.
  final failures = <String, FakeResponse>{};

  String? accessToken;
  String? refreshToken;
  int _tokenCounter = 0;
  int _playlistCounter = 0;
  final DateTime now = DateTime.utc(2026, 2, 1, 10);

  Map<String, Object?> _tokens() {
    _tokenCounter++;
    accessToken = 'access-$_tokenCounter';
    refreshToken = 'refresh-$_tokenCounter';
    return {
      'access_token': accessToken,
      'token_type': 'Bearer',
      'expires_in': 900,
      'refresh_token': refreshToken,
      'refresh_expires_in': 2592000,
      'device_id': 'device-1',
    };
  }

  FakeHandler _auth(FakeHandler handler) => (req) {
    final forced = failures.remove('${req.method} ${req.path}');
    if (forced != null) return forced;
    if (req.bearer == null || req.bearer != accessToken) {
      return apiError(401, 'unauthorized', 'Missing or invalid access token');
    }
    return handler(req);
  };

  static const _noContent = FakeResponse(204, null);

  Map<String, Object?> _pageMeta(int total, {int perPage = 50}) => {
    'page': 1,
    'per_page': perPage,
    'total': total,
    'total_pages': total == 0 ? 1 : (total / perPage).ceil(),
  };

  Song _song(String seokey) =>
      catalog.songs[seokey] ?? (throw StateError('unknown song $seokey'));

  PlaylistDetail _touch(PlaylistDetail p) =>
      p.copyWith(trackCount: p.tracks.length, updatedAt: now);

  void _routes() {
    // Auth ------------------------------------------------------------------
    http
      ..on('POST', '/auth/google', (req) {
        final uid = FakeGoogleIdentity.uidOf(req.json['id_token'] as String?);
        if (uid == null) {
          return apiError(401, 'unauthorized', 'Invalid Google sign-in token');
        }
        final isNew = uid != accountUid;
        if (isNew) {
          // A new Firebase UID is a new account, keyed by the UID.
          accountsCreated++;
          accountUid = uid;
          user = User(
            id: 'user-$uid',
            email: '$uid@gmail.com',
            username: uid,
            createdAt: now,
          );
          preferences = const MusicPreferences();
          favorites.clear();
          playlists.clear();
          dislikes.clear();
        }
        return ok({'user': user.toJson(), 'is_new_user': isNew, ..._tokens()});
      })
      ..on('POST', '/auth/refresh', (req) {
        if (req.json['refresh_token'] != refreshToken) {
          return apiError(401, 'unauthorized', 'Refresh token reused');
        }
        return ok(_tokens());
      })
      ..on('POST', '/auth/logout', (_) {
        accessToken = null;
        refreshToken = null;
        return _noContent;
      })
      ..on('GET', '/auth/me', _auth((_) => ok(user.toJson())))
      ..on(
        'GET',
        '/users/me/devices',
        _auth(
          (_) => ok([
            Device(
              id: 'device-1',
              deviceName: 'Resonance for Android',
              platform: 'android',
              createdAt: now,
              lastSeenAt: now,
              current: true,
            ).toJson(),
          ]),
        ),
      )
      ..on(
        'DELETE',
        '/users/me',
        _auth((req) {
          final uid = FakeGoogleIdentity.uidOf(req.json['id_token'] as String?);
          if (uid == null) {
            return apiError(
              401,
              'unauthorized',
              'Invalid Google sign-in token',
            );
          }
          if (uid != accountUid) {
            return apiError(403, 'forbidden', 'Sign in with this account');
          }
          accountUid = null;
          accessToken = null;
          refreshToken = null;
          favorites.clear();
          playlists.clear();
          return _noContent;
        }),
      )
      ..on(
        'GET',
        '/users/me/preferences',
        _auth((_) => ok(preferences.toJson())),
      )
      ..on(
        'PUT',
        '/users/me/preferences',
        _auth((req) {
          final j = req.json;
          final complete = j['complete_onboarding'] == true;
          preferences = preferences.copyWith(
            languages:
                (j['languages'] as List?)?.cast<String>() ??
                preferences.languages,
            genres:
                (j['genres'] as List?)?.cast<String>() ?? preferences.genres,
            favoriteArtists: {
              ...((j['artist_seokeys'] as List?)?.cast<String>() ?? []),
              ...preferences.favoriteArtists,
            }.toList(),
            onboardingCompleted: preferences.onboardingCompleted || complete,
          );
          if (complete) user = user.copyWith(onboardingCompleted: true);
          return ok(preferences.toJson());
        }),
      )
      ..on('GET', '/users/me/settings', _auth((_) => ok(settings.toJson())))
      ..on(
        'PUT',
        '/users/me/settings',
        _auth((req) {
          settings = UserSettings.fromJson(req.json);
          return ok(settings.toJson());
        }),
      );

    // Discovery (the server's catalogue) -----------------------------------
    http.on(
      'GET',
      '/discovery/languages',
      _auth((_) => ok([for (final l in discoveryLanguages) l.toJson()])),
    );

    // Onboarding and recommendations ------------------------------------------
    http
      ..on(
        'GET',
        '/onboarding/languages',
        (_) => ok([for (final l in onboardingLanguages) l.toJson()]),
      )
      ..on(
        'GET',
        '/onboarding/genres',
        (_) => ok([for (final g in onboardingGenres) g.toJson()]),
      )
      ..on(
        'GET',
        '/onboarding/artists',
        _auth((req) {
          final q = (req.query['q'] ?? '').toLowerCase();
          final page = int.tryParse(req.query['page'] ?? '') ?? 1;
          final matches = onboardingArtists
              .where((a) => q.isEmpty || a.name.toLowerCase().contains(q))
              .toList();
          const perPage = 4;
          final start = (page - 1) * perPage;
          return ok(
            OnboardingArtistPage(
              artists: matches.skip(start).take(perPage).toList(),
              page: page,
              hasMore: matches.length > start + perPage,
            ).toJson(),
          );
        }),
      )
      ..on(
        'GET',
        '/recommendations/home',
        _auth((req) => ok(personalHome().toJson())),
      )
      ..on(
        'POST',
        '/recommendations/feedback',
        _auth((req) {
          final seokey = req.json['song_seokey'] as String;
          if (req.json['action'] == 'dislike') {
            dislikes.add(seokey);
          } else {
            dislikes.remove(seokey);
          }
          return _noContent;
        }),
      )
      ..on(
        'GET',
        '/recommendations/profile',
        _auth((_) => ok(const TasteProfile().toJson())),
      )
      ..on('DELETE', '/recommendations/profile', _auth((_) => _noContent));

    // Catalogue -------------------------------------------------------------
    http
      ..on(
        'GET',
        '/music/home',
        _auth(
          (req) => ok(
            HomeFeed(
              language: req.query['language'] ?? 'English',
              trending: songs,
            ).toJson(),
          ),
        ),
      )
      ..on(
        'GET',
        '/music/recommendations',
        _auth((_) => ok(const Recommendations().toJson())),
      )
      ..on(
        'GET',
        '/music/search',
        _auth((req) {
          final q = (req.query['q'] ?? '').toLowerCase();
          final limit = int.tryParse(req.query['limit'] ?? '') ?? 20;
          final matches = songs
              .where(
                (s) =>
                    s.title.toLowerCase().contains(q) ||
                    s.artistLine.toLowerCase().contains(q),
              )
              .take(limit)
              .toList();
          return ok(
            SearchResults(query: req.query['q'] ?? '', songs: matches).toJson(),
          );
        }),
      )
      ..on(
        'GET',
        '/music/songs/:seokey',
        _auth(
          (req) => ok(
            SongDetail(
              song: _song(req.params['seokey']!),
              playback: const PlaybackAvailability(
                available: true,
                qualities: [Quality.low, Quality.high],
              ),
            ).toJson(),
          ),
        ),
      );

    // Library -----------------------------------------------------------------
    http
      ..on(
        'GET',
        '/library/favorites',
        _auth(
          (_) => ok([
            for (final f in favorites) f.toJson(),
          ], meta: _pageMeta(favorites.length)),
        ),
      )
      ..on(
        'POST',
        '/library/favorites',
        _auth((req) {
          final seokey = req.json['song_seokey'] as String;
          final created = !favorites.any((f) => f.songSeokey == seokey);
          if (created) {
            favorites.insert(
              0,
              FavoriteEntry(
                songSeokey: seokey,
                addedAt: now,
                song: _song(seokey),
              ),
            );
          }
          return ok(
            AddFavoriteResponse(songSeokey: seokey, created: created).toJson(),
            status: created ? 201 : 200,
          );
        }),
      )
      ..on(
        'DELETE',
        '/library/favorites/:seokey',
        _auth((req) {
          favorites.removeWhere((f) => f.songSeokey == req.params['seokey']);
          return _noContent;
        }),
      )
      ..on(
        'GET',
        '/library/recently-played',
        _auth((_) => ok(const <Object>[])),
      )
      ..on(
        'GET',
        '/library/artists',
        _auth((_) => ok(const <Object>[], meta: _pageMeta(0))),
      )
      ..on(
        'GET',
        '/library/history',
        _auth((_) => ok(const <Object>[], meta: _pageMeta(0, perPage: 30))),
      );

    // Playlists -------------------------------------------------------------
    http
      ..on(
        'GET',
        '/playlists',
        _auth((_) {
          final list = playlists.values.map((p) => p.summary.toJson()).toList();
          return ok(list, meta: _pageMeta(list.length));
        }),
      )
      ..on(
        'POST',
        '/playlists',
        _auth((req) {
          final body = req.json;
          final name = (body['name'] as String? ?? '').trim();
          if (name.isEmpty) {
            return apiError(
              422,
              'validation_error',
              'Invalid input',
              details: {'name': 'must be 1-100 characters'},
            );
          }
          final id =
              '00000000-0000-4000-8000-${(++_playlistCounter).toString().padLeft(12, '0')}';
          final detail = PlaylistDetail(
            id: id,
            name: name,
            description: body['description'] as String?,
            isPublic: body['is_public'] as bool? ?? false,
            owner: PlaylistOwner(id: user.id, username: user.username),
            isOwner: true,
            createdAt: now,
            updatedAt: now,
          );
          playlists[id] = detail;
          return ok(detail.summary.toJson(), status: 201);
        }),
      )
      ..on(
        'GET',
        '/playlists/:id',
        _auth((req) {
          final p = playlists[req.params['id']];
          if (p == null) {
            return apiError(404, 'not_found', 'Playlist not found');
          }
          return ok(p.toJson(), meta: _pageMeta(p.tracks.length, perPage: 100));
        }),
      )
      ..on(
        'PATCH',
        '/playlists/:id',
        _auth((req) {
          final p = playlists[req.params['id']]!;
          final body = req.json;
          final next = p.copyWith(
            name: body['name'] as String? ?? p.name,
            description: body.containsKey('description')
                ? body['description'] as String?
                : p.description,
            isPublic: body['is_public'] as bool? ?? p.isPublic,
            updatedAt: now,
          );
          playlists[p.id] = next;
          return ok(next.summary.toJson());
        }),
      )
      ..on(
        'DELETE',
        '/playlists/:id',
        _auth((req) {
          playlists.remove(req.params['id']);
          return _noContent;
        }),
      )
      ..on(
        'POST',
        '/playlists/:id/tracks',
        _auth((req) {
          final p = playlists[req.params['id']]!;
          final keys = (req.json['song_seokeys'] as List).cast<String>();
          if (keys.isEmpty || keys.length > 50) {
            return apiError(
              422,
              'validation_error',
              'Invalid input',
              details: {'song_seokeys': 'must contain 1-50 seokeys'},
            );
          }
          final existing = {for (final t in p.tracks) t.songSeokey};
          final added = <String>[];
          final skipped = <String>[];
          final tracks = [...p.tracks];
          for (final k in keys) {
            if (existing.add(k)) {
              added.add(k);
              tracks.add(
                PlaylistTrack(
                  position: tracks.length,
                  songSeokey: k,
                  addedAt: now,
                  song: catalog.songs[k],
                ),
              );
            } else {
              skipped.add(k);
            }
          }
          final next = _touch(p.copyWith(tracks: tracks));
          playlists[p.id] = next;
          return ok(
            AddTracksResponse(
              added: added,
              skippedDuplicates: skipped,
              trackCount: next.trackCount,
            ).toJson(),
          );
        }),
      )
      ..on(
        'DELETE',
        '/playlists/:id/tracks/:seokey',
        _auth((req) {
          final p = playlists[req.params['id']]!;
          final remaining = [
            for (final t in p.tracks)
              if (t.songSeokey != req.params['seokey']) t,
          ];
          playlists[p.id] = _touch(
            p.copyWith(
              tracks: [
                for (var i = 0; i < remaining.length; i++)
                  remaining[i].copyWith(position: i),
              ],
            ),
          );
          return _noContent;
        }),
      )
      ..on(
        'PUT',
        '/playlists/:id/tracks/reorder',
        _auth((req) {
          final p = playlists[req.params['id']]!;
          final from = req.json['from_position'] as int;
          final to = req.json['to_position'] as int;
          final tracks = [...p.tracks];
          tracks.insert(to, tracks.removeAt(from));
          playlists[p.id] = _touch(
            p.copyWith(
              tracks: [
                for (var i = 0; i < tracks.length; i++)
                  tracks[i].copyWith(position: i),
              ],
            ),
          );
          return ok([for (final t in tracks) t.songSeokey]);
        }),
      );

    // Playback ----------------------------------------------------------------
    http
      ..on(
        'POST',
        '/playback/sessions',
        _auth((req) async {
          final j = req.json;
          final view = await playback.start(
            CreatePlaybackSessionRequest(
              songSeokey: j['song_seokey'] as String,
              queue: (j['queue'] as List?)?.cast<String>(),
              queueIndex: j['queue_index'] as int?,
              quality: j['quality'] == null
                  ? null
                  : Quality.fromWire(j['quality'] as String),
              shuffle: j['shuffle'] as bool? ?? false,
              repeatMode: RepeatMode.values.byName(
                j['repeat_mode'] as String? ?? 'off',
              ),
            ),
          );
          return ok(view.toJson(), status: 201);
        }),
      )
      ..on(
        'GET',
        '/playback/sessions/:id',
        _auth(
          (req) async =>
              ok((await playback.refresh(req.params['id']!)).toJson()),
        ),
      )
      ..on(
        'GET',
        '/playback/sessions/latest',
        _auth((_) => apiError(404, 'not_found', 'No playback session')),
      )
      ..on(
        'PATCH',
        '/playback/sessions/:id',
        _auth((req) async {
          final j = req.json;
          final view = await playback.update(
            req.params['id']!,
            UpdatePlaybackSessionRequest(
              progressSeconds: j['progress_seconds'] as int?,
              quality: j['quality'] == null
                  ? null
                  : Quality.fromWire(j['quality'] as String),
              shuffle: j['shuffle'] as bool?,
              repeatMode: j['repeat_mode'] == null
                  ? null
                  : RepeatMode.values.byName(j['repeat_mode'] as String),
              queue: (j['queue'] as List?)?.cast<String>(),
              queueIndex: j['queue_index'] as int?,
              action: j['action'] == null
                  ? null
                  : QueueAction.values.byName(j['action'] as String),
            ),
          );
          return ok(view.toJson());
        }),
      )
      ..on(
        'DELETE',
        '/playback/sessions/:id',
        _auth((req) async {
          await playback.end(req.params['id']!);
          return _noContent;
        }),
      )
      ..on(
        'POST',
        '/playback/events',
        _auth((req) async {
          final j = req.json;
          final view = await playback.event(
            PlaybackEventRequest(
              sessionId: j['session_id'] as String,
              event: PlaybackEventType.values.byName(j['event'] as String),
              positionSeconds: j['position_seconds'] as int,
              durationSeconds: j['duration_seconds'] as int?,
              errorCode: j['error_code'] as String?,
            ),
          );
          return ok(view.toJson());
        }),
      )
      ..on(
        'POST',
        '/playback/progress',
        _auth((req) {
          final j = req.json;
          return ok({
            'session_id': j['session_id'],
            'progress_seconds': j['position_seconds'],
            'state': j['state'] ?? 'paused',
            'updated_at': now.toIso8601String(),
          });
        }),
      );
  }

  final onboardingLanguages = const [
    LanguageOption(
      name: 'Hindi',
      nativeName: 'हिन्दी',
      glyph: 'ह',
      color: '#FF6B6B',
    ),
    LanguageOption(
      name: 'Tamil',
      nativeName: 'தமிழ்',
      glyph: 'த',
      color: '#2EC4B6',
    ),
    LanguageOption(
      name: 'English',
      nativeName: 'English',
      glyph: 'E',
      color: '#7C5CFF',
    ),
  ];

  /// `GET /discovery/languages`: what the server's catalogue offers. Tests
  /// may replace it to simulate a language added on the server.
  List<DiscoveryLanguage> discoveryLanguages = const [
    DiscoveryLanguage(
      id: 'English',
      slug: 'english',
      name: 'English',
      availableTracks: 40,
      availableArtists: 12,
    ),
    DiscoveryLanguage(
      id: 'Hindi',
      slug: 'hindi',
      name: 'Hindi',
      nativeName: 'हिन्दी',
      availableTracks: 60,
      availableArtists: 20,
    ),
    DiscoveryLanguage(
      id: 'Tamil',
      slug: 'tamil',
      name: 'Tamil',
      nativeName: 'தமிழ்',
      availableTracks: 25,
      availableArtists: 9,
    ),
  ];

  final onboardingGenres = const [
    GenreOption(id: 'romantic', label: 'Romantic', color: '#FF5C8A'),
    GenreOption(id: 'pop', label: 'Pop', color: '#FFB703'),
    GenreOption(id: 'lofi', label: 'Lo-fi', color: '#8ECAE6'),
  ];

  final onboardingArtists = const [
    OnboardingArtist(seokey: 'arijit-singh', name: 'Arijit Singh'),
    OnboardingArtist(seokey: 'shreya-ghoshal', name: 'Shreya Ghoshal'),
    OnboardingArtist(seokey: 'pritam', name: 'Pritam'),
    OnboardingArtist(seokey: 'anirudh', name: 'Anirudh Ravichander'),
    OnboardingArtist(seokey: 'ed-sheeran', name: 'Ed Sheeran'),
    OnboardingArtist(seokey: 'dua-lipa', name: 'Dua Lipa'),
  ];

  /// A home in the backend's shape, without "Not interested" songs.
  PersonalHome personalHome() {
    final picks = [
      for (final song in songs)
        if (!dislikes.contains(song.seokey)) song,
    ];
    final liked = preferences.favoriteArtists;
    return PersonalHome(
      generatedAt: now,
      daypart: Daypart.morning,
      languages: preferences.languages,
      coldStart: liked.isEmpty,
      sections: [
        HomeSection(
          id: 'made-for-you',
          kind: SectionKind.songs,
          title: 'Made for you',
          songs: [
            for (final song in picks.take(4))
              RecommendedSong(
                song: song,
                reason: 'Because you like ${song.artistLine}',
                score: 1,
              ),
          ],
        ),
        if (liked.isNotEmpty)
          HomeSection(
            id: 'favorite-artists',
            kind: SectionKind.artists,
            title: 'Your favourite artists',
            artists: [
              for (final seokey in liked)
                RecommendedArtist(
                  seokey: seokey,
                  name: seokey,
                  reason: 'You follow them',
                ),
            ],
          ),
        HomeSection(
          id: 'daily-mixes',
          kind: SectionKind.mixes,
          title: 'Daily mixes',
          mixes: [
            Mix(
              id: 'daily-mix-1',
              title: 'Daily Mix 1',
              subtitle: 'Arijit Singh and more',
              songs: picks.take(3).toList(),
            ),
          ],
        ),
      ],
    );
  }

  /// Provider overrides that route the whole app through this backend.
  Future<List<Override>> overrides({
    FakeAudioBackend? audio,
    TokenStore? tokens,
    LocalCache? cache,
    FakeGoogleIdentity? google,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPreferences(await SharedPreferences.getInstance());
    return [
      appConfigProvider.overrideWithValue(
        const AppConfig(
          apiBaseUrl: 'http://api.test/api/v1',
          platform: ClientPlatform.android,
        ),
      ),
      httpAdapterProvider.overrideWithValue(http),
      tokenStoreProvider.overrideWithValue(tokens ?? MemoryTokenStore()),
      localCacheProvider.overrideWithValue(cache ?? MemoryLocalCache()),
      preferencesProvider.overrideWithValue(prefs),
      audioBackendProvider.overrideWithValue(audio ?? FakeAudioBackend()),
      googleIdentityProvider.overrideWithValue(google ?? FakeGoogleIdentity()),
      // No real connectivity plugin in tests: always online.
      connectivityProvider.overrideWith(
        (ref) => Stream.value(const [ConnectivityResult.wifi]),
      ),
    ];
  }
}
