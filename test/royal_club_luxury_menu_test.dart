import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/royal_club_game_page.dart';

void main() {
  testWidgets('Luxury bilingual Royal Club menu preserves all six destinations on a compact phone', (tester) async {
    tester.view.physicalSize = const Size(340, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    int? selected;
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.25)),
        child: child!,
      ),
      home: Scaffold(body: RoyalClubMenuPanel(onSelected: (index) => selected = index)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('ROYAL CLUB'), findsOneWidget);
    for(final label in ['MEMBERSHIP','RC TICKET STORE','ROYAL GAMES','MEMBER PRIVILEGES','PHOTO ALBUM','MY PROFILE']) {
      expect(find.text(label), findsOneWidget);
    }
    for(var index=0; index<6; index++) {
      final tile = find.byKey(ValueKey('rc:menu:$index'));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      expect(selected, index);
      expect(tester.takeException(), isNull);
    }
  });
}
