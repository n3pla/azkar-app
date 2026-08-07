/// Text folding for every search box in the app.
///
/// People do not type diacritics, and they do not agree on how to spell an
/// Arabic name in Latin letters: `Ya-Sin`, `yaseen` and `yasin` are the same
/// surah, and `المؤمنون` typed without the hamza is still Al-Mu'minun. Every
/// search here compares the folded query against the folded text, so none of
/// that has to match exactly.
library;

/// Arabic harakat, tanween, shadda, sukun, the Quranic annotation marks, the
/// superscript alef and tatweel -- none of which anyone types into a search
/// box.
final _arabicMarks = RegExp(
  '[ؐ-ًؚ-ٰۖ-ۭـ]',
);

/// Combining marks, which is how a decomposed `ā` or `ḥ` arrives.
final _combining = RegExp('[̀-ͯ]');

/// Letter forms that differ only by a hamza, a dot or a macron: the same
/// consonant as far as a reader looking for a word is concerned. Covers both
/// the Arabic script and the academic transliteration the dua and reciter data
/// is written in (`Alḥamdu`, `Yā-Sīn`).
const _letterFolds = {
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا',
  'ى': 'ي', 'ئ': 'ي',
  'ة': 'ه',
  'ؤ': 'و',
  'ء': '',
  'ā': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ă': 'a', 'ạ': 'a',
  'ē': 'e', 'é': 'e', 'ê': 'e', 'ě': 'e',
  'ī': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
  'ō': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o',
  'ū': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
  'ḥ': 'h', 'ḩ': 'h', 'ḫ': 'h', 'ĥ': 'h',
  'ṣ': 's', 'š': 's', 'ş': 's',
  'ḍ': 'd', 'ḏ': 'd', 'đ': 'd', 'ð': 'd',
  'ṭ': 't', 'ţ': 't', 'ŧ': 't',
  'ẓ': 'z', 'ż': 'z', 'ž': 'z', 'ẕ': 'z',
  'ġ': 'g', 'ğ': 'g',
  'ṇ': 'n', 'ñ': 'n',
  'ṛ': 'r', 'ṃ': 'm', 'ḳ': 'k', 'ḷ': 'l',
  'ʿ': '', 'ʾ': '', 'ʻ': '', 'ʼ': '',
};

/// Words that name no surah: an article or the word "surah" itself, which
/// people type in front of the name they actually mean.
const _stopWords = {'the', 'surah', 'sura', 'sourat', 'al', 'ash', 'an', 'as', 'ar', 'at', 'of'};

/// Anything that is neither a Latin alphanumeric nor an Arabic letter becomes
/// a space: apostrophes, hyphens and the rest of the punctuation people sprinkle
/// through transliterations.
final _noise = RegExp(r'[^a-z0-9؀-ۿ]+');

/// Latin vowels carry no information once a name has been transliterated three
/// different ways, so they all fold to `a`; any run of one letter then
/// collapses. `mumineen`, `muminoon` and `Mu'minun` all land on `mamanan`.
final _latinVowels = RegExp('[eiouy]');
final _doubled = RegExp(r'(.)\1+');

/// The comparable form of [input], words kept separate by single spaces.
String foldSearch(String input) {
  final buffer = StringBuffer();
  final stripped = input
      .toLowerCase()
      .replaceAll(_arabicMarks, '')
      .replaceAll(_combining, '');
  for (final rune in stripped.runes) {
    final ch = String.fromCharCode(rune);
    buffer.write(_letterFolds[ch] ?? ch);
  }
  return buffer
      .toString()
      .replaceAll(_noise, ' ')
      .replaceAll(_latinVowels, 'a')
      .replaceAll(_doubled, r'$1')
      .trim();
}

/// [foldSearch] with the word breaks gone too, for names: `Ya-Sin`, `ya sin`
/// and `yasin` have to compare equal, and a space in the middle would stop
/// them.
String foldTight(String input) => foldSearch(input).replaceAll(' ', '');

/// True when every word of [query] appears somewhere in [text].
///
/// Unordered and per-word rather than one substring, so "believers succeed"
/// finds "Certainly will the believers have succeeded".
bool matchesAllWords(String text, String query) {
  final haystack = foldSearch(text);
  if (haystack.isEmpty) return false;
  final words = foldSearch(query).split(' ').where((w) => w.isNotEmpty);
  if (words.isEmpty) return false;
  return words.every(haystack.contains);
}

