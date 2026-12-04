import 'package:flutter/material.dart';

class AppTheme {
  static const Color darkSpace = Color(0xFF141226);
  static const Color starBlue = Color(0xFFB7D4F2);
  static const Color glowingStar = Color(0xFFFFF6D8);
  static const Color accentGold = Color(0xFFF3D48A);
  static const Color textLight = Color(0xFFF7F1E6);
  static const Color mist = Color(0xFFD7CCE4);

  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkSpace,
      primaryColor: starBlue,
      colorScheme: const ColorScheme.dark(
        primary: starBlue,
        secondary: accentGold,
        surface: darkSpace,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textLight,
          fontSize: 44,
          fontWeight: FontWeight.w300,
          letterSpacing: 6,
        ),
        bodyLarge: TextStyle(color: textLight, fontSize: 18, height: 1.45),
        bodyMedium: TextStyle(color: textLight, fontSize: 15, height: 1.4),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textLight,
          textStyle: const TextStyle(
            fontSize: 16,
            letterSpacing: 2.4,
            fontWeight: FontWeight.w300,
          ),
        ),
      ),
    );
  }
}
