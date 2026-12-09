import 'package:flutter/material.dart';

/// Semantic color tokens for Play Lume.
/// Rooted in a disciplined dark foundation (#100D18) with a luminous violet identity (#9B78FF).
class LumeColors {
  const LumeColors._();

  // --- Foundation Surfaces ---
  /// Deep primary canvas background (#100D18)
  static const Color background = Color(0xFF100D18);
  /// Slightly elevated container / sheet background (#191423)
  static const Color backgroundElevated = Color(0xFF191423);
  /// Standard card surface (#211A2E)
  static const Color surface = Color(0xFF211A2E);
  /// Elevated card surface / hovered / active (#2B223B)
  static const Color surfaceElevated = Color(0xFF2B223B);
  /// Glass surface tint for modal panels and overlays
  static const Color surfaceGlass = Color(0xCC211A2E);

  // --- Semantic Borders ---
  /// Subtle translucent hairline border
  static const Color borderSubtle = Color(0x1FFFFFFF);
  /// Interactive or focused border with violet accent
  static const Color borderAccent = Color(0x4D9B78FF);
  /// Legacy alias
  static const Color border = Color(0x1FFFFFFF);

  // --- Primary Brand Accents ---
  /// Luminous electric violet - primary interactive element
  static const Color primaryViolet = Color(0xFF9B78FF);
  /// Deep interactive violet
  static const Color deepViolet = Color(0xFF6B42E8);
  /// Soft lavender for secondary highlights and readable labels
  static const Color softLavender = Color(0xFFD9CCFF);

  // --- Content & Typography ---
  /// High-contrast primary text
  static const Color textPrimary = Color(0xFFF6F1FF);
  /// Secondary supporting copy
  static const Color textSecondary = Color(0xFFB1A7C1);
  /// Muted labels, timestamps, and subtle hints
  static const Color textMuted = Color(0xFF7E7394);

  // --- Semantic Signals ---
  /// Danger, elimination, Mafia theme, error states
  static const Color danger = Color(0xFFFF4D6D);
  /// Alive, connected, success confirmation
  static const Color success = Color(0xFF38E1A4);
  /// Warning, countdown, attention, voting alert
  static const Color warning = Color(0xFFFFB84D);
  /// Gold / featured star / trophy accent
  static const Color gold = Color(0xFFFFC107);
  /// Electric party yellow (highlight)
  static const Color electricYellow = Color(0xFFFFF35A);
  /// Vibrant party yellow (base)
  static const Color partyYellow = Color(0xFFFFD21F);
  /// Warm golden glow for yellow CTAs
  static const Color yellowGlow = Color(0xFFFFB800);
  /// High-contrast deep plum text for yellow buttons
  static const Color partyTextDark = Color(0xFF1B1230);
  /// Deep royal plum for light-mode text and branding
  static const Color royalPlum = Color(0xFF2F0C7A);
  /// Information, active stream, neutral signal
  static const Color info = Color(0xFF48B8FF);

  // --- Legacy Compatibility Aliases ---
  static const Color ink = Color(0xFF100D18);
  static const Color midnight = Color(0xFF191423);
  static const Color navy = Color(0xFF2B223B);
  static const Color deepPlum = Color(0xFF100D18);
  static const Color lavender = Color(0xFFD9CCFF);
  static const Color surfaceHigh = Color(0xFF2B223B);
  static const Color warmWhite = Color(0xFFF6F1FF);
  static const Color warmGray = Color(0xFFB1A7C1);
  static const Color mutedGray = Color(0xFF7E7394);
  static const Color violet = Color(0xFF9B78FF);
  static const Color indigo = Color(0xFF6B42E8);
  static const Color coral = Color(0xFFFF4D6D);
  static const Color amber = Color(0xFFFFB84D);
  static const Color teal = Color(0xFF38E1A4);
  static const Color green = Color(0xFF38E1A4);
  static const Color blue = Color(0xFF48B8FF);
  static const Color midnightPlum = Color(0xFF191423);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color lightLavender = Color(0xFFD9CCFF);
  static const Color royalPurple = Color(0xFF2F0C7A);
  static const Color vibrantPurple = Color(0xFF9B78FF);
  static const Color crystal = Color(0xFFE2B4FF);
  static const Color roseVelvet = Color(0xFFFF85FF);
  static const Color neonPink = Color(0xFFFF4D8D);
  static const Color emerald = Color(0xFF38E1A4);
  static const Color overlayBackdrop = Color(0xCC100D18);
  static const LinearGradient goldSparkGradient = LinearGradient(
    colors: [Color(0xFFFFF35A), Color(0xFFFFD21F)],
  );
  static const Color mutedLavender = Color(0xFFB1A7C1);
  static const LinearGradient neonCyanGradient = LinearGradient(
    colors: [Color(0xFF00F0FF), Color(0xFF7000FF)],
  );
  static const LinearGradient goldenLumeGradient = LinearGradient(
    colors: [Color(0xFFFFF35A), Color(0xFFFFD21F)],
  );
  static const LinearGradient cyberMagentaGradient = LinearGradient(
    colors: [Color(0xFFFF007A), Color(0xFF7928CA)],
  );
  static const LinearGradient midnightPlumGradient = LinearGradient(
    colors: [Color(0xFF191423), Color(0xFF100D18)],
  );
  static const LinearGradient deepPurpleGradient = LinearGradient(
    colors: [Color(0xFF6B42E8), Color(0xFF2F0C7A)],
  );

  // Playful Party Color Palette
  static const Color hotPink = Color(0xFFFF2E93);
  static const Color partyPink = Color(0xFFFF3385);
  static const Color berryPink = Color(0xFFFF4D8D);
  static const Color softPink = Color(0xFFFFD1EA);
  static const Color candyPink = Color(0xFFFFE3F1);
  static const Color velvetPurple = Color(0xFF381061);
  static const Color surfacePlum = Color(0xFF28114B);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color emeraldMint = Color(0xFF10E7B2);

  // Game-specific highlights
  static const Color gameMafia = Color(0xFFFF3F6C);
  static const Color gameSpy = Color(0xFFFFB84D);
  static const Color gameWord = Color(0xFFFF7A39);
  static const Color gameBluff = Color(0xFFB259FF);
  static const Color gameFamily = Color(0xFF38E1A4);

  static const LinearGradient berryPunchGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF2E93), Color(0xFFFF6584)],
  );

  static const LinearGradient partyYellowGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF35A), Color(0xFFFFD21F)],
  );

  static LinearGradient primaryGradient([Color? accent]) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent ?? hotPink, deepViolet],
  );

  static LinearGradient playfulBackgroundGradient() => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFF0F7),
      Color(0xFFF6E4FC),
      Color(0xFFEADBFF),
    ],
    stops: [0.0, 0.45, 1.0],
  );

  static LinearGradient darkBackgroundGradient() => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF1F0838),
      Color(0xFF130324),
      Color(0xFF0B0117),
    ],
    stops: [0.0, 0.45, 1.0],
  );

  static LinearGradient warmBackground({Color accent = primaryViolet}) =>
      playfulBackgroundGradient();
}
