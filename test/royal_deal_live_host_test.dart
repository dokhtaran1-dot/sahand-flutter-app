import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/royal_deal_live_host.dart';

void main() {
  test('host mesh anchors all patch edges, without affecting case buttons', () {
    for (final phase in [0.0, .125, .25, .5, .75, .875, 1.0]) {
      for (var i = 0; i <= 20; i++) {
        final p = i / 20;
        expect(RoyalDealHostMotion.displacement(0, p, phase), Offset.zero);
        expect(RoyalDealHostMotion.displacement(1, p, phase), Offset.zero);
        expect(RoyalDealHostMotion.displacement(p, 0, phase), Offset.zero);
        expect(RoyalDealHostMotion.displacement(p, 1, phase), Offset.zero);
      }
    }
    expect(RoyalDealHostMotion.region.top, greaterThan(240));
    expect(RoyalDealHostMotion.region.bottom, lessThanOrEqualTo(690));
  });

  test('head, torso and hand move smoothly but within a small range', () {
    for (final p in [const Offset(.49, .19), const Offset(.55, .65),
                     const Offset(.33, .53)]) {
      expect(RoyalDealHostMotion.displacement(p.dx, p.dy, 0), Offset.zero);
      expect(RoyalDealHostMotion.displacement(p.dx, p.dy, .25).distance,
        greaterThan(1));
      for (var i = 0; i <= 100; i++) {
        final d = RoyalDealHostMotion.displacement(p.dx, p.dy, i / 100);
        expect(d.distance, lessThan(30));
      }
    }
  });

  testWidgets('reduce motion does not start an endless animation', (tester) async {
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: const Scaffold(body: RoyalDealLiveHost(
        asset: 'assets/image/royal_deal_cinematic_approved.png',
      )),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('royal-deal-live-host')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
