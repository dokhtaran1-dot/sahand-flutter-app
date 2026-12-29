import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/heritage_page.dart';

void main(){
 testWidgets('Only contact links remain under SC', (tester) async {
   await tester.pumpWidget(const MaterialApp(home: HeritagePage()));
   expect(find.byType(ListTile), findsNWidgets(4));
   expect(find.byType(Image), findsOneWidget);
   for (final value in ['sahand-consortium.com','@the_royalmall','@royallvillage_official','hamed@sahand-consortium.com']) {
     expect(find.text(value), findsOneWidget);
   }
   expect(find.text('فلسفه مدیریت مرگ'), findsNothing);
   expect(tester.takeException(), isNull);
 });
}
