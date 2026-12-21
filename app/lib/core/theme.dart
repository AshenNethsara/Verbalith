import 'package:flutter/material.dart';

class VerbalithColors {
  static const obsidian = Color(0xFF09090B);
  static const surfaceDark = Color(0xFF121216);
  static const elevatedDark = Color(0xFF1A1A21);
  static const borderDark = Color(0x14FFFFFF);

  static const canvasLight = Color(0xFFFAFAFA);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const elevatedLight = Color(0xFFF4F4F5);
  static const borderLight = Color(0xFFE4E4E7);

  static const indigo = Color(0xFF6366F1);
  static const emerald = Color(0xFF10B981);
  static const amber = Color(0xFFF59E0B);
  static const sky = Color(0xFF0EA5E9);
  static const rose = Color(0xFFF43F5E);
}

class VerbalithTheme {
  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: VerbalithColors.obsidian,
      colorScheme: const ColorScheme.dark(
        primary: VerbalithColors.indigo,
        secondary: VerbalithColors.emerald,
        surface: VerbalithColors.surfaceDark,
        error: VerbalithColors.rose,
      ),
      cardTheme: CardTheme(
        color: VerbalithColors.surfaceDark,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: VerbalithColors.borderDark, width: 1),
        ),
      ),
      dividerColor: VerbalithColors.borderDark,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VerbalithColors.obsidian,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VerbalithColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VerbalithColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VerbalithColors.indigo, width: 1.4),
        ),
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: VerbalithColors.canvasLight,
      colorScheme: const ColorScheme.light(
        primary: VerbalithColors.indigo,
        secondary: VerbalithColors.emerald,
        surface: VerbalithColors.surfaceLight,
        error: VerbalithColors.rose,
      ),
      cardTheme: CardTheme(
        color: VerbalithColors.surfaceLight,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: VerbalithColors.borderLight, width: 1),
        ),
      ),
      dividerColor: VerbalithColors.borderLight,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VerbalithColors.canvasLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VerbalithColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VerbalithColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VerbalithColors.indigo, width: 1.4),
        ),
      ),
    );
  }
}
