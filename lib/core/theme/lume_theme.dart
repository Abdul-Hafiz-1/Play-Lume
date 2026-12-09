import 'package:flutter/material.dart';

import 'lume_colors.dart';
import 'lume_radius.dart';
import 'lume_spacing.dart';
import 'lume_typography.dart';

enum AppThemePreset { playfulParty, midnightArcade, neonTabletop, caseFile }

class ThemeController {
  static final ValueNotifier<AppThemePreset> preset =
      ValueNotifier<AppThemePreset>(AppThemePreset.playfulParty);

  static void setPreset(AppThemePreset value) {
    preset.value = value;
  }

  static void togglePlayfulMode() {
    if (preset.value == AppThemePreset.playfulParty) {
      preset.value = AppThemePreset.midnightArcade;
    } else {
      preset.value = AppThemePreset.playfulParty;
    }
  }
}

class AppTheme {
  static const Color darkBase = LumeColors.background;
  static const Color surfaceBlue = LumeColors.surface;
  static const Color borderBlue = LumeColors.borderSubtle;
  static const Color primaryBlue = LumeColors.primaryViolet;
  static const Color glowBlue = LumeColors.deepViolet;
  static const Color textHigh = LumeColors.textPrimary;
  static const Color textMed = LumeColors.textSecondary;

  static ThemeData themeFor(AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.playfulParty:
        return _buildTheme(
          base: const Color(0xFFFFF0F7),
          surface: Colors.white,
          border: const Color(0x33FF2E93),
          primary: LumeColors.hotPink,
          secondary: LumeColors.partyYellow,
          textMed: const Color(0xFF76539B),
          isDark: false,
        );
      case AppThemePreset.midnightArcade:
        return darkTheme;
      case AppThemePreset.neonTabletop:
        return _buildTheme(
          base: const Color(0xFF0F1522),
          surface: const Color(0xFF182033),
          border: const Color(0x3347D7AC),
          primary: const Color(0xFFFFB84D),
          secondary: const Color(0xFF47D7AC),
          textMed: const Color(0xFFBAC5D6),
          isDark: true,
        );
      case AppThemePreset.caseFile:
        return _buildTheme(
          base: const Color(0xFF140F0D),
          surface: const Color(0xFF221A16),
          border: const Color(0x33E0B56B),
          primary: const Color(0xFFE0B56B),
          secondary: const Color(0xFFFF4D6D),
          textMed: const Color(0xFFD6C8B2),
          isDark: true,
        );
    }
  }

  static ThemeData get darkTheme {
    return _buildTheme(
      base: LumeColors.background,
      surface: LumeColors.surface,
      border: LumeColors.borderSubtle,
      primary: LumeColors.primaryViolet,
      secondary: LumeColors.softLavender,
      textMed: LumeColors.textSecondary,
      isDark: true,
    );
  }

  static ThemeData _buildTheme({
    required Color base,
    required Color surface,
    required Color border,
    required Color primary,
    required Color secondary,
    required Color textMed,
    bool isDark = true,
  }) {
    final textTheme = LumeTypography.textTheme(
      bodyColor: isDark ? LumeColors.textPrimary : const Color(0xFF240A42),
      headingColor: isDark ? LumeColors.textPrimary : const Color(0xFF18042C),
      secondaryColor: isDark ? textMed : const Color(0xFF6A458E),
      mutedColor: isDark ? LumeColors.textMuted : const Color(0xFF9070B0),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: base,
      fontFamily: LumeTypography.bodyFamily,
      textTheme: textTheme,
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: primary,
              secondary: secondary,
              surface: surface,
              onSurface: LumeColors.textPrimary,
              error: LumeColors.danger,
            )
          : ColorScheme.light(
              primary: primary,
              secondary: secondary,
              surface: surface,
              onSurface: const Color(0xFF240A42),
              error: LumeColors.danger,
            ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: isDark ? 0 : 2,
        shadowColor: const Color(0x1A2B0759),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LumeRadius.md),
          side: BorderSide(color: border, width: 1.0),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: isDark ? LumeColors.textPrimary : const Color(0xFF240A42)),
        titleTextStyle: TextStyle(
          color: isDark ? LumeColors.textPrimary : const Color(0xFF240A42),
          fontSize: 18,
          fontWeight: FontWeight.w700,
          fontFamily: LumeTypography.headingFamily,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: const Color(0xFF0F0A1A),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LumeRadius.md),
          ),
          padding: LumeSpacing.button,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LumeColors.surface,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: LumeColors.textMuted,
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
