import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('both approved Royal Deal audio tracks are bundled offline', () async {
    final intro = await rootBundle.load('assets/audio/royal_deal_intro.mp3');
    final gameplay = await rootBundle.load('assets/audio/royal_deal_gameplay.mp3');
    expect(intro.lengthInBytes, greaterThan(100000));
    expect(gameplay.lengthInBytes, greaterThan(100000));
    expect(intro.lengthInBytes, isNot(gameplay.lengthInBytes));
  });
}
