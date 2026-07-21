import 'package:flutter/material.dart';

class LumeShadows {
  const LumeShadows._();

  static List<BoxShadow> glow(Color color, {double opacity = 0.22}) => [
    BoxShadow(
      color: color.withOpacity(opacity),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> panel = [
    BoxShadow(color: Color(0x52000000), blurRadius: 30, offset: Offset(0, 18)),
  ];
}
