import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/tajweed.dart';

/// Mishari Rashid al-`Afasy on QUL -- the reciter the app used before the
/// picker existed, so upgrading users hear no change.
const kDefaultRecitationId = 7;

/// The Arabic faces the reader can be set to. All four are bundled, so
/// switching costs nothing and works offline.
enum QuranArabicFont {
  /// KFGQPC Uthmanic Hafs -- the Madinah mushaf script, the default.
  uthmani('Uthmanic Hafs', 'Uthmani (Madinah)'),

  /// The subcontinent's Nastaleeq script.
  indopak('Indopak Nastaleeq', 'Indopak (Nastaleeq)'),

  /// The app's UI Arabic face: modern, very legible at small sizes.
  naskh('Noto Naskh Arabic', 'Naskh'),

  /// Classical book face.
  amiri('Amiri', 'Amiri');

  final String family;
  final String label;
  const QuranArabicFont(this.family, this.label);
}

/// How the surah index is laid out.
enum QuranIndexView { grid, list }

/// Quran reading preferences: reciter, display toggles, Arabic typeface and
/// size, and the surah-index layout.
class QuranSettingsController extends ChangeNotifier {
  static const _recitationKey = 'quran_recitation_id';
  static const _tajweedKey = 'quran_tajweed';
  static const _wordByWordKey = 'quran_word_by_word';
  static const _fontKey = 'quran_arabic_font';
  static const _scaleKey = 'quran_arabic_scale';
  static const _indexViewKey = 'quran_index_view';
  static const _highlightKey = 'quran_highlight_words';
  static const _translationKey = 'quran_translation_id';
  static const _translationLabelKey = 'quran_translation_label';
  static const _translationRtlKey = 'quran_translation_rtl';
  static const _paletteKey = 'quran_tajweed_palette';

  /// The Arabic size the reader used before this setting existed, and the
  /// base every scale multiplies.
  static const baseArabicSize = 24.0;
  static const minScale = 0.7;
  static const maxScale = 2.2;

  int _recitationId = kDefaultRecitationId;
  int get recitationId => _recitationId;

  bool _tajweed = false;
  bool get tajweed => _tajweed;

  /// Which tajweed colour code is drawn. Mirrored into
  /// [activeTajweedPalette], which the per-word render path reads.
  TajweedPalette _tajweedPalette = TajweedPalette.mushaf;
  TajweedPalette get tajweedPalette => _tajweedPalette;

  bool _wordByWord = false;
  bool get wordByWord => _wordByWord;

  QuranArabicFont _arabicFont = QuranArabicFont.uthmani;
  QuranArabicFont get arabicFont => _arabicFont;

  double _arabicScale = 1;
  double get arabicScale => _arabicScale;

  /// The point size to render verse text at.
  double get arabicSize => baseArabicSize * _arabicScale;

  QuranIndexView _indexView = QuranIndexView.grid;
  QuranIndexView get indexView => _indexView;

  /// Whether the word being recited is tinted as it is read. On by default,
  /// but switchable: the timings come from QUL and some reciters' are loose
  /// enough that a drifting highlight is worse than none.
  bool _highlightWords = true;
  bool get highlightWords => _highlightWords;

  /// Which api.quran.com translation the reader shows, and enough about it to
  /// draw the picker and set the text direction without a network call.
  int _translationId = 20;
  int get translationId => _translationId;

  String _translationLabel = 'English · Saheeh International';
  String get translationLabel => _translationLabel;

  bool _translationRtl = false;
  bool get translationRtl => _translationRtl;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _recitationId = prefs.getInt(_recitationKey) ?? kDefaultRecitationId;
    _tajweed = prefs.getBool(_tajweedKey) ?? false;
    _wordByWord = prefs.getBool(_wordByWordKey) ?? false;
    _arabicFont = _byName(
      QuranArabicFont.values,
      prefs.getString(_fontKey),
      QuranArabicFont.uthmani,
    );
    _arabicScale = (prefs.getDouble(_scaleKey) ?? 1).clamp(minScale, maxScale);
    _indexView = _byName(
      QuranIndexView.values,
      prefs.getString(_indexViewKey),
      QuranIndexView.grid,
    );
    _highlightWords = prefs.getBool(_highlightKey) ?? true;
    _tajweedPalette = _byName(
      TajweedPalette.values,
      prefs.getString(_paletteKey),
      TajweedPalette.mushaf,
    );
    activeTajweedPalette = _tajweedPalette;
    _translationId = prefs.getInt(_translationKey) ?? _translationId;
    _translationLabel = prefs.getString(_translationLabelKey) ?? _translationLabel;
    _translationRtl = prefs.getBool(_translationRtlKey) ?? false;
    notifyListeners();
  }

  static T _byName<T extends Enum>(List<T> values, String? name, T fallback) =>
      values.firstWhere((v) => v.name == name, orElse: () => fallback);

  Future<void> setArabicFont(QuranArabicFont font) async {
    _arabicFont = font;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fontKey, font.name);
  }

  Future<void> setArabicScale(double scale) async {
    _arabicScale = scale.clamp(minScale, maxScale);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_scaleKey, _arabicScale);
  }

  Future<void> setIndexView(QuranIndexView view) async {
    _indexView = view;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_indexViewKey, view.name);
  }

  Future<void> setRecitationId(int id) async {
    _recitationId = id;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_recitationKey, id);
  }

  Future<void> setTajweed(bool on) async {
    _tajweed = on;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_tajweedKey, on);
  }

  Future<void> setWordByWord(bool on) async {
    _wordByWord = on;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_wordByWordKey, on);
  }

  Future<void> setTajweedPalette(TajweedPalette palette) async {
    _tajweedPalette = palette;
    activeTajweedPalette = palette;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_paletteKey, palette.name);
  }

  Future<void> setHighlightWords(bool on) async {
    _highlightWords = on;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_highlightKey, on);
  }

  Future<void> setTranslation(int id, String label, {bool rtl = false}) async {
    _translationId = id;
    _translationLabel = label;
    _translationRtl = rtl;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_translationKey, id);
    await prefs.setString(_translationLabelKey, label);
    await prefs.setBool(_translationRtlKey, rtl);
  }
}
