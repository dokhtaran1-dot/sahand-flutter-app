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
  testWidgets('Fit-screen mode shows the entire artwork with no vertical scroll', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    const artKey = Key('fit-screen-art');
    for (final size in const [Size(320,840), Size(412,915), Size(768,900), Size(900,768)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(MaterialApp(
        builder: (context,child) => MediaQuery(data: MediaQuery.of(context).copyWith(
          padding: const EdgeInsets.only(top: 28,bottom: 24)), child: child!),
        home: const Scaffold(body: RcArtworkViewport(
          artWidth: 941, artHeight: 1672, fitScreen: true,
          child: ColoredBox(key: artKey,color: Colors.green))),
      ));
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byKey(artKey));
      expect(rect.left, greaterThanOrEqualTo(-.01));
      expect(rect.top, greaterThanOrEqualTo(27.99));
      expect(rect.right, lessThanOrEqualTo(size.width+.01));
      expect(rect.bottom, lessThanOrEqualTo(size.height-24+.01));
      expect(rect.height/rect.width, closeTo(1672/941,.01));
      expect(find.byType(Scrollable), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
}
