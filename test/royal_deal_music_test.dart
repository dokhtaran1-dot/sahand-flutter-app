import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahand_consortium/src/royal_deal_page.dart';
import 'package:sahand_consortium/src/royal_deal_case_reaction.dart';
import 'package:sahand_consortium/src/royal_deal_case_cinema.dart';
import 'package:sahand_consortium/src/royal_selected_case_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all five Royal Deal audio tracks are bundled offline', () async {
    final intro = await rootBundle.load('assets/audio/royal_deal_intro.mp3');
    final gameplay = await rootBundle.load('assets/audio/royal_deal_gameplay.mp3');
    final ring = await rootBundle.load('assets/audio/royal_deal_banker_ring.mp3');
    final good = await rootBundle.load('assets/audio/royal_deal_case_favorable.mp3');
    final bad = await rootBundle.load('assets/audio/royal_deal_case_unfavorable.mp3');
    expect(good.lengthInBytes, greaterThan(20000));
    expect(bad.lengthInBytes, greaterThan(20000));
    expect(ring.lengthInBytes, greaterThan(20000));
    expect(intro.lengthInBytes, greaterThan(100000));
    expect(gameplay.lengthInBytes, greaterThan(100000));
    expect(intro.lengthInBytes, isNot(gameplay.lengthInBytes));
  });

  test('approved Royal Crown music is bundled offline', () async {
    final crown = await rootBundle.load('assets/audio/royal_crown_theme.mp3');
    expect(crown.lengthInBytes, greaterThan(100000));
  });

  test('low-value removals improve the average; high-value or equal removals do not', () {
    expect(raisesRemainingAverage(10, [10, 100, 50000]), isTrue);
    expect(raisesRemainingAverage(50000, [10, 100, 50000]), isFalse);
    expect(raisesRemainingAverage(100, [10, 100, 190]), isFalse);
    expect(raisesRemainingAverage(10, [10]), isFalse);
  });

  test('game and opening cues do not request audio focus; music loops and stays on at results', () {
    final game = File('lib/src/royal_deal_page.dart').readAsStringSync();
    final intro = File('lib/src/royal_deal_intro_page.dart').readAsStringSync();
    for (final source in [game, intro]) {
      expect(source, contains('AndroidAudioFocus.none'));
      expect(source, contains('ReleaseMode.loop'));
    }
    final result = game.substring(game.indexOf('Future<void> _result('), game.indexOf('void dispose()'));
    expect(result, isNot(contains('_music.stop()')));
    expect(result, contains('_music.setVolume(_resultMusicVolume)'));
  });

  test('all three original case animation frames are bundled', () async {
    for (final path in RoyalDealCaseCinema.frames) {
      expect((await rootBundle.load(path)).lengthInBytes, greaterThan(20000));
    }
  });

  testWidgets('cinematic opening hides score until real reveal and fits compact screens', (tester) async {
    tester.view.physicalSize = const Size(320, 650);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Widget scene(int? value) => MaterialApp(
      home: Scaffold(body: RoyalDealCaseCinema(
        key: const ValueKey('same-case'), caseNumber: 3, value: value,
        favorable: value == null ? null : true, reduceMotion: false,
      )),
    );
    await tester.pumpWidget(scene(null));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const ValueKey('royal-case-revealed-value')), findsNothing);
    expect(find.byKey(const ValueKey('royal-case-ticket-value')), findsNothing);
    await tester.pumpWidget(scene(10));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('royal-case-revealed-value')), findsOneWidget);
    final ticket = find.byKey(const ValueKey('royal-case-ticket-value'));
    expect(ticket, findsOneWidget);
    expect(tester.widget<Text>(ticket).data, '10');
    expect(find.text('10'), findsNWidgets(2));
    expect(tester.getCenter(ticket).dy,
      lessThan(tester.getCenter(find.byKey(const ValueKey('royal-case-revealed-value'))).dy));
    expect(find.text('به نفع شما'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('case deadline chooses a legal case and banker deadline accepts offer',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: const RoyalDealPage(initialSoundOn: false),
    ));
    await tester.pump();
    expect(find.text('00:30'), findsOneWidget);
    final board = tester.getRect(find.byKey(const ValueKey('royal:fit-art')));
    const centers = [
      [154,315,470,628,787], [116,291,466,644,823],
      [104,291,469,643,827], [100,283,470,656,839],
    ];
    final targets = <Rect>[];
    for (var n=0; n<20; n++) {
      final hit = find.byWidgetPredicate((w) => w is Semantics &&
        w.properties.label == 'Case ${n+1}');
      expect(hit, findsOneWidget);
      final rect = tester.getRect(hit);
      final row = n ~/ 5;
      final center = board.topLeft + Offset(
        centers[row][n%5]*board.width/940,
        [385,535,710,917][row]*board.height/1672);
      expect(rect.contains(center), isTrue);
      expect(targets.any((other) => other.overlaps(rect)), isFalse);
      targets.add(rect);
    }
    await tester.pump(const Duration(seconds: 29));
    expect(find.text('00:01'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(RoyalSelectedCasePage), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('personal_case_continue')));
    await tester.tap(find.byKey(const ValueKey('personal_case_continue')));
    await tester.pumpAndSettle();
    expect(find.text('00:30'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      final legal = find.byWidgetPredicate((widget) =>
        widget is Semantics && RegExp(r'^Case [0-9]+$')
          .hasMatch(widget.properties.label ?? ''));
      expect(legal, findsWidgets);
      await tester.tap(legal.first);
      await tester.pumpAndSettle();
      await tester.pump();
    }
    expect(find.text('00:20'), findsOneWidget);
    await tester.pump(const Duration(seconds: 19));
    expect(find.text('00:01'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    for (var i = 0; i < 10 && find.textContaining('پیشنهاد بانکدار خودکار قبول شد').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('پیشنهاد بانکدار خودکار قبول شد'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
