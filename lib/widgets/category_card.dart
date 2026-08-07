import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'glow_card.dart';
import 'progress_ring.dart';

/// A category tile: accent icon, title, dhikr count, and an optional
/// progress ring -- replacing the old photographic arch-framed card (no
/// more bespoke marble art in the new design).
class CategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// 0..1 completion, or null to omit the ring (used in the Home preview).
  final double? progress;

  const CategoryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final t = appTokensOf(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: t.tile,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: t.div),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: t.acc, size: 20),
                if (progress != null)
                  ProgressRing(
                    progress: progress!,
                    size: 26,
                    strokeWidth: 3,
                    trackColor: t.text.withValues(alpha: 0.14),
                    color: t.acc,
                    glowColor: t.glow,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: t.text,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(subtitle, style: TextStyle(fontSize: 11, color: t.muted)),
          ],
        ),
      ),
    );
  }
}
