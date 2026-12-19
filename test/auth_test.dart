import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:csrender/auth/auth_api.dart';
import 'package:csrender/auth/auth_controller.dart';
import 'package:csrender/auth/auth_models.dart';
import 'package:csrender/auth/pkce.dart';
import 'package:csrender/auth/session_store.dart';
import 'package:csrender/auth/web_authenticator.dart';

const _steamOnly = {
  'id': -42,
  'username': '',
  'telegramLinked': false,
  'steamLinked': true,
  'faceitLinked': false,
};

const _telegramLinked = {
  'id': 777,
  'username': 'linked_user',
  'telegramLinked': true,
  'steamLinked': true,
  'faceitLinked': false,
};

/// Replays a canned redirect and remembers the URL it was asked to open.
class _FakeWeb implements WebAuthenticator {
  _FakeWeb(this.result);

  final Object result; // Uri to return, or AuthException to throw.
  Uri? opened;

  @override
  Future<Uri> authenticate(Uri url) async {
    opened = url;
    if (result is AuthException) throw result as AuthException;
    return result as Uri;
  }
}

String _challengeOf(String verifier) =>
    base64Url.encode(sha256.convert(utf8.encode(verifier)).bytes).replaceAll('=', '');

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

AuthController _controller({
  required MockClientHandler handler,
  required WebAuthenticator web,
  StoredSession? session,
  MemorySessionStore? store,
}) {
  final sessionStore = store ?? MemorySessionStore(session);
  return AuthController(
    api: AuthApi(client: MockClient(handler)),
    store: sessionStore,
    web: web,
  );
}

typedef MockClientHandler = Future<http.Response> Function(http.Request request);

