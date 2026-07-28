import '../models/azkar.dart';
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
    final lowerQuery = trimmed.toLowerCase();
    final results = <Dhikr>[];
    for (final category in categories) {
      for (final dhikr in category.items) {
        if (dhikr.arabic.contains(trimmed) ||
            dhikr.transliteration.toLowerCase().contains(lowerQuery) ||
            dhikr.translation.values.any(
              (value) => value.toLowerCase().contains(lowerQuery),
            )) {
          results.add(dhikr);
        }
      }
    }
    return results;
  }
}
