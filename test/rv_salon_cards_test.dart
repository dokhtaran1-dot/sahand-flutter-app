import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/imperial_black_diamond_page.dart';
import 'package:sahand_consortium/src/reservation_page.dart';
import 'package:sahand_consortium/src/rv_salon_cards.dart';

const _root = 'https://royal-village-ame-du-poete.dokhtaran1.chatgpt.site';
const _stories = {
  'Salon Doré': '/stories/dore/',
  'Salon Jardin': '/stories/jardin/',
  'Salon Âme du Poète': '/',
};

Widget _host(Widget cards) => MaterialApp(
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: SingleChildScrollView(
      padding: const EdgeInsets.all(18), child: cards,
    )),
  ),
);

void main() {
  for (final width in [320.0, 720.0]) {
    testWidgets('Salon stories and reservation actions at width $width', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final opened = <String>[];
      final selected = <String>[];
      await tester.pumpWidget(_host(RvSalonCards(
        selected: 'Grand Salon',
        onSelected: selected.add,
        launcher: (url) async {
          opened.add(url.toString());
          return true;
        },
      )));
      for (final room in _stories.keys) {
        await tester.ensureVisible(find.byKey(ValueKey('rv:history:$room')));
        await tester.tap(find.byKey(ValueKey('rv:history:$room')));
        await tester.pump();
      }
      expect(opened, _stories.values.map((path) => '$_root$path').toList());
      expect(selected, isEmpty);
      for (final amount in [
        '۱۰٬۰۰۰٬۰۰۰ تومان / ۳ ساعت',
        '۱۲٬۰۰۰٬۰۰۰ تومان / ۳ ساعت',
        '۱۵٬۰۰۰٬۰۰۰ تومان / ۳ ساعت',
        '۲۰٬۰۰۰٬۰۰۰ تومان / ۱ ساعت',
      ]) {
        expect(find.text(amount), findsOneWidget);
      }
      await tester.ensureVisible(find.byKey(const ValueKey('rv:price:Salon Doré')));
      await tester.tap(find.byKey(const ValueKey('rv:price:Salon Doré')));
      await tester.pump();
      expect(selected, ['Salon Doré']);
      expect(opened, hasLength(3));
      expect(find.byKey(const ValueKey('rv:story:$imperialSalonName')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
      if (width < 400) return;
      await tester.ensureVisible(find.byKey(const ValueKey('rv:history:$imperialSalonName')));
      await tester.tap(find.byKey(const ValueKey('rv:history:$imperialSalonName')));
      await tester.pumpAndSettle();
      expect(find.byType(ImperialBlackDiamondPage), findsOneWidget);
      expect(find.byKey(const ValueKey('rv:imperial:cinema')), findsOneWidget);
      expect(selected, ['Salon Doré']);
      expect(opened, hasLength(3));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('The general form uses the picked salon', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: ReservationPage(salonName: 'Royal Village'),
    ));
    final price = find.byKey(const ValueKey('rv:price:Salon Doré'));
    await tester.ensureVisible(price);
    await tester.tap(price);
    await tester.pump();
    expect(tester.widget<DropdownButton<String>>(
        find.byType(DropdownButton<String>)).value, 'Salon Doré');
    expect(find.byKey(const ValueKey('rv:duration-slider')), findsOneWidget);
    expect(find.text('۲٬۵۰۰٬۰۰۰ تومان'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('A direct reservation only offers its own story', (tester) async {
    await tester.pumpWidget(_host(RvSalonCards(
      selected: 'Salon Doré', launcher: (_) async => false,
    )));
    expect(find.text('Jardin'), findsNothing);
    expect(find.text('RV Imperial Classique'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('rv:story:Salon Doré')));
    await tester.pumpAndSettle();
    expect(find.text('داستان سالن باز نشد. دوباره تلاش کنید.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('No additional rate for other rooms', (tester) async {
    await tester.pumpWidget(_host(const RvSalonCards(selected: 'Salon Noir')));
    expect(find.textContaining('تومان'), findsNothing);
  });
}
