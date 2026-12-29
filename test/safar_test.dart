import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/heritage_page.dart';

void main(){
 testWidgets('Only the four requested archive options are shown', (tester) async {
   await tester.pumpWidget(const MaterialApp(home:HeritagePage()));
   expect(find.byType(ListTile),findsNWidgets(2));
   expect(find.byKey(const Key('sc:history')),findsOneWidget);
   expect(find.text('فلسفه مدیریت مرگ'),findsOneWidget);
   expect(find.text('مجموعه اشعار'),findsOneWidget);
   await tester.tap(find.text('تحصیلات و سوابق'));
   await tester.pumpAndSettle();
   expect(find.textContaining('MBA'),findsOneWidget);
   await tester.scrollUntilVisible(find.textContaining('آیلتس ۸٫۵'),120);
   expect(find.textContaining('DALF C2'),findsOneWidget);
   expect(find.textContaining('آیلتس ۸٫۵'),findsOneWidget);
   await tester.scrollUntilVisible(find.text('مالکیت و مدیریت رویال مال تبریز'),180);
   expect(find.text('ریاست کنسرسیوم سهند'),findsOneWidget);
   await tester.pageBack();
   await tester.pumpAndSettle();
   await tester.tap(find.byKey(const Key('sc:book')));
   await tester.pumpAndSettle();
   expect(find.byType(PhilosophyBookPage),findsOneWidget);
   expect(find.text('۱. فلسفه مدیریت مرگ'),findsOneWidget);
   await tester.tap(find.byTooltip('فهرست کتاب'));
   await tester.pumpAndSettle();
   await tester.scrollUntilVisible(find.byKey(const ValueKey('chapter-8')),150,scrollable:find.byType(Scrollable).last);
   await tester.tap(find.byKey(const ValueKey('chapter-8')));
   await tester.pumpAndSettle();
   expect(find.text('۹. سخن پایانی'),findsOneWidget);
   expect(tester.takeException(),isNull);
 });
}

