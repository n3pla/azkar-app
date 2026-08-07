import 'package:flutter/material.dart';

import '../theme/accent_theme.dart';
import '../theme/fonts.dart';
import '../utils/tajweed.dart';

/// What each tajweed colour means, in the same colours the reader draws.
///
/// Shown under the tajweed switch in Settings. The rule names stay in
/// transliterated Arabic in every locale -- that is what they are called in
/// every tajweed class, translating them would make them harder to look up.
class TajweedLegend extends StatelessWidget {
  final AppTokens tokens;

  const TajweedLegend({super.key, required this.tokens});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in tajweedLegend())
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: tajweedColor(entry.rule),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The Arabic name needs the Arabic face named
                      // explicitly: the app's default family is Latin-only
                      // outside the `ar` locale, and these rows render in
                      // every locale.
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: entry.arabic,
                              style: const TextStyle(
                                fontFamily: kArabicFontFamily,
                              ),
                            ),
                            TextSpan(text: '  ·  ${entry.name}'),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          color: tajweedColor(entry.rule),
                        ),
                      ),
                      Text(
                        entry.note,
                        style: TextStyle(
                          fontSize: 11,
                          color: tokens.text.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
