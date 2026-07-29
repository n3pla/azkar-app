import 'package:flutter/material.dart';

/// Flat chrome-bar title, replacing the old stretchable marble plate image
/// -- the new design has no photographic chrome, just the accent-tinted
/// screen title with the app's active font (Manrope/Amiri, picked up from
/// the ambient theme).
class HeaderPlate extends StatelessWidget {
  final String title;

  const HeaderPlate({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
    );
  }
}
