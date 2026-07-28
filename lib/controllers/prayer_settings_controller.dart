import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/prayer_time_service.dart';

class PrayerSettingsController extends ChangeNotifier {
  static const _prefsKey = 'prayer_calculation_method';

  PrayerCalculationMethod _method = PrayerCalculationMethod.muslimWorldLeague;
  PrayerCalculationMethod get method => _method;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefsKey);
    if (stored != null) {
      _method = PrayerCalculationMethod.values.firstWhere(
        (value) => value.name == stored,
        orElse: () => PrayerCalculationMethod.muslimWorldLeague,
      );
      notifyListeners();
    }
  }

  Future<void> setMethod(PrayerCalculationMethod method) async {
    _method = method;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, method.name);
  }
}
