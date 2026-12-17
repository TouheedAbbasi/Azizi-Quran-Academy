import 'package:flutter/material.dart';

import 'l10n.dart';

/// Brand colours sampled from the official AQA logo.
class AqaColors {
  static const green = Color(0xFF0B3B2A);
  static const greenDark = Color(0xFF062617);
  static const gold = Color(0xFFBE8F3C);
  static const goldDark = Color(0xFF8A5F14);
  static const goldTint = Color(0xFFF4E8C8);
  static const cream = Color(0xFFFBF3E0);
  static const card = Color(0xFFFFFCF3);
  static const line = Color(0xFFE3D7BC);
  static const ink = Color(0xFF1C2A23);
}

ThemeData buildTheme(Lang lang) {
  final ur = lang == Lang.ur;
  final scheme = ColorScheme.fromSeed(seedColor: AqaColors.green, brightness: Brightness.light).copyWith(
    primary: AqaColors.green,
    onPrimary: AqaColors.cream,
    secondary: AqaColors.gold,
    onSecondary: AqaColors.greenDark,
    surface: AqaColors.cream,
    onSurface: AqaColors.ink,
    outline: AqaColors.line,
  );
  final radius = BorderRadius.circular(14);

  return ThemeData(
    useMaterial3: true,
    fontFamily: ur ? 'NotoNaskh' : 'Hind',
    colorScheme: scheme,
    scaffoldBackgroundColor: AqaColors.cream,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
    }),
    appBarTheme: AppBarTheme(
      backgroundColor: AqaColors.green,
      foregroundColor: AqaColors.cream,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: ur ? 'NotoNaskh' : 'Marcellus',
        fontSize: ur ? 19 : 20,
        fontWeight: ur ? FontWeight.w700 : FontWeight.w400,
        letterSpacing: ur ? 0 : 0.4,
        color: AqaColors.cream,
      ),
    ),
    cardTheme: CardThemeData(
      color: AqaColors.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: radius, side: const BorderSide(color: AqaColors.line)),
    ),
    dividerTheme: const DividerThemeData(color: AqaColors.line, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AqaColors.card,
      border: OutlineInputBorder(borderRadius: radius, borderSide: const BorderSide(color: AqaColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: const BorderSide(color: AqaColors.line)),
      focusedBorder:
          OutlineInputBorder(borderRadius: radius, borderSide: const BorderSide(color: AqaColors.green, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AqaColors.green,
        foregroundColor: AqaColors.cream,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AqaColors.green,
        side: const BorderSide(color: AqaColors.gold),
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: AqaColors.green)),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AqaColors.green,
        selectedForegroundColor: AqaColors.cream,
        foregroundColor: AqaColors.green,
        side: const BorderSide(color: AqaColors.gold),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AqaColors.green,
      foregroundColor: AqaColors.cream,
      extendedTextStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AqaColors.greenDark,
      contentTextStyle: const TextStyle(color: AqaColors.cream),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AqaColors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: AqaColors.goldTint,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: AqaColors.green,
        ),
      ),
    ),
  );
}
