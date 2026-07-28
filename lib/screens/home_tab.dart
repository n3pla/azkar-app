import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/azkar_repository.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../utils/category_titles.dart';
import '../widgets/category_card.dart';
import '../widgets/hijri_date_card.dart';
import '../widgets/prayer_times_card.dart';
import 'azkar_list_screen.dart';
import 'qibla_screen.dart';
import 'tasbih_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final Future<List<AzkarCategory>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = context.read<AzkarRepository>().loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<List<AzkarCategory>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final categories = snapshot.data!;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const HijriDateCard(),
            const SizedBox(height: 12),
            const PrayerTimesCard(),
            const SizedBox(height: 12),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: ListTile(
                leading: const Icon(Icons.fingerprint),
                title: Text(l10n.tasbihCounterTitle),
                subtitle: Text(l10n.tasbihCounterSubtitle),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TasbihScreen()),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.explore_outlined),
                title: Text(l10n.qiblaTitle),
                subtitle: Text(l10n.qiblaEntrySubtitle),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const QiblaScreen()),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.azkarCategoriesHeader,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...categories.map(
              (category) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CategoryCard(
                  categoryId: category.id,
                  title: categoryDisplayTitle(l10n, category.id),
                  subtitle: l10n.azkarCountLabel(category.items.length),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AzkarListScreen(category: category),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
