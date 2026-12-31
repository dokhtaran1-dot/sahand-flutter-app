import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/home_page.dart';
import 'package:sahand_consortium/src/royal_club_explore_page.dart';
import 'package:sahand_consortium/src/royal_games_page.dart';
import 'package:sahand_consortium/src/royal_club_style.dart';
import 'package:sahand_consortium/src/heritage_page.dart';
import 'package:sahand_consortium/src/royal_village_page.dart';
import 'package:sahand_consortium/src/royal_mall_page.dart';

Widget app() => MaterialApp(theme: ThemeData.dark().copyWith(textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'PreviewSans')), builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!), home: const HomePage());
Future<void> loadImages(WidgetTester tester, BuildContext context, List<String> assets) async {
  await tester.runAsync(() async {
    for (final asset in assets) { await precacheImage(AssetImage(asset), context); }
  });
  await tester.pumpAndSettle();
}
void main() {
  test('Approved SC rotates and gently floats', () {
    final source = File('lib/src/home_page.dart').readAsStringSync();
    expect(source.contains("class _VerticalSpinningSc"), isTrue);
    expect(source.contains("const Duration(seconds: 22)"), isTrue);
    expect(source.contains("longitude + turn"), isTrue);
    expect(source.contains("const Duration(seconds: 8)"), isTrue);
    expect(source.contains("math.sin(hover.value"), isTrue);
    expect(source.contains("_VerticalSpinningSc(left:0,top:0,size:260)"), isTrue);
    expect(source.contains("const _ApprovedScGlint(left:"), isFalse);
    expect(source.contains("R1_home_palace_live.png"), isTrue);
  });
  test('Original RV room files and correct French labels are present', () {
    final entry = File('lib/src/royal_village_entry_page.dart').readAsStringSync();
    final gallery = File('lib/src/rv_gallery_page.dart').readAsStringSync();
    for (final item in {
      'Salon Âme du Poète': 'rv_real_poete.jpg',
      'Salon Jardin': 'rv_real_jardin.jpg',
      'Salon Lumière': 'rv_real_lumiere.jpg',
      'Salon Doré': 'rv_real_dore.jpg',
      'Salon Royal': 'rv_real_royal.jpg',
      'RV Lounge Impérial Classique': 'rv_real_imperial.jpg',
      'Salon Noir': 'rv_real_noir.jpg',
      'Salon Privé': 'rv_real_prive.png',
      'Grand Salon': 'RV_grand_salon_header.png',
    }.entries) {
      expect(File('assets/image/${item.value}').lengthSync(), greaterThan(100000));
      expect(entry, contains(item.value));
      expect(gallery, contains("'${item.key}', 'assets/image/${item.value}'"));
    }
  });
  test('Approved Grand Salon and Imperial collection assets are wired', () {
    final entry = File('lib/src/royal_village_entry_page.dart').readAsStringSync();
    expect(entry, contains("static const _grand = 'assets/image/RV_grand_salon_header.png'"));
    expect(entry, isNot(contains("label: const Text('مشاهدهٔ گالری')")));
    final imperial = File('lib/src/imperial_black_diamond_page.dart').readAsStringSync();
    for (final asset in ['imperial_fruit.webp', 'imperial_blue.webp', 'imperial_emerald.webp', 'imperial_hookah.webp']) {
      expect(File('assets/image/$asset').lengthSync(), greaterThan(100000));
      expect(imperial, contains(asset));
      expect(entry, isNot(contains(asset)));
    }
  });
  test('RV footer opens a separate approved-guest-only gallery', () {
    final entry = File('lib/src/royal_village_entry_page.dart').readAsStringSync();
    final guest = File('lib/src/rv_guest_memories_page.dart').readAsStringSync();
    expect(entry, contains("key: const Key('rv:guest-memories')"));
    expect(entry, contains('const RvGuestMemoriesPage()'));
    expect(guest, contains('assets/image/rv_guest_approved_'));
    expect(guest, contains('p.startsWith(RvGuestMemoriesPage.assetPrefix)'));
    expect(guest, isNot(contains('rv_real_')));
    expect(guest, contains('InteractiveViewer'));
  });
  test('Public archive excludes personal pages', () {
    final source=File('lib/src/heritage_page.dart').readAsStringSync();
    for(final value in ['_Reader','PresidentPage','_FatherPage','volumes.json','_OriginalPortrait','گالری شخصی']) {
      expect(source, isNot(contains(value)));
    }
  });
  test('All seven circular portal targets map to the original sections', () {
    final source = File('lib/src/home_page.dart').readAsStringSync();
    final mapping = <String, int>{};
    final pattern = RegExp(r"_OrbPortal\([^\n]*?label: '([^']+)'[^\n]*onTap: \(\) => open\((\d+)\)");
    for (final match in pattern.allMatches(source)) {
      mapping[match.group(1)!] = int.parse(match.group(2)!);
    }
    expect(mapping, <String, int>{
      'RM': 0, 'RC': 1, 'RV': 2, 'SC': 6,
      'RE': 3, 'RS': 4, 'RH': 5,
    });
  });
  setUpAll(() async {
    final font = File('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf');
    if (await font.exists()) {
      final loader = FontLoader('PreviewSans')..addFont(Future.value(ByteData.sublistView(await font.readAsBytes())));
      await loader.load();
    }
  });
  testWidgets('Approved home: all portals fit and heritage is reachable', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(app());
    await loadImages(tester, tester.element(find.byType(HomePage)), ['assets/image/R1_home_palace_live.png', 'assets/image/R1_sc_atlas.png']);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byKey(const Key('home:full-viewport'))).height, closeTo(844, .01));
    expect(find.byKey(const Key('home:riyal-store')), findsOneWidget);
    // Visual anchor: the separate SC texture must exist for vertical-axis spin.
    expect(find.byKey(const Key('orb:SC')), findsOneWidget);
    for (final portal in ['RM', 'RC', 'RV', 'SC', 'RE', 'RS', 'RH']) {
      expect(find.byKey(Key('orb:' + portal)), findsOneWidget, reason: 'Missing restored orb: $portal');
    }
    expect(find.byWidgetPredicate((w) => w is RoyalTouchTarget && w.label.startsWith('ENTER ')), findsNothing);
    await tester.tap(find.byKey(const Key('orb:RM')));
    await tester.pumpAndSettle();
    expect(find.byType(RoyalMallPage), findsOneWidget);
    Navigator.of(tester.element(find.byType(RoyalMallPage))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('orb:SC')));
    await tester.pumpAndSettle();
    expect(find.byType(HeritagePage), findsOneWidget);
    await loadImages(tester, tester.element(find.byType(HeritagePage)), ['assets/image/R1_sc_owner_logo.webp']);
    expect(tester.getRect(find.byKey(const Key('heritage:full-viewport'))).height, closeTo(844, .01));
    final scroll = tester.state<ScrollableState>(find.descendant(
      of: find.byType(HeritagePage), matching: find.byType(Scrollable)));
    expect(scroll.position.maxScrollExtent, 0);
    expect(find.byKey(const Key('sc:history')), findsNothing);
    expect(find.text('CONTACT US'), findsOneWidget);
    expect(find.textContaining('hamed@'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Home and Heritage fill tall and wide Fold viewports even with Android insets', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final size in [const Size(375, 900), const Size(760, 900)]) {
      tester.view.physicalSize = size;
      for (final heritage in [false, true]) {
        await tester.pumpWidget(MaterialApp(builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true,
            padding: const EdgeInsets.only(top: 28, bottom: 24),
            viewPadding: const EdgeInsets.only(top: 28, bottom: 24)), child: child!),
          home: heritage ? const HeritagePage() : const HomePage()));
        await tester.pump();
        if (!heritage) {
          final orbs = <Rect>[];
          for (final id in ['RM','RC','RV','SC','RE','RS','RH']) {
            final rect = tester.getRect(find.byKey(Key('orb:$id')));
            expect(rect.width, closeTo(rect.height,.01));
            expect(rect.top, greaterThanOrEqualTo(28));
            expect(rect.bottom, lessThanOrEqualTo(size.height-24));
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.right, lessThanOrEqualTo(size.width));
            expect(orbs.any((other)=>other.overlaps(rect)), isFalse);
            orbs.add(rect);
          }
        }
        final canvas = find.byKey(Key(heritage ? 'heritage:full-viewport' : 'home:full-viewport'));
        expect(canvas, findsOneWidget);
        final rect = tester.getRect(canvas);
        expect(rect.left, closeTo(0, .01));
        expect(rect.top, closeTo(0, .01));
        expect(rect.width, closeTo(size.width, .01));
        expect(rect.height, closeTo(size.height, .01));
      }
    }
  });
  testWidgets('RV ENTER opens readable salon selection on a small phone', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(app());
    await loadImages(tester, tester.element(find.byType(HomePage)), ['assets/image/R1_home_palace_live.png', 'assets/image/R1_sc_atlas.png']);
    await tester.tap(find.byKey(const Key('orb:RV')));
    await tester.pumpAndSettle();
    expect(find.byType(RoyalVillagePage), findsOneWidget);
    await loadImages(tester, tester.element(find.byType(RoyalVillagePage)), ['Grand_Salon_Original.png', 'salon_gallery/lumiere/design_01.webp', 'salon_gallery/noir/design_01.webp', 'salon_gallery/jardin/design_01.webp', 'salon_gallery/prive/design_01.webp', 'salon_gallery/imperial/design_01.webp', 'salon_gallery/dore/design_01.webp', 'salon_gallery/ame_du_poete/design_01.webp', 'salon_gallery/royal/design_01.webp'].map((p) => 'assets/image/$p').toList());
    expect(find.text('رزرو میز و سالن'), findsOneWidget);
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.byType(RoyalVillagePage))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Royal Club internal menus use the profile style and remain interactive', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: RoyalClubExplorePage()));
    await tester.pumpAndSettle();
    expect(find.byType(RcScaffold), findsOneWidget);
    final games = find.text('بازی‌های رویال');
    await tester.ensureVisible(games);
    await tester.tap(games);
    await tester.pumpAndSettle();
    expect(find.byType(RoyalGamesPage), findsOneWidget);
    expect(find.byKey(const ValueKey('rc-games:deal')), findsOneWidget);
    expect(find.byKey(const ValueKey('rc-games:rewards')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  test('Luxury membership and privileges use the approved photographic header', () {
    expect(File('assets/image/royal_club_membership_luxury.webp').lengthSync(), greaterThan(100000));
    expect(File('lib/src/royal_club_membership_page.dart').readAsStringSync(), contains('RoyalClubLuxuryBanner'));
    expect(File('lib/src/royal_club_privileges_page.dart').readAsStringSync(), contains('RoyalClubLuxuryBanner'));
  });
  testWidgets('Approved luxury Royal Club menu keeps all six live targets on screen', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final size in const [Size(320,840), Size(412,915), Size(760,900)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const MaterialApp(home: RoyalGamesPage()));
      await tester.pumpAndSettle();
      expect(find.byType(Scrollable), findsNothing);
      for (final id in ['store','deal','crown','difference','top10','rewards']) {
        final target = find.byKey(ValueKey('rc-games:$id'));
        expect(target, findsOneWidget);
        final rect = tester.getRect(target);
        expect(rect.left, greaterThanOrEqualTo(-.01));
        expect(rect.top, greaterThanOrEqualTo(-.01));
        expect(rect.right, lessThanOrEqualTo(size.width + .01));
        expect(rect.bottom, lessThanOrEqualTo(size.height + .01));
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

}



