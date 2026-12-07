import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/royal_club_style.dart';

void main() {
  testWidgets('Approved art keeps its aspect ratio and full width on foldables',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const artKey = Key('test-art');
    for (final size in const [Size(320, 840), Size(412, 915),
      Size(768, 900), Size(900, 768)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const MaterialApp(home: Scaffold(
        body: RcArtworkViewport(artWidth: 941, artHeight: 1672,
          child: ColoredBox(key: artKey, color: Colors.green)),
      )));
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byKey(artKey));
      expect(rect.width, closeTo(size.width, 0.01));
      expect(rect.height / rect.width, closeTo(1672 / 941, 0.01));
      expect(tester.takeException(), isNull);
      if (rect.height > size.height) {
        final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
        scroll.position.jumpTo(scroll.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byKey(artKey)).bottom,
          lessThanOrEqualTo(size.height + 1));
      }
    }
  });
}
