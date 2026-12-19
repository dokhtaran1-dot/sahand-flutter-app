import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahand_consortium/src/royal_leaderboard_page.dart';

Widget _app() => MaterialApp(
  theme: ThemeData.dark(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child!,
  ),
  home: const RoyalLeaderboardPage(),
);

void main() {
  testWidgets('Empty leaderboard has three podium slots without invented scores', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.text('بدون امتیاز'), findsNWidgets(3));
    expect(find.text('—'), findsNWidgets(3));
    expect(find.byKey(const ValueKey('leaderboard-rank:1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Podium shows actual scores and updates when filtering', (tester) async {
    SharedPreferences.setMockInitialValues({
      'rc_local_scores_v1': jsonEncode([
        {'name': 'Hamed', 'deal': 500, 'crown': 0, 'difference': 0, 'firstPlayed': 1},
        {'name': 'Royal', 'deal': 0, 'crown': 200, 'difference': 0, 'firstPlayed': 2},
        {'name': 'Player', 'deal': 50, 'crown': 0, 'difference': 0, 'firstPlayed': 3},
      ]),
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const ValueKey('leaderboard-rank:1')),
      matching: find.text('Hamed')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('leaderboard-filter:crown')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const ValueKey('leaderboard-rank:1')),
      matching: find.text('Royal')), findsOneWidget);
    expect(find.text('Hamed'), findsNothing);
    expect(find.text('بدون امتیاز'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
