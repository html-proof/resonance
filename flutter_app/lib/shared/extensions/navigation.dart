import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The bottom-navigation branch the user is in ('home', 'search' or
/// 'library'); detail pages open inside it so the tab keeps its stack.
final ValueNotifier<String> currentBranch = ValueNotifier('home');

extension ResonanceNavigation on BuildContext {
  String get _branchPrefix => '/${currentBranch.value}';

  /// Root-level pages (player, queue) are closed first so the detail page
  /// opens in the tab underneath.
  void _openInBranch(String path) {
    final router = GoRouter.of(this);
    final location = router.state.uri.path;
    if (location.startsWith('/player') ||
        location.startsWith('/queue') ||
        location.startsWith('/lyrics')) {
      router.go('$_branchPrefix/$path');
      return;
    }
    router.push('$_branchPrefix/$path');
  }

  void openAlbum(String seokey) => _openInBranch('album/$seokey');
  void openArtist(String seokey) => _openInBranch('artist/$seokey');
  void openArtistTracks(String seokey) =>
      _openInBranch('artist/$seokey/tracks');
  void openPlaylist(String id) => _openInBranch('playlist/$id');
  void openChart(String seokey) => _openInBranch('chart/$seokey');
  void openSong(String seokey) => _openInBranch('song/$seokey');
  void openLanguage(String language) =>
      _openInBranch('language/${Uri.encodeComponent(language)}');

  void openPlayer() => GoRouter.of(this).push('/player');
  void openQueue() => GoRouter.of(this).push('/queue');
  void openLyrics() => GoRouter.of(this).push('/lyrics');

  void showMessage(String message, {SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }
}
