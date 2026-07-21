import 'package:flutter/material.dart';

class LumeColors {
  const LumeColors._();

  static const ink = Color(0xFF160034);
  static const midnight = Color(0xFF2C006E);
  static const navy = Color(0xFF4B0AB8);
  static const surface = Color(0xFF21004B); // Deep purple surface
  static const surfaceHigh = Color(0xFF350073); // Elevated deep purple surface
  static const border = Color(0x2EFFFFFF);

  static const warmWhite = Color(0xFFFFFFFF);
  static const warmGray = Color(0xFFFFE8FF);
  static const mutedGray = Color(0xFF9F65C7); // Readable lighter purple/gray

  static const violet = Color(0xFFB51CFF);
  static const indigo = Color(0xFF5C00D8);
  static const coral = Color(0xFFFF4CA8);
  static const amber = Color(0xFFFFD537);
  static const teal = Color(0xFF35D6FF);
  static const green = Color(0xFF52E38B);
  static const blue = Color(0xFF48B8FF);

  static const gameMafia = Color(0xFFFF3F7F);
  static const gameSpy = Color(0xFFFFD537);
  static const gameWord = Color(0xFFFF7A39);
  static const gameBluff = Color(0xFFC946FF);
  static const gameFamily = Color(0xFF7AF0A8);

  static LinearGradient primaryGradient([Color? accent]) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent ?? violet, indigo],
  );

  static LinearGradient warmBackground({Color accent = violet}) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [coral.withOpacity(0.38), midnight, ink],
        stops: const [0, 0.48, 1],
      );
}
