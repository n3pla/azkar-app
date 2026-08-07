import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../theme/accent_theme.dart';
import '../widgets/glow_card.dart';
import '../widgets/live_sky_background.dart';
import 'books_screen.dart';
import 'categories_screen.dart';
import 'home_tab.dart';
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
    // The nav pill's active-tab indicator tracks the live sky accent, same
    // as every other restyled surface.
    final t = withAccent(
      appTokensOf(context),
      context.watch<ThemeController>().sky.accent,
    );

    // Built lazily (only once a tab has actually been visited, then kept
    // alive) rather than all four up front -- see the note this replaced in
    // the previous 5-tab version for why (autofocus/loadCategories races).
    final tabs = [
      const HomeTab(),
      _visitedIndices.contains(1)
          ? const BooksScreen()
          : const SizedBox.shrink(),
      _visitedIndices.contains(2)
          ? const CategoriesScreen()
          : const SizedBox.shrink(),
      const SettingsScreen(),
    ];
    // No app bar: in this design every tab carries its own header, and the
    // sky runs edge to edge behind them.
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            bottom: false,
            child: IndexedStack(index: _selectedIndex, children: tabs),
          ),
        ],
      ),
      bottomNavigationBar: _FloatingNavPill(
        tokens: t,
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() {
          _selectedIndex = index;
          _visitedIndices.add(index);
        }),
        items: [
          (
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            label: l10n.navHome,
          ),
          (
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book,
            label: l10n.navBooks,
          ),
          (
            icon: Icons.auto_awesome_outlined,
            selectedIcon: Icons.auto_awesome,
            label: l10n.navAzkar,
          ),
          (
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings,
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}

/// The Badr Lite navigation: not a bar but a floating cluster of separate
/// 52px glass buttons. The active one expands (`flex .22s ease`) to show its
/// uppercase label; the rest stay icon-only circles.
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 9),
            // The active button is the only one allowed to grow; the others
            // stay at their 52px intrinsic width.
            if (i == selectedIndex)
              Flexible(child: _navItem(context, i))
            else
              _navItem(context, i),
          ],
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, int index) {
    final selected = index == selectedIndex;
    final item = items[index];

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: () => onSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              height: 52,
              constraints: const BoxConstraints(minWidth: 52),
              padding: EdgeInsets.symmetric(horizontal: selected ? 20 : 0),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: selected ? 0.44 : 0.28),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: Colors.white.withValues(alpha: selected ? 0.34 : 0.16),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected ? item.selectedIcon : item.icon,
                    color: selected
                        ? tokens.text
                        : Colors.white.withValues(alpha: 0.55),
                    size: 19,
                  ),
                  if (selected) ...[
                    const SizedBox(width: 9),
                    Flexible(
                      child: Text(
                        item.label.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.4,
                          color: tokens.text,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
