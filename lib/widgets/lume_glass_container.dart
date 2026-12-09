import 'dart:ui';
import 'package:flutter/material.dart';

import '../core/lume_glass.dart';
import '../effects/lume_reflection.dart';

/// Frosted, fluid glassmorphic surface styled with elevation presets,
/// soft ambient shadows, adaptive blurs, and interactive reflections.
class LumeGlassContainer extends StatefulWidget {
  final Widget child;
  final LumeGlassStyle style;
  final double? width;
  final double? height;
  final double? customOpacity;
  final double? customBlurSigma;
  final double? customBorderWidth;
  final double borderRadius;
  final Color? customBorderColor;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final VoidCallback? onTap;
  final Alignment? alignment;

  const LumeGlassContainer({
    super.key,
    required this.child,
    this.style = LumeGlassStyle.medium,
    this.width,
    this.height,
    this.customOpacity,
    this.customBlurSigma,
    this.customBorderWidth,
    this.borderRadius = LumeRadiusTokens.medium,
    this.customBorderColor,
    this.padding = const EdgeInsets.all(18.0),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.alignment,
  });

  @override
  State<LumeGlassContainer> createState() => _LumeGlassContainerState();
}

class _LumeGlassContainerState extends State<LumeGlassContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reflectionController;

  @override
  void initState() {
    super.initState();
    // 1.8-second duration for a premium, non-flashy reflection sweep
    _reflectionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // Sweep reflection once when the page opens (entrance animation)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _reflectionController.forward();
      }
    });
  }

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onTap != null) {
      // Trigger a brief shimmer reflection on card tap/interaction
      if (_reflectionController.isAnimating) {
        _reflectionController.stop();
      }
      _reflectionController.forward(from: 0.0);
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final properties = LumeGlassTheme.propertiesFor(widget.style);
    final brightness = Theme.of(context).brightness;

    // Resolve style properties (with parameter override checks)
    final double opacity = widget.customOpacity ?? properties.opacity;
    final double baseBlur = widget.customBlurSigma ?? properties.blurSigma;
    final double borderWidth = widget.customBorderWidth ?? properties.borderWidth;

    // Adaptive Blur: Automatically adjust blur depending on dark/light background brightness
    final double adaptedBlur = brightness == Brightness.dark
        ? baseBlur * 0.8  // Reduce blur in dark theme
        : baseBlur * 1.2; // Increase blur in light theme to maintain readability

    // Resolve shadow colors (very soft ambient shadows)
    final shadowColor = Colors.black.withOpacity(0.05); // 5% opacity

    Widget glassPanel = Container(
      width: widget.width,
      height: widget.height,
      margin: widget.margin,
      alignment: widget.alignment,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: (widget.customBorderColor ?? Colors.white).withOpacity(borderWidth * 0.08),
          width: borderWidth,
        ),
        boxShadow: [
          // Soft ambient shadow that almost disappears
          BoxShadow(
            color: shadowColor,
            offset: const Offset(0, 4), // 2-6 px offset
            blurRadius: 30, // 20-40 blur
            spreadRadius: -1,
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.antiAlias,
        children: [
          // Specifies reflection overlay (restricted sweep sheen)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _reflectionController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: LumeReflectionPainter(
                      progress: _reflectionController.value,
                      opacity: 0.03, // Low opacity specular sweep (3%)
                    ),
                  );
                },
              ),
            ),
          ),

          // Main child content
          Padding(
            padding: widget.padding,
            child: widget.child,
          ),
        ],
      ),
    );

    // Apply BackdropFilter only if adaptedBlur is valid (> 0.0)
    if (adaptedBlur > 0.0) {
      glassPanel = ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: adaptedBlur, sigmaY: adaptedBlur),
          child: glassPanel,
        ),
      );
    } else {
      glassPanel = ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: glassPanel,
      );
    }

    // Wrap in RepaintBoundary to prevent container anim repaints from spreading
    Widget interactiveWidget = RepaintBoundary(child: glassPanel);

    if (widget.onTap != null) {
      interactiveWidget = GestureDetector(
        onTap: _handleTap,
        behavior: HitTestBehavior.opaque,
        child: interactiveWidget,
      );
    }

    return interactiveWidget;
  }
}
