/// A single chapter (surah) of the Quran.
class Surah {
  final int number;
  final String nameArabic;
  final String nameSimple;
  final String nameTranslated;
  final int versesCount;
  final String revelationPlace;

  const Surah({
    required this.number,
    required this.nameArabic,
    required this.nameSimple,
    required this.nameTranslated,
    required this.versesCount,
    required this.revelationPlace,
  });

  factory Surah.fromJson(Map<String, dynamic> json) => Surah(
    number: json['id'] as int,
    nameArabic: json['name_arabic'] as String,
    nameSimple: json['name_simple'] as String,
    nameTranslated:
        (json['translated_name'] as Map<String, dynamic>)['name'] as String,
    versesCount: json['verses_count'] as int,
    revelationPlace: json['revelation_place'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': number,
    'name_arabic': nameArabic,
    'name_simple': nameSimple,
    'translated_name': {'name': nameTranslated},
    'verses_count': versesCount,
    'revelation_place': revelationPlace,
  };
}

/// One translation available from api.quran.com, as offered in the picker.
class TranslationResource {
  final int id;
  final String name;
  final String authorName;
  final String languageName;

  const TranslationResource({
    required this.id,
    required this.name,
    required this.authorName,
    required this.languageName,
  });

  /// The scripts that read right to left, so the reader can set the direction
  /// of a translation it has never seen before.
  static const _rtlLanguages = {
    'arabic',
    'divehi',
    'hebrew',
    'kurdish',
    'pashto',
    'persian',
    'sindhi',
    'urdu',
    'uyghur',
  };

  bool get isRtl => _rtlLanguages.contains(languageName.toLowerCase());

  /// "Russian · Elmir Kuliev" -- language first, because that is what the
  /// reader is looking for.
  String get label {
    final language = languageName.isEmpty
        ? ''
        : languageName[0].toUpperCase() + languageName.substring(1);
    final who = authorName.isNotEmpty ? authorName : name;
    return who.isEmpty ? language : '$language · $who';
  }

  factory TranslationResource.fromJson(Map<String, dynamic> json) =>
      TranslationResource(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        authorName: json['author_name'] as String? ?? '',
        languageName: json['language_name'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'author_name': authorName,
    'language_name': languageName,
  };
}

/// A single verse (ayah) within a surah.
///
/// Deliberately carries no audio URL: recitation audio comes from QUL keyed by
/// the selected reciter, so keeping it here would bake one reciter's URLs into
/// the cached chapter JSON and replay them after the user switched.
class Ayah {
  final int surahNumber;
  final int verseNumber;
  final String verseKey;
  final String textUthmani;
  final String translation;

  const Ayah({
    required this.surahNumber,
    required this.verseNumber,
    required this.verseKey,
    required this.textUthmani,
    required this.translation,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) => Ayah(
    surahNumber: json['surah_number'] as int,
    verseNumber: json['verse_number'] as int,
    verseKey: json['verse_key'] as String,
    textUthmani: json['text_uthmani'] as String,
    translation: json['translation'] as String,
  );

  Map<String, dynamic> toJson() => {
    'surah_number': surahNumber,
    'verse_number': verseNumber,
    'verse_key': verseKey,
    'text_uthmani': textUthmani,
    'translation': translation,
  };
}

/// One word of an ayah, from the bundled `assets/quran/words` data.
///
/// [tajweed] holds the Arabic with inline `<rule class=...>` markup; the plain
/// Arabic is that string stripped (see `lib/utils/tajweed.dart`). Storing one
/// string keeps the plain and coloured renderings glyph-identical.
class QuranWord {
  final String tajweed;
  final String transliteration;
  final String translation;

  const QuranWord({
    required this.tajweed,
    required this.transliteration,
    required this.translation,
  });
}
