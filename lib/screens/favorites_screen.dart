import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/favorites_controller.dart';
import '../data/azkar_repository.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../theme/badr.dart';
import '../widgets/dhikr_tile.dart';
import '../widgets/live_sky_background.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late final Future<List<AzkarCategory>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = context.read<AzkarRepository>().loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final favoriteIds = context.watch<FavoritesController>().favoriteIds;

    // Header lives in the body, not a Material AppBar -- a transparent AppBar
    // still reserves an opaque scaffold strip, which showed as a white band
    // over the sky.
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
                          l10n.navFavorites.toUpperCase(),
                          style: Badr.eyebrow(size: 11, tracking: 0.14),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<AzkarCategory>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final favoriteDhikrs = <Dhikr>[
                  for (final category in snapshot.data!)
                    for (final dhikr in category.items)
                      if (favoriteIds.contains(dhikr.id)) dhikr,
                ];

                if (favoriteDhikrs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.favoritesEmptyMessage,
                        textAlign: TextAlign.center,
                        style: Badr.sub(size: 12.5),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: favoriteDhikrs.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final dhikr = favoriteDhikrs[index];
                    return DhikrTile(key: ValueKey(dhikr.id), dhikr: dhikr);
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
