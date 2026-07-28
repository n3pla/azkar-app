import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesController extends ChangeNotifier {
  static const _prefsKey = 'favorite_dhikr_ids';

  Set<String> _favoriteIds = <String>{};
  Set<String> get favoriteIds => _favoriteIds;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _favoriteIds = (prefs.getStringList(_prefsKey) ?? const <String>[]).toSet();
    notifyListeners();
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Future<void> toggle(String id) async {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _favoriteIds.toList());
  }
}
