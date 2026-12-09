import 'package:flutter/material.dart';

/// Specular reflection sheen painter simulating premium glass light reflections.
class LumeReflectionPainter extends CustomPainter {
  final double progress;
  final double opacity; // Restricted to 2-4% (0.02 - 0.04)

  LumeReflectionPainter({
    required this.progress,
    this.opacity = 0.03, // 3% default
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    // Linear travel: Restricted to 20% of width (from 40% to 60% of size.width)
    final double startX = size.width * 0.40;
    final double endX = size.width * 0.60;
    final double currentX = startX + (progress * (endX - startX));

    // Sheen angle offset (45-degree slash)
    final double widthOffset = size.width * 0.15;

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(opacity),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.35, 0.5, 0.65],
      ).createShader(
        Rect.fromPoints(
          Offset(currentX - widthOffset, 0),
          Offset(currentX + widthOffset, size.height),
        ),
      );

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant LumeReflectionPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.opacity != opacity;
  }
}
