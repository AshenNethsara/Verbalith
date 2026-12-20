import 'package:flutter/material.dart';

class VerbalithTheme {
  static const Color amberAccent = Color(0xFFF59E0B);
  static const Color obsidianBg = Color(0xFF080B12);
  static const Color obsidianSurface = Color(0xFF0E131F);
  static const Color obsidianCard = Color(0xFF161E2E);

  static ThemeData darkTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: amberAccent,
      brightness: Brightness.dark,
      surface: obsidianSurface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: obsidianBg,
      cardTheme: CardTheme(
        color: obsidianCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF1F293D)),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: obsidianSurface,
        indicatorColor: Color(0x26F59E0B),
      ),
    );
  }

  static ThemeData lightTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: amberAccent,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
    );
  }
}
