import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/imperial_cinema_gallery.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Single continuous Imperial cinema asset is bundled as offline MP4', () async {
    expect(imperialCinemaClips, hasLength(1));
    expect(imperialCinemaClips.toSet(), hasLength(1));
    for (final path in imperialCinemaClips) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(1024), reason: path);
      expect(String.fromCharCodes(data.buffer.asUint8List(data.offsetInBytes + 4, 4)),
          'ftyp', reason: path);
    }
  });
}
