import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahand_consortium/src/royal_prize_tv.dart';
import 'package:sahand_consortium/src/royal_rewards_page.dart';

const _products = [
  'iPhone 18 Pro Max', 'iPhone 17 Pro Max', 'iPhone 17',
  'Galaxy Z Fold8 Ultra', 'Galaxy Z Fold8', 'Galaxy S26 Ultra',
  'Galaxy Z Flip8', 'Galaxy Z Flip7', 'PlayStation 5',
  'PS5 HD Camera', 'DJI Avata 2',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('all catalogue photos and original treasury artwork are available offline', () async {
    for (final name in _products) {
      expect((await rootBundle.load(rcPrizePhotoAsset(name))).lengthInBytes,
        greaterThan(1000), reason: name);
    }
    for (final asset in [
      'royal_rewards_treasury.webp', 'royal_rewards_discount40.webp',
      'royal_rewards_discount50.webp', 'royal_rewards_discount70.webp',
      'royal_leaderboard_champions.webp', 'rv_real_imperial.jpg',
      'rv_real_grand.png', 'rv_real_poete.jpg',
    ]) {
      expect((await rootBundle.load('assets/image/$asset')).lengthInBytes,
        greaterThan(1000), reason: asset);
    }
  });

  test('updated RC targets match the approved catalogue values', () {
    const expected = <String, String>{
      'iPhone 17 Pro Max': '۶۰۰٬۰۰۰',
      'iPhone 17': '۵۰۰٬۰۰۰',
      'Galaxy Z Fold8': '۸۰۰٬۰۰۰',
      'Galaxy Z Flip8': '۶۰۰٬۰۰۰',
      'PS5 HD Camera': '۲۵۰٬۰۰۰',
      'RV Lounge Impérial Classique': '۲۰۰٬۰۰۰',
      'ناهار دونفره': '۵۰٬۰۰۰',
      'اتاق Âme du Poète · ۲ نفر': '۱۰۰٬۰۰۰',
    };
    for (final entry in expected.entries) {
      final reward = RoyalRewardsPage.grand.singleWhere((r) => r.name == entry.key);
      expect(reward.tickets, entry.value, reason: entry.key);
    }
    expect(RoyalRewardsPage.grand.singleWhere((r) => r.name == 'ناهار دونفره').brand, 'ULTRA EX');
    expect(RoyalRewardsPage.grand.singleWhere((r) => r.name == 'اتاق Âme du Poète · ۲ نفر').brand, 'ULTRA EX VIP');
    expect(RoyalRewardsPage.grand.singleWhere((r) => r.name == 'PlayStation 5').tickets,
      '۳۰۰٬۰۰۰');
  });

  testWidgets('all product categories can be browsed and open genuine draft reward details', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: RoyalRewardsPage()));
    await tester.pumpAndSettle();
    final grid = find.byKey(const ValueKey('rc:all-rewards-grid'));
    expect(grid, findsOneWidget);
    expect(find.text('iPhone 18 Pro Max'), findsOneWidget);
    final scroll = find.descendant(of: grid, matching: find.byType(Scrollable));
    final camera = find.byKey(const ValueKey('rc:reward:PS5 HD Camera'));
    await tester.scrollUntilVisible(camera, 200, scrollable: scroll);
    await tester.pumpAndSettle();
    await tester.tap(camera);
    await tester.pumpAndSettle();
    expect(find.text('ROYAL GOAL'), findsOneWidget);
    expect(find.text('PS5 HD Camera'), findsOneWidget);
    expect(find.text('250,000'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('تخفیف‌ها'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rc:discount-grid')), findsOneWidget);
    for (final discount in ['۴۰٪ تخفیف', '۵۰٪ تخفیف', '۷۰٪ تخفیف']) {
      expect(find.byKey(ValueKey('rc:reward:$discount')), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
