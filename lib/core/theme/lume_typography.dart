import 'package:flutter/material.dart';

import 'lume_colors.dart';

class LumeTypography {
  const LumeTypography._();

  static const headingFamily = 'Sora';
  static const bodyFamily = 'Space Grotesk';
  static const monoFamily = 'Space Grotesk';
  static const codeFamily = 'Space Grotesk';
  static const List<String> fallbackFamilies = ['Roboto', 'Segoe UI', 'sans-serif'];

  static TextTheme textTheme({
    Color bodyColor = LumeColors.textPrimary,
    Color headingColor = LumeColors.textPrimary,
    Color secondaryColor = LumeColors.textSecondary,
    Color mutedColor = LumeColors.textMuted,
  }) {
    final display = TextStyle(
      fontFamily: headingFamily,
      fontFamilyFallback: fallbackFamilies,
      color: headingColor,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    );

    final body = TextStyle(
      fontFamily: bodyFamily,
      fontFamilyFallback: fallbackFamilies,
      color: secondaryColor,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    );

    return TextTheme(
      displayLarge: display.copyWith(
        fontSize: 38,
        height: 1.10,
        fontWeight: FontWeight.w900,
        letterSpacing: -1.0,
      ),
      displayMedium: display.copyWith(
        fontSize: 32,
        height: 1.15,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
      ),
      headlineLarge: display.copyWith(
        fontSize: 26,
        height: 1.20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineMedium: display.copyWith(
        fontSize: 22,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: display.copyWith(
        fontSize: 18,
        height: 1.30,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: display.copyWith(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: display.copyWith(
        fontSize: 14,
        height: 1.40,
        fontWeight: FontWeight.w600,
        color: secondaryColor,
      ),
      bodyLarge: body.copyWith(
        color: bodyColor,
        fontSize: 16,
        height: 1.50,
      ),
      bodyMedium: body.copyWith(
        fontSize: 14,
        height: 1.45,
      ),
      bodySmall: body.copyWith(
        fontSize: 12,
        height: 1.40,
        color: mutedColor,
      ),
      labelLarge: body.copyWith(
        color: headingColor,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      labelMedium: body.copyWith(
        color: secondaryColor,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelSmall: body.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: mutedColor,
        letterSpacing: 0.4,
      ),
    );
  }
}
