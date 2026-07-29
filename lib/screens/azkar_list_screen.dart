import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/streak_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../utils/category_titles.dart';
import '../widgets/dhikr_tile.dart';
import '../widgets/glow_card.dart';

class AzkarListScreen extends StatefulWidget {
  final AzkarCategory category;

  const AzkarListScreen({super.key, required this.category});

  @override
  State<AzkarListScreen> createState() => _AzkarListScreenState();
}

class _AzkarListScreenState extends State<AzkarListScreen> {
  final Set<String> _completedIds = {};

  void _onDhikrCompleted(String dhikrId) {
    setState(() => _completedIds.add(dhikrId));
    if (_completedIds.length == widget.category.items.length) {
      context.read<StreakController>().markCategoryCompleted(widget.category.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = appTokensOf(context);
    final total = widget.category.items.length;
    final done = _completedIds.length;

    return Scaffold(
      appBar: AppBar(title: Text(categoryDisplayTitle(l10n, widget.category.id))),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(
              color: t.bg,
              border: Border(bottom: BorderSide(color: t.div)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.recitedCountLabel(done, total),
                  style: TextStyle(fontSize: 11.5, color: t.muted),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 3,
                    backgroundColor: t.text.withValues(alpha: 0.12),
                    color: t.acc,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: total,
              separatorBuilder: (context, index) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final dhikr = widget.category.items[index];
                return DhikrTile(
                  key: ValueKey(dhikr.id),
                  dhikr: dhikr,
                  index: index + 1,
                  total: total,
                  onCompleted: () => _onDhikrCompleted(dhikr.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
