import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/heritage_page.dart';

void main() {
  testWidgets('Reader navigation and archive index', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PresidentPage()));
    await tester.tap(find.text('زندگی‌نامه و سوابق'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('اندازه متن'), findsOneWidget);
    expect(find.byTooltip('فهرست'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
