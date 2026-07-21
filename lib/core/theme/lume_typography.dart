import 'package:flutter/material.dart';

import 'lume_colors.dart';

class LumeTypography {
  const LumeTypography._();

  static const headingFamily = 'Sora';
  static const bodyFamily = 'Space Grotesk';

  static TextTheme textTheme({Color bodyColor = LumeColors.warmWhite}) {
    const display = TextStyle(
      fontFamily: headingFamily,
      color: LumeColors.warmWhite,
      fontWeight: FontWeight.w800,
      letterSpacing: 0,
    );
    const body = TextStyle(
      fontFamily: bodyFamily,
      color: LumeColors.warmGray,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
    );

    return TextTheme(
      displayLarge: display.copyWith(
        fontSize: 40,
        height: 1.04,
        fontWeight: FontWeight.w900,
      ),
      displayMedium: display.copyWith(fontSize: 34, height: 1.05),
      headlineLarge: display.copyWith(fontSize: 30, height: 1.08),
      headlineMedium: display.copyWith(fontSize: 24, height: 1.12),
      titleLarge: display.copyWith(fontSize: 20, height: 1.16),
      titleMedium: display.copyWith(
        fontSize: 16,
        height: 1.22,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: body.copyWith(color: bodyColor, fontSize: 16, height: 1.45),
      bodyMedium: body.copyWith(fontSize: 14, height: 1.42),
      bodySmall: body.copyWith(
        fontSize: 12,
        height: 1.32,
        color: LumeColors.mutedGray,
      ),
      labelLarge: body.copyWith(
        color: LumeColors.warmWhite,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
      labelMedium: body.copyWith(
        color: LumeColors.warmWhite,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      labelSmall: body.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: LumeColors.warmGray,
      ),
    );
  }
}