/// Latin spellings of surah names that folding alone does not connect to the
/// `name_simple` the API returns -- either the English name is used instead
/// ("The Cave" for Al-Kahf), or the article is dropped ("Fatiha" for
/// "Al-Fatihah"). Only the ones people actually type; folding handles the rest.
const kSurahAliases = <String, int>{
  'fatiha': 1, 'opening': 1,
  'baqara': 2, 'cow': 2,
  'imran': 3,
  'nisa': 4, 'women': 4,
  'maida': 5, 'table': 5,
  'anam': 6, 'cattle': 6,
  'araf': 7,
  'anfal': 8, 'spoils': 8,
  'tawba': 9, 'repentance': 9,
  'yunus': 10, 'jonah': 10,
  'hud': 11,
  'yusuf': 12, 'joseph': 12,
  'rad': 13, 'thunder': 13,
  'ibrahim': 14, 'abraham': 14,
  'hijr': 15,
  'nahl': 16, 'bee': 16,
  'isra': 17, 'night journey': 17,
  'kahf': 18, 'cave': 18,
  'maryam': 19, 'mary': 19,
  'taha': 20,
  'anbiya': 21, 'prophets': 21,
  'hajj': 22, 'pilgrimage': 22,
  'muminun': 23, 'mumineen': 23, 'believers': 23,
  'nur': 24, 'light': 24,
  'furqan': 25, 'criterion': 25,
  'shuara': 26, 'poets': 26,
  'naml': 27, 'ant': 27,
  'qasas': 28, 'stories': 28,
  'ankabut': 29, 'spider': 29,
  'rum': 30, 'romans': 30,
  'luqman': 31,
  'sajda': 32, 'prostration': 32,
  'ahzab': 33,
  'saba': 34, 'sheba': 34,
  'fatir': 35,
  'yasin': 36, 'yaseen': 36,
  'saffat': 37,
  'sad': 38,
  'zumar': 39,
  'ghafir': 40,
  'fussilat': 41,
  'shura': 42,
  'zukhruf': 43,
  'dukhan': 44, 'smoke': 44,
  'jathiya': 45,
  'ahqaf': 46,
  'muhammad': 47,
  'fath': 48, 'victory': 48,
  'hujurat': 49,
  'qaf': 50,
  'dhariyat': 51,
  'tur': 52,
  'najm': 53, 'star': 53,
  'qamar': 54, 'moon': 54,
  'rahman': 55,
  'waqia': 56,
  'hadid': 57, 'iron': 57,
  'mujadila': 58,
  'hashr': 59,
  'mumtahana': 60,
  'saff': 61,
  'jumua': 62, 'friday': 62,
  'munafiqun': 63, 'hypocrites': 63,
  'taghabun': 64,
  'talaq': 65, 'divorce': 65,
  'tahrim': 66,
  'mulk': 67, 'sovereignty': 67, 'tabarak': 67,
  'qalam': 68, 'pen': 68,
  'haqqa': 69,
  'maarij': 70,
  'nuh': 71, 'noah': 71,
  'jinn': 72,
  'muzzammil': 73,
  'muddathir': 74,
  'qiyama': 75, 'resurrection': 75,
  'insan': 76, 'dahr': 76,
  'mursalat': 77,
  'naba': 78,
  'naziat': 79,
  'abasa': 80,
  'takwir': 81,
  'infitar': 82,
  'mutaffifin': 83,
  'inshiqaq': 84,
  'buruj': 85,
  'tariq': 86,
  'ala': 87,
  'ghashiya': 88,
  'fajr': 89, 'dawn': 89,
  'balad': 90,
  'shams': 91, 'sun': 91,
  'layl': 92, 'night': 92,
  'duha': 93,
  'sharh': 94, 'inshirah': 94,
  'tin': 95, 'fig': 95,
  'alaq': 96, 'iqra': 96,
  'qadr': 97, 'power': 97,
  'bayyina': 98,
  'zalzala': 99, 'earthquake': 99,
  'adiyat': 100,
  'qaria': 101,
  'takathur': 102,
  'asr': 103,
  'humaza': 104,
  'fil': 105, 'elephant': 105,
  'quraysh': 106,
  'maun': 107,
  'kawthar': 108,
  'kafirun': 109, 'disbelievers': 109,
  'nasr': 110,
  'masad': 111, 'lahab': 111,
  'ikhlas': 112, 'tawhid': 112,
  'falaq': 113, 'daybreak': 113,
  'nas': 114, 'mankind': 114,
};

/// Folded once at import rather than on every keystroke. A fold can collide
/// (`nas` and `nas`-like spellings), and the earlier surah wins -- the map
/// literal above is already in surah order.
final _foldedAliases = () {
  final out = <String, int>{};
  for (final e in kSurahAliases.entries) {
    out.putIfAbsent(foldTight(e.key), () => e.value);
  }
  return out;
}();

/// The surah number [query] names, or null: the number itself, a known alias,
/// or a prefix of one (`mumin` → 23). Lowest surah number wins a tie.
///
/// Articles are dropped first, so "The Cave", "surah al-kahf" and "kahf" are
/// one question.
int? surahNumberFor(String query) {
  final asNumber = int.tryParse(query.trim());
  if (asNumber != null) {
    return asNumber >= 1 && asNumber <= 114 ? asNumber : null;
  }

  final words = query
      .toLowerCase()
      .split(RegExp(r"[^a-zÀ-ɏ؀-ۿ']+"))
      .where((w) => w.isNotEmpty && !_stopWords.contains(w))
      .toList();
  if (words.isEmpty) return null;

  // Whole phrase first ("night journey"), then each word on its own, so a
  // stray extra word does not sink an otherwise clear name.
  for (final candidate in [words.join(' '), ...words]) {
    final hit = _lookupAlias(foldTight(candidate));
    if (hit != null) return hit;
  }
  return null;
}

int? _lookupAlias(String folded) {
  if (folded.isEmpty) return null;
  final exact = _foldedAliases[folded];
  if (exact != null) return exact;
  int? best;
  for (final entry in _foldedAliases.entries) {
    if (entry.key.startsWith(folded) && (best == null || entry.value < best)) {
      best = entry.value;
    }
  }
  return best;
}
