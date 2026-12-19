import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/royal_find_difference_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('approved Difference and Banker media are available offline', () async {
    final music = await rootBundle.load('assets/audio/royal_difference_theme.mp3');
    final banker = await rootBundle.load('assets/image/royal_deal_banker_wide.webp');
    expect(music.lengthInBytes, greaterThan(100000));
    expect(banker.lengthInBytes, greaterThan(100000));
  });

  for (final size in const [Size(360, 640), Size(412, 915), Size(720, 780), Size(900, 520)]) {
    testWidgets('Difference fits both whole images without scroll at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(
        home: RoyalFindDifferencePage(initialSoundOn: false),
      ));
      await tester.pumpAndSettle();
      final first = find.byKey(const ValueKey('difference_original_photo'));
      final second = find.byKey(const ValueKey('difference_altered_photo'));
      final play = find.byKey(const ValueKey('difference_start'));
      expect(first, findsOneWidget);
      expect(second, findsOneWidget);
      expect(play, findsOneWidget);
      expect(find.byType(Scrollable), findsNothing);
      final a = tester.getRect(first);
      final b = tester.getRect(second);
      final control = tester.getRect(play);
      for (final rect in [a, b, control]) {
        expect(rect.left, greaterThanOrEqualTo(-.01));
        expect(rect.top, greaterThanOrEqualTo(-.01));
        expect(rect.right, lessThanOrEqualTo(size.width + .01));
        expect(rect.bottom, lessThanOrEqualTo(size.height + .01));
      }
      expect(a.overlaps(b), isFalse);
      expect(a.overlaps(control), isFalse);
      expect(b.overlaps(control), isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
