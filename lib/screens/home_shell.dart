import 'dart:ui';

import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/accent_theme.dart';
import '../widgets/glow_card.dart';
import '../widgets/header_plate.dart';
import 'favorites_screen.dart';
import 'home_tab.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final Set<int> _visitedIndices = {0};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = appTokensOf(context);

    // Built lazily (only once a tab has actually been visited, then kept
    // alive) rather than all four up front: SearchScreen's autofocus
    // TextField would otherwise silently steal keyboard focus on launch --
    // IndexedStack only limits paint/hit-testing to the active child, not
    // focus -- and all three of Home/Favorites/Search would fire
    // AzkarRepository.loadCategories() concurrently before the user has
    // even chosen a tab.
    final tabs = [
      const HomeTab(),
      _visitedIndices.contains(1)
          ? const FavoritesScreen()
          : const SizedBox.shrink(),
      _visitedIndices.contains(2)
          ? const SearchScreen()
          : const SizedBox.shrink(),
      const SettingsScreen(),
    ];
    final titles = [
      l10n.appTitle,
      l10n.navFavorites,
      l10n.navSearch,
      l10n.navSettings,
    ];

    return Scaffold(
      extendBody: true,
      appBar: AppBar(title: HeaderPlate(title: titles[_selectedIndex])),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _selectedIndex, children: tabs),
      ),
      bottomNavigationBar: _FloatingNavPill(
        tokens: t,
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() {
          _selectedIndex = index;
          _visitedIndices.add(index);
        }),
        items: [
          (icon: Icons.home_outlined, selectedIcon: Icons.home, label: l10n.navHome),
          (icon: Icons.favorite_border, selectedIcon: Icons.favorite, label: l10n.navFavorites),
          (icon: Icons.search_outlined, selectedIcon: Icons.search, label: l10n.navSearch),
          (icon: Icons.settings_outlined, selectedIcon: Icons.settings, label: l10n.navSettings),
        ],
      ),
    );
  }
}

/// The floating, blurred nav bar from the design handoff -- 999px radius,
/// translucent `--surface`, a glowing accent-filled indicator on the active
/// item. Kept as the existing 4-destination nav (the shipped design's own
/// pill is Home/Settings-only, with Favorites/Search reached differently;
/// restructuring the app's navigation was out of scope for a visual
/// refresh, so this only re-skins the existing bar).
class _FloatingNavPill extends StatelessWidget {
  final AppTokens tokens;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<({IconData icon, IconData selectedIcon, String label})> items;

  const _FloatingNavPill({
    required this.tokens,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: tokens.surface.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: tokens.div),
              boxShadow: [
                BoxShadow(color: tokens.glow, blurRadius: 26),
                const BoxShadow(
                  color: Color(0x73000000),
                  blurRadius: 34,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(child: _navItem(context, i)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(BuildContext context, int index) {
    final selected = index == selectedIndex;
    final item = items[index];
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => onSelected(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: selected ? tokens.acc.withValues(alpha: 0.2) : null,
              borderRadius: BorderRadius.circular(999),
              border: selected ? Border.all(color: tokens.acc) : null,
              boxShadow: selected
                  ? [BoxShadow(color: tokens.glow, blurRadius: 20)]
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? item.selectedIcon : item.icon,
                  color: selected ? tokens.text : tokens.muted,
                  size: 20,
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 10,
                    color: selected ? tokens.text : tokens.muted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
