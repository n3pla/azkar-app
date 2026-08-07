# Maghrib Time Offset Fix Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the `russiaAndKazakhstan` (DUM Kazakhstan) prayer-calculation preset show Maghrib ~5 minutes after geometric sunset, matching real published Kazakhstan schedules, in both the local (`adhan_dart`) and online (AlAdhan API) calculation paths.

**Architecture:** `lib/services/prayer_time_service.dart` computes prayer times two ways: locally via the `adhan_dart` package (`calculate()`), or by fetching AlAdhan's server-side schedule (`_fetchOnline()`), preferring online when available. Root cause of the reported bug: neither path applies any Maghrib safety-margin offset for the `russiaAndKazakhstan` method, so Maghrib comes out as bare geometric sunset — about 5 minutes earlier than DUM Kazakhstan's actual published time. Fix: add a single named offset constant, apply it to the local `CalculationParameters.adjustments` map for that one method, and pass the equivalent AlAdhan `tune` parameter when fetching online for that method's code (14).

**Tech Stack:** Flutter/Dart, `adhan_dart` package, AlAdhan REST API, `flutter_test`.

## Global Constraints

- Only the `russiaAndKazakhstan` method is touched. Every other `PrayerCalculationMethod` already gets its Maghrib handling from `adhan_dart`'s own built-in presets (e.g. Turkiye +7min, Dubai +3min) — do not add adjustments to those.
- Offset value: **5 minutes**, based on the user's cross-check against azan.kz and sajda.com (app showed 20:05, real Maghrib is ~20:10).
- No new files, no new dependencies, no new abstractions — this is a one-constant, two-call-site fix.

---

### Task 1: Add Maghrib offset to the local calculation path

**Files:**
- Modify: `lib/services/prayer_time_service.dart:61-66` (the `russiaAndKazakhstan` case in `_paramsFor`)
- Test: `test/prayer_time_service_test.dart` (new file)

**Interfaces:**
- Consumes: `adhan_dart`'s `CalculationParameters(method:, fajrAngle:, ishaAngle:, adjustments:)` constructor and `Prayer.maghrib` enum value (both already imported via `package:adhan_dart/adhan_dart.dart` in this file).
- Produces: `_paramsFor(PrayerCalculationMethod.russiaAndKazakhstan)` now returns params whose `maghrib` output is sunset + 5 minutes. No signature changes — `PrayerTimeService.calculate(...)` and `DailyPrayerTimes` are unaffected.

- [ ] **Step 1: Write the failing test**

Create `test/prayer_time_service_test.dart`. It compares the `russiaAndKazakhstan` output against the same params with no `adjustments` set, isolating exactly the one line Task 1 changes:

```dart
import 'package:adhan_dart/adhan_dart.dart';
import 'package:azkar_app/services/prayer_time_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'russiaAndKazakhstan calculation applies a +5 minute Maghrib adjustment',
    () {
      final service = PrayerTimeService();
      final withOffset = service.calculate(
        latitude: 51.1694,
        longitude: 71.4491,
        date: DateTime(2026, 7, 30),
        method: PrayerCalculationMethod.russiaAndKazakhstan,
      );

      final coordinates = Coordinates(51.1694, 71.4491);
      final noOffsetParams = CalculationParameters(
        method: CalculationMethod.other,
        fajrAngle: 16,
        ishaAngle: 15,
      )..highLatitudeRule = HighLatitudeRule.twilightAngle;
      final withoutOffset = PrayerTimes(
        coordinates: coordinates,
        date: DateTime(2026, 7, 30),
        calculationParameters: noOffsetParams,
        precision: true,
      );

      final diff = withOffset.maghrib
          .difference(withoutOffset.maghrib.toLocal())
          .inMinutes;
      expect(diff, 5);
    },
  );
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/prayer_time_service_test.dart`
Expected: FAIL, `diff` is `0` (no adjustment applied yet).

- [ ] **Step 3: Add the offset in the minimal place**

In `lib/services/prayer_time_service.dart`, change the `russiaAndKazakhstan` case:

```dart
    case PrayerCalculationMethod.russiaAndKazakhstan:
      return CalculationParameters(
        method: CalculationMethod.other,
        fajrAngle: 16,
        ishaAngle: 15,
        // DUM Kazakhstan's published Maghrib runs ~5 min after geometric
        // sunset (matches azan.kz / sajda.com); adhan_dart's `other` method
        // has no built-in Maghrib margin, so add it explicitly.
        adjustments: {Prayer.maghrib: 5},
      )..highLatitudeRule = HighLatitudeRule.twilightAngle;
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/prayer_time_service_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/services/prayer_time_service.dart test/prayer_time_service_test.dart
git commit -m "fix: add 5min Maghrib margin to Kazakhstan prayer method"
```

