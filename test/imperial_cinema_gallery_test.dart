import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/imperial_cinema_gallery.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All nine unique Imperial videos are bundled as offline MP4 assets', () async {
    expect(imperialCinemaClips, hasLength(9));
    expect(imperialCinemaClips.toSet(), hasLength(9));
    for (final path in imperialCinemaClips) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(1024), reason: path);
      expect(String.fromCharCodes(data.buffer.asUint8List(data.offsetInBytes + 4, 4)),
          'ftyp', reason: path);
    }
  });
}
