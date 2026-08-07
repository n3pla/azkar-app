/// One hadith collection, as described by `assets/hadith/books.json`.
///
/// [bytes] and [sha] describe the *gzipped* download; [sha] is the version
/// identity used to offer an update, not an on-device checksum.
class HadithBook {
  final String slug;
  final String nameEn;
  final String nameAr;
  final String authorEn;
  final int hadithCount;
  final int chapterCount;
  final int bytes;
  final String sha;

  const HadithBook({
    required this.slug,
    required this.nameEn,
    required this.nameAr,
    required this.authorEn,
    required this.hadithCount,
    required this.chapterCount,
    required this.bytes,
    required this.sha,
  });

  factory HadithBook.fromJson(Map<String, dynamic> json) => HadithBook(
    slug: json['slug'] as String,
    nameEn: json['nameEn'] as String? ?? '',
    nameAr: json['nameAr'] as String? ?? '',
    authorEn: json['authorEn'] as String? ?? '',
    hadithCount: json['hadithCount'] as int? ?? 0,
    chapterCount: json['chapterCount'] as int? ?? 0,
    bytes: json['bytes'] as int? ?? 0,
    sha: json['sha'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'nameEn': nameEn,
    'nameAr': nameAr,
    'authorEn': authorEn,
    'hadithCount': hadithCount,
    'chapterCount': chapterCount,
    'bytes': bytes,
    'sha': sha,
  };
}

/// A kitab within a book.
class HadithChapter {
  final int id;
  final String number;
  final String titleEn;
  final String titleAr;

  const HadithChapter({
    required this.id,
    required this.number,
    required this.titleEn,
    required this.titleAr,
  });

  /// Some collections carry untitled chapters (19 in Sahih Ibn Khuzaymah), so
  /// fall back to the number rather than rendering a blank, dead-looking row.
  String get displayTitle => titleEn.isNotEmpty
      ? titleEn
      : titleAr.isNotEmpty
      ? titleAr
      : number;

  /// Whether [displayTitle] is Arabic, so the row can set its direction.
  bool get displayIsArabic => titleEn.isEmpty && titleAr.isNotEmpty;

  factory HadithChapter.fromRow(Map<String, Object?> row) => HadithChapter(
    id: row['chapter_id'] as int,
    number: row['number'] as String? ?? '',
    titleEn: row['title_en'] as String? ?? '',
    titleAr: row['title_ar'] as String? ?? '',
  );
}

/// A bab within a kitab.
class HadithSubchapter {
  final int id;
  final String number;
  final String titleEn;
  final String titleAr;

  const HadithSubchapter({
    required this.id,
    required this.number,
    required this.titleEn,
    required this.titleAr,
  });

  /// 427 sub-chapters across the corpus have no title at all -- see
  /// [HadithChapter.displayTitle].
  String get displayTitle => titleEn.isNotEmpty
      ? titleEn
      : titleAr.isNotEmpty
      ? titleAr
      : number;

  bool get displayIsArabic => titleEn.isEmpty && titleAr.isNotEmpty;

  factory HadithSubchapter.fromRow(Map<String, Object?> row) =>
      HadithSubchapter(
        id: row['subchapter_id'] as int,
        number: row['number'] as String? ?? '',
        titleEn: row['title_en'] as String? ?? '',
        titleAr: row['title_ar'] as String? ?? '',
      );
}

/// The upstream Tohed export carries `¤` as a plain-text control marker that
/// was never meant to reach a reader:
///
///   * `¤---------------------------------¤` separates a dua's transliteration
///     from its translation inside one `english` value (245 of Hisnul Muslim's
///     280 duas -- the stray line the reader used to show mid-paragraph).
///   * a bare `¤` ends a line: a hemistich of poetry in `arabic` (489 rows),
///     or a segment of a takhreej note (12 033 rows).
///
/// So: split on the first, turn the second into the line break it stands for.
final _translitRule = RegExp(r'¤\s*-{3,}\s*¤');
final _lineMarker = RegExp(r'[ \t]*¤[ \t]*');

String cleanHadithText(String raw) => raw
    .replaceAll(_lineMarker, '\n')
    .replaceAll(RegExp(r'\n{3,}'), '\n\n')
    .trim();

/// A single hadith.
///
/// [number] is the display and lookup number; [hadithNumber] is the internal
/// one, kept only because the explanations table joins on it.
class Hadith {
  final int id;
  final int chapterId;
  final int subchapterId;
  final String number;
  final String hadithNumber;
  final String arabic;

  /// Latin transliteration of [arabic], when the source carried one ahead of
  /// the translation. Empty for the collections that do not (most of them).
  final String transliteration;
  final String english;
  final String gradeGeneral;
  final String gradeAlbani;
  final String reference;
  final String takhreej;

  const Hadith({
    required this.id,
    this.chapterId = 0,
    required this.subchapterId,
    required this.number,
    required this.hadithNumber,
    required this.arabic,
    this.transliteration = '',
    required this.english,
    required this.gradeGeneral,
    required this.gradeAlbani,
    required this.reference,
    required this.takhreej,
  });

  /// The gradings this hadith carries, most authoritative first.
  List<String> get grades => [
    for (final g in [gradeGeneral, gradeAlbani])
      if (g.isNotEmpty) g,
  ];

  factory Hadith.fromRow(Map<String, Object?> row) {
    // Sanitise here rather than in each screen: duas, the book reader, search
    // results and favourites all build from this one factory.
    final english = (row['english'] as String? ?? '').split(_translitRule);
    return Hadith(
      id: row['hadith_id'] as int,
      chapterId: row['chapter_id'] as int? ?? 0,
      subchapterId: row['subchapter_id'] as int? ?? 0,
      number: row['number'] as String? ?? '',
      hadithNumber: row['hadith_number'] as String? ?? '',
      arabic: cleanHadithText(row['arabic'] as String? ?? ''),
      transliteration: english.length > 1 ? cleanHadithText(english.first) : '',
      english: cleanHadithText(
        english.length > 1 ? english.sublist(1).join('\n') : english.first,
      ),
      gradeGeneral: row['grade_general'] as String? ?? '',
      gradeAlbani: row['grade_albani'] as String? ?? '',
      reference: row['reference'] as String? ?? '',
      takhreej: cleanHadithText(row['takhreej'] as String? ?? ''),
    );
  }
}

/// A scholarly explanation attached to a hadith.
class Wazaha {
  final String title;
  final String text;

  const Wazaha({required this.title, required this.text});

  factory Wazaha.fromRow(Map<String, Object?> row) => Wazaha(
    title: row['title'] as String? ?? '',
    text: row['text'] as String? ?? '',
  );
}
