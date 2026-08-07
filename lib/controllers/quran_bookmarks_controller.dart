import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bookmarked ayahs (by `verse_key`, e.g. "2:255") and the last-read
/// position. Kept separate from [FavoritesController] since azkar dhikr IDs
/// and Quran verse keys are different ID spaces.
class QuranBookmarksController extends ChangeNotifier {
  static const _bookmarksKey = 'quran_bookmark_verse_keys';
  static const _lastReadSurahKey = 'quran_last_read_surah';
  static const _lastReadVerseKey = 'quran_last_read_verse';

  Set<String> _bookmarkedVerseKeys = <String>{};
  Set<String> get bookmarkedVerseKeys => _bookmarkedVerseKeys;

  int? _lastReadSurah;
  int? _lastReadVerse;
  int? get lastReadSurah => _lastReadSurah;
  int? get lastReadVerse => _lastReadVerse;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _bookmarkedVerseKeys =
        (prefs.getStringList(_bookmarksKey) ?? const <String>[]).toSet();
    _lastReadSurah = prefs.getInt(_lastReadSurahKey);
    _lastReadVerse = prefs.getInt(_lastReadVerseKey);
    notifyListeners();
  }

  bool isBookmarked(String verseKey) => _bookmarkedVerseKeys.contains(verseKey);

  Future<void> toggle(String verseKey) async {
    if (!_bookmarkedVerseKeys.add(verseKey)) {
      _bookmarkedVerseKeys.remove(verseKey);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_bookmarksKey, _bookmarkedVerseKeys.toList());
  }

  Future<void> setLastRead(int surah, int verse) async {
    _lastReadSurah = surah;
    _lastReadVerse = verse;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastReadSurahKey, surah);
    await prefs.setInt(_lastReadVerseKey, verse);
  }
}
