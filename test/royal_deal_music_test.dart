import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahand_consortium/src/royal_deal_page.dart';
import 'package:sahand_consortium/src/royal_deal_case_reaction.dart';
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
