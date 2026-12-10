import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/config/app_config.dart';
import 'package:resonance/core/errors/app_exception.dart';
import 'package:resonance/core/network/api_client.dart';
import 'package:resonance/core/network/session_manager.dart';
import 'package:resonance/core/network/token_store.dart';
import 'package:resonance/domain/entities/library.dart';

import '../support/fakes.dart';

void main() {
  final now = DateTime.utc(2026, 3, 1, 9);
  late FakeHttpAdapter server;
  late MemoryTokenStore store;
  late SessionManager session;
  late ApiClient client;

  void build({ClientPlatform platform = ClientPlatform.android}) {
    final config = AppConfig(
      apiBaseUrl: 'http://api.test/api/v1',
      platform: platform,
    );
    server = FakeHttpAdapter();
    store = MemoryTokenStore();
    session = SessionManager(
      store: store,
      config: config,
      clock: () => now,
      refreshClient: SessionManager.defaultClient(config)
        ..httpClientAdapter = server,
    );
    client = ApiClient(config: config, session: session, adapter: server);
  }

  setUp(build);

  group('envelope', () {
    test('unwraps data', () async {
      server.on('GET', '/ping', (_) => ok({'pong': true}));
      final data = await client.get('/ping', parse: (json) => json);
      expect(data, {'pong': true});
    });

    test('reads pagination meta', () async {
      server.on(
        'GET',
        '/items',
        (_) => ok(
          [
            {'n': 1},
            {'n': 2},
          ],
          meta: {'page': 1, 'per_page': 2, 'total': 5, 'total_pages': 3},
        ),
      );
      final page = await client.getPaged('/items', parseItem: (j) => j['n']);
      expect(page.items, [1, 2]);
      expect(page.meta.total, 5);
      expect(page.meta.hasMore, isTrue);
    });

    test('drops null query values', () async {
      server.on('GET', '/search', (_) => ok([]));
      await client.get(
        '/search',
        query: {'q': 'abc', 'type': null},
        parse: (j) => j,
      );
      expect(server.requests.single.query, {'q': 'abc'});
    });

    test('identical concurrent GETs share one request', () async {
      final gate = Completer<void>();
      server.on('GET', '/slow', (_) async {
        await gate.future;
        return ok(1);
      });
      final a = client.get('/slow', parse: (j) => j);
      final b = client.get('/slow', parse: (j) => j);
      gate.complete();
      expect(await Future.wait([a, b]), [1, 1]);
      expect(server.count('GET', '/slow'), 1);
    });
  });

  group('errors', () {
    test('validation errors expose field messages', () async {
      server.on(
        'POST',
        '/users/me/preferences',
        (_) => apiError(
          422,
          'validation_error',
          'Invalid input',
          details: {'languages': 'is not available', 'genres': 'is unknown'},
        ),
      );
      final error = await client
          .post('/users/me/preferences', parse: ignoreBody, skipAuth: true)
          .then<ApiException?>(
            (_) => null,
            onError: (Object e) => e as ApiException,
          );
      expect(error!.kind, ApiErrorKind.validation);
      expect(error.fieldErrors, {
        'languages': 'is not available',
        'genres': 'is unknown',
      });
    });

    test('rate limits carry Retry-After', () async {
      server.on(
        'POST',
        '/auth/google',
        (_) => apiError(
          429,
          'rate_limited',
          'Slow down',
          headers: {'retry-after': '120'},
        ),
      );
      await expectLater(
        client.post('/auth/google', parse: ignoreBody, skipAuth: true),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiErrorKind.rateLimited)
              .having(
                (e) => e.retryAfter,
                'retryAfter',
                const Duration(minutes: 2),
              ),
        ),
      );
    });

    test('provider failures and server errors are classified', () async {
      server
        ..on('GET', '/a', (_) => apiError(502, 'provider_unavailable', 'Down'))
        ..on('GET', '/b', (_) => const FakeResponse(500, {'oops': true}));
      await expectLater(
        client.get('/a', parse: (j) => j),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.provider,
          ),
        ),
      );
      await expectLater(
        client.get('/b', parse: (j) => j),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.server,
          ),
        ),
      );
    });

    test('no connection is reported as offline', () async {
      server.offline = true;
      await expectLater(
        client.get('/x', parse: (j) => j),
        throwsA(
          isA<ApiException>().having((e) => e.isOffline, 'isOffline', true),
        ),
      );
    });
  });

  group('authentication', () {
    Future<void> signIn({String refresh = 'r1', int expiresIn = 900}) => session
        .save(accessToken: 'a1', expiresIn: expiresIn, refreshToken: refresh);

    test('attaches the bearer token unless the call opts out', () async {
      await signIn();
      server
        ..on('GET', '/me', (_) => ok({}))
        ..on('POST', '/auth/google', (_) => ok({}));
      await client.get('/me', parse: (j) => j);
      await client.post('/auth/google', parse: ignoreBody, skipAuth: true);
      expect(server.requests[0].bearer, 'a1');
      expect(server.requests[1].bearer, isNull);
    });

    test('concurrent 401s trigger exactly one refresh, then retry', () async {
      await signIn();
      var refreshes = 0;
      server
        ..on('POST', '/auth/refresh', (req) async {
          refreshes++;
          expect(req.json['refresh_token'], 'r1');
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return ok({
            'access_token': 'a2',
            'expires_in': 900,
            'refresh_token': 'r2',
            'refresh_expires_in': 86400,
          });
        })
        ..on('GET', '/data/:n', (req) {
          if (req.bearer != 'a2') {
            return apiError(401, 'unauthorized', 'Token expired');
          }
          return ok(req.params['n']);
        });

      final results = await Future.wait([
        for (var i = 0; i < 3; i++) client.get('/data/$i', parse: (j) => j),
      ]);
      expect(results, ['0', '1', '2']);
      expect(refreshes, 1);
      // The rotated refresh token is stored.
      expect((await store.read())!.refreshToken, 'r2');
      expect(session.accessToken, 'a2');
    });

    test('an expired access token is refreshed before the request', () async {
      await signIn(expiresIn: 10); // inside the 30 s skew
      server
        ..on(
          'POST',
          '/auth/refresh',
          (_) => ok({
            'access_token': 'a2',
            'expires_in': 900,
            'refresh_expires_in': 1,
          }),
        )
        ..on('GET', '/me', (req) => ok(req.bearer));
      expect(await client.get('/me', parse: (j) => j), 'a2');
      expect(server.count('GET', '/me'), 1);
    });

    test('a rejected refresh ends the session', () async {
      await signIn();
      final expired = expectLater(session.onSessionExpired, emits(null));
      server
        ..on(
          'POST',
          '/auth/refresh',
          (_) => apiError(401, 'unauthorized', 'Reused'),
        )
        ..on('GET', '/me', (_) => apiError(401, 'unauthorized', 'Expired'));
      await expectLater(
        client.get('/me', parse: (j) => j),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.unauthorized,
          ),
        ),
      );
      await expired;
      expect(await store.read(), isNull);
      expect(session.hasSession, isFalse);
    });

    test('a failed retry does not loop', () async {
      await signIn();
      server
        ..on(
          'POST',
          '/auth/refresh',
          (_) => ok({
            'access_token': 'a2',
            'expires_in': 900,
            'refresh_expires_in': 1,
          }),
        )
        ..on('GET', '/me', (_) => apiError(401, 'unauthorized', 'Still no'));
      await expectLater(
        client.get('/me', parse: (j) => j),
        throwsA(isA<ApiException>()),
      );
      expect(server.count('GET', '/me'), 2);
      expect(server.count('POST', '/auth/refresh'), 1);
    });

    test('web refreshes with the cookie and CSRF header, not a body', () async {
      build(platform: ClientPlatform.web);
      await session.save(
        accessToken: 'a1',
        expiresIn: 900,
        csrfToken: 'csrf-1',
      );
      server
        ..on('POST', '/auth/refresh', (req) {
          expect(req.headers['X-CSRF-Token'], 'csrf-1');
          expect(req.json.containsKey('refresh_token'), isFalse);
          return ok({
            'access_token': 'a2',
            'expires_in': 900,
            'refresh_expires_in': 1,
            'csrf_token': 'csrf-2',
          });
        })
        ..on(
          'GET',
          '/me',
          (req) => req.bearer == 'a2'
              ? ok('ok')
              : apiError(401, 'unauthorized', 'x'),
        );
      expect(await client.get('/me', parse: (j) => j), 'ok');
      expect(session.tokens!.csrfToken, 'csrf-2');
      expect(session.tokens!.refreshToken, isNull);
    });
  });
}
