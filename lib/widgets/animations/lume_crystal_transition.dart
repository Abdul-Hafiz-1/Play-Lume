import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_animation.dart';

class FlightWaypoint {
  final double x;
  final double y;
  final double? scale;
  final double? rotation;

  const FlightWaypoint({
    required this.x,
    required this.y,
    this.scale,
    this.rotation,
  });
}

class LumeCrystalTransition extends StatefulWidget {
  final String heroTag;
  final bool isActive;
  final double size;
  final Color glowColor;
  final double rotationAngle;
  final double scale;
  final List<FlightWaypoint>? flightPath;
  final Duration duration;
  final VoidCallback? onComplete;
  final Widget? customSvgContent;
  final String assetPath;

  const LumeCrystalTransition({
    super.key,
    this.heroTag = 'play-lume-crystal-hero',
    this.isActive = true,
    this.size = 120.0,
    this.glowColor = LumeColors.lavender,
    this.rotationAngle = 360.0,
    this.scale = 1.25,
    this.flightPath,
    this.duration = LumeAnimation.crystalFlightDuration,
    this.onComplete,
    this.customSvgContent,
    this.assetPath = 'assets/images/lume_logo.png',
  });

  @override
  State<LumeCrystalTransition> createState() => _LumeCrystalTransitionState();
}

class _LumeCrystalTransitionState extends State<LumeCrystalTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotateAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: widget.rotationAngle * (math.pi / 180.0),
    ).animate(
      CurvedAnimation(parent: _controller, curve: LumeAnimation.bounce),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: widget.scale),
        weight: 50.0,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: widget.scale, end: 1.0),
        weight: 50.0,
      ),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });

    if (widget.isActive) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(LumeCrystalTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller.forward(from: 0.0);
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive && _controller.isDismissed) {
      return const SizedBox.shrink();
    }

    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return Hero(
      tag: widget.heroTag,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final rotation = disableAnimations ? 0.0 : _rotateAnimation.value;
          final scale = disableAnimations ? 1.0 : _scaleAnimation.value;
          final glowOpacity = disableAnimations ? 0.8 : _glowAnimation.value;

          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Radial Glow Backdrop
                Container(
                  width: widget.size * 1.4,
                  height: widget.size * 1.4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        widget.glowColor.withValues(alpha: 0.6 * glowOpacity),
                        LumeColors.neonPink.withValues(alpha: 0.3 * glowOpacity),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.4, 0.75],
                    ),
                  ),
                ),

                // Rotating & Scaling Real Official Crystal Image Asset
                Transform.scale(
                  scale: scale,
                  child: Transform.rotate(
                    angle: rotation,
                    child: widget.customSvgContent ??
                        Image.asset(
                          widget.assetPath,
                          width: widget.size,
                          height: widget.size,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Image.asset(
                            'assets/images/lume_crystal.png',
                            width: widget.size,
                            height: widget.size,
                            fit: BoxFit.contain,
                          ),
                        ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
