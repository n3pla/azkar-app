import 'package:azkar_app/data/quran_search_index.dart';
import 'package:flutter_test/flutter_test.dart';

/// The offline ayah search, against the real bundled index.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('finds an ayah by its meaning in the English glosses', () async {
    final hits = await QuranSearchIndex.search('believers successful');
    expect(hits.map((h) => h.verseKey), contains('23:1'));
  });

  test('finds an ayah by Arabic typed without diacritics', () async {
    final hits = await QuranSearchIndex.search('المومنون');
    expect(hits.map((h) => h.verseKey), contains('23:1'));
  });

  test('all the words have to be there', () async {
    final hits = await QuranSearchIndex.search('believers spaceship');
    expect(hits, isEmpty);
  });

  test('an empty query returns nothing rather than everything', () async {
    expect(await QuranSearchIndex.search('   '), isEmpty);
  });

  test('the index covers the whole Quran, not just the first surahs', () async {
    // Hitting the cap on a common word proves it is not a stub; a hit in the
    // last surah proves all 114 files went in.
    expect(await QuranSearchIndex.search('Allah', limit: 500), hasLength(500));

    final last = await QuranSearchIndex.search('mankind king', limit: 500);
    expect(last.map((h) => h.verseKey), contains('114:2'));
  });
}
