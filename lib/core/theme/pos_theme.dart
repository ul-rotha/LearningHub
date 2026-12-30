import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_language.dart';

/// Selectable primary theme colors for the POS application.
enum AppThemeColor {
  navyBlue(
    label: 'Navy Blue',
    primary: Color(0xFF1E3A8A),
  ),
  chocolate(
    label: 'Chocolate',
    primary: Color(0xFF6D4C41),
  ),
  orange(
    label: 'Orange',
    primary: Color(0xFFEA580C),
  ),
  green(
    label: 'Green',
    primary: Color(0xFF15803D),
  );

  const AppThemeColor({
    required this.label,
    required this.primary,
  });

  final String label;
  final Color primary;
}

class PosTheme {
  static const ink = Color(0xFF202433);
  static const muted = Color(0xFF8A90A0);
  static const line = Color(0xFFE9EBF0);
  static const blue = Color(0xFF1E3A8A);
  static const canvas = Color(0xFFF5F6F9);

  static const TextTheme _baseTextTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 40),
    displayMedium: TextStyle(fontSize: 34),
    displaySmall: TextStyle(fontSize: 30),
    headlineLarge: TextStyle(fontSize: 26),
    headlineMedium: TextStyle(fontSize: 24),
    headlineSmall: TextStyle(fontSize: 22),
    titleLarge: TextStyle(fontSize: 20),
    titleMedium: TextStyle(fontSize: 16),
    titleSmall: TextStyle(fontSize: 14),
    bodyLarge: TextStyle(fontSize: 16),
    bodyMedium: TextStyle(fontSize: 14),
    bodySmall: TextStyle(fontSize: 12),
    labelLarge: TextStyle(fontSize: 14),
    labelMedium: TextStyle(fontSize: 12),
    labelSmall: TextStyle(fontSize: 11),
  );

  static ThemeData get data =>
      dataFor(AppThemeColor.navyBlue, AppLanguage.english);

  static ThemeData dataFor(
    AppThemeColor themeColor, [
    AppLanguage language = AppLanguage.english,
  ]) {
    final textTheme = switch (language) {
      AppLanguage.khmer => GoogleFonts.kantumruyProTextTheme(_baseTextTheme),
      AppLanguage.chinese => GoogleFonts.notoSansScTextTheme(_baseTextTheme),
      AppLanguage.english => GoogleFonts.robotoTextTheme(_baseTextTheme),
    };

    final fontFamily = switch (language) {
      AppLanguage.khmer => GoogleFonts.kantumruyPro().fontFamily,
      AppLanguage.chinese => GoogleFonts.notoSansSc().fontFamily,
      AppLanguage.english => GoogleFonts.roboto().fontFamily,
    };

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: themeColor.primary,
        primary: themeColor.primary,
        surface: Colors.white,
      ),
      fontFamily: fontFamily,
      textTheme: textTheme,
    );
  }
}
