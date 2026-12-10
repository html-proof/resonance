import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/albums/album_screen.dart';
import '../../features/artists/artist_screen.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/auth/auth_screens.dart';
import '../../features/downloads/downloads_screen.dart';
import '../../features/favorites/favorites_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/library/library_screen.dart';
import '../../features/lyrics/lyrics_view.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/player/presentation/full_player_screen.dart';
import '../../features/playlists/chart_screen.dart';
import '../../features/playlists/playlist_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/queue/queue_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/songs/song_detail_screen.dart';
import '../../shared/widgets/app_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

const _authRoutes = {'/welcome'};
const _onboarding = '/onboarding';

/// Where the router sends [location] for the given auth [status]; `null`
/// keeps it. Pure so it is unit-tested without a widget tree.
///
/// [pending] remembers a deep link opened before the session was restored
/// and is used once the user is signed in (and, for a new account, once
/// onboarding is done). [needsOnboarding] holds signed-in users on the
/// onboarding flow until they finish or skip it.
String? authRedirect({
  required AuthStatus status,
  required String location,
  required String fullLocation,
  required ValueNotifier<String?> pending,
  bool needsOnboarding = false,
}) {
  final isAuthRoute = _authRoutes.contains(location);
  switch (status) {
    case AuthStatus.unknown:
      if (location == '/splash') return null;
      pending.value ??= fullLocation;
      return '/splash';
    case AuthStatus.signedOut:
      // Only a link opened at startup is remembered; after signing out the
      // next sign-in starts at Home.
      return isAuthRoute ? null : '/welcome';
    case AuthStatus.signedIn when needsOnboarding:
      return location == _onboarding ? null : _onboarding;
    case AuthStatus.signedIn:
      if (isAuthRoute || location == '/splash' || location == _onboarding) {
        final target = pending.value;
        pending.value = null;
        return (target == null || target == '/' || target == '/splash')
            ? '/home'
            : target;
      }
      if (location == '/') return '/home';
      return null;
  }
}

/// Detail pages available inside every tab, so the tab keeps its own back
/// stack (`/home/album/x`, `/search/album/x`, ...).
List<RouteBase> _detailRoutes() => [
  GoRoute(
    path: 'album/:seokey',
    builder: (_, s) => AlbumScreen(seokey: s.pathParameters['seokey']!),
  ),
  GoRoute(
    path: 'artist/:seokey',
    builder: (_, s) => ArtistScreen(seokey: s.pathParameters['seokey']!),
    routes: [
      GoRoute(
        path: 'tracks',
        builder: (_, s) =>
            ArtistTracksScreen(seokey: s.pathParameters['seokey']!),
      ),
    ],
  ),
  GoRoute(
    path: 'playlist/:id',
    builder: (_, s) => PlaylistScreen(id: s.pathParameters['id']!),
  ),
  GoRoute(
    path: 'chart/:seokey',
    builder: (_, s) => ChartScreen(seokey: s.pathParameters['seokey']!),
  ),
  GoRoute(
    path: 'song/:seokey',
    builder: (_, s) => SongDetailScreen(seokey: s.pathParameters['seokey']!),
  ),
  GoRoute(
    path: 'language/:language',
    builder: (_, s) => LanguageScreen(language: s.pathParameters['language']!),
  ),
];

/// Slides the player up from the bottom.
Page<void> _sheetPage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      transitionsBuilder: (context, animation, _, child) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        ),
        child: child,
      ),
    );

GoRouter buildRouter({
  required ValueNotifier<int> refresh,
  required AuthState Function() auth,
  String initialLocation = '/splash',
}) {
  final pending = ValueNotifier<String?>(null);
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (context, state) {
      final current = auth();
      return authRedirect(
        status: current.status,
        needsOnboarding: current.needsOnboarding,
        location: state.matchedLocation,
        fullLocation: state.uri.toString(),
        pending: pending,
      );
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.explore_off_rounded, size: 48),
            const SizedBox(height: 12),
            Text('Nothing at ${state.uri.path}'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go home'),
            ),
          ],
        ),
      ),
    ),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: _onboarding, builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const HomeScreen(),
                routes: _detailRoutes(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (_, _) => const SearchScreen(),
                routes: _detailRoutes(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (_, _) => const LibraryScreen(),
                routes: [
                  ..._detailRoutes(),
                  GoRoute(
                    path: 'favorites',
                    builder: (_, _) => const FavoritesScreen(),
                  ),
                  GoRoute(
                    path: 'history',
                    builder: (_, _) => const HistoryScreen(),
                  ),
                  GoRoute(
                    path: 'downloads',
                    builder: (_, _) => const DownloadsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/player',
        pageBuilder: (_, s) => _sheetPage(s, const FullPlayerScreen()),
      ),
      GoRoute(
        path: '/queue',
        pageBuilder: (_, s) => _sheetPage(s, const QueueScreen()),
      ),
      GoRoute(
        path: '/lyrics',
        pageBuilder: (_, s) => _sheetPage(s, const LyricsScreen()),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      // Change languages, artists and genres later (same flow as onboarding).
      GoRoute(
        path: '/preferences',
        builder: (_, _) => const OnboardingScreen(editing: true),
      ),
      GoRoute(path: '/privacy', builder: (_, _) => const PrivacyScreen()),
      // Deep-link aliases: resonance://app/album/<seokey> and friends open
      // in the Home tab.
      for (final kind in ['album', 'artist', 'playlist', 'chart', 'song'])
        GoRoute(
          path: '/$kind/:id',
          redirect: (_, s) => '/home/$kind/${s.pathParameters['id']}',
        ),
    ],
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(
    authControllerProvider.select((s) => (s.status, s.needsOnboarding)),
    (_, _) => refresh.value++,
  );
  final router = buildRouter(
    refresh: refresh,
    auth: () => ref.read(authControllerProvider),
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
