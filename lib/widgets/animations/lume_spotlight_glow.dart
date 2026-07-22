import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_animation.dart';

enum GlowPosition {
  center,
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
  touchPosition,
}

class LumeSpotlightGlow extends StatefulWidget {
  final GlowPosition position;
  final Offset? customOffset;
  final double radius;
  final double intensity;
  final Color color;
  final bool pulsate;
  final Duration pulseSpeed;
  final bool interactive;
  final Widget? child;

  const LumeSpotlightGlow({
    super.key,
    this.position = GlowPosition.center,
    this.customOffset,
    this.radius = 450.0,
    this.intensity = 0.45,
    this.color = LumeColors.lavender,
    this.pulsate = true,
    this.pulseSpeed = LumeAnimation.spotlightPulseSpeed,
    this.interactive = false,
    this.child,
  });

  @override
  State<LumeSpotlightGlow> createState() => _LumeSpotlightGlowState();
}

class _LumeSpotlightGlowState extends State<LumeSpotlightGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Offset _pointerOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.pulseSpeed,
    );

    if (widget.pulsate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _getGlowOffset(Size size) {
    if (widget.customOffset != null) return widget.customOffset!;
    if (widget.position == GlowPosition.touchPosition || widget.interactive) {
      return _pointerOffset == Offset.zero
          ? Offset(size.width / 2, size.height / 2)
          : _pointerOffset;
    }

    switch (widget.position) {
      case GlowPosition.topLeft:
        return Offset(size.width * 0.15, size.height * 0.15);
      case GlowPosition.topRight:
        return Offset(size.width * 0.85, size.height * 0.15);
      case GlowPosition.bottomLeft:
        return Offset(size.width * 0.15, size.height * 0.85);
      case GlowPosition.bottomRight:
        return Offset(size.width * 0.85, size.height * 0.85);
      case GlowPosition.center:
      default:
        return Offset(size.width * 0.5, size.height * 0.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    Widget glowWidget = LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final offset = _getGlowOffset(size);

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final pulseScale = disableAnimations || !widget.pulsate
                ? 1.0
                : 0.95 + sin(_controller.value * pi) * 0.15;
            final currentIntensity = disableAnimations || !widget.pulsate
                ? widget.intensity
                : widget.intensity * (0.7 + sin(_controller.value * pi) * 0.3);

            return Stack(
              children: [
                Positioned(
                  left: offset.dx - (widget.radius * pulseScale) / 2,
                  top: offset.dy - (widget.radius * pulseScale) / 2,
                  child: Container(
                    width: widget.radius * pulseScale,
                    height: widget.radius * pulseScale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          widget.color.withValues(alpha: currentIntensity),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.75],
                      ),
                    ),
                  ),
                ),
                if (widget.child != null) widget.child!,
              ],
            );
          },
        );
      },
    );

    if (widget.interactive || widget.position == GlowPosition.touchPosition) {
      return Listener(
        onPointerHover: (event) {
          setState(() {
            _pointerOffset = event.localPosition;
          });
        },
        onPointerMove: (event) {
          setState(() {
            _pointerOffset = event.localPosition;
          });
        },
        child: glowWidget,
      );
    }

    return glowWidget;
  }
}
