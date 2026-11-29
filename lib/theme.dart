import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Karamogo's palette: warm earth tones from the Sahel (terracotta, saffron,
/// leaf green) on a cream background, with a deep ink for text.
class KColors {
  static const ink = Color(0xFF1F2437);
  static const muted = Color(0xFF6B6F80);
  static const cream = Color(0xFFFFF8F0);
  static const sand = Color(0xFFF6E7D3);
  static const line = Color(0xFFE9DCCB);
  static const terracotta = Color(0xFFE0603A);
  static const saffron = Color(0xFFF5A524);
  static const leaf = Color(0xFF2F9E6E);
  static const indigo = Color(0xFF4C5FD5);
  static const red = Color(0xFFD64545);
  static const star = Color(0xFFF5A524);

  // Kept for older widgets.
  static const orange = terracotta;
  static const green = leaf;

  static Color darken(Color c, [double amount = 0.18]) =>
      Color.lerp(c, Colors.black, amount)!;

  static Color tint(Color c, [double amount = 0.86]) =>
      Color.lerp(c, Colors.white, amount)!;
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: KColors.terracotta,
      primary: KColors.terracotta,
      secondary: KColors.leaf,
      surface: KColors.cream,
    ),
    scaffoldBackgroundColor: KColors.cream,
  );
  final text = GoogleFonts.nunitoTextTheme(base.textTheme).apply(
    bodyColor: KColors.ink,
    displayColor: KColors.ink,
  );
  return base.copyWith(
    textTheme: text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(fontSize: 34, fontWeight: FontWeight.w900),
      headlineMedium: text.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w900),
      headlineSmall: text.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w800),
      titleLarge: text.titleLarge?.copyWith(fontSize: 21, fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w800),
      bodyLarge: text.bodyLarge?.copyWith(fontSize: 18, height: 1.4, fontWeight: FontWeight.w600),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: KColors.cream,
      foregroundColor: KColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.nunito(
          fontSize: 20, fontWeight: FontWeight.w900, color: KColors.ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(58),
        textStyle: GoogleFonts.nunito(fontSize: 19, fontWeight: FontWeight.w900),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        foregroundColor: KColors.ink,
        side: const BorderSide(color: KColors.line, width: 2),
        textStyle: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: KColors.ink,
      contentTextStyle: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// The three subjects of the curriculum.
class Subject {
  final String key;
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;

  const Subject(this.key, this.title, this.subtitle, this.emoji, this.color);

  static const all = [
    Subject('lecture', 'Lire', 'Lettres, sons, mots et histoires', '📖', KColors.terracotta),
    Subject('calcul', 'Compter', 'Nombres, calcul, argent et formes', '🔢', KColors.indigo),
    Subject('decouverte', 'Découvrir', 'Santé, nature et vie de tous les jours', '🌍', KColors.leaf),
  ];

  static List<String> get keys => all.map((s) => s.key).toList();

  static Subject of(String key) =>
      all.firstWhere((s) => s.key == key, orElse: () => all.first);
}
