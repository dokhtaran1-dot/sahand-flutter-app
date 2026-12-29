import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/heritage_page.dart';

void main(){
 testWidgets('Only the four requested archive options are shown', (tester) async {
   await tester.pumpWidget(const MaterialApp(home:HeritagePage()));
   expect(find.byType(ListTile),findsNWidgets(3));
   expect(find.byKey(const Key('sc:history')),findsOneWidget);
   expect(find.text('فلسفه مدیریت مرگ'),findsOneWidget);
   expect(find.text('مجموعه اشعار'),findsOneWidget);
   await tester.tap(find.text('تحصیلات'));
   await tester.pumpAndSettle();
   expect(find.text('MBA'),findsOneWidget);
   expect(find.text('DALF C2'),findsOneWidget);
   expect(tester.takeException(),isNull);
 });
}
