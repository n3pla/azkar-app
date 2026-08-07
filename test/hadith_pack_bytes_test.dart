import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:azkar_app/controllers/hadith_library_controller.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reproduces, off-device, the shape of asset data that broke the hadith
/// library on Android: a ByteData that is a *view* into a larger buffer.
///
/// `flutter test` loads assets as ByteData covering their buffer exactly, so
/// this condition never arises there naturally -- which is precisely why the
/// bug shipped.
void main() {
  final pack = Uint8List.fromList(gzip.encode(utf8.encode('a hadith pack')));

  test('pack bytes are read from the view, not the whole buffer', () {
    // The asset, sitting in the middle of a larger allocation with junk on
    // both sides -- how Android hands it over.
    const lead = 64;
    final backing = Uint8List(lead + pack.length + 128)..fillRange(0, lead, 0xAB);
    backing.setRange(lead, lead + pack.length, pack);
    final view = ByteData.view(backing.buffer, lead, pack.length);

    final bytes = HadithLibraryController.packBytes(view);

    expect(bytes, pack, reason: 'trailing/leading bytes leaked in');
    // The point of it all: this must still gunzip.
    expect(utf8.decode(gzip.decode(bytes)), 'a hadith pack');
  });

  test('an exactly-sized ByteData is unchanged', () {
    final bytes = HadithLibraryController.packBytes(
      ByteData.view(pack.buffer),
    );
    expect(bytes, pack);
  });
}
