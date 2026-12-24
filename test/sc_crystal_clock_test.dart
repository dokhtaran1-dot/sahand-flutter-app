import 'dart:math' as math;
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/sc_crystal_clock.dart';

void main() {
  test('clock hands follow actual device time with correct continuous angles', () {
    final midnight = ScClockAngles.at(DateTime(2026, 12, 24));
    expect(midnight.hour, 0);
    expect(midnight.minute, 0);
    expect(midnight.second, 0);
    final half = ScClockAngles.at(DateTime(2026, 12, 24, 6, 30, 30, 500));
    expect(half.second, closeTo(30.5 / 60 * 2 * math.pi, 1e-10));
    expect(half.minute, closeTo((30 + 30.5 / 60) / 60 * 2 * math.pi, 1e-10));
    expect(half.hour, closeTo((6 + (30 + 30.5 / 60) / 60) / 12 * 2 * math.pi, 1e-10));
    final same = ScClockAngles.at(DateTime(2026, 12, 24, 18, 30, 30, 500));
    expect(same.hour, half.hour);
  });
  testWidgets('all crystal dial gradients paint without runtime exceptions', (tester) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    expect(() => paintScCrystalClock(canvas, const ui.Offset(130, 130),
      DateTime(2026, 12, 24, 10, 10, 30), null), returnsNormally);
    final picture = recorder.endRecording();
    picture.dispose();
  });
  test('original owner medallion is bundled and live clock is connected to SC', () {
    expect(File('assets/image/R1_sc_owner_logo.webp').lengthSync(), 113336);
    final home = File('lib/src/home_page.dart').readAsStringSync();
    expect(home, contains('DateTime.now()'));
    expect(home, contains('paintScCrystalClock(canvas, center, clockTime, logo)'));
    expect(home, contains('R1_sc_owner_logo.webp'));
    expect(home, isNot(contains("TextSpan(text:'SC'")));
  });
}
