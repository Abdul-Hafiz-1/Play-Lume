import 'package:flutter/material.dart';

import '../core/theme/lume_colors.dart';
import '../core/lume_glass.dart';
import '../effects/lume_background_blob.dart';
import '../effects/lume_spotlight.dart';

/// Premium background system implementing the Gradular Blur visual language.
/// It uses a single GPU-isolated layer with slow, ambient breathing blobs and
/// a soft radial spotlight depth layer.
class LumeGradularBackground extends StatefulWidget {
  final Widget? child;
  final List<Color>? backgroundPalette;
  final Color? accentColor;
  final Brightness themeBrightness;
  final double ambientSpotlightRadius;

  const LumeGradularBackground({
    super.key,
    this.child,
    this.backgroundPalette,
    this.accentColor,
    this.themeBrightness = Brightness.dark,
    this.ambientSpotlightRadius = 700.0,
  });

  @override
  State<LumeGradularBackground> createState() => _LumeGradularBackgroundState();
}

class _LumeGradularBackgroundState extends State<LumeGradularBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    // 4-minute slow cycle (240 seconds) to ensure motion is completely subconscious
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(minutes: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine color layers
    final palette = widget.backgroundPalette ?? LumeGlassTheme.defaultBackgroundPalette;
    
    final blob1Color = palette.isNotEmpty ? palette[0] : LumeGlassTheme.royalPurple;
    final blob2Color = palette.length > 1 ? palette[1] : LumeGlassTheme.deepPlum;
    final blob3Color = palette.length > 2 ? palette[2] : LumeGlassTheme.softPink;

    // Define 3 large, soft, edge-concentrated blobs matching constraints:
    // Kept away from the center (X = 0.5) to avoid interfering with headings and text fields.
    final blobs = [
      // Blob 1: Top-Left Corner
      BackgroundBlobConfig(
        color: blob1Color,
        baseCenterPercent: const Offset(0.12, 0.16),
        sizePercent: 0.85,
        xAmplitude: 0.08,
        yAmplitude: 0.06,
        speedMultiplier: 1.0,
      ),
      // Blob 2: Bottom-Right Corner
      BackgroundBlobConfig(
        color: blob2Color,
        baseCenterPercent: const Offset(0.88, 0.84),
        sizePercent: 0.95,
        xAmplitude: 0.06,
        yAmplitude: 0.08,
        speedMultiplier: 0.8,
      ),
      // Blob 3: Center-Right Edge (behind potential artwork positions)
      BackgroundBlobConfig(
        color: blob3Color,
        baseCenterPercent: const Offset(0.92, 0.45),
        sizePercent: 0.65,
        xAmplitude: 0.05,
        yAmplitude: 0.07,
        speedMultiplier: 1.2,
      ),
    ];

    return Stack(
      children: [
        // GPU Isolated Paint Layer
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, _) {
                final progress = _animationController.value;
                return CustomPaint(
                  painter: _CombinedBackgroundPainter(
                    progress: progress,
                    blobs: blobs,
                    brightness: widget.themeBrightness,
                    accentColor: widget.accentColor,
                    spotlightRadius: widget.ambientSpotlightRadius,
                  ),
                );
              },
            ),
          ),
        ),

        // Optional hook for noise / grain (left as future-proof extension)
        const Positioned.fill(
          child: SizedBox.shrink(),
        ),

        // Foreground Content
        if (widget.child != null) Positioned.fill(child: widget.child!),
      ],
    );
  }
}

/// Helper painter that combines base ink fill, soft blobs, and the ambient depth spotlight.
class _CombinedBackgroundPainter extends CustomPainter {
  final double progress;
  final List<BackgroundBlobConfig> blobs;
  final Brightness brightness;
  final Color? accentColor;
  final double spotlightRadius;

  _CombinedBackgroundPainter({
    required this.progress,
    required this.blobs,
    required this.brightness,
    required this.accentColor,
    required this.spotlightRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw solid background base (Deep midnight/ink color)
    final basePaint = Paint()..color = LumeColors.ink;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), basePaint);

    // 2. Draw breathing blobs
    final blobPainter = LumeBlobPainter(progress: progress, blobs: blobs);
    blobPainter.paint(canvas, size);

    // 3. Draw Ambient Depth Spotlight layer (between background blobs and glass content)
    final spotlightColor = accentColor ?? LumeGlassTheme.lavender;
    final spotlightPainter = LumeSpotlightPainter(
      progress: progress,
      color: spotlightColor,
      opacity: brightness == Brightness.dark ? 0.06 : 0.10, // Adapts to theme brightness
      radius: spotlightRadius,
    );
    spotlightPainter.paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant _CombinedBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.blobs != blobs ||
        oldDelegate.brightness != brightness ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.spotlightRadius != spotlightRadius;
  }
}
