import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/lume_animation.dart';

class LumePageReveal extends StatefulWidget {
  final List<Widget> children;
  final Duration staggerDelay;
  final Duration initialDelay;
  final double slideDistance;
  final double blurAmount;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;

  const LumePageReveal({
    super.key,
    required this.children,
    this.staggerDelay = LumeAnimation.cardStagger,
    this.initialDelay = const Duration(milliseconds: 50),
    this.slideDistance = 24.0,
    this.blurAmount = 14.0,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  State<LumePageReveal> createState() => _LumePageRevealState();
}

class _LumePageRevealState extends State<LumePageReveal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final totalMs = widget.initialDelay.inMilliseconds +
        (widget.children.length * widget.staggerDelay.inMilliseconds) +
        LumeAnimation.pageRevealDuration.inMilliseconds;

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return Column(
      mainAxisAlignment: widget.mainAxisAlignment,
      crossAxisAlignment: widget.crossAxisAlignment,
      children: List.generate(widget.children.length, (index) {
        final child = widget.children[index];
        if (disableAnimations) return child;

        final startMs = widget.initialDelay.inMilliseconds +
            (index * widget.staggerDelay.inMilliseconds);
        final durationMs = LumeAnimation.pageRevealDuration.inMilliseconds;
        final totalMs = _controller.duration!.inMilliseconds;

        final startInterval = (startMs / totalMs).clamp(0.0, 1.0);
        final endInterval = ((startMs + durationMs) / totalMs).clamp(0.0, 1.0);

        final animation = CurvedAnimation(
          parent: _controller,
          curve: Interval(
            startInterval,
            endInterval,
            curve: LumeAnimation.smooth,
          ),
        );

        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final progress = animation.value;
            final opacity = progress;
            final yOffset = widget.slideDistance * (1.0 - progress);
            final blur = widget.blurAmount * (1.0 - progress);

            return ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: max(0.001, blur),
                sigmaY: max(0.001, blur),
              ),
              child: Transform.translate(
                offset: Offset(0, yOffset),
                child: Opacity(
                  opacity: opacity,
                  child: child,
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
