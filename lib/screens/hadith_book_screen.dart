import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/hadith_library_controller.dart';
import '../controllers/theme_controller.dart';
import '../data/hadith_store.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/hadith.dart';
import '../theme/accent_theme.dart';
import '../theme/badr.dart';
import '../theme/fonts.dart';
import '../widgets/glow_card.dart';
import '../widgets/live_sky_background.dart';
import 'hadith_chapter_screen.dart';
import 'hadith_list_screen.dart';

/// Browses one collection: its chapters, and a book-wide search.
///
/// Every collection ships with the app, so opening one never needs a network.
/// It may need unpacking first -- sqflite wants a file path and the pack is an
/// asset -- which is what the spinner on entry is, the first time only.
class HadithBookScreen extends StatefulWidget {
  final HadithBook book;

  const HadithBookScreen({super.key, required this.book});

  @override
  State<HadithBookScreen> createState() => _HadithBookScreenState();
}

class _HadithBookScreenState extends State<HadithBookScreen> {
  final _store = HadithStore();
  final _searchController = TextEditingController();
  Timer? _debounce;

  late Future<List<HadithChapter>> _chaptersFuture;
  Future<List<Hadith>>? _searchFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _chaptersFuture = _openBook();
  }

  /// Unpacks the bundled pack if this is the book's first open, then reads its
  /// chapters. Throws if the unpack failed, so the error lands in the
  /// [FutureBuilder] rather than showing an empty book.
  Future<List<HadithChapter>> _openBook() async {
    final library = context.read<HadithLibraryController>();
    if (!await library.ensureUnpacked(widget.book)) {
      // Carries the underlying failure, not just the fact of one.
      throw StateError(
        library.errorFor(widget.book.slug) ??
            'Could not unpack ${widget.book.slug}',
      );
    }
    await _store.open(widget.book.slug);
    return _store.chapters();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _store.close();
    super.dispose();
  }

  // Same 250ms debounce as the azkar search -- a full-scan LIKE on a 40k-row
  // book is not something to run on every keystroke.
  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _query = value.trim();
        _searchFuture = _query.isEmpty ? null : _store.search(_query);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = withAccent(
      appTokensOf(context),
      context.watch<ThemeController>().sky.accent,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.book.nameEn, style: const TextStyle(fontSize: 16)),
            Text(
              widget.book.nameAr,
              textDirection: TextDirection.rtl,
              style: TextStyle(fontFamily: kArabicFontFamily, fontSize: 13),
            ),
          ],
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onQueryChanged,
                    style: Badr.label(size: 14),
                    decoration: InputDecoration(
                      hintText: l10n.hadithSearchHint,
                      hintStyle: Badr.sub(size: 13),
                      prefixIcon: Icon(
                        Icons.search,
                        size: 18,
                        color: Badr.textTertiary,
                      ),
                      filled: true,
                      fillColor: Badr.glassFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Badr.glassBorder),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _query.isEmpty
                      ? _buildChapters(l10n, t.acc)
                      : _buildResults(l10n, t.acc),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChapters(AppLocalizations l10n, Color accent) =>
      FutureBuilder<List<HadithChapter>>(
        future: _chaptersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            // Unpacking a big collection takes a moment, so say what is
            // happening rather than showing a bare spinner.
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 14),
                  Text(l10n.hadithPreparingMessage, style: Badr.sub()),
                ],
              ),
            );
          }
          final chapters = snapshot.data ?? const [];
          if (chapters.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.hadithPrepareErrorMessage, style: Badr.sub()),
                    // The reason, not just the fact. A bare "try again" told
                    // nobody -- including me -- which stage actually failed.
                    if (snapshot.error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: Badr.sub(size: 10).copyWith(
                          color: Colors.redAccent.shade100,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }
          // A book whose whole content is one "Miscellaneous" chapter has no
          // table of contents worth showing -- five of the packs are like
          // that. Put the reader straight in the text.
          if (chapters.length == 1) {
            return HadithChapterScreen.body(
              store: _store,
              chapter: chapters.first,
              accent: accent,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: chapters.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _ChapterTile(
              store: _store,
              chapter: chapters[index],
              accent: accent,
            ),
          );
        },
      );

  Widget _buildResults(AppLocalizations l10n, Color accent) =>
      FutureBuilder<List<Hadith>>(
        future: _searchFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final results = snapshot.data ?? const [];
          if (results.isEmpty) {
            return Center(
              child: Text(l10n.hadithSearchNoResults, style: Badr.sub()),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => HadithCard(
              hadith: results[index],
              store: _store,
              accent: accent,
            ),
          );
        },
      );
}

/// A chapter row that expands in place to reveal its sub-chapters.
class _ChapterTile extends StatefulWidget {
  final HadithStore store;
  final HadithChapter chapter;
  final Color accent;

  const _ChapterTile({
    required this.store,
    required this.chapter,
    required this.accent,
  });

  @override
  State<_ChapterTile> createState() => _ChapterTileState();
}

class _ChapterTileState extends State<_ChapterTile> {
  bool _open = false;
  Future<List<HadithSubchapter>>? _subchapters;

  void _toggle() {
    setState(() {
      _open = !_open;
      _subchapters ??= widget.store.subchapters(widget.chapter.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final chapter = widget.chapter;
    return BadrGlass(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      // The row itself opens the kitab as one continuous read; the chevron
      // beside it opens the bab list for anyone who wants the index instead.
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => HadithChapterScreen(
            store: widget.store,
            chapter: widget.chapter,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Untitled chapters fall back to their number, so a row is
                    // never blank and unreadable.
                    Text(
                      chapter.displayTitle,
                      textDirection: chapter.displayIsArabic
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: chapter.displayIsArabic
                          ? TextStyle(
                              fontFamily: kArabicFontFamily,
                              fontSize: 13.5,
                              color: Badr.textPrimary,
                            )
                          : Badr.label(size: 13.5),
                    ),
                    if (chapter.titleEn.isNotEmpty &&
                        chapter.titleAr.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        chapter.titleAr,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: kArabicFontFamily,
                          fontSize: 12.5,
                          color: Badr.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              InkWell(
                onTap: _toggle,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: _open ? widget.accent : Badr.textTertiary,
                  ),
                ),
              ),
            ],
          ),
          if (_open)
            FutureBuilder<List<HadithSubchapter>>(
              future: _subchapters,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                final subchapters = snapshot.data ?? const [];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Divider(color: Badr.hairline, height: 20),
                    for (final sub in subchapters)
                      InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => HadithListScreen(
                              store: widget.store,
                              subchapter: sub,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  sub.displayTitle,
                                  textDirection: sub.displayIsArabic
                                      ? TextDirection.rtl
                                      : TextDirection.ltr,
                                  style: Badr.sub(size: 12.5),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: Badr.textQuaternary,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
