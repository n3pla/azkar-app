import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/hadith_library_controller.dart';
import '../controllers/theme_controller.dart';
import '../data/machine_translations.dart';
import '../data/hadith_store.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/hadith.dart';
import '../theme/badr.dart';
import '../theme/fonts.dart';
import '../widgets/live_sky_background.dart';
import 'hadith_list_screen.dart' show HadithCard;

/// Dua by occasion -- waking, travel, entering the home, distress, and 130
/// other situations.
///
/// Built on the Hisnul Muslim pack that already ships with the hadith library
/// (`assets/hadith/packs/hisnul-muslim.db.gz`, 280 duas): its sub-chapters are
/// exactly these occasions. No extra asset, no API call, works offline like
/// every other book.
class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key});

  /// The book slug in `assets/hadith/books.json`.
  static const slug = 'hisnul-muslim';

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  final _store = HadithStore();
  final _searchController = TextEditingController();
  Timer? _debounce;

  late Future<List<HadithSubchapter>> _occasionsFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _occasionsFuture = _open();
  }

  /// Unpacks the pack on first open (77 KB gzipped, so this is quick), then
  /// reads the occasion list. The pack has a single chapter holding all of
  /// them, so the sub-chapters are read straight off it.
  Future<List<HadithSubchapter>> _open() async {
    final library = context.read<HadithLibraryController>();
    final book = library.books.firstWhere(
      (b) => b.slug == DuasScreen.slug,
      orElse: () => throw StateError('Hisnul Muslim pack is missing'),
    );
    if (!await library.ensureUnpacked(book)) {
      throw StateError('Could not unpack ${DuasScreen.slug}');
    }
    await _store.open(DuasScreen.slug);
    final chapters = await _store.chapters();
    final occasions = <HadithSubchapter>[];
    for (final chapter in chapters) {
      occasions.addAll(await _store.subchapters(chapter.id));
    }
    return occasions;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _store.close();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                  child: Row(
                    children: [
                      BadrBackButton(
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          l10n.duasTitle.toUpperCase(),
                          style: Badr.eyebrow(size: 11, tracking: 0.14),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onQueryChanged,
                    style: Badr.label(size: 14),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: l10n.duasSearchHint,
                      hintStyle: Badr.sub(size: 13),
                      prefixIcon: Icon(
                        Icons.search,
                        size: 18,
                        color: Badr.textTertiary,
                      ),
                      filled: true,
                      fillColor: Badr.glassFill,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Badr.glassBorder),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<HadithSubchapter>>(
                    future: _occasionsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final all = snapshot.data ?? const [];
                      if (all.isEmpty) {
                        return Center(
                          child: Text(
                            l10n.hadithPrepareErrorMessage,
                            style: Badr.sub(),
                          ),
                        );
                      }
                      final query = _query.toLowerCase();
                      final occasions = query.isEmpty
                          ? all
                          : [
                              for (final o in all)
                                if (o.titleEn.toLowerCase().contains(query) ||
                                    o.titleAr.contains(_query))
                                  o,
                            ];
                      if (occasions.isEmpty) {
                        return Center(
                          child: Text(
                            l10n.hadithSearchNoResults,
                            style: Badr.sub(),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount: occasions.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) => _OccasionTile(
                          occasion: occasions[index],
                          accent: accent,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => _DuaListScreen(
                                store: _store,
                                occasion: occasions[index],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OccasionTile extends StatelessWidget {
  final HadithSubchapter occasion;
  final Color accent;
  final VoidCallback onTap;

  const _OccasionTile({
    required this.occasion,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => BadrGlass(
    radius: 16,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    onTap: onTap,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(occasion.displayTitle, style: Badr.label(size: 13.5)),
              if (occasion.titleAr.isNotEmpty &&
                  !occasion.displayIsArabic) ...[
                const SizedBox(height: 5),
                Text(
                  occasion.titleAr,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: kArabicFontFamily,
                    fontSize: 13,
                    height: 1.4,
                    color: Badr.textTertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 10),
        Icon(Icons.chevron_right, size: 18, color: accent),
      ],
    ),
  );
}

/// The duas for one occasion.
class _DuaListScreen extends StatelessWidget {
  final HadithStore store;
  final HadithSubchapter occasion;

  const _DuaListScreen({required this.store, required this.occasion});

  Future<(List<Hadith>, Map<String, String>)> _load(String language) async {
    final duas = await store.hadiths(occasion.id);
    final translations = await MachineTranslations.duas(language);
    return (duas, translations);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;
    final language = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                  child: Row(
                    children: [
                      BadrBackButton(
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          occasion.displayTitle,
                          style: Badr.label(size: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FutureBuilder<(List<Hadith>, Map<String, String>)>(
                    future: _load(language),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final (duas, translations) =
                          snapshot.data ?? (const <Hadith>[], const {});
                      if (duas.isEmpty) {
                        return Center(
                          child: Text(
                            l10n.hadithSearchNoResults,
                            style: Badr.sub(),
                          ),
                        );
                      }
                      final translated = translations.isNotEmpty;
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount: duas.length + (translated ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          // Machine translation is disclosed where it is read,
                          // not buried in Settings.
                          if (translated && index == 0) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
                              child: Text(
                                l10n.duasMachineTranslationNote,
                                style: Badr.sub(size: 10.5),
                              ),
                            );
                          }
                          final dua = duas[index - (translated ? 1 : 0)];
                          return HadithCard(
                            hadith: dua,
                            store: store,
                            accent: accent,
                            // Keyed by row id: three duas share a display number.
                            translationOverride: translations['${dua.id}'],
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
