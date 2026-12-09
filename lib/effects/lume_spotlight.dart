import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Ambient Depth Spotlight Layer to introduce depth under glass components.
class LumeSpotlightPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double opacity;
  final double radius;

  LumeSpotlightPainter({
    required this.progress,
    this.color = Colors.white,
    this.opacity = 0.08, // Very faint (8%)
    this.radius = 700.0,  // 500-900 px
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Drifts slowly in a soft circular orbit
    final double angle = progress * 2.0 * math.pi;
    final double x = size.width * (0.5 + 0.08 * math.sin(angle));
    final double y = size.height * (0.4 + 0.08 * math.cos(angle));

    final center = Offset(x, y);

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withOpacity(opacity),
          color.withOpacity(0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant LumeSpotlightPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.opacity != opacity ||
        oldDelegate.radius != radius;
  }
}
