import 'package:flutter/material.dart';

/// Represents a single app disguise theme
class AppDisguiseTheme {
  final String id;
  final String displayName;
  final String backgroundAsset;
  final Color primaryColor;
  final Color accentColor;
  final Color buttonTextColor;
  final Color buttonBorderColor;
  final Color buttonBackgroundColor;
  final Color overlayTextColor;

  const AppDisguiseTheme({
    required this.id,
    required this.displayName,
    required this.backgroundAsset,
    required this.primaryColor,
    required this.accentColor,
    required this.buttonTextColor,
    required this.buttonBorderColor,
    required this.buttonBackgroundColor,
    required this.overlayTextColor,
  });
}

/// All available themes
class AppThemes {
  static const List<AppDisguiseTheme> all = [
    jungleChase,
    spaceAdventure,
    candyWorld,
    dinoPark,
  ];

  static const jungleChase = AppDisguiseTheme(
    id: 'jungle_chase',
    displayName: 'Jungle Chase',
    backgroundAsset: 'assets/themes/jungle_chase.png',
    primaryColor: Color(0xFF4CAF50),
    accentColor: Color(0xFFFFA726),
    buttonTextColor: Color(0xFFFFFFFF),
    buttonBorderColor: Color(0xFF4CAF50),
    buttonBackgroundColor: Color(0xCC2E7D32),
    overlayTextColor: Color(0xFFFFFFFF),
  );

  static const spaceAdventure = AppDisguiseTheme(
    id: 'space_adventure',
    displayName: 'Space Adventure',
    backgroundAsset: 'assets/themes/space_adventure.png',
    primaryColor: Color(0xFF7C4DFF),
    accentColor: Color(0xFFFF4081),
    buttonTextColor: Color(0xFFFFFFFF),
    buttonBorderColor: Color(0xFF7C4DFF),
    buttonBackgroundColor: Color(0xCC4A148C),
    overlayTextColor: Color(0xFFE1BEE7),
  );

  static const candyWorld = AppDisguiseTheme(
    id: 'candy_world',
    displayName: 'Candy World',
    backgroundAsset: 'assets/themes/candy_world.png',
    primaryColor: Color(0xFFEC407A),
    accentColor: Color(0xFFFFEB3B),
    buttonTextColor: Color(0xFFFFFFFF),
    buttonBorderColor: Color(0xFFEC407A),
    buttonBackgroundColor: Color(0xCCAD1457),
    overlayTextColor: Color(0xFFFCE4EC),
  );

  static const dinoPark = AppDisguiseTheme(
    id: 'dino_park',
    displayName: 'Dino Park',
    backgroundAsset: 'assets/themes/dino_park.png',
    primaryColor: Color(0xFF26A69A),
    accentColor: Color(0xFFFF7043),
    buttonTextColor: Color(0xFFFFFFFF),
    buttonBorderColor: Color(0xFF26A69A),
    buttonBackgroundColor: Color(0xCC00695C),
    overlayTextColor: Color(0xFFE0F2F1),
  );
}
