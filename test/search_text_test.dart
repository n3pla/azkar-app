import 'package:azkar_app/utils/search_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('surah names', () {
    test('spelling variants of the same name fold together', () {
      for (final spelling in ['Ya-Sin', 'ya sin', 'YaSin', 'yaseen', 'Yā-Sīn']) {
        expect(surahNumberFor(spelling), 36, reason: spelling);
      }
      for (final spelling in [
        "Al-Mu'minun",
        'al mumineen',
        'MUMINUN',
        'muminoon',
      ]) {
        expect(surahNumberFor(spelling), 23, reason: spelling);
      }
    });

    test('a surah number is a valid search', () {
      expect(surahNumberFor('36'), 36);
      expect(surahNumberFor('1'), 1);
      expect(surahNumberFor('114'), 114);
      expect(surahNumberFor('115'), isNull);
      expect(surahNumberFor('0'), isNull);
    });

    test('a prefix resolves to the first surah that matches', () {
      expect(surahNumberFor('fati'), 1);
      expect(surahNumberFor('kah'), 18);
    });

    test('the English name works too', () {
      expect(surahNumberFor('the cave'), 18);
      expect(surahNumberFor('believers'), 23);
    });

    test('nonsense resolves to nothing', () {
      expect(surahNumberFor('zzzzq'), isNull);
      expect(surahNumberFor('   '), isNull);
    });
  });

  group('folding', () {
    test('Arabic loses its harakat and its hamza forms', () {
      // The reader types the bare letters; the mushaf carries every mark.
      expect(foldTight('ٱلْمُؤْمِنُونَ'), foldTight('المومنون'));
      expect(foldTight('الفاتحة'), foldTight('الفاتحه'));
      expect(foldTight('إِنَّآ'), foldTight('انا'));
    });

    test('folded names still match by substring', () {
      expect(foldTight('Al-Fatihah').contains(foldTight('fatih')), isTrue);
      expect(foldTight('An-Nas').contains(foldTight('nas')), isTrue);
    });
  });

  group('matchesAllWords', () {
    const ayah = 'Certainly will the believers have succeeded:';

    test('matches words in any order, not as one substring', () {
      expect(matchesAllWords(ayah, 'believers succeed'), isTrue);
      expect(matchesAllWords(ayah, 'succeeded believers'), isTrue);
      expect(matchesAllWords(ayah, 'believers certainly'), isTrue);
    });

    test('every word has to be there', () {
      expect(matchesAllWords(ayah, 'believers camel'), isFalse);
    });

    test('an empty query matches nothing', () {
      expect(matchesAllWords(ayah, '   '), isFalse);
      expect(matchesAllWords('', 'believers'), isFalse);
    });

    test('Arabic matches without diacritics', () {
      expect(matchesAllWords('قَدۡ أَفۡلَحَ ٱلۡمُؤۡمِنُونَ', 'المومنون'), isTrue);
      expect(matchesAllWords('قَدۡ أَفۡلَحَ ٱلۡمُؤۡمِنُونَ', 'افلح'), isTrue);
    });
  });
}
