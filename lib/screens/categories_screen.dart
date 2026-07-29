import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../utils/category_titles.dart';
import '../widgets/category_card.dart';
import '../widgets/glow_card.dart';
import 'azkar_list_screen.dart';

const _categoryIcons = {
  'morning': Icons.wb_twilight,
  'evening': Icons.nightlight_round,
  'after_prayer': Icons.self_improvement,
  'before_sleep': Icons.bedtime_outlined,
};

/// The full azkar-categories grid, reached from Home's "See all N" link --
/// the design handoff's own Categories screen (its progress ring lives on
/// each CategoryCard; there's no real per-category completion percentage
/// tracked yet beyond the Streak feature's all-or-nothing per day, so this
/// uses that same signal rather than a separate untracked metric).
class CategoriesScreen extends StatelessWidget {
  final List<AzkarCategory> categories;

  const CategoriesScreen({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = appTokensOf(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
        children: categories
            .map(
              (category) => CategoryCard(
                icon: _categoryIcons[category.id] ?? Icons.auto_awesome,
                title: categoryDisplayTitle(l10n, category.id),
                subtitle: l10n.azkarCountLabel(category.items.length),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AzkarListScreen(category: category),
                  ),
                ),
              ),
            )
            .toList(),
      ),
      backgroundColor: t.bg,
    );
  }
}
