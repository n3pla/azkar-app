import 'package:azkar_app/theme/badr.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A tappable [BadrGlass] used to lay a full-size ink overlay *over* its own
/// child, so anything interactive inside it was unreachable -- the hadith
/// chapter rows inside an expanded book card being the case that showed it.
void main() {
  testWidgets('an inner tappable wins over the card it sits in', (tester) async {
    var cardTaps = 0;
    var rowTaps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: BadrGlass(
              onTap: () => cardTaps++,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('header'),
                  InkWell(
                    onTap: () => rowTaps++,
                    child: const SizedBox(
                      height: 40,
                      width: 200,
                      child: Text('chapter row'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('chapter row'));
    await tester.pumpAndSettle();
    expect(rowTaps, 1);
    expect(cardTaps, 0, reason: 'the card must not also toggle');

    // And the card itself still works where nothing else claims the tap.
    await tester.tap(find.text('header'));
    await tester.pumpAndSettle();
    expect(cardTaps, 1);
    expect(rowTaps, 1);
  });
}
