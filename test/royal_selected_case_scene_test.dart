import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahand_consortium/src/royal_club_membership_page.dart';
import 'package:sahand_consortium/src/royal_selected_case_page.dart';

Widget _host({required bool reduce, required int number}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
    child: child!,
  ),
  home: Builder(builder: (context) => Scaffold(
    body: Center(child: TextButton(
      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => RoyalSelectedCasePage(caseNumber: number))),
      child: const Text('OPEN'),
    )),
  )),
);

void main() {
  testWidgets('registered name is engraved on the sealed selected case',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        RoyalClubMembershipPage.fullNameKey: 'حامد قنبری',
        'rc_display_name_v1': 'Other name',
      });
      await tester.pumpWidget(_host(reduce: true, number: 13));
      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('personal_case_number')), findsOneWidget);
      expect(find.text('13'), findsOneWidget);
      expect(find.text('چمدان حامد'), findsNWidgets(2));
      expect(find.text('50,000'), findsOneWidget);
      expect(find.text('تیکت سرگرمی · مبلغ واقعی چمدان هنوز محرمانه است'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('personal_case_continue')));
      await tester.tap(find.byKey(const ValueKey('personal_case_continue')));
      await tester.pumpAndSettle();
      expect(find.text('OPEN'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

  testWidgets('unregistered player has a numbered case, with motion',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_host(reduce: false, number: 5));
      await tester.tap(find.text('OPEN'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2200));
      expect(find.text('5'), findsOneWidget);
      expect(find.text('چمدان شما'), findsNWidgets(2));
      final button = tester.widget<FilledButton>(find.byKey(const ValueKey('personal_case_continue')));
      expect(button.onPressed, isNotNull);
      await tester.ensureVisible(find.byKey(const ValueKey('personal_case_continue')));
      await tester.tap(find.byKey(const ValueKey('personal_case_continue')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('OPEN'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
}
