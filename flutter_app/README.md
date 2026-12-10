# Resonance (Flutter)

The Resonance client for Android, iOS and the web. It talks to the Rust API
in [`../backend`](../backend) (`/api/v1`). It is the only Resonance client:
it replaces the planned Kotlin Android app and the removed Next.js web app.

## Features

- **Account**: one "Continue with Google" button (Firebase Authentication).
  There is no email/password, username or phone sign-in. The API verifies
  the Firebase ID token and keys the account on the Firebase UID, so the same
  Google account always reaches the same library. The session survives
  restarts; access tokens refresh in a single request even when many calls
  fail at once. You can edit your profile, see and remove your devices, sign
  out (also of Google), and delete your account and all its data (after a
  fresh Google confirmation).
- **Onboarding**: new listeners pick languages, then artists from the real
  catalogue for those languages (search, "Discover more"), then genres. Every
  step is optional, and "Skip" goes straight home. It runs once per account;
  Profile → Music preferences edits the same choices later.
- **Personal home**: server-built sections (Made for you, Recommended for
  today, Your favourite artists, Daily mixes, Based on your listening,
  Similar to your favourites, Discover new artists, Trending in your
  languages, New releases for you) plus Pick up where you left off and
  Recently played. Each song says why it was picked; long-press offers
  "Not interested" with Undo. Settings → Reset recommendations clears what
  the app has learned. The trending, new-release and chart sections still
  load below, each with skeletons and an "unavailable" notice.
- **Search**: debounced, with All, Songs, Albums, Artists and Your playlists
  tabs, recent searches and suggestions, and "show more" paging. It browses
  by language.
- **Detail pages**: song, album (with similar albums), artist (popular songs,
  paged full list, appears-on and fans-also-like, follow), chart, language,
  and playlists.
- **Player**: mini player, full player, a player bar on tablet and desktop,
  and a queue screen (reorder, remove, clear, play next, add to queue).
  - Shuffle, repeat off/all/one, seek, volume and speed.
  - Quality choice limited to the qualities the server reports.
  - Autoplay when the queue ends.
  - Background playback with lock-screen and notification controls
    (audio_service) and audio focus/interruptions (audio_session).
  - The server owns the session: the queue, position and next/previous are
    kept by the API, so playback resumes on another device. Expired stream
    links and network drops are recovered automatically, up to two attempts
    per song.
- **Library**: playlists (create, edit, delete, public/private, reorder,
  remove, add songs in batches, share links), liked songs, followed artists
  and listening history (clear). Filter and sort are included. Edits apply
  immediately and roll back if the server refuses them.
- **Offline**: the last copy of the home feed, library, playlists, liked
  songs, history and catalogue pages is cached and shown when the network is
  down. A banner says you are offline.
- **Settings**:
  - Appearance: theme (system, light, dark), accent colour, accent taken
    from the artwork.
  - Account playback settings, synced to the server: quality, autoplay,
    explicit content, crossfade, language.
  - Device options: data saver on cellular, notification artwork.
  - Clear search history and cache.
  - About, privacy and licences.
- **Layouts**: phone (bottom navigation), tablet (navigation rail) and wide
  screens (sidebar with your playlists).

## Setup

Requirements: Flutter 3.47 or later (Dart 3.13), the Android SDK and JDK 17
or later for Android, and Xcode for iOS.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # only after model changes
```

Start the API, for example with Docker Compose from the repository root
(`docker compose up -d`; it publishes nginx on `127.0.0.1:${HTTP_PORT:-8080}`).
Then run:

```sh
# Android emulator: the default URL is http://10.0.2.2:8080/api/v1 (the host machine)
flutter run

# Any other API
flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1

# Web: the origin must be listed in the API's CORS_ALLOWED_ORIGINS
flutter run -d chrome --web-port 3000 --dart-define=API_BASE_URL=http://localhost:8080/api/v1
```

### Google sign-in (Firebase)

The app signs in only with Google through Firebase project
`music-app-a7a1c`. These client values are public identifiers, not secrets;
no service-account key ships in the app. One-time setup in the
[Firebase console](https://console.firebase.google.com/project/music-app-a7a1c):

1. **Authentication → Sign-in method**: enable **Google**.
2. **Android**: add the SHA-1 and SHA-256 of every signing key (debug:
   `cd android && ./gradlew signingReport`) to the Android app
   `com.resonance.app`, then download `google-services.json` again into
   `android/app/`. It must contain an Android OAuth client (`client_type: 1`);
   without one, the Google picker fails with a configuration error.
3. **iOS**: add an iOS app, put `GoogleService-Info.plist` in `ios/Runner/`
   (added to the Runner target), and add its `REVERSED_CLIENT_ID` as a URL
   scheme in `ios/Runner/Info.plist`. Or run `flutterfire configure`.
4. **Web**: add a web app, copy `firebase.web.json.example` to
   `firebase.web.json`, fill in `FIREBASE_API_KEY` and `FIREBASE_APP_ID`, and
   add your web origin under **Authentication → Settings → Authorised
   domains**:
   ```sh
   flutter run -d chrome --web-port 3000 --dart-define-from-file=firebase.web.json
   ```

| Define | Needed for | Notes |
| --- | --- | --- |
| `FIREBASE_API_KEY`, `FIREBASE_APP_ID` | web; iOS without the plist | From the Firebase app settings. |
| `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_AUTH_DOMAIN`, `FIREBASE_STORAGE_BUCKET` | optional | Default to the `music-app-a7a1c` values. |
| `GOOGLE_IOS_CLIENT_ID` | iOS without the plist | The plist's `CLIENT_ID`. |
| `GOOGLE_SERVER_CLIENT_ID` | optional | Web OAuth client id; Android reads it from google-services.json. |

The API must run with the same `FIREBASE_PROJECT_ID` (see
`backend/.env.example`). Builds without Firebase (desktop, or web without the
defines) show the welcome screen with a notice that sign-in is unavailable.

### API configuration

| Setting | Where | Notes |
| --- | --- | --- |
| `API_BASE_URL` | `--dart-define` at build/run time | Includes `/api/v1`. Defaults: `http://10.0.2.2:8080/api/v1` on Android, `http://localhost:8080/api/v1` elsewhere. |
| `CORS_ALLOWED_ORIGINS` | API `.env` | Must contain the web app's origin, e.g. `http://localhost:3000`. |
| `PLAYBACK_MODE` | API `.env` | `disabled` (the default) means songs show as unavailable and nothing plays. Set `secure_link` with a licensed media origin to stream. |

