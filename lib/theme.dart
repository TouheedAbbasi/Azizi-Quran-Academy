import 'package:flutter/material.dart';

/// Brand colours sampled from the official AQA logo.
class AqaColors {
  static const green = Color(0xFF0B3B2A);
  static const greenDark = Color(0xFF062617);
  static const gold = Color(0xFFBE8F3C);
  static const cream = Color(0xFFFBF3E0);
  static const card = Color(0xFFFFFCF3);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AqaColors.green,
    brightness: Brightness.light,
  ).copyWith(
    primary: AqaColors.green,
    onPrimary: AqaColors.cream,
    secondary: AqaColors.gold,
    onSecondary: AqaColors.greenDark,
    surface: AqaColors.cream,
    onSurface: AqaColors.greenDark,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AqaColors.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: AqaColors.green,
      foregroundColor: AqaColors.cream,
      centerTitle: true,
      titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AqaColors.cream),
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AqaColors.greenDark,
      contentTextStyle: const TextStyle(color: AqaColors.cream),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AqaColors.card,
      indicatorColor: AqaColors.gold.withValues(alpha: 0.3),
    ),
    cardTheme: CardThemeData(
      color: AqaColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AqaColors.gold.withValues(alpha: 0.5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AqaColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AqaColors.gold),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AqaColors.gold.withValues(alpha: 0.6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AqaColors.green, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AqaColors.green,
        foregroundColor: AqaColors.cream,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AqaColors.green,
        selectedForegroundColor: AqaColors.cream,
        foregroundColor: AqaColors.green,
        side: const BorderSide(color: AqaColors.gold),
      ),
    ),
  );
}