void main() {
  group('PKCE', () {
    test('matches the RFC 7636 S256 example', () {
      final pair = PkcePair.fromVerifier('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk');
      expect(pair.challenge, 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM');
    });

    test('a new pair has a 43-character challenge the backend accepts', () {
      final pair = PkcePair.create();
      expect(pair.challenge.length, 43);
      expect(pair.verifier.length, inInclusiveRange(43, 128));
      expect(RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(pair.challenge), isTrue);
      expect(pair.verifier, isNot(PkcePair.create().verifier));
    });
  });

  group('Steam sign-in', () {
    test('exchanges the code with the verifier and stores the session', () async {
      final store = MemorySessionStore();
      final web = _FakeWeb(Uri.parse('csrender://auth?code=one-time'));
      final controller = _controller(
        store: store,
        web: web,
        handler: (request) async {
          if (request.url.path == '/api/auth/mobile/exchange') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['code'], 'one-time');
            // The verifier must hash to the challenge that was sent to the backend.
            expect(_challengeOf(body['code_verifier'] as String),
                web.opened!.queryParameters['challenge']);
            return _json({'access_token': 'tok-1', 'token_type': 'bearer', 'expires_in': 604800});
          }
          expect(request.url.path, '/api/auth/mobile/me');
          expect(request.headers['Authorization'], 'Bearer tok-1');
          return _json(_steamOnly);
        },
      );
      await controller.restore();

      expect(await controller.signInWithSteam(), isNull);
      expect(web.opened!.path, '/api/auth/steam/login');
      expect(controller.status, AuthStatus.signedIn);
      expect(controller.account!.steamLinked, isTrue);
      expect(controller.account!.telegramLinked, isFalse);
      final saved = await store.read();
      expect(saved!.token, 'tok-1');
      expect(saved.account!.id, -42);
    });

    test('closing the browser is quiet and changes nothing', () async {
      final controller = _controller(
        store: MemorySessionStore(),
        web: _FakeWeb(const AuthException(AuthFailure.cancelled)),
        handler: (_) async => fail('no request expected'),
      );
      await controller.restore();
      expect(await controller.signInWithSteam(), AuthFailure.cancelled);
      expect(controller.status, AuthStatus.signedOut);
    });

    test('a backend error code from the redirect is mapped', () async {
      final controller = _controller(
        store: MemorySessionStore(),
        web: _FakeWeb(Uri.parse('csrender://auth?error=steam_auth_failed')),
        handler: (_) async => fail('no request expected'),
      );
      await controller.restore();
      expect(await controller.signInWithSteam(), AuthFailure.providerFailed);
      expect(controller.status, AuthStatus.signedOut);
    });

    test('a redirect with no code is an invalid request', () async {
      final controller = _controller(
        store: MemorySessionStore(),
        web: _FakeWeb(Uri.parse('csrender://auth')),
        handler: (_) async => fail('no request expected'),
      );
      await controller.restore();
      expect(await controller.signInWithSteam(), AuthFailure.invalidRequest);
    });

    test('a rejected exchange (used or expired code) asks the user to restart', () async {
      final controller = _controller(
        store: MemorySessionStore(),
        web: _FakeWeb(Uri.parse('csrender://auth?code=used')),
        handler: (_) async => _json({'detail': 'invalid_code'}, 400),
      );
      await controller.restore();
      expect(await controller.signInWithSteam(), AuthFailure.invalidRequest);
      expect(controller.status, AuthStatus.signedOut);
    });
  });

  group('restore', () {
    test('no saved session shows the login', () async {
      final controller = _controller(
        store: MemorySessionStore(),
        web: _FakeWeb(Uri.parse('csrender://auth')),
        handler: (_) async => fail('no request expected'),
      );
      await controller.restore();
      expect(controller.status, AuthStatus.signedOut);
    });

    test('a rejected token clears the session', () async {
      final store = MemorySessionStore(const StoredSession(token: 'old', account: null));
      final controller = _controller(
        store: store,
        web: _FakeWeb(Uri.parse('csrender://auth')),
        handler: (_) async => _json({'detail': 'Telegram authentication required'}, 401),
      );
      await controller.restore();
      expect(controller.status, AuthStatus.signedOut);
      expect(await store.read(), isNull);
    });

    test('offline keeps the cached account signed in', () async {
      const cached = Account(
        id: -42,
        username: '',
        telegramLinked: false,
        steamLinked: true,
        faceitLinked: false,
      );
      final controller = _controller(
        store: MemorySessionStore(const StoredSession(token: 'tok', account: cached)),
        web: _FakeWeb(Uri.parse('csrender://auth')),
        handler: (_) async => throw http.ClientException('offline'),
      );
      await controller.restore();
      expect(controller.status, AuthStatus.signedIn);
      expect(controller.account!.steamLinked, isTrue);
    });

    test('offline with no cache shows the login', () async {
      final controller = _controller(
        store: MemorySessionStore(const StoredSession(token: 'tok')),
        web: _FakeWeb(Uri.parse('csrender://auth')),
        handler: (_) async => throw http.ClientException('offline'),
      );
      await controller.restore();
      expect(controller.status, AuthStatus.signedOut);
    });
  });

  group('Telegram linking (optional)', () {
    const steamAccount = Account(
      id: -42,
      username: '',
      telegramLinked: false,
      steamLinked: true,
      faceitLinked: false,
    );

    test('replaces the token and account after a successful link', () async {
      final store = MemorySessionStore(const StoredSession(token: 'old', account: steamAccount));
      final web = _FakeWeb(Uri.parse('csrender://auth?code=link-code'));
      final controller = _controller(
        store: store,
        web: web,
        handler: (request) async {
          switch (request.url.path) {
            case '/api/auth/mobile/me':
              return _json(request.headers['Authorization'] == 'Bearer new' ? _telegramLinked : _steamOnly);
            case '/api/auth/mobile/telegram/link':
              expect(request.headers['Authorization'], 'Bearer old');
              return _json({'url': 'https://csrender.uz/api/auth/mobile/telegram/start?state=abc'});
            case '/api/auth/mobile/exchange':
              return _json({'access_token': 'new', 'token_type': 'bearer', 'expires_in': 604800});
          }
          fail('unexpected ${request.url}');
        },
      );
      await controller.restore();

      expect(await controller.linkTelegram(), isNull);
      expect(web.opened!.host, 'csrender.uz');
      expect(controller.account!.telegramLinked, isTrue);
      expect((await store.read())!.token, 'new');
    });

    test('a Telegram that already has a profile reports the conflict and keeps the session', () async {
      final store = MemorySessionStore(const StoredSession(token: 'old', account: steamAccount));
      final controller = _controller(
        store: store,
        web: _FakeWeb(Uri.parse('csrender://auth?error=telegram_conflict')),
        handler: (request) async {
          if (request.url.path == '/api/auth/mobile/telegram/link') {
            return _json({'url': 'https://csrender.uz/api/auth/mobile/telegram/start?state=abc'});
          }
          return _json(_steamOnly);
        },
      );
      await controller.restore();

      expect(await controller.linkTelegram(), AuthFailure.telegramConflict);
      expect(controller.account!.telegramLinked, isFalse);
      expect((await store.read())!.token, 'old');
    });

    test('a link URL on another host is refused', () async {
      final controller = _controller(
        store: MemorySessionStore(const StoredSession(token: 'old', account: steamAccount)),
        web: _FakeWeb(Uri.parse('csrender://auth?code=x')),
        handler: (request) async {
          if (request.url.path == '/api/auth/mobile/telegram/link') {
            return _json({'url': 'https://evil.example/start'});
          }
          return _json(_steamOnly);
        },
      );
      await controller.restore();
      expect(await controller.linkTelegram(), AuthFailure.invalidRequest);
    });
  });

  group('FACEIT sign-in', () {
    test('opens the FACEIT login with the app challenge and signs in', () async {
      final store = MemorySessionStore();
      final web = _FakeWeb(Uri.parse('csrender://auth?code=faceit-one-time'));
      final controller = _controller(
        store: store,
        web: web,
        handler: (request) async {
          if (request.url.path == '/api/auth/mobile/exchange') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(_challengeOf(body['code_verifier'] as String),
                web.opened!.queryParameters['challenge']);
            return _json({'access_token': 'faceit-token', 'token_type': 'bearer', 'expires_in': 604800});
          }
          return _json({
            'id': -43,
            'username': '',
            'telegramLinked': false,
            'steamLinked': false,
            'faceitLinked': true,
          });
        },
      );
      await controller.restore();

      expect(await controller.signInWithFaceit(), isNull);
      expect(web.opened!.path, '/api/auth/faceit/login');
      expect(controller.account!.faceitLinked, isTrue);
      expect((await store.read())!.token, 'faceit-token');
    });

    test('a FACEIT provider failure from the redirect is reported', () async {
      final controller = _controller(
        store: MemorySessionStore(),
        web: _FakeWeb(Uri.parse('csrender://auth?error=faceit_auth_failed')),
        handler: (_) async => fail('no request expected'),
      );
      await controller.restore();
      expect(await controller.signInWithFaceit(), AuthFailure.providerFailed);
    });
  });

  test('sign out calls the backend and clears the saved session', () async {
    final store = MemorySessionStore(const StoredSession(token: 'tok'));
    var loggedOut = false;
    final controller = _controller(
      store: store,
      web: _FakeWeb(Uri.parse('csrender://auth')),
      handler: (request) async {
        if (request.url.path == '/api/auth/mobile/logout') {
          loggedOut = true;
          expect(request.headers['Authorization'], 'Bearer tok');
          return _json({'ok': true});
        }
        return _json(_steamOnly);
      },
    );
    await controller.restore();
    await controller.signOut();

    expect(loggedOut, isTrue);
    expect(controller.status, AuthStatus.signedOut);
    expect(await store.read(), isNull);
  });
}
