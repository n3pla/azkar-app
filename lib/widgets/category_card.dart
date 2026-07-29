import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../theme/app_theme.dart';
import '../theme/category_style.dart';
import 'arch_clipper.dart';
import 'sprite_crop.dart';

class CategoryCard extends StatelessWidget {
  final String categoryId;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.categoryId,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Only the Stone skin has real art so far; fall back to it rather than
    // trying (and failing) to load images that don't exist yet for Rose/Dark.
    final skin =
        context.watch<ThemeController>().selectedSkin ?? AppSkin.stone;
    final folder = 'assets/skins/${skin.assetFolder}';
    final imagePath = '$folder/${categoryImageFile(categoryId)}';
    final framePath = '$folder/card_frame.png';
    final floralPath = '$folder/floral_accent.png';

    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        // card_frame.png's own aspect ratio (408x491) -- keeping the card
        // this shape is what makes the frame overlay line up correctly.
        aspectRatio: 408 / 491,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            // Same springline/base fractions measured for ArchClipper.
            final springlineY = height * 0.47;
            final baseY = height * 0.86;

            return Stack(
              fit: StackFit.expand,
              children: [
                ClipPath(
                  clipper: const ArchClipper(),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => ColoredBox(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: springlineY,
                  bottom: height - baseY,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xA6000000), Colors.transparent],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                ),
                Image.asset(
                  framePath,
                  fit: BoxFit.fill,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
                Positioned(
                  right: constraints.maxWidth * 0.06,
                  top: height * 0.03,
                  child: SpriteCrop(
                    assetPath: floralPath,
                    column: 0,
                    row: 0,
                    columns: 5,
                    rows: 2,
                    width: 30,
                    height: 33,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: height - baseY + 8,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
