import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/hadith_library_controller.dart';
import '../controllers/theme_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../theme/badr.dart';
import 'duas_screen.dart';
import 'hadith_books_screen.dart';
import 'quran_screen.dart';

/// The Books tab: pick a library to read. The Quran surah index and the 39
/// hadith collections both hang off here, so the reading material lives in one
/// place instead of being split across the Quran tab and the Azkar tab.
class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 100),
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 16),
          child: Text(
            l10n.navBooks.toUpperCase(),
            style: Badr.eyebrow(size: 11, tracking: 0.14),
          ),
        ),
        _LibraryCard(
          eyebrow: l10n.quranTitle,
          title: l10n.booksQuranSubtitle,
          icon: Icons.auto_stories_outlined,
          accent: accent,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const QuranScreen()),
          ),
        ),
        const SizedBox(height: 10),
        _LibraryCard(
          eyebrow: l10n.duasTitle,
          title: l10n.duasSubtitle,
          icon: Icons.volunteer_activism_outlined,
          accent: accent,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DuasScreen()),
          ),
        ),
        const SizedBox(height: 10),
        _LibraryCard(
          eyebrow: l10n.hadithLibraryTitle,
          title: l10n.hadithLibrarySubtitle(
            context.watch<HadithLibraryController>().books.length,
          ),
          icon: Icons.menu_book_outlined,
          accent: accent,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const HadithBooksScreen()),
          ),
        ),
      ],
    );
  }
}

class _LibraryCard extends StatelessWidget {
  final String eyebrow;
  final String title;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _LibraryCard({
    required this.eyebrow,
    required this.title,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => BadrGlass(
    radius: 22,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    onTap: onTap,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: Badr.eyebrow(
                  color: Colors.white.withValues(alpha: 0.38),
                ),
              ),
              const SizedBox(height: 4),
              Text(title, style: Badr.label(size: 15)),
            ],
          ),
        ),
        Icon(icon, size: 26, color: accent),
      ],
    ),
  );
}
