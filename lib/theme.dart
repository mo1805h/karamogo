import 'package:flutter/material.dart';

/// Warm, high-contrast colours and big type: the app is used by young
/// children, often outdoors, on small and cheap screens.
class KColors {
  static const orange = Color(0xFFE2662B);
  static const green = Color(0xFF2E7D32);
  static const red = Color(0xFFC62828);
  static const cream = Color(0xFFFFF7EC);
  static const ink = Color(0xFF2B1D14);
  static const sand = Color(0xFFF3E2CC);
  static const star = Color(0xFFF5A623);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: KColors.orange,
    primary: KColors.orange,
    secondary: KColors.green,
    surface: KColors.cream,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: KColors.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: KColors.cream,
      foregroundColor: KColors.ink,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
          fontSize: 22, fontWeight: FontWeight.w800, color: KColors.ink),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: KColors.ink),
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: KColors.ink),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: KColors.ink),
      bodyLarge: TextStyle(fontSize: 18, height: 1.35, color: KColors.ink),
      bodyMedium: TextStyle(fontSize: 16, color: KColors.ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(60),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        foregroundColor: KColors.ink,
        side: const BorderSide(color: KColors.ink, width: 1.5),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
  );
}
