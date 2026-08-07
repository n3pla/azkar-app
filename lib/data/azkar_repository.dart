import '../models/azkar.dart';
import '../utils/search_text.dart';
import 'azkar_data.dart';

class AzkarRepository {
  List<AzkarCategory>? _categories;

  List<AzkarCategory>? get categories => _categories;

  Future<List<AzkarCategory>> loadCategories() async {
    return _categories ??= await loadAzkarCategories();
  }

  Dhikr? findById(String id) {
    final categories = _categories;
    if (categories == null) return null;
    for (final category in categories) {
      for (final dhikr in category.items) {
        if (dhikr.id == id) return dhikr;
      }
    }
    return null;
  }

  List<Dhikr> search(String query) {
    final categories = _categories;
    final trimmed = query.trim();
    if (categories == null || trimmed.isEmpty) return const [];
    // Folded, not raw: the Arabic in this data carries full harakat, which
    // nobody types, and the transliterations use apostrophes and macrons.
    final results = <Dhikr>[];
    for (final category in categories) {
      for (final dhikr in category.items) {
        if (matchesAllWords(dhikr.arabic, trimmed) ||
            matchesAllWords(dhikr.transliteration, trimmed) ||
            dhikr.translation.values.any(
              (value) => matchesAllWords(value, trimmed),
            )) {
          results.add(dhikr);
        }
      }
    }
    return results;
  }
}
