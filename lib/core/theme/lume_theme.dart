import 'package:flutter/material.dart';

import 'lume_colors.dart';
import 'lume_radius.dart';
import 'lume_spacing.dart';
import 'lume_typography.dart';

enum AppThemePreset { lumeGlass, neonTabletop, caseFile }

class ThemeController {
  static final ValueNotifier<AppThemePreset> preset =
      ValueNotifier<AppThemePreset>(AppThemePreset.lumeGlass);

  static void setPreset(AppThemePreset value) {
    preset.value = value;
  }
}

class AppTheme {
  static const Color darkBase = LumeColors.midnight;
  static const Color surfaceBlue = LumeColors.surface;
  static const Color borderBlue = Color(0xFF2A3154);
  static const Color primaryBlue = LumeColors.violet;
  static const Color glowBlue = LumeColors.blue;
  static const Color textHigh = LumeColors.warmWhite;
  static const Color textMed = LumeColors.warmGray;

  static ThemeData themeFor(AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.neonTabletop:
        return _buildTheme(
          base: const Color(0xFF101826),
          surface: const Color(0xFF172238),
          border: const Color(0xFF3B5278),
          primary: LumeColors.amber,
          secondary: const Color(0xFF47D7AC),
          textMed: const Color(0xFFC4CEDB),
        );
      case AppThemePreset.caseFile:
        return _buildTheme(
          base: const Color(0xFF15110C),
          surface: const Color(0xFF241C14),
          border: const Color(0xFF5A4632),
          primary: const Color(0xFFE0B56B),
          secondary: const Color(0xFFB85252),
          textMed: const Color(0xFFD6C8B2),
        );
      case AppThemePreset.lumeGlass:
        return darkTheme;
    }
  }

  static ThemeData get darkTheme {
    return _buildTheme(
      base: LumeColors.midnight,
      surface: LumeColors.surface,
      border: LumeColors.border,
      primary: LumeColors.violet,
      secondary: LumeColors.teal,
      textMed: LumeColors.warmGray,
    );
  }

  static ThemeData _buildTheme({
    required Color base,
    required Color surface,
    required Color border,
    required Color primary,
    required Color secondary,
    required Color textMed,
  }) {
    final textTheme = LumeTypography.textTheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: base,
      fontFamily: LumeTypography.bodyFamily,
      textTheme: textTheme,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
        onSurface: LumeColors.warmWhite,
        error: LumeColors.coral,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LumeRadius.md),
          side: BorderSide(color: border, width: 1.2),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(color: LumeColors.warmWhite),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: LumeColors.warmWhite,
          elevation: 0,
          shadowColor: primary.withOpacity(0.34),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LumeRadius.md),
          ),
          padding: LumeSpacing.button,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: base.withOpacity(0.72),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: textMed.withOpacity(0.58),
        ),
        labelStyle: textTheme.labelMedium?.copyWith(color: textMed),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LumeRadius.md),
          borderSide: BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LumeRadius.md),
          borderSide: BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LumeRadius.md),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
    );
  }
}
