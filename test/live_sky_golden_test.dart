import 'package:azkar_app/controllers/theme_controller.dart';
import 'package:azkar_app/theme/sky_theme.dart';
import 'package:azkar_app/widgets/live_sky_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pins the live sky's render at fixed times of day.
///
/// The goldens are the Flutter half of a visual comparison: `tool/sky_reference.html`
/// renders the very same minutes using the prototype's own code, screenshot at
/// the same 430x932 through headless Chrome. If a change here moves the sun,
/// look at both before accepting the new golden.
///
///   flutter test --update-goldens test/live_sky_golden_test.dart
void main() {
  // Every segment of the SKY keyframe table, plus both horizon crossings.
  const times = [300, 345, 390, 480, 600, 720, 840, 960, 1080, 1170, 1230, 1280];
  const surface = Size(430, 932);

  Widget harness(ThemeController controller, int m) => MediaQuery(
    data: const MediaQueryData(size: surface),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: ChangeNotifierProvider<ThemeController>.value(
        value: controller,
        child: SizedBox.fromSize(
          size: surface,
          child: LiveSkyBackground(minutesOverride: m),
        ),
      ),
    ),
  );

  Future<void> pumpAt(
    WidgetTester tester,
    int m, {
    SkyPalette palette = SkyPalette.full,
  }) async {
    SharedPreferences.setMockInitialValues({});
    // Deliberately not `load()`: that starts the minute clock, and a pending
    // timer trips the test binding. `minutesOverride` supplies the time, so
    // the palette is the only state these goldens need.
    final controller = ThemeController();
    if (palette != SkyPalette.full) await controller.setSkyPalette(palette);
    addTearDown(controller.dispose);

    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness(controller, m));
  }

  for (final m in times) {
    testWidgets('sky at m=$m', (tester) async {
      await pumpAt(tester, m);
      await expectLater(
        find.byType(LiveSkyBackground),
        matchesGoldenFile('goldens/sky_full_$m.png'),
      );
    });
  }

  for (final palette in [SkyPalette.calm, SkyPalette.warm]) {
    testWidgets('sky at m=720 on ${palette.name}', (tester) async {
      await pumpAt(tester, 720, palette: palette);
      await expectLater(
        find.byType(LiveSkyBackground),
        matchesGoldenFile('goldens/sky_${palette.name}_720.png'),
      );
    });
  }
}
