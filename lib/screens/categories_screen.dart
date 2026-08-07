import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/favorites_controller.dart';
import '../controllers/streak_controller.dart';
import '../controllers/theme_controller.dart';
import '../data/azkar_repository.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../theme/badr.dart';
import '../utils/category_titles.dart';
import 'azkar_browse_screen.dart';
import 'azkar_list_screen.dart';
import 'favorites_screen.dart';
import 'search_screen.dart';
import 'streak_screen.dart';
import 'tasbih_screen.dart';

/// The Badr Lite Azkar tab: the tasbih card, the four category tiles, then
/// the Favorites row -- glass over the sky, no app bar.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late final Future<List<AzkarCategory>> _categoriesFuture;
  int _tasbihCount = 0;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = context.read<AzkarRepository>().loadCategories();
    _loadTasbihPreview();
  }

  Future<void> _openCategory(AzkarCategory category) async {
    final navigator = Navigator.of(context);
    final chosen = await navigator.push<int>(
      MaterialPageRoute(
        builder: (_) =>
            AzkarBrowseScreen(category: category, currentIndex: -1),
      ),
    );
    if (chosen == null) return;
    await navigator.push(
      MaterialPageRoute(
        builder: (_) =>
            AzkarListScreen(category: category, initialIndex: chosen),
      ),
    );
  }

  Future<void> _loadTasbihPreview() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _tasbihCount = prefs.getInt('tasbih_count') ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;

    return FutureBuilder<List<AzkarCategory>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final categories = snapshot.data!;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 100),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 6, bottom: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.navAzkar.toUpperCase(),
                              style: Badr.eyebrow(size: 11, tracking: 0.14),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const SearchScreen(),
                              ),
                            ),
                            child: Icon(
                              Icons.search,
                              size: 18,
                              color: Badr.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    BadrGlass(
                      radius: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TasbihScreen(),
                          ),
                        );
                        _loadTasbihPreview();
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.tasbihCounterTitle.toUpperCase(),
                                  style: Badr.eyebrow(
                                    color: Colors.white.withValues(alpha: 0.38),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.tasbihTodayLabel(_tasbihCount),
                                  style: Badr.label(size: 17),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '$_tasbihCount',
                            style: TextStyle(
                              fontSize: 40,
                              height: 1,
                              fontWeight: FontWeight.w200,
                              letterSpacing: -1.6,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.75,
                      children: [
                        for (final category in categories)
                          BadrGlass(
                            // Fill the grid cell rather than shrink-wrapping
                            // the label.
                            alignment: AlignmentDirectional.centerStart,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 16,
                            ),
                            // Browse first: the set is shown in full and the
                            // chosen dhikr opens the one-at-a-time reader.
                            onTap: () => _openCategory(category),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  categoryDisplayTitle(l10n, category.id),
                                  style: Badr.label(),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.azkarCountLabel(category.items.length),
                                  style: Badr.sub(),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _MetaRow(
                      icon: Icons.bookmark_border,
                      accent: accent,
                      label: l10n.navFavorites,
                      meta: l10n.savedCountLabel(
                        context.watch<FavoritesController>().favoriteIds.length,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const FavoritesScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Not in the prototype, but the app's streak feature has
                    // to stay reachable now that the home screen follows the
                    // design and no longer carries a streak row.
                    _MetaRow(
                      icon: Icons.local_fire_department_outlined,
                      accent: accent,
                      label: l10n.navStreak,
                      meta: l10n.streakRowLabel(
                        context.watch<StreakController>().currentStreak(
                          totalCategories: categories.length,
                        ),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              StreakScreen(totalCategories: categories.length),
                        ),
                      ),
                    ),
                  ],
                );
              },
    );
  }
}

/// A full-width glass row: accent icon, label, trailing meta.
class _MetaRow extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String label;
  final String meta;
  final VoidCallback onTap;

  const _MetaRow({
    required this.icon,
    required this.accent,
    required this.label,
    required this.meta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BadrGlass(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: Badr.label())),
          Text(meta, style: Badr.sub()),
        ],
      ),
    );
  }
}
