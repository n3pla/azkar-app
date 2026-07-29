import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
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
      appBar: AppBar(title: HeaderPlate(title: titles[_selectedIndex])),
      body: SafeArea(child: IndexedStack(index: _selectedIndex, children: tabs)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() {
          _selectedIndex = index;
          _visitedIndices.add(index);
        }),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: l10n.navFavorites,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search),
            label: l10n.navSearch,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
