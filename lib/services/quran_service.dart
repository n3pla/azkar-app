import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quran.dart';

/// Fetches Quran text and translation from api.quran.com (backed by the
/// same QUL corpus Tarteel publishes at qul.tarteel.ai) and caches each
/// chapter's verses to [SharedPreferences] as JSON so re-opening a surah
/// works offline after the first successful fetch -- mirrors the
/// try-online-then-degrade-gracefully shape of [PrayerTimeService], just
/// with a persisted cache instead of a local calculation as the fallback.
///
/// Audio is deliberately *not* fetched here: recitations come from
/// [QulRecitationService] keyed by the reciter the user picked. That keeps
/// what this class caches reciter-independent, so switching reciter needs no
/// cache invalidation.
class QuranService {
  static const _base = 'https://api.quran.com/api/v4';

  /// Saheeh International (English) -- what the app shipped with, and the
  /// fallback whenever nothing has been chosen.
  static const defaultTranslationId = 20;

  /// Which translation this instance reads. Part of the cache key: without it
  /// switching language would show the previous one's cached text.
  final int translationId;

  const QuranService({this.translationId = defaultTranslationId});

  static const _translationsCacheKey = 'quran_translations_cache';
  static String _chaptersCacheKey(String language) =>
      'quran_chapters_cache_$language';
  String _chapterCacheKey(int number) =>
      'quran_chapter_cache_${number}_$translationId';

  /// Every translation api.quran.com offers, cached so the picker opens
  /// offline once it has been seen.
  Future<List<TranslationResource>> getTranslations() async {
    try {
      final response = await http
          .get(Uri.parse('$_base/resources/translations'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final list = (body['translations'] as List)
          .map((t) => TranslationResource.fromJson(t as Map<String, dynamic>))
          .toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _translationsCacheKey,
        jsonEncode(list.map((t) => t.toJson()).toList()),
      );
      return list;
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_translationsCacheKey);
      if (cached == null) rethrow;
      return (jsonDecode(cached) as List)
          .map((t) => TranslationResource.fromJson(t as Map<String, dynamic>))
          .toList();
    }
  }

  /// [language] only names the surah titles ("The Opening" / "Открывающая"),
  /// not the verse translation -- that is [translationId].
  Future<List<Surah>> getChapters({String language = 'en'}) async {
    try {
      final response = await http
          .get(Uri.parse('$_base/chapters?language=$language'))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final chapters = (body['chapters'] as List)
          .map((c) => Surah.fromJson(c as Map<String, dynamic>))
          .toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _chaptersCacheKey(language),
        jsonEncode(chapters.map((s) => s.toJson()).toList()),
      );
      return chapters;
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_chaptersCacheKey(language));
      if (cached == null) rethrow;
      return (jsonDecode(cached) as List)
          .map((c) => Surah.fromJson(c as Map<String, dynamic>))
          .toList();
    }
  }

  Future<List<Ayah>> getAyahs(int chapterNumber) async {
    try {
      final ayahs = await _fetchAyahs(chapterNumber);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _chapterCacheKey(chapterNumber),
        jsonEncode(ayahs.map((a) => a.toJson()).toList()),
      );
      return ayahs;
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_chapterCacheKey(chapterNumber));
      if (cached == null) rethrow;
      return (jsonDecode(cached) as List)
          .map((a) => Ayah.fromJson(a as Map<String, dynamic>))
          .toList();
    }
  }

  Future<List<Ayah>> _fetchAyahs(int chapterNumber) async {
    final results = await Future.wait([
      http
          .get(
            Uri.parse(
              '$_base/quran/verses/uthmani?chapter_number=$chapterNumber',
            ),
          )
          .timeout(const Duration(seconds: 10)),
      http
          .get(
            Uri.parse(
              '$_base/quran/translations/$translationId?chapter_number=$chapterNumber',
            ),
          )
          .timeout(const Duration(seconds: 10)),
    ]);

    for (final response in results) {
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}');
      }
    }

    final uthmaniVerses =
        (jsonDecode(results[0].body) as Map<String, dynamic>)['verses'] as List;
    final translations =
        (jsonDecode(results[1].body) as Map<String, dynamic>)['translations']
            as List;
    final ayahs = <Ayah>[];
    for (var i = 0; i < uthmaniVerses.length; i++) {
      final verse = uthmaniVerses[i] as Map<String, dynamic>;
      final verseKey = verse['verse_key'] as String;
      final rawTranslation = i < translations.length
          ? (translations[i] as Map<String, dynamic>)['text'] as String
          : '';
      ayahs.add(
        Ayah(
          surahNumber: chapterNumber,
          verseNumber: int.parse(verseKey.split(':')[1]),
          verseKey: verseKey,
          textUthmani: verse['text_uthmani'] as String,
          translation: _stripFootnotes(rawTranslation),
        ),
      );
    }
    return ayahs;
  }

  /// The translation API embeds footnote markers as `<sup foot_note=...>n</sup>`
  /// -- strip the markup for plain reading text rather than rendering raw HTML.
  static String _stripFootnotes(String text) =>
      text.replaceAll(RegExp(r'<sup[^>]*>.*?</sup>'), '').trim();
}
