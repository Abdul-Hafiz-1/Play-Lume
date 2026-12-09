import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Configuration for a single ambient background blob.
class BackgroundBlobConfig {
  final Color color;
  final Offset baseCenterPercent;
  final double sizePercent;
  final double xAmplitude;
  final double yAmplitude;
  final double speedMultiplier;

  const BackgroundBlobConfig({
    required this.color,
    required this.baseCenterPercent,
    required this.sizePercent,
    required this.xAmplitude,
    required this.yAmplitude,
    required this.speedMultiplier,
  });
}

/// Custom painter that draws soft, animated breathing background blobs.
class LumeBlobPainter extends CustomPainter {
  final double progress;
  final List<BackgroundBlobConfig> blobs;

  LumeBlobPainter({
    required this.progress,
    required this.blobs,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final blob in blobs) {
      // Calculate breathing offset using slow sine/cosine curves
      final double angle = progress * 2.0 * math.pi * blob.speedMultiplier;
      final double x = size.width * (blob.baseCenterPercent.dx + blob.xAmplitude * math.sin(angle));
      final double y = size.height * (blob.baseCenterPercent.dy + blob.yAmplitude * math.cos(angle));
      final double radius = size.width * blob.sizePercent;

      final center = Offset(x, y);
      
      // Paint with radial gradient for soft edge fading (Apple-like)
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            blob.color.withOpacity(0.24), // Subtle opacity
            blob.color.withOpacity(0.0),  // Extremely soft, no hard edges
          ],
          stops: const [0.0, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant LumeBlobPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.blobs != blobs;
  }
}
