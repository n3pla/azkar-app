import 'package:flutter_test/flutter_test.dart';

import 'package:azkar_app/data/azkar_data.dart';
import 'package:azkar_app/data/azkar_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every bundled azkar JSON file loads with required fields present', () async {
    final categories = await loadAzkarCategories();

    expect(categories, hasLength(azkarCategoryAssetPaths.length));
    for (final category in categories) {
      expect(category.id, isNotEmpty);
      expect(category.title, isNotEmpty);
      expect(category.items, isNotEmpty);
      for (final dhikr in category.items) {
        expect(dhikr.id, isNotEmpty);
        expect(dhikr.arabic, isNotEmpty);
        expect(dhikr.transliteration, isNotEmpty);
        expect(dhikr.translation, isNotEmpty);
        expect(dhikr.repeatCount, greaterThan(0));
      }
    }
  });

  test('AzkarRepository.search finds a known dhikr by translation text', () async {
    final repository = AzkarRepository();
    await repository.loadCategories();

    final results = repository.search('Allah');
    expect(results, isNotEmpty);
  });

  test('AzkarRepository.findById returns null before content is loaded', () {
    final repository = AzkarRepository();
    expect(repository.findById('adhkar_1'), isNull);
  });
}
