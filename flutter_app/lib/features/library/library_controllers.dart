import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models/requests.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/music.dart';
import '../auth/auth_controller.dart';

bool _signedIn(Ref ref) =>
    ref.watch(authControllerProvider.select((s) => s.isSignedIn));

// -----------------------------------------------------------------------------
// Favourites

/// Favourite songs, newest first. The set of seokeys drives the heart icon
/// everywhere a song appears.
class FavoritesController extends AsyncNotifier<List<FavoriteEntry>> {
  @override
  Future<List<FavoriteEntry>> build() async {
    if (!_signedIn(ref)) return const [];
    return ref.read(libraryRepositoryProvider).allFavorites();
  }

  bool isFavorite(String seokey) =>
      state.value?.any((e) => e.songSeokey == seokey) ?? false;

  /// Optimistically toggles [song]; reverts and rethrows on failure.
  Future<bool> toggle(Song song) async {
    final repo = ref.read(libraryRepositoryProvider);
    final current = state.value ?? const <FavoriteEntry>[];
    final wasFavorite = current.any((e) => e.songSeokey == song.seokey);
    state = AsyncData(
      wasFavorite
          ? current.where((e) => e.songSeokey != song.seokey).toList()
          : [
              FavoriteEntry(
                songSeokey: song.seokey,
                addedAt: DateTime.now().toUtc(),
                song: song,
              ),
              ...current,
            ],
    );
    try {
      if (wasFavorite) {
        await repo.removeFavorite(song.seokey);
      } else {
        await repo.addFavorite(song.seokey);
      }
      return !wasFavorite;
    } on Object {
      state = AsyncData(current);
      rethrow;
    }
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesController, List<FavoriteEntry>>(
      FavoritesController.new,
    );

final favoriteKeysProvider = Provider<Set<String>>(
  (ref) => {
    for (final e
        in ref.watch(favoritesProvider).value ?? const <FavoriteEntry>[])
      e.songSeokey,
  },
);

final isFavoriteProvider = Provider.family<bool, String>(
  (ref, seokey) => ref.watch(favoriteKeysProvider).contains(seokey),
);

// -----------------------------------------------------------------------------
// Playlists

class PlaylistsController extends AsyncNotifier<List<Playlist>> {
  @override
  Future<List<Playlist>> build() async {
    if (!_signedIn(ref)) return const [];
    return ref.read(playlistRepositoryProvider).playlists();
  }

  Future<Playlist> create({
    required String name,
    String? description,
    bool isPublic = false,
  }) async {
    final playlist = await ref
        .read(playlistRepositoryProvider)
        .create(
          CreatePlaylistRequest(
            name: name,
            description: description,
            isPublic: isPublic,
          ),
        );
    state = AsyncData([playlist, ...?state.value]);
    return playlist;
  }

  Future<Playlist> edit(String id, UpdatePlaylistRequest request) async {
    final updated = await ref
        .read(playlistRepositoryProvider)
        .update(id, request);
    _replace(updated);
    ref.invalidate(playlistDetailProvider(id));
    return updated;
  }

  /// Optimistic delete with rollback.
  Future<void> delete(String id) async {
    final before = state.value ?? const <Playlist>[];
    state = AsyncData(before.where((p) => p.id != id).toList());
    try {
      await ref.read(playlistRepositoryProvider).delete(id);
    } on Object {
      state = AsyncData(before);
      rethrow;
    }
  }

  Future<AddTracksResponse> addSongs(String id, List<Song> songs) async {
    final result = await ref
        .read(playlistRepositoryProvider)
        .addTracks(id, songs.map((s) => s.seokey).toList());
    final list = state.value;
    if (list != null) {
      state = AsyncData([
        for (final p in list)
          if (p.id == id)
            p.copyWith(
              trackCount: result.trackCount,
              updatedAt: DateTime.now().toUtc(),
            )
          else
            p,
      ]);
    }
    ref.invalidate(playlistDetailProvider(id));
    return result;
  }

  void _replace(Playlist updated) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([for (final p in list) p.id == updated.id ? updated : p]);
  }

  void adjustTrackCount(String id, int delta) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([
      for (final p in list)
        if (p.id == id) p.copyWith(trackCount: p.trackCount + delta) else p,
    ]);
  }
}

