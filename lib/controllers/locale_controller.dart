import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  static const _prefsKey = 'locale_code';
  static const defaultLocale = Locale('en');

  /// Defaults to English rather than following the device/browser locale,
  /// since the app's content is only fully verified in English/Arabic so far
  /// and silently switching to a system language (e.g. Russian) with no
  /// visible way to change it back was confusing for users.
  Locale _locale = defaultLocale;

  Locale get locale => _locale;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefsKey);
    if (stored != null) {
      _locale = Locale(stored);
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, locale.languageCode);
  }
}
