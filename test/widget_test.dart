import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:csrender/main.dart';

void main() {
  testWidgets('shows Uzbek navigation and switches language', (tester) async {
    await tester.pumpWidget(const CsRenderApp());
    await tester.pumpAndSettle();

    expect(find.text('Matchlar'), findsOneWidget);
    expect(find.text('Lavhalar'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();

    expect(find.text('Матчи'), findsOneWidget);
    expect(find.text('Войти через Telegram'), findsOneWidget);
  });
}
