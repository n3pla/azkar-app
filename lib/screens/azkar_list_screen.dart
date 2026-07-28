import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../utils/category_titles.dart';
import '../widgets/dhikr_tile.dart';

class AzkarListScreen extends StatelessWidget {
  final AzkarCategory category;

  const AzkarListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(categoryDisplayTitle(l10n, category.id))),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: category.items.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final dhikr = category.items[index];
          return DhikrTile(key: ValueKey(dhikr.id), dhikr: dhikr);
        },
      ),
    );
  }
}
