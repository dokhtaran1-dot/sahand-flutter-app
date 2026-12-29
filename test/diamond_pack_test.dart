import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/royal_loyalty_page.dart';

void main() {
  testWidgets('Diamond follows Black VIP on narrow and wide layouts', (tester) async {
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for(final size in [const Size(360,780),const Size(760,850),const Size(880,500)]) {
      tester.view.physicalSize=size;
      await tester.pumpWidget(const MaterialApp(home:RoyalLoyaltyPage()));
      await tester.pumpAndSettle();
      final black=tester.getRect(find.byKey(const ValueKey('store:pack:BLACK VIP')));
      final diamond=tester.getRect(find.byKey(const ValueKey('store:pack:DIAMOND')));
      if(size.width>size.height){
        expect(diamond.left,greaterThan(black.right));
      }else{
        expect(diamond.top,greaterThan(black.bottom));
      }
      expect(diamond.bottom,lessThanOrEqualTo(size.height));
      expect(find.text('DIAMOND'),findsOneWidget);
      expect(tester.takeException(),isNull);
    }
  });
}