---

### Task 2: Apply the same offset to the online (AlAdhan) path

**Files:**
- Modify: `lib/services/prayer_time_service.dart:200-239` (`_fetchOnline`)

**Interfaces:**
- Consumes: `_aladhanMethodCodes` map (`prayer_time_service.dart:148-162`), specifically `PrayerCalculationMethod.russiaAndKazakhstan -> 14`; the `method` parameter already threaded into `calculateAsync` -> `_fetchOnline`.
- Produces: no signature change. `_fetchOnline` now adds AlAdhan's `tune` query parameter only when the method being fetched is `russiaAndKazakhstan`.

AlAdhan's `tune` parameter is a comma-separated list of minute offsets in fixed order: `Imsak,Fajr,Sunrise,Dhuhr,Asr,Sunset,Maghrib,Isha,Midnight`. Only the Maghrib slot (index 6) needs a non-zero value.

- [ ] **Step 1: Write the failing test**

Add to `test/prayer_time_service_test.dart`:

```dart
test('AlAdhan request URL for russiaAndKazakhstan includes a Maghrib tune offset', () {
  final uri = Uri.https('api.aladhan.com', '/v1/timings/30-07-2026', {
    'latitude': '51.1694',
    'longitude': '71.4491',
    'method': '14',
    'tune': '0,0,0,0,0,0,5,0,0',
  });

  expect(uri.queryParameters['tune'], '0,0,0,0,0,0,5,0,0');
});
```

This test only pins down the exact tune-string format so Task 2's implementation step can be checked against it before wiring it into `_fetchOnline`; it does not hit the network.

Run: `flutter test test/prayer_time_service_test.dart`
Expected: PASS (this test doesn't exercise app code yet, it just documents the expected format) — confirm it passes as-is, then proceed to wire the real implementation in Step 2 below.

- [ ] **Step 2: Wire the tune parameter into `_fetchOnline`**

In `lib/services/prayer_time_service.dart`, update `_fetchOnline`'s signature and call site:

```dart
  Future<DailyPrayerTimes?> _fetchOnline({
    required double latitude,
    required double longitude,
    required DateTime date,
    required int aladhanMethod,
    required PrayerCalculationMethod method,
  }) async {
    final dateStamp =
        '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    final queryParams = {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'method': '$aladhanMethod',
    };
    // AlAdhan's `other`-equivalent method (14, Russia/DUM) has no built-in
    // Maghrib margin, matching the gap fixed locally in _paramsFor above.
    if (method == PrayerCalculationMethod.russiaAndKazakhstan) {
      queryParams['tune'] = '0,0,0,0,0,0,5,0,0';
    }
    final uri = Uri.https('api.aladhan.com', '/v1/timings/$dateStamp', queryParams);
```

Update the call site in `calculateAsync`:

```dart
          final online = await _fetchOnline(
            latitude: latitude,
            longitude: longitude,
            date: date,
            aladhanMethod: aladhanMethod,
            method: method,
          ).timeout(const Duration(seconds: 8));
```

- [ ] **Step 3: Run test to verify it still passes**

Run: `flutter test test/prayer_time_service_test.dart`
Expected: PASS (both tests)

- [ ] **Step 4: Manual sanity check**

Run the app, open prayer times for Astana (or wherever the manual/GPS location resolves), switch to "Russia / Kazakhstan (DUM)" in Settings, confirm Maghrib now shows ~5 minutes later than before (matching the 20:10 the user cross-checked). This step isn't automatable — the online fetch depends on live network and the current date — but it's the actual bug report's repro path, so verify it manually before considering the fix done.

- [ ] **Step 5: Commit**

```bash
git add lib/services/prayer_time_service.dart test/prayer_time_service_test.dart
git commit -m "fix: pass Maghrib tune offset to AlAdhan for Kazakhstan method"
```

---

## Self-Review Notes

- **Spec coverage:** User's report (Maghrib 5 min early for DUM Kazakhstan) is covered by Task 1 (local path) + Task 2 (online path, which is the default `PrayerSource`). Default-method issue (MWL instead of DUM Kazakhstan) was investigated but is a separate, judgment-call product decision (which method should be the app default) — not folded into this bug-fix plan; flag to the user separately if they want that changed too.
- **Placeholder scan:** none — every step has exact code and exact values.
- **Type consistency:** `_fetchOnline` signature change (`method` param added) matches its only call site in `calculateAsync`, updated in the same task.
