import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_animation.dart';

enum GradientPalette {
  deepPurple,
  neonCyan,
  goldenLume,
  cyberMagenta,
  midnightPlum,
  custom,
}

class LumeAnimatedGradient extends StatefulWidget {
  final GradientPalette palette;
  final List<Color>? customColors;
  final Duration speed;
  final bool showNoise;
  final bool showRadialGlow;
  final Widget? child;

  const LumeAnimatedGradient({
    super.key,
    this.palette = GradientPalette.deepPurple,
    this.customColors,
    this.speed = LumeAnimation.gradientSpeed,
    this.showNoise = true,
    this.showRadialGlow = true,
    this.child,
  });

  @override
  State<LumeAnimatedGradient> createState() => _LumeAnimatedGradientState();
}

class _LumeAnimatedGradientState extends State<LumeAnimatedGradient>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  LinearGradient get _baseGradient {
    if (widget.palette == GradientPalette.custom &&
        widget.customColors != null &&
        widget.customColors!.length >= 2) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: widget.customColors!,
      );
    }

    switch (widget.palette) {
      case GradientPalette.neonCyan:
        return LumeColors.neonCyanGradient;
      case GradientPalette.goldenLume:
        return LumeColors.goldenLumeGradient;
      case GradientPalette.cyberMagenta:
        return LumeColors.cyberMagentaGradient;
      case GradientPalette.midnightPlum:
        return LumeColors.midnightPlumGradient;
      case GradientPalette.deepPurple:
      default:
        return LumeColors.deepPurpleGradient;
    }
  }

  List<Color> get _glowColors {
    switch (widget.palette) {
      case GradientPalette.neonCyan:
        return [const Color(0x5906B6D4), const Color(0x4010B981)];
      case GradientPalette.goldenLume:
        return [const Color(0x59FFD43B), const Color(0x40F59E0B)];
      case GradientPalette.cyberMagenta:
        return [const Color(0x59EC4899), const Color(0x40A855F7)];
      case GradientPalette.midnightPlum:
        return [const Color(0x4DA855F7), const Color(0x337C3AED)];
      case GradientPalette.deepPurple:
      default:
        return [const Color(0x598B5CF6), const Color(0x40EC4899)];
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.speed,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return Stack(
      children: [
        // Base Animated Dynamic Gradient
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = disableAnimations ? 0.5 : _controller.value;
            final alignStart = Alignment(-1.0 + sin(t * pi) * 0.4, -1.0 + cos(t * pi) * 0.3);
            final alignEnd = Alignment(1.0 - sin(t * pi) * 0.4, 1.0 - cos(t * pi) * 0.3);

            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: alignStart,
                  end: alignEnd,
                  colors: _baseGradient.colors,
                  stops: _baseGradient.stops,
                ),
              ),
            );
          },
        ),

        // Ambient Radial Spotlights
        if (widget.showRadialGlow)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = disableAnimations ? 0.5 : _controller.value;
              final glow = _glowColors;

              return Stack(
                children: [
                  Positioned(
                    top: -100 + sin(t * pi) * 40,
                    left: -100 + cos(t * pi) * 30,
                    child: Container(
                      width: 600,
                      height: 600,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [glow[0], Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -100 - sin(t * pi) * 35,
                    right: -100 - cos(t * pi) * 25,
                    child: Container(
                      width: 500,
                      height: 500,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [glow[1], Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

        // Foreground Content
        if (widget.child != null) widget.child!,
      ],
    );
  }
}