final playlistsProvider =
    AsyncNotifierProvider<PlaylistsController, List<Playlist>>(
      PlaylistsController.new,
    );

class PlaylistDetailController extends AsyncNotifier<PlaylistDetail> {
  PlaylistDetailController(this.id);
  final String id;

  @override
  Future<PlaylistDetail> build() =>
      ref.read(playlistRepositoryProvider).detail(id);

  /// Optimistic removal with rollback.
  Future<void> removeTrack(String seokey) async {
    final before = state.value;
    if (before == null) return;
    final remaining = [
      for (final t in before.tracks)
        if (t.songSeokey != seokey) t,
    ];
    state = AsyncData(
      before.copyWith(
        tracks: [
          for (var i = 0; i < remaining.length; i++)
            remaining[i].copyWith(position: i),
        ],
        trackCount: before.trackCount - 1,
      ),
    );
    try {
      await ref.read(playlistRepositoryProvider).removeTrack(id, seokey);
      if (!ref.mounted) return;
      ref.read(playlistsProvider.notifier).adjustTrackCount(id, -1);
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  /// Optimistic move with rollback; the server's order wins on success.
  Future<void> moveTrack(int from, int to) async {
    final before = state.value;
    if (before == null || from == to) return;
    final tracks = [...before.tracks];
    final item = tracks.removeAt(from);
    tracks.insert(to, item);
    state = AsyncData(
      before.copyWith(
        tracks: [
          for (var i = 0; i < tracks.length; i++)
            tracks[i].copyWith(position: i),
        ],
      ),
    );
    try {
      final order = await ref
          .read(playlistRepositoryProvider)
          .moveTrack(id, from, to);
      if (!ref.mounted) return;
      final current = state.value!;
      final bySeokey = {for (final t in current.tracks) t.songSeokey: t};
      if (order.every(bySeokey.containsKey) &&
          order.length == current.tracks.length) {
        state = AsyncData(
          current.copyWith(
            tracks: [
              for (var i = 0; i < order.length; i++)
                bySeokey[order[i]]!.copyWith(position: i),
            ],
          ),
        );
      }
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }
}

final playlistDetailProvider = AsyncNotifierProvider.autoDispose
    .family<PlaylistDetailController, PlaylistDetail, String>(
      PlaylistDetailController.new,
    );

// -----------------------------------------------------------------------------
// Followed artists

class FollowedArtistsController extends AsyncNotifier<List<FollowedArtist>> {
  @override
  Future<List<FollowedArtist>> build() async {
    if (!_signedIn(ref)) return const [];
    return ref.read(libraryRepositoryProvider).followedArtists();
  }

  bool isFollowing(String seokey) =>
      state.value?.any((a) => a.artistSeokey == seokey) ?? false;

  Future<bool> toggle(Artist artist) async {
    final repo = ref.read(libraryRepositoryProvider);
    final before = state.value ?? const <FollowedArtist>[];
    final following = before.any((a) => a.artistSeokey == artist.seokey);
    state = AsyncData(
      following
          ? before.where((a) => a.artistSeokey != artist.seokey).toList()
          : [
              FollowedArtist(
                artistSeokey: artist.seokey,
                followedAt: DateTime.now().toUtc(),
                artist: artist,
              ),
              ...before,
            ],
    );
    try {
      if (following) {
        await repo.unfollowArtist(artist.seokey);
      } else {
        await repo.followArtist(artist.seokey);
      }
      return !following;
    } on Object {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final followedArtistsProvider =
    AsyncNotifierProvider<FollowedArtistsController, List<FollowedArtist>>(
      FollowedArtistsController.new,
    );

final isFollowingProvider = Provider.family<bool, String>(
  (ref, seokey) =>
      ref
          .watch(followedArtistsProvider)
          .value
          ?.any((a) => a.artistSeokey == seokey) ??
      false,
);

// -----------------------------------------------------------------------------
// Recently played

final recentlyPlayedProvider = FutureProvider<List<RecentlyPlayed>>((
  ref,
) async {
  if (!_signedIn(ref)) return const [];
  return ref.read(libraryRepositoryProvider).recentlyPlayed(limit: 30);
});
