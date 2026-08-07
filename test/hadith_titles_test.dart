import 'package:azkar_app/models/hadith.dart';
import 'package:flutter_test/flutter_test.dart';

/// 19 chapters and 427 sub-chapters in the corpus carry no title in either
/// language (almost all in Sahih Ibn Khuzaymah). Without a fallback they render
/// as blank rows that look broken and untappable.
void main() {
  HadithChapter chapter({String en = '', String ar = '', String number = '7'}) =>
      HadithChapter(id: 1, number: number, titleEn: en, titleAr: ar);

  HadithSubchapter subchapter({
    String en = '',
    String ar = '',
    String number = '7',
  }) => HadithSubchapter(id: 1, number: number, titleEn: en, titleAr: ar);

  group('HadithChapter.displayTitle', () {
    test('prefers English', () {
      final c = chapter(en: 'The Book of Revelation', ar: 'كتاب بدء الوحي');
      expect(c.displayTitle, 'The Book of Revelation');
      expect(c.displayIsArabic, isFalse);
    });

    test('falls back to Arabic, flagged for RTL', () {
      final c = chapter(ar: 'كتاب بدء الوحي');
      expect(c.displayTitle, 'كتاب بدء الوحي');
      expect(c.displayIsArabic, isTrue);
    });

    test('falls back to the number when untitled in both languages', () {
      final c = chapter(number: '26');
      expect(c.displayTitle, '26');
      expect(c.displayIsArabic, isFalse);
    });

    test('is never empty as long as a number exists', () {
      // Verified against every pack: no untitled row lacks a number.
      expect(chapter(number: '1').displayTitle, isNotEmpty);
    });
  });

  group('HadithSubchapter.displayTitle', () {
    test('follows the same fallback chain', () {
      expect(subchapter(en: 'Chapter. How it started').displayTitle,
          'Chapter. How it started');
      expect(subchapter(ar: 'باب').displayTitle, 'باب');
      expect(subchapter(number: '509').displayTitle, '509');
    });
  });

  group('Hadith.grades', () {
    test('lists only the gradings that are present', () {
      const h = Hadith(
        id: 1,
        subchapterId: 1,
        number: '1',
        hadithNumber: '1',
        arabic: '',
        english: '',
        gradeGeneral: 'Sahih',
        gradeAlbani: '',
        reference: '',
        takhreej: '',
      );
      expect(h.grades, ['Sahih']);
    });

    test('is empty when a hadith carries no grading', () {
      const h = Hadith(
        id: 1,
        subchapterId: 1,
        number: '1',
        hadithNumber: '1',
        arabic: '',
        english: '',
        gradeGeneral: '',
        gradeAlbani: '',
        reference: '',
        takhreej: '',
      );
      expect(h.grades, isEmpty);
    });
  });
}
