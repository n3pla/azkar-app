import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../data/hadith_store.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/hadith.dart';
import '../theme/accent_theme.dart';
import '../theme/badr.dart';
import '../theme/fonts.dart';
import '../widgets/glow_card.dart';
import '../widgets/live_sky_background.dart';
import 'hadith_list_screen.dart';

/// A whole kitab as one scroll: every hadith in order, with the bab titles as
/// headings between them.
///
/// This is how a hadith collection is actually read -- you open "Prayer" and
/// keep going, glancing at the headings as they pass. Tapping through a
/// chapter list to reach four hadiths and then back out again is a table of
/// contents pretending to be a reading experience. The list is still there:
/// the chapters button opens it as an index to jump from.
class HadithChapterScreen extends StatelessWidget {
  final HadithStore store;
  final HadithChapter chapter;

  const HadithChapterScreen({
    super.key,
    required this.store,
    required this.chapter,
  });

  /// The same read without the route around it, for a book whose only chapter
  /// is a catch-all -- there the book screen *is* the chapter, and pushing a
  /// second screen to say so would be a tap that tells the reader nothing.
  static Widget body({
    required HadithStore store,
    required HadithChapter chapter,
    required Color accent,
  }) => HadithChapterBody(store: store, chapter: chapter, accent: accent);

  @override
  Widget build(BuildContext context) {
    final accent = withAccent(
      appTokensOf(context),
      context.watch<ThemeController>().sky.accent,
    ).acc;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          chapter.displayTitle,
          textDirection: chapter.displayIsArabic
              ? TextDirection.rtl
              : TextDirection.ltr,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: HadithChapterBody(
              store: store,
              chapter: chapter,
              accent: accent,
            ),
          ),
        ],
      ),
    );
  }
}

/// The scroll itself: hadiths in order, bab headings between them, and the
/// index to jump by.
class HadithChapterBody extends StatefulWidget {
  final HadithStore store;
  final HadithChapter chapter;
  final Color accent;

  const HadithChapterBody({
    super.key,
    required this.store,
    required this.chapter,
    required this.accent,
  });

  @override
  State<HadithChapterBody> createState() => _HadithChapterBodyState();
}

class _HadithChapterBodyState extends State<HadithChapterBody> {
  late final Future<_ChapterContents> _contents = _load();
  final _scrollController = ScrollController();

  /// One key per bab heading, so a jump can land exactly on it once the
  /// heading has been built.
  final _headingKeys = <int, GlobalKey>{};

  Future<_ChapterContents> _load() async {
    final hadiths = await widget.store.chapterHadiths(widget.chapter.id);
    final subchapters = await widget.store.subchapters(widget.chapter.id);
    final titles = {for (final s in subchapters) s.id: s};

    // Flattened once: headings and hadiths in one indexable list, so the
    // ListView stays lazy and the jump has an index to aim at.
    final items = <_Item>[];
    var lastSubchapter = -1;
    for (final hadith in hadiths) {
      if (hadith.subchapterId != lastSubchapter) {
        lastSubchapter = hadith.subchapterId;
        final title = titles[hadith.subchapterId];
        if (title != null) items.add(_Item.heading(title, items.length));
      }
      items.add(_Item.hadith(hadith));
    }
    return _ChapterContents(items: items, subchapters: subchapters);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Scrolls to the heading at [index] of the flat item list.
  ///
  // ponytail: two-phase. A lazy ListView has no offset for an item it has not
  // built, so this estimates one from the item's position in the list, then
  // corrects with ensureVisible on the (now built) heading. Exact enough that
  // the correction is invisible; swap in a positioned-list package if it ever
  // isn't.
  Future<void> _jumpTo(int index, int itemCount) async {
    if (!_scrollController.hasClients) return;
    final estimate =
        _scrollController.position.maxScrollExtent * (index / itemCount);
    _scrollController.jumpTo(
      estimate.clamp(0.0, _scrollController.position.maxScrollExtent),
    );
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    final target = _headingKeys[index]?.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 200),
      );
    }
  }

  Future<void> _showIndex(_ChapterContents contents, Color accent) async {
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0B0C10),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.7,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              Text(
                l10n.hadithChaptersTitle.toUpperCase(),
                style: Badr.eyebrow(size: 11, tracking: 0.14),
              ),
              const SizedBox(height: 8),
              for (final entry in contents.headingIndices.entries)
                InkWell(
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _jumpTo(entry.value, contents.items.length);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      entry.key.displayTitle,
                      textDirection: entry.key.displayIsArabic
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: Badr.label(size: 13, color: Badr.textSecondary),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = widget.accent;

    return FutureBuilder<_ChapterContents>(
      future: _contents,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final contents = snapshot.data;
        if (contents == null || contents.items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.hadithSearchNoResults, style: Badr.sub()),
                  // An empty kitab and a failed read look identical without
                  // this, which is how a broken query hides.
                  if (snapshot.error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: Badr.sub(
                        size: 10,
                      ).copyWith(color: Colors.redAccent.shade100),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Stack(
          children: [
            ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
              itemCount: contents.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = contents.items[index];
                final heading = item.heading;
                if (heading != null) {
                  return _BabHeading(
                    key: _headingKeys.putIfAbsent(index, () => GlobalKey()),
                    subchapter: heading,
                    accent: accent,
                  );
                }
                return HadithCard(
                  hadith: item.hadith!,
                  store: widget.store,
                  accent: accent,
                );
              },
            ),
            if (contents.headingIndices.isNotEmpty)
              PositionedDirectional(
                end: 18,
                bottom: 22,
                child: FloatingActionButton.extended(
                  heroTag: 'hadith-chapter-index',
                  backgroundColor: const Color(0xE60B0C10),
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.list, size: 18),
                  label: Text(
                    l10n.hadithChaptersTooltip.toUpperCase(),
                    style: Badr.eyebrow(size: 10, color: Colors.white),
                  ),
                  onPressed: () => _showIndex(contents, accent),
                ),
              ),
          ],
        );
      },
    );
  }
}
/// A bab title where it belongs -- in the flow of the reading, not on a screen
/// of its own.
class _BabHeading extends StatelessWidget {
  final HadithSubchapter subchapter;
  final Color accent;

  const _BabHeading({
    super.key,
    required this.subchapter,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(width: 18, height: 1.5, color: accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                subchapter.displayTitle,
                textDirection: subchapter.displayIsArabic
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                style: Badr.label(size: 14),
              ),
            ),
          ],
        ),
        if (subchapter.titleEn.isNotEmpty && subchapter.titleAr.isNotEmpty) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 26),
            child: Text(
              subchapter.titleAr,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: kArabicFontFamily,
                fontSize: 12.5,
                color: Badr.textSecondary,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// One row of the flattened chapter: either a bab heading or a hadith.
class _Item {
  final HadithSubchapter? heading;
  final Hadith? hadith;
  final int index;

  const _Item.heading(this.heading, this.index) : hadith = null;
  _Item.hadith(this.hadith) : heading = null, index = -1;
}

class _ChapterContents {
  final List<_Item> items;
  final List<HadithSubchapter> subchapters;

  const _ChapterContents({required this.items, required this.subchapters});

  /// Bab → its position in [items], for the jump index.
  Map<HadithSubchapter, int> get headingIndices => {
    for (final item in items)
      if (item.heading != null) item.heading!: item.index,
  };
}
