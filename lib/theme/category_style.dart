import 'package:flutter/material.dart';

enum CategoryScene { sunrise, sunset, night, warm }

class CategoryStyle {
  final CategoryScene scene;
  final List<Color> skyColors;
  final Color hillColorFar;
  final Color hillColorNear;

  const CategoryStyle({
    required this.scene,
    required this.skyColors,
    required this.hillColorFar,
    required this.hillColorNear,
  });
}

const Map<String, CategoryStyle> categoryStyles = {
  'morning': CategoryStyle(
    scene: CategoryScene.sunrise,
    skyColors: [Color(0xFFBEE3F8), Color(0xFFFFF3D6)],
    hillColorFar: Color(0xFF5CAE7C),
    hillColorNear: Color(0xFF347A54),
  ),
  'evening': CategoryStyle(
    scene: CategoryScene.sunset,
    skyColors: [Color(0xFFFFC98A), Color(0xFFEF7F54)],
    hillColorFar: Color(0xFF4A7A63),
    hillColorNear: Color(0xFF2A4E3C),
  ),
  'after_prayer': CategoryStyle(
    scene: CategoryScene.warm,
    skyColors: [Color(0xFFCDEAC0), Color(0xFF8FC1A9)],
    hillColorFar: Color(0xFF3E6E56),
    hillColorNear: Color(0xFF234838),
  ),
  'before_sleep': CategoryStyle(
    scene: CategoryScene.night,
    skyColors: [Color(0xFF25335C), Color(0xFF0B1120)],
    hillColorFar: Color(0xFF1B2440),
    hillColorNear: Color(0xFF0E1426),
  ),
};

const CategoryStyle defaultCategoryStyle = CategoryStyle(
  scene: CategoryScene.warm,
  skyColors: [Color(0xFFCDEAC0), Color(0xFF8FC1A9)],
  hillColorFar: Color(0xFF3E6E56),
  hillColorNear: Color(0xFF234838),
);

CategoryStyle styleForCategory(String categoryId) =>
    categoryStyles[categoryId] ?? defaultCategoryStyle;
