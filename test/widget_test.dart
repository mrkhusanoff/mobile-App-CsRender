import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:csrender/auth/auth_api.dart';
import 'package:csrender/auth/auth_controller.dart';
import 'package:csrender/auth/auth_models.dart';
import 'package:csrender/auth/session_store.dart';
import 'package:csrender/auth/web_authenticator.dart';
import 'package:csrender/data/news.dart';
import 'package:csrender/main.dart';

const _account = Account(
  id: -42,
  username: '',
  telegramLinked: false,
  steamLinked: true,
  faceitLinked: false,
);

/// A controller that already has a saved session, so the app opens signed in.
AuthController _signedInAuth() {
  final api = AuthApi(
    client: MockClient((request) async => http.Response(
          jsonEncode({
            'id': -42,
            'username': '',
            'telegramLinked': false,
            'steamLinked': true,
            'faceitLinked': false,
          }),
          200,
          headers: {'content-type': 'application/json'},
        )),
  );
  return AuthController(
    api: api,
    store: MemorySessionStore(const StoredSession(token: 'tok', account: _account)),
    web: _NoWeb(),
  );
}

AuthController _signedOutAuth() => AuthController(
      api: AuthApi(client: MockClient((_) async => throw StateError('no request expected'))),
      store: MemorySessionStore(),
      web: _NoWeb(),
    );

void main() {
  testWidgets('login shows Uzbek provider buttons and switches language', (tester) async {
    // The logo floats forever; reduced motion lets pumpAndSettle finish.
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: CsRenderApp(auth: _signedOutAuth()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Birgalikda rivojlanamiz'), findsOneWidget);
    expect(find.text('Steam orqali kirish'), findsOneWidget);
    expect(find.text('FACEIT orqali kirish'), findsOneWidget);
    expect(find.textContaining('Telegram'), findsNothing);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Русский'));
    await tester.pumpAndSettle();

    expect(find.text('Развиваемся вместе'), findsOneWidget);
    expect(find.text('Войти через Steam'), findsOneWidget);
  });

  testWidgets('a signed-in account opens the app and shows the profile status', (tester) async {
    await tester.pumpWidget(CsRenderApp(auth: _signedInAuth()));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('So‘nggi matchlar'), findsOneWidget);
    expect(find.text('Mirage'), findsOneWidget);
    expect(find.text('WIN'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(find.text('CS RENDER'), findsNothing);
    expect(find.text('Telegram ulash'), findsOneWidget);
    expect(find.text('Chiqish'), findsOneWidget);
  });

  testWidgets('matches tab groups matches by date', (tester) async {
    await tester.pumpWidget(CsRenderApp(auth: _signedInAuth()));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.text('Matchlar'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('10.12.2026'), findsOneWidget);
    expect(find.text('09.12.2026'), findsOneWidget);
    expect(find.text('Ancient'), findsOneWidget);
  });

  testWidgets('news tab lists news and opens an article', (tester) async {
    await tester.pumpWidget(CsRenderApp(
      auth: _signedInAuth(),
      newsSource: _FakeNewsSource(),
    ));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.text('Yangiliklar'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('CS2 YANGILIKLARI'), findsOneWidget);
    expect(find.text('Fake update: patch notes'), findsOneWidget);
    await tester.tap(find.text('Fake update: patch notes'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Fake article body.'), findsOneWidget);
  });
}

/// Browser sign-in is not exercised by the widget tests.
class _NoWeb implements WebAuthenticator {
  @override
  Future<Uri> authenticate(Uri url) async =>
      throw const AuthException(AuthFailure.cancelled);
}

class _FakeNewsSource implements NewsSource {
  @override
  Future<List<NewsItem>> fetchNews(String languageCode) async => [
        NewsItem(
          gid: '1',
          title: 'Fake update: patch notes',
          date: DateTime(2026, 12, 10),
          author: 'Valve',
          feedLabel: 'CS2',
          excerpt: 'https://cdn.example/img.png Short summary.',
        ),
      ];

  @override
  Future<String> fetchArticleText(String gid, String languageCode) async =>
      '[p]Fake article body.[/p]';
}
