import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../theme/app_theme.dart';

/// The marble title plate used in the home shell's AppBar. Stretches only
/// its plain middle section via `centerSlice` (like a nine-patch) so the
/// ornate scrollwork end-caps keep their proportions regardless of screen
/// width, instead of distorting if the whole image were naively scaled.
class HeaderPlate extends StatelessWidget {
  final String title;

  const HeaderPlate({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final skin =
        context.watch<ThemeController>().selectedSkin ?? AppSkin.stone;
    final path = 'assets/skins/${skin.assetFolder}/header_plate.png';

    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          Image.asset(
            path,
            // header_plate.png is 990x252; its scrollwork end-caps occupy
            // roughly the outer 22% on each side, with a plain stretchable
            // marble section in between.
            centerSlice: const Rect.fromLTRB(218, 0, 772, 252),
            fit: BoxFit.fill,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
