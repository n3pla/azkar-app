import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/quran_bookmarks_controller.dart';
import '../data/quran_search_index.dart';
import '../utils/search_text.dart';
import '../controllers/quran_settings_controller.dart';
import '../controllers/theme_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/quran.dart';
import '../services/quran_service.dart';
import '../theme/badr.dart';
import '../theme/fonts.dart';
import '../widgets/live_sky_background.dart';
import 'quran_reader_screen.dart';

/// The Badr Lite Quran tab: an eyebrow with the list/grid view switcher, a
/// search field, the "continue reading" card, then the surah index in
/// whichever view is selected.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  Future<List<Surah>>? _chaptersFuture;
  String _query = '';

  /// Ayah hits for [_query]. Searched off the keystroke so typing stays smooth
  /// and the 2 MB index is only touched once the reader means it.
  List<AyahSearchHit> _ayahHits = const [];
  Timer? _debounce;
  int _searchGeneration = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Surah titles follow the app's language, so this waits for the locale
    // rather than firing in initState.
    _chaptersFuture ??= const QuranService().getChapters(
      language: Localizations.localeOf(context).languageCode,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() => _ayahHits = const []);
      return;
    }
    final generation = ++_searchGeneration;
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      final hits = await QuranSearchIndex.search(value);
      // A later keystroke already won; dropping this keeps results from
      // flicking back to an older query's answer.
      if (mounted && generation == _searchGeneration) {
        setState(() => _ayahHits = hits);
      }
    });
  }

  /// Surahs matching [query], most obviously-meant first.
  ///
  /// Matches the number, a known alias ("yasin", "the cave", "36"), or any of
  /// the four names folded -- so a reader does not have to reproduce the exact
  /// hyphenation and apostrophes of `Ya-Sin` or `Al-Mu'minun`.
  static List<Surah> _filter(List<Surah> chapters, String query) {
    if (query.trim().isEmpty) return chapters;
    final folded = foldTight(query);
    if (folded.isEmpty) return chapters;

    final aliased = surahNumberFor(query);
    final hits = <Surah>[
      for (final s in chapters)
        if (s.number == aliased ||
            foldTight(s.nameSimple).contains(folded) ||
            foldTight(s.nameTranslated).contains(folded) ||
            foldTight(s.nameArabic).contains(folded))
          s,
    ];
    // The alias is the strongest signal there is; put it on top.
    hits.sort((a, b) {
      if (a.number == aliased) return -1;
      if (b.number == aliased) return 1;
      return a.number.compareTo(b.number);
    });
    return hits;
  }

  void _open(Surah surah, {int? verse}) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => QuranReaderScreen(surah: surah, initialVerseNumber: verse),
    ),
  );

  /// Pushed from the Books tab rather than being a tab itself, so it owns the
  /// sky background and the safe area the home shell used to provide.
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: Stack(
      fit: StackFit.expand,
      children: [
        const LiveSkyBackground(),
        SafeArea(bottom: false, child: _buildBody(context)),
      ],
    ),
  );

  Widget _buildBody(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;
    final bookmarks = context.watch<QuranBookmarksController>();
    final settings = context.watch<QuranSettingsController>();

    return FutureBuilder<List<Surah>>(
      future: _chaptersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 48,
                    color: Badr.textTertiary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.quranLoadErrorMessage,
                    textAlign: TextAlign.center,
                    style: Badr.sub(size: 12.5),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => setState(
                      () => _chaptersFuture = const QuranService().getChapters(
                        language: Localizations.localeOf(context).languageCode,
                      ),
                    ),
                    child: Text(l10n.retryLabel),
                  ),
                ],
              ),
            ),
          );
        }

        final chapters = snapshot.data!;
        final filtered = _filter(chapters, _query);

        final lastSurah = bookmarks.lastReadSurah;
        final lastVerse = bookmarks.lastReadVerse;
        Surah? continueChapter;
        if (lastSurah != null) {
          for (final chapter in chapters) {
            if (chapter.number == lastSurah) continueChapter = chapter;
          }
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      BadrBackButton(
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          l10n.quranTitle.toUpperCase(),
                          style: Badr.eyebrow(size: 11, tracking: 0.14),
                        ),
                      ),
                      _ViewSwitcher(
                        view: settings.indexView,
                        onChanged: (v) => context
                            .read<QuranSettingsController>()
                            .setIndexView(v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SearchField(
                    hint: l10n.quranAyahSearchHint,
                    onChanged: _onQueryChanged,
                  ),
                ],
              ),
            ),
            if (continueChapter != null && lastVerse != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: _ContinueCard(
                  l10n: l10n,
                  accent: accent,
                  surah: continueChapter,
                  verse: lastVerse,
                  onTap: () => _open(continueChapter!, verse: lastVerse),
                ),
              ),
            if (_query.trim().isNotEmpty)
              Expanded(
                child: _SearchResults(
                  l10n: l10n,
                  surahs: filtered,
                  ayahs: _ayahHits,
                  chapters: chapters,
                  onOpenSurah: _open,
                  onOpenAyah: (hit) {
                    for (final chapter in chapters) {
                      if (chapter.number == hit.surahNumber) {
                        _open(chapter, verse: hit.verseNumber);
                        return;
                      }
                    }
                  },
                ),
              )
            else
            Expanded(
              child: settings.indexView == QuranIndexView.list
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(26, 0, 26, 100),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) => _SurahRow(
                        surah: filtered[i],
                        onTap: () => _open(filtered[i]),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1.45,
                          ),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) => _SurahCard(
                        surah: filtered[i],
                        onTap: () => _open(filtered[i]),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Search results: matching surahs first, then the ayahs whose Arabic or
/// word-by-word English contains every word of the query.
class _SearchResults extends StatelessWidget {
  final AppLocalizations l10n;
  final List<Surah> surahs;
  final List<AyahSearchHit> ayahs;
  final List<Surah> chapters;
  final void Function(Surah surah, {int? verse}) onOpenSurah;
  final ValueChanged<AyahSearchHit> onOpenAyah;

  const _SearchResults({
    required this.l10n,
    required this.surahs,
    required this.ayahs,
    required this.chapters,
    required this.onOpenSurah,
    required this.onOpenAyah,
  });

  String _surahName(int number) {
    for (final chapter in chapters) {
      if (chapter.number == number) return chapter.nameSimple;
    }
    return '$number';
  }

  @override
  Widget build(BuildContext context) {
    if (surahs.isEmpty && ayahs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(26, 30, 26, 0),
        child: Text(
          l10n.quranSearchAyahsEmpty,
          textAlign: TextAlign.center,
          style: Badr.sub(size: 12.5),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(26, 0, 26, 100),
      children: [
        if (surahs.isNotEmpty) ...[
          Text(
            l10n.quranSearchSurahsTab.toUpperCase(),
            style: Badr.eyebrow(size: 10),
          ),
          for (final surah in surahs)
            _SurahRow(surah: surah, onTap: () => onOpenSurah(surah)),
          const SizedBox(height: 20),
        ],
        Text(
          l10n.quranSearchAyahsTab.toUpperCase(),
          style: Badr.eyebrow(size: 10),
        ),
        const SizedBox(height: 4),
        if (ayahs.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l10n.quranSearchAyahsHint, style: Badr.sub(size: 11.5)),
          )
        else
          for (final hit in ayahs)
            GestureDetector(
              onTap: () => onOpenAyah(hit),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Badr.hairline)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_surahName(hit.surahNumber)} · ${hit.verseKey}',
                      style: Badr.eyebrow(size: 9.5),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hit.arabic,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: kArabicFontFamily,
                        fontSize: 17,
                        height: 1.85,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    if (hit.gloss.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        hit.gloss,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Badr.sub(size: 11.5),
                      ),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

/// The grid/list switcher: icon buttons in a glass pill, active one filled.
class _ViewSwitcher extends StatelessWidget {
  final QuranIndexView view;
  final ValueChanged<QuranIndexView> onChanged;

  const _ViewSwitcher({required this.view, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget button(QuranIndexView value, IconData icon) {
      final selected = value == view;
      return GestureDetector(
        onTap: () => onChanged(value),
        child: Container(
          width: 30,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? Colors.white.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 14,
            color: selected ? Colors.white : Badr.textTertiary,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(QuranIndexView.grid, Icons.grid_view),
          const SizedBox(width: 3),
          button(QuranIndexView.list, Icons.format_list_bulleted),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;

  const _SearchField({required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      style: const TextStyle(fontSize: 13, color: Colors.white),
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: Badr.sub(size: 13),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.25),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Badr.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Badr.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final AppLocalizations l10n;
  final Color accent;
  final Surah surah;
  final int verse;
  final VoidCallback onTap;

  const _ContinueCard({
    required this.l10n,
    required this.accent,
    required this.surah,
    required this.verse,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BadrGlass(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.quranContinueReadingLabel.toUpperCase(),
                  style: Badr.eyebrow(
                    color: Colors.white.withValues(alpha: 0.36),
                  ),
                ),
                const SizedBox(height: 3),
                Text(surah.nameSimple, style: Badr.label(size: 15)),
                const SizedBox(height: 3),
                Text(
                  l10n.quranContinueReadingSubtitle(surah.nameSimple, verse),
                  style: Badr.sub(),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                surah.nameArabic,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: kArabicFontFamily,
                  fontSize: 20,
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${l10n.openLabel.toUpperCase()} →',
                style: Badr.eyebrow(tracking: 0.1).copyWith(color: accent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A list-view surah row: number chip, name + meta, Arabic name.
class _SurahRow extends StatelessWidget {
  final Surah surah;
  final VoidCallback onTap;

  const _SurahRow({required this.surah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Badr.hairline)),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                color: Colors.black.withValues(alpha: 0.25),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.09),
                ),
              ),
              child: Text(
                '${surah.number}',
                style: TextStyle(
                  fontFamily: kMonoFontFamily,
                  fontSize: 10,
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.45),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah.nameSimple,
                    style: Badr.label(
                      size: 13,
                      color: Colors.white.withValues(alpha: 0.88),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(_meta(l10n, surah), style: Badr.sub(size: 10.5)),
                ],
              ),
            ),
            Text(
              surah.nameArabic,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: kArabicFontFamily,
                fontSize: 16,
                height: 1,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A grid-view surah card.
class _SurahCard extends StatelessWidget {
  final Surah surah;
  final VoidCallback onTap;

  const _SurahCard({required this.surah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BadrGlass(
      onTap: onTap,
      alignment: AlignmentDirectional.topStart,
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${surah.number}',
                  style: TextStyle(
                    fontFamily: kMonoFontFamily,
                    fontSize: 9.5,
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.34),
                  ),
                ),
              ),
              Text(
                surah.nameArabic,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: kArabicFontFamily,
                  fontSize: 19,
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(surah.nameSimple, style: Badr.label(size: 13)),
          const SizedBox(height: 3),
          Text(
            _meta(l10n, surah),
            style: Badr.sub(size: 10.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

String _meta(AppLocalizations l10n, Surah surah) =>
    '${surah.revelationPlace == 'makkah' ? l10n.quranMeccan : l10n.quranMedinan}'
    ' · ${l10n.quranVersesLabel(surah.versesCount)}';
