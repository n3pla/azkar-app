import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/hadith_library_controller.dart';
import '../controllers/theme_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/hadith.dart';
import '../theme/accent_theme.dart';
import '../theme/badr.dart';
import '../theme/fonts.dart';
import '../widgets/glow_card.dart';
import '../widgets/live_sky_background.dart';
import 'hadith_book_screen.dart';

/// The 39 hadith collections. All of them ship with the app, so every row
/// opens straight away -- there is nothing to download, and no connection
/// involved. A book that has not been read yet is unpacked from the bundle on
/// the way in, which is the only reason a row ever shows progress.
class HadithBooksScreen extends StatelessWidget {
  const HadithBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = withAccent(
      appTokensOf(context),
      context.watch<ThemeController>().sky.accent,
    );
    final library = context.watch<HadithLibraryController>();

    // Same two-column card grid as the Quran surah index: these are the two
    // library screens in the app and they should not look like two apps.
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  child: Row(
                    children: [
                      BadrBackButton(
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          l10n.hadithLibraryTitle.toUpperCase(),
                          style: Badr.eyebrow(size: 11, tracking: 0.14),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: library.books.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 1.5,
                              ),
                          // One trailing cell, spanning nothing special, for
                          // the credit the dataset asks for.
                          itemCount: library.books.length,
                          itemBuilder: (context, index) => _BookCard(
                            book: library.books[index],
                            accent: t.acc,
                          ),
                        ),
                ),
                if (library.books.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(
                      l10n.hadithAttribution,
                      textAlign: TextAlign.center,
                      style: Badr.sub(size: 10),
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

class _BookCard extends StatelessWidget {
  final HadithBook book;
  final Color accent;

  const _BookCard({required this.book, required this.accent});

  static String _megabytes(int bytes) =>
      '${(bytes / 1048576).toStringAsFixed(bytes < 10485760 ? 1 : 0)} MB';

  /// Long-press offers to drop the expanded copy. The book itself never goes
  /// anywhere -- it lives in the app bundle -- so this only reclaims disk.
  Future<void> _confirmFreeSpace(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final library = context.read<HadithLibraryController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.hadithFreeSpaceConfirmMessage(book.nameEn)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.hadithFreeSpaceLabel),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await library.evict(book.slug);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final library = context.watch<HadithLibraryController>();
    final unpacked = library.isUnpacked(book.slug);
    final preparing = library.isPreparing(book.slug);

    return BadrGlass(
      radius: 18,
      alignment: AlignmentDirectional.topStart,
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 13),
      // Always openable: the reader unpacks on entry if it has to.
      onTap: preparing
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => HadithBookScreen(book: book),
              ),
            ),
      onLongPress: unpacked ? () => _confirmFreeSpace(context) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // A dot marks a book already expanded on disk; the spinner
              // replaces it while one is being unpacked.
              if (preparing)
                SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.6,
                    color: accent,
                  ),
                )
              else if (unpacked)
                Container(
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.75),
                  ),
                ),
              const Spacer(),
              Expanded(
                flex: 6,
                child: Text(
                  book.nameAr,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kArabicFontFamily,
                    // 15.5, not 17: at 17 half the collections' Arabic names
                    // ellipsised inside a half-width card.
                    fontSize: 15.5,
                    height: 1.35,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            book.nameEn,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Badr.label(size: 13),
          ),
          const SizedBox(height: 3),
          Text(
            library.errorFor(book.slug) != null
                ? l10n.hadithPrepareErrorMessage
                : '${l10n.hadithCountLabel(book.hadithCount)} · '
                      '${_megabytes(book.bytes)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: library.errorFor(book.slug) != null
                ? Badr.sub(size: 10.5, color: Colors.redAccent.shade100)
                : Badr.sub(size: 10.5),
          ),
        ],
      ),
    );
  }
}
