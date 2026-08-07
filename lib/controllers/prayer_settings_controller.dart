import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/prayer_time_service.dart';

class PrayerSettingsController extends ChangeNotifier {
  static const _prefsKey = 'prayer_calculation_method';
  static const _manualLatKey = 'manual_location_latitude';
  static const _manualLngKey = 'manual_location_longitude';
  static const _sourceKey = 'prayer_time_source';
  static const _madhabKey = 'prayer_asr_madhab';
  static const _countdownLongKey = 'countdown_format_long';

  PrayerCalculationMethod _method = PrayerCalculationMethod.muslimWorldLeague;
  PrayerCalculationMethod get method => _method;

  // Defaults to online: an authentic published source is preferred over a
  // local astronomical approximation whenever the network is available.
  PrayerSource _source = PrayerSource.online;
  PrayerSource get source => _source;

  /// Which shadow rule sets Asr. Standard (Shafi'i / Maliki / Hanbali) by
  /// default, matching adhan_dart's and AlAdhan's own defaults.
  AsrMadhab _madhab = AsrMadhab.standard;
  AsrMadhab get madhab => _madhab;

  /// The Badr Lite "Countdown" setting: compact ("2h 36m") by default, or
  /// the spelled-out long form ("2 hours 36 minutes").
  bool _countdownLong = false;
  bool get countdownLong => _countdownLong;

  double? _manualLatitude;
  double? _manualLongitude;
  double? get manualLatitude => _manualLatitude;
  double? get manualLongitude => _manualLongitude;
  bool get hasManualLocation =>
      _manualLatitude != null && _manualLongitude != null;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefsKey);
    if (stored != null) {
      _method = PrayerCalculationMethod.values.firstWhere(
        (value) => value.name == stored,
        orElse: () => PrayerCalculationMethod.muslimWorldLeague,
      );
    }
    _countdownLong = prefs.getBool(_countdownLongKey) ?? false;
    _manualLatitude = prefs.getDouble(_manualLatKey);
    _manualLongitude = prefs.getDouble(_manualLngKey);
    final storedSource = prefs.getString(_sourceKey);
    if (storedSource != null) {
      _source = PrayerSource.values.firstWhere(
        (value) => value.name == storedSource,
        orElse: () => PrayerSource.online,
      );
    }
    final storedMadhab = prefs.getString(_madhabKey);
    if (storedMadhab != null) {
      _madhab = AsrMadhab.values.firstWhere(
        (value) => value.name == storedMadhab,
        orElse: () => AsrMadhab.standard,
      );
    }
    notifyListeners();
  }

  Future<void> setMadhab(AsrMadhab madhab) async {
    _madhab = madhab;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_madhabKey, madhab.name);
  }

  Future<void> setMethod(PrayerCalculationMethod method) async {
    _method = method;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, method.name);
  }

  Future<void> setSource(PrayerSource source) async {
    _source = source;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sourceKey, source.name);
  }

  Future<void> setCountdownLong(bool long) async {
    _countdownLong = long;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_countdownLongKey, long);
  }

  Future<void> setManualLocation(double latitude, double longitude) async {
    _manualLatitude = latitude;
    _manualLongitude = longitude;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_manualLatKey, latitude);
    await prefs.setDouble(_manualLngKey, longitude);
  }

  Future<void> clearManualLocation() async {
    _manualLatitude = null;
    _manualLongitude = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_manualLatKey);
    await prefs.remove(_manualLngKey);
  }
}
