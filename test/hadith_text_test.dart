import 'package:azkar_app/models/hadith.dart';
import 'package:flutter_test/flutter_test.dart';

/// The `¤` marker in the upstream Tohed export must never reach the reader.
/// Strings here are copied verbatim out of the bundled packs.
void main() {
  Hadith row({String arabic = '', String english = '', String takhreej = ''}) =>
      Hadith.fromRow({
        'hadith_id': 1,
        'subchapter_id': 2,
        'number': '15',
        'hadith_number': '15',
        'arabic': arabic,
        'english': english,
        'takhreej': takhreej,
      });

  test('splits a dua transliteration from its translation', () {
    final h = row(
      english:
          "Al-ḥamdu lillāhil-ladhī `āfānī fī jasadī, wa radda `alayya rūḥī, "
          "wa 'adhina lī bidhikrihi. "
          '¤---------------------------------¤ '
          'Praise is to Allah Who gave strength to my body and returned my '
          'soul to me and permitted me to remember Him.',
    );

    expect(h.transliteration, startsWith('Al-ḥamdu lillāhil-ladhī'));
    expect(h.transliteration, endsWith('bidhikrihi.'));
    expect(h.english, startsWith('Praise is to Allah'));
    expect(h.english, endsWith('remember Him.'));
    expect(h.transliteration, isNot(contains('¤')));
    expect(h.english, isNot(contains('¤')));
    expect(h.english, isNot(contains('---')));
  });

  test('handles the whitespace variants of the separator', () {
    for (final rule in [
      '¤---------------------------------¤',
      ' ¤---------------------------------¤ ',
      '¤ --------------------------------- ¤',
    ]) {
      final h = row(english: 'Bismillāh. ${rule}In the name of Allah.');
      expect(h.transliteration, 'Bismillāh.', reason: rule);
      expect(h.english, 'In the name of Allah.', reason: rule);
    }
  });

  test('a bare marker becomes the line break it stands for', () {
    final h = row(
      arabic: 'يَقُولُ: ¤ إِنِّي لَهَا بَعِيرُهَا الْمُذَلَّلُ ¤ إِنْ أُذْعِرَتْ',
      takhreej: 'أخرجه الطبراني ¤ سعدالأغطش لین الحدیث',
    );

    expect(h.arabic, isNot(contains('¤')));
    expect(h.arabic.split('\n').length, 3);
    expect(h.takhreej, 'أخرجه الطبراني\nسعدالأغطش لین الحدیث');
  });

  test('text without a marker is left alone, only trimmed', () {
    final h = row(english: '  Actions are judged by intentions.  ');
    expect(h.english, 'Actions are judged by intentions.');
    expect(h.transliteration, isEmpty);
  });
}
