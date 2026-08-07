import 'package:azkar_app/widgets/bead_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The bead string is pure geometry with no text, so a golden is the cheapest
/// thing that fails when it regresses -- and the only way to see that beads
/// are evenly spaced rather than bunched at the turns of the wave.
Widget _string(int target, int count, BeadDesign design) => MaterialApp(
  home: Scaffold(
    backgroundColor: const Color(0xFF060607),
    body: BeadString(target: target, count: count, design: design),
  ),
);

void main() {
  testWidgets('33-bead string (Subhanallah), 12 counted', (tester) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_string(33, 12, BeadDesign.dots));
    await expectLater(
      find.byType(BeadString),
      matchesGoldenFile('goldens/bead_string_33.png'),
    );
  });

  testWidgets('100-bead string (La ilaha illallah), 40 counted', (tester) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_string(100, 40, BeadDesign.dots));
    await expectLater(
      find.byType(BeadString),
      matchesGoldenFile('goldens/bead_string_100.png'),
    );
  });

  testWidgets('100 pearls', (tester) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_string(100, 40, BeadDesign.pearls));
    await expectLater(
      find.byType(BeadString),
      matchesGoldenFile('goldens/bead_string_100_pearls.png'),
    );
  });
}
