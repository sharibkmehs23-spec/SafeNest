import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF4F0E8);
  static const Color surface = Color(0xFFFFFBF5);
  static const Color ink = Color(0xFF111827);
  static const Color muted = Color(0xFF667085);
  static const Color primary = Color(0xFF11745A);
  static const Color primaryLight = Color(0xFF20A77B);
  static const Color gold = Color(0xFFD8A63A);
  static const Color blush = Color(0xFFFFE7DC);
  static const Color mint = Color(0xFFE7F6EF);

  static const Color darkBackground = Color(0xFF08130F);
  static const Color darkSurface = Color(0xFF101C17);
  static const Color darkInk = Color(0xFFF8FAFC);
  static const Color darkMuted = Color(0xFFB6C4BE);
}

class AppTheme {
  AppTheme._();

  static TextTheme get _textTheme => const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.2,
        ),
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.8,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        bodyMedium: TextStyle(fontSize: 14, height: 1.35),
      );

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    );

    return _base(
      colorScheme: colorScheme,
      background: AppColors.background,
      textColor: AppColors.ink,
      inputFill: Colors.white,
      borderColor: Colors.black.withOpacity(0.08),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryLight,
      brightness: Brightness.dark,
    );

    return _base(
      colorScheme: colorScheme,
      background: AppColors.darkBackground,
      textColor: AppColors.darkInk,
      inputFill: AppColors.darkSurface,
      borderColor: Colors.white.withOpacity(0.10),
    );
  }

  static ThemeData _base({
    required ColorScheme colorScheme,
    required Color background,
    required Color textColor,
    required Color inputFill,
    required Color borderColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      fontFamily: 'Roboto',
      textTheme: _textTheme.apply(bodyColor: textColor, displayColor: textColor),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.brightness == Brightness.dark
            ? AppColors.primaryLight
            : AppColors.ink,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
    );
  }
}
