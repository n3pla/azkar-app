import 'package:azkar_app/widgets/badr_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Renders the launcher icon source art. Not a regression test so much as the
/// build step for `assets/icon/app_icon.png`: the mark is already drawn by
/// [BadrLogo], so rendering it here beats redrawing it in an image editor.
///
///     flutter test test/app_icon_golden_test.dart --update-goldens
///     dart run flutter_launcher_icons
void main() {
  testWidgets('app icon source art', (tester) async {
    tester.view.physicalSize = const Size(1024, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const RepaintBoundary(
        child: DecoratedBox(
          // Opaque: iOS rejects launcher icons with an alpha channel, and a
          // flat dark ground is what the app itself sits on at night.
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.25),
              radius: 0.95,
              colors: [Color(0xFF1B1D26), Color(0xFF08090C)],
            ),
          ),
          child: Center(child: BadrLogo(size: 620)),
        ),
      ),
    );

    await expectLater(
      find.byType(BadrLogo),
      matchesGoldenFile('../assets/icon/app_icon.png'),
    );
  });
}
