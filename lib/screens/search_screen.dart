import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/azkar_repository.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../theme/badr.dart';
import '../widgets/dhikr_tile.dart';
import '../widgets/live_sky_background.dart';

OutlineInputBorder _border(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(14),
  borderSide: BorderSide(color: color),
);

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final Future<List<AzkarCategory>> _categoriesFuture;
  final _controller = TextEditingController();
  String _query = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = context.read<AzkarRepository>().loadCategories();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // No Material AppBar: a transparent one still reserves an opaque strip of
    // scaffold surface above the body, which is what used to show as a white
    // band over the sky. The header is part of the body instead, same as every
    // other screen in this design.
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: FutureBuilder<List<AzkarCategory>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final trimmedQuery = _query.trim();
                final results = trimmedQuery.isEmpty
                    ? const <Dhikr>[]
                    : context.read<AzkarRepository>().search(trimmedQuery);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Row(
                        children: [
                          BadrBackButton(
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              autofocus: true,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: l10n.searchHintText,
                                hintStyle: Badr.sub(size: 13),
                                filled: true,
                                fillColor: Badr.glassFill,
                                prefixIcon: Icon(
                                  Icons.search,
                                  size: 18,
                                  color: Badr.textTertiary,
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 40,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 13,
                                ),
                                border: _border(Badr.glassBorder),
                                enabledBorder: _border(Badr.glassBorder),
                                focusedBorder: _border(
                                  Colors.white.withValues(alpha: 0.24),
                                ),
                              ),
                              onChanged: _onChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: trimmedQuery.isEmpty
                          ? Center(
                              child: Text(
                                l10n.searchPromptMessage,
                                style: Badr.sub(size: 12.5),
                              ),
                            )
                          : results.isEmpty
                          ? Center(
                              child: Text(
                                l10n.searchNoResultsMessage,
                                style: Badr.sub(size: 12.5),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount: results.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final dhikr = results[index];
                                return DhikrTile(
                                  key: ValueKey(dhikr.id),
                                  dhikr: dhikr,
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
