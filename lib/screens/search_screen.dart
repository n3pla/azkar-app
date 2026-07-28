import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/azkar_repository.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../widgets/dhikr_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final Future<List<AzkarCategory>> _categoriesFuture;
  final _controller = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categoriesFuture = context.read<AzkarRepository>().loadCategories();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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

        final trimmedQuery = _query.trim();
        final results = trimmedQuery.isEmpty
            ? const <Dhikr>[]
            : context.read<AzkarRepository>().search(trimmedQuery);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.searchHintText,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: trimmedQuery.isEmpty
                  ? Center(child: Text(l10n.searchPromptMessage))
                  : results.isEmpty
                  ? Center(child: Text(l10n.searchNoResultsMessage))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: results.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final dhikr = results[index];
                        return DhikrTile(key: ValueKey(dhikr.id), dhikr: dhikr);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