- **Clear-text HTTP** is allowed on Android only for `10.0.2.2`, `localhost`
  and `127.0.0.1` (`android/app/src/main/res/xml/network_security_config.xml`).
  On iOS it is allowed only for local networking. A server on your LAN or the
  internet must use HTTPS.
- **Web sessions** use the API's browser mode: the refresh token is an
  HttpOnly cookie and refreshes send the `X-CSRF-Token` header. Serve the
  web build from the same site as the API in production so the cookie is
  sent.
- **Firebase**: Authentication on Android, iOS and web (above); Analytics
  and Crashlytics on Android only (`android/app/google-services.json`,
  initialised in `lib/main.dart`). Crash reports are sent from profile and
  release builds only. The in-app privacy page describes what is collected.
- **Tokens** are kept in the platform keychain/keystore
  (flutter_secure_storage). On the web, only the short-lived access token and
  the CSRF token are stored. The Google ID token is sent to the API once and
  never stored.
- **Deep links**: `resonance://app/<path>` on Android and iOS, plus share
  links of the form `/album/<seokey>`, `/artist/<seokey>`, `/song/<seokey>`,
  `/playlist/<id>` and `/chart/<seokey>`.

## Project layout

```
lib/
  core/        config, network (Dio client, auth interceptor, session manager),
               errors, storage (secure tokens, Hive cache, preferences), router, theme
  domain/      entities (freezed), repository interfaces, use cases
  data/        remote API, request models, repository implementations, cache policy
  features/    auth, home, search, albums, artists, songs, playlists, library,
               favorites, history, downloads, lyrics, player, queue, settings, profile
  shared/      reusable widgets (artwork, song tile, headers, skeletons, states, shell)
test/          unit, widget and app-flow tests, plus test/live (contract test)
integration_test/  the app flows as an integration test
```

## Checks

```sh
dart format --set-exit-if-changed .
flutter analyze
flutter test                      # unit, widget and app-flow tests
flutter build apk --debug         # build/app/outputs/flutter-apk/app-debug.apk
flutter build web                 # build/web
```

- `test/flows/` drives the whole app: router, screens, controllers,
  repositories, the Dio client and the playback engine. The HTTP transport is
  replaced by an in-memory API that uses the backend's envelope and field
  names. The flows cover:
  - a returning listener signing in with Google and landing home;
  - a new listener's one-time onboarding, and skipping it;
  - "Not interested" on a recommendation;
  - deleting the account (confirmation, then Google re-authentication);
  - search, play, like, create a playlist and add the song;
  - background playback with progress reports;
  - sign-out;
  - the wide layout.
- `integration_test/app_test.dart` runs the same flows on a device or
  desktop with `flutter test integration_test`. On the web, use
  `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d chrome`.
- `test/live/` checks the contract against a running API using the app's own
  repositories. It signs in with a real Firebase ID token for a test Google
  account (from a signed-in debug build, `FirebaseAuth.instance.currentUser
  ?.getIdToken()`; tokens last an hour):
  ```sh
  flutter test test/live --dart-define=RESONANCE_LIVE_API=http://127.0.0.1:8080/api/v1 --dart-define=RESONANCE_LIVE_ID_TOKEN=<token>
  ```

## Known limitations

These are limits of the API or the catalogue. The app does not work around
them.

- **Playback** works only when the API runs with `PLAYBACK_MODE=secure_link`
  and a licensed media origin. The app never uses the provider's protected
  stream URLs.
- **Downloads** are disabled everywhere, and the app explains why. The API
  grants no offline-storage rights, and its sources are short-lived signed
  links.
- **Lyrics** show a clear "unavailable" state. The API has no licensed lyrics
  source, and nothing is scraped. A licensed source can be plugged in by
  overriding `lyricsSourceProvider` (the LRC parser and synced view are
  ready).
- **Not offered by the API**:
  - saved albums ("Add all to playlist" is offered instead);
  - artist biographies and artist album lists ("Appears on" is built from
    the artist's songs);
  - playlist search (your own playlists are filtered on the device).
- **Crossfade** is saved to your account but not applied by the player.
  Gapless playback and loudness normalisation are not available and are
  shown as disabled.
- **Search** needs at least one Latin letter or digit (an API rule). Charts
  may have no track list when the upstream catalogue returns none.
- **Web**:
  - HLS streams play only in browsers with native HLS (Safari). Other
    browsers show a clear message.
  - Playback starts only from a tap. A restored session waits for the play
    button, and if the browser still blocks autoplay, the app asks you to
    press play.
  - There is no lock-screen integration.
