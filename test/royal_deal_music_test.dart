import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahand_consortium/src/royal_deal_page.dart';
import 'package:sahand_consortium/src/royal_selected_case_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all three approved Royal Deal audio tracks are bundled offline', () async {
    final intro = await rootBundle.load('assets/audio/royal_deal_intro.mp3');
    final gameplay = await rootBundle.load('assets/audio/royal_deal_gameplay.mp3');
    final ring = await rootBundle.load('assets/audio/royal_deal_banker_ring.mp3');
    expect(ring.lengthInBytes, greaterThan(20000));
    expect(intro.lengthInBytes, greaterThan(100000));
    expect(gameplay.lengthInBytes, greaterThan(100000));
    expect(intro.lengthInBytes, isNot(gameplay.lengthInBytes));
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
    expect(find.textContaining('پیشنهاد بانکدار خودکار قبول شد'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
