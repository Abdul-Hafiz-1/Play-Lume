import 'package:flutter/material.dart';

import 'theme/lume_colors.dart';

/// Presets representing different glass elevations and visual density.
enum LumeGlassStyle {
  subtle,
  medium,
  prominent,
}

/// Standard radius tokens for rounded corners across the app.
class LumeRadiusTokens {
  const LumeRadiusTokens._();

  static const double small = 12.0;
  static const double medium = 18.0;
  static const double large = 24.0;
  static const double hero = 32.0;
}

/// Central configuration class for Fluid Glass and Gradular Background tokens.
class LumeGlassTheme {
  const LumeGlassTheme._();

  static const Color royalPurple = LumeColors.backgroundElevated;
  static const Color deepPlum = LumeColors.surface;
  static const Color lavender = LumeColors.softLavender;
  static const Color crystalWhite = LumeColors.textPrimary;
  static const Color primaryViolet = LumeColors.primaryViolet;
  static const Color softPink = Color(0xFFFF85FF);

  /// Default background palette colors for breathing background effects.
  static const List<Color> defaultBackgroundPalette = [
    LumeColors.background,
    LumeColors.backgroundElevated,
    LumeColors.surface,
  ];

  /// Get glass style properties for a preset.
  static GlassStyleProperties propertiesFor(LumeGlassStyle style) {
    switch (style) {
      case LumeGlassStyle.subtle:
        return const GlassStyleProperties(
          opacity: 0.08,
          blurSigma: 0.0, // Bypass blur for subtle chips to save GPU
          borderWidth: 0.8,
        );
      case LumeGlassStyle.medium:
        return const GlassStyleProperties(
          opacity: 0.14,
          blurSigma: 6.0,
          borderWidth: 1.0,
        );
      case LumeGlassStyle.prominent:
        return const GlassStyleProperties(
          opacity: 0.22,
          blurSigma: 12.0,
          borderWidth: 1.2,
        );
    }
  }
}

/// Model holding standard glass container styling properties.
class GlassStyleProperties {
  final double opacity;
  final double blurSigma;
  final double borderWidth;

  const GlassStyleProperties({
    required this.opacity,
    required this.blurSigma,
    required this.borderWidth,
  });
}
