import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DayCompletion { full, partial, missed, future }

String _dayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

/// Tracks which azkar categories were completed on which day, so Home's
/// streak row and the new Streak screen have real data to show instead of
/// the design handoff's mocked history.
///
/// A day is "full" when every category the user recited from at all that
/// day reached zero remaining reps for *all* its azkar; "partial" when at
/// least one dhikr was recited but not every category is complete. The
/// design doc leaves this threshold undefined -- this is the chosen
/// interpretation, not something the handoff specifies.
class StreakController extends ChangeNotifier {
  static const _prefsKey = 'streak_log_v1';

  // dayKey -> set of completed category ids.
  final Map<String, Set<String>> _log = {};
  // dayKey -> whether the day had any recitation at all (for "partial").
  final Set<String> _touchedDays = {};

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_prefsKey) ?? const [];
    for (final entry in raw) {
      final parts = entry.split('|');
      if (parts.length != 2) continue;
      final day = parts[0];
      final cats = parts[1].split(',').where((c) => c.isNotEmpty).toSet();
      if (cats.isNotEmpty) _log[day] = cats;
      _touchedDays.add(day);
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = <String>{..._log.keys, ..._touchedDays}
        .map((day) => '$day|${_log[day]?.join(',') ?? ''}')
        .toList();
    await prefs.setStringList(_prefsKey, entries);
  }

  /// Call whenever a dhikr is recited (not just on category completion) so
  /// a partially-worked day is distinguishable from an untouched one.
  Future<void> markTouched([DateTime? day]) async {
    final key = _dayKey(day ?? DateTime.now());
    if (_touchedDays.add(key)) {
      notifyListeners();
      await _persist();
    }
  }

  Future<void> markCategoryCompleted(String categoryId, [DateTime? day]) async {
    final key = _dayKey(day ?? DateTime.now());
    final set = _log.putIfAbsent(key, () => <String>{});
    if (set.add(categoryId)) {
      _touchedDays.add(key);
      notifyListeners();
      await _persist();
    }
  }

  DayCompletion stateFor(DateTime day, {required int totalCategories}) {
    final today = DateTime.now();
    final normalized = DateTime(day.year, day.month, day.day);
    final normalizedToday = DateTime(today.year, today.month, today.day);
    if (normalized.isAfter(normalizedToday)) return DayCompletion.future;

    final key = _dayKey(day);
    final completed = _log[key]?.length ?? 0;
    if (totalCategories > 0 && completed >= totalCategories) {
      return DayCompletion.full;
    }
    if (completed > 0 || _touchedDays.contains(key)) {
      return DayCompletion.partial;
    }
    return DayCompletion.missed;
  }

  int currentStreak({required int totalCategories}) {
    var count = 0;
    var day = DateTime.now();
    // A day still in progress doesn't break the streak yet -- start
    // counting from today, but don't require today to already be full.
    if (stateFor(day, totalCategories: totalCategories) != DayCompletion.full) {
      day = day.subtract(const Duration(days: 1));
    }
    while (stateFor(day, totalCategories: totalCategories) == DayCompletion.full) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int bestStreak({required int totalCategories}) {
    if (_log.isEmpty) return 0;
    final days = _log.keys.toList()..sort();
    var best = 0;
    var running = 0;
    DateTime? prev;
    for (final key in days) {
      final parts = key.split('-').map(int.parse).toList();
      final date = DateTime(parts[0], parts[1], parts[2]);
      final isFull = (_log[key]?.length ?? 0) >= totalCategories;
      if (!isFull) {
        running = 0;
        prev = null;
        continue;
      }
      if (prev != null && date.difference(prev).inDays == 1) {
        running++;
      } else {
        running = 1;
      }
      if (running > best) best = running;
      prev = date;
    }
    return best;
  }

  double completionRate({required int totalCategories, int overDays = 30}) {
    if (totalCategories <= 0) return 0;
    var full = 0;
    final today = DateTime.now();
    for (var i = 0; i < overDays; i++) {
      final day = today.subtract(Duration(days: i));
      if (stateFor(day, totalCategories: totalCategories) == DayCompletion.full) {
        full++;
      }
    }
    return full / overDays;
  }
}
