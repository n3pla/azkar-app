import 'package:flutter/material.dart';

/// Displays one cell of a grid sprite sheet without needing to pre-crop the
/// source file: scales the whole image up so one cell equals the requested
/// display size, then clips a window over just that cell.
///
/// Used for `floral_accent.png`, which arrived as a 5x2 sheet of flower
/// variations rather than a single accent graphic.
class SpriteCrop extends StatelessWidget {
  final String assetPath;
  final int column;
  final int row;
  final int columns;
  final int rows;
  final double width;
  final double height;

  const SpriteCrop({
    super.key,
    required this.assetPath,
    required this.column,
    required this.row,
    required this.columns,
    required this.rows,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        width: width,
        height: height,
        child: OverflowBox(
          maxWidth: width * columns,
          maxHeight: height * rows,
          alignment: Alignment.topLeft,
          child: Transform.translate(
            offset: Offset(-width * column, -height * row),
            child: SizedBox(
              width: width * columns,
              height: height * rows,
              child: Image.asset(assetPath, fit: BoxFit.fill),
            ),
          ),
        ),
      ),
    );
  }
}
