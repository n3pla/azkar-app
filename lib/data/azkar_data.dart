import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/azkar.dart';

const azkarCategoryAssetPaths = [
  'assets/azkar/morning.json',
  'assets/azkar/evening.json',
  'assets/azkar/after_prayer.json',
  'assets/azkar/before_sleep.json',
];

Future<List<AzkarCategory>> loadAzkarCategories() async {
  final categories = <AzkarCategory>[];
  for (final path in azkarCategoryAssetPaths) {
    final raw = await rootBundle.loadString(path);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    categories.add(AzkarCategory.fromJson(json));
  }
  return categories;
}
