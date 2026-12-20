import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/rv_digital_menu_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the QR image is a local asset for the owner-supplied URL', () async {
    expect(RvDigitalMenuCard.menuUrl, 'https://sahand-consortium.com/rv/menu.html');
    expect((await rootBundle.load(RvDigitalMenuCard.qrAsset)).lengthInBytes,
      greaterThan(1000));
  });

  testWidgets('menu opens exact URL and scan poster can be expanded', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final opened = <Uri>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(16),
        child: RvDigitalMenuCard(launcher: (uri) async {
          opened.add(uri);
          return true;
        }),
      ))),
    ));
    final link = find.byKey(const ValueKey('rv:menu-link'));
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(opened.single.toString(), RvDigitalMenuCard.menuUrl);

    await tester.tap(find.byKey(const ValueKey('rv:menu-qr')));
    await tester.pumpAndSettle();
    expect(find.byType(RvMenuQrPage), findsOneWidget);
    expect(find.byKey(const ValueKey('rv:menu-full-qr')), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('rv:menu-full-qr'))).width,
      greaterThan(220));
    final fullLink = find.byKey(const ValueKey('rv:menu-full-link'));
    await tester.ensureVisible(fullLink);
    await tester.tap(fullLink);
    await tester.pumpAndSettle();
    expect(opened.length, 2);
    expect(opened.last.toString(), RvDigitalMenuCard.menuUrl);
    expect(tester.takeException(), isNull);
  });
}
