import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_animation.dart';

enum TextRevealMode { words, chars, lines, children }
enum SlideDirection { up, down, left, right, none }

class LumeBlurRevealText extends StatefulWidget {
  final String? text;
  final Widget? child;
  final double blurAmount;
  final Color glowColor;
  final SlideDirection slideDirection;
  final double slideDistance;
  final Duration staggerDelay;
  final Duration initialDelay;
  final Duration duration;
  final TextRevealMode mode;
  final TextStyle? style;

  const LumeBlurRevealText({
    super.key,
    this.text,
    this.child,
    this.blurAmount = 12.0,
    this.glowColor = LumeColors.gold,
    this.slideDirection = SlideDirection.up,
    this.slideDistance = 18.0,
    this.staggerDelay = LumeAnimation.wordStagger,
    this.initialDelay = Duration.zero,
    this.duration = LumeAnimation.pageRevealDuration,
    this.mode = TextRevealMode.words,
    this.style,
  });

  @override
  State<LumeBlurRevealText> createState() => _LumeBlurRevealTextState();
}

class _LumeBlurRevealTextState extends State<LumeBlurRevealText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    if (widget.initialDelay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.initialDelay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _getSlideOffset() {
    switch (widget.slideDirection) {
      case SlideDirection.up:
        return Offset(0, widget.slideDistance);
      case SlideDirection.down:
        return Offset(0, -widget.slideDistance);
      case SlideDirection.left:
        return Offset(widget.slideDistance, 0);
      case SlideDirection.right:
        return Offset(-widget.slideDistance, 0);
      case SlideDirection.none:
        return Offset.zero;
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    if (widget.child != null || widget.text == null) {
      return _buildSingleAnimatedItem(
        child: widget.child ?? const SizedBox.shrink(),
        disableAnimations: disableAnimations,
        index: 0,
      );
    }

    final textStr = widget.text!;
    List<String> items = [];

    switch (widget.mode) {
      case TextRevealMode.chars:
        items = textStr.split('');
        break;
      case TextRevealMode.lines:
        items = textStr.split('\n');
        break;
      case TextRevealMode.words:
      case TextRevealMode.children:
        items = textStr.split(' ');
        break;
    }

    return Wrap(
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: List.generate(items.length, (i) {
        final item = items[i];
        final spacing = (widget.mode == TextRevealMode.words && i < items.length - 1)
            ? ' '
            : '';

        return _buildSingleAnimatedItem(
          child: Text(
            '$item$spacing',
            style: (widget.style ?? const TextStyle()).copyWith(
              shadows: [
                Shadow(
                  color: widget.glowColor.withValues(alpha: 0.6),
                  blurRadius: 15,
                ),
              ],
            ),
          ),
          disableAnimations: disableAnimations,
          index: i,
        );
      }),
    );
  }

  Widget _buildSingleAnimatedItem({
    required Widget child,
    required bool disableAnimations,
    required int index,
  }) {
    if (disableAnimations) return child;

    final startDelay = (index * widget.staggerDelay.inMilliseconds) /
        (_controller.duration?.inMilliseconds ?? 500);

    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        startDelay.clamp(0.0, 0.9),
        1.0,
        curve: LumeAnimation.smooth,
      ),
    );

    final offset = _getSlideOffset();

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final progress = animation.value;
        final currentBlur = widget.blurAmount * (1.0 - progress);
        final currentOffset = Offset(
          offset.dx * (1.0 - progress),
          offset.dy * (1.0 - progress),
        );

        return ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: max(0.001, currentBlur),
            sigmaY: max(0.001, currentBlur),
          ),
          child: Transform.translate(
            offset: currentOffset,
            child: Opacity(
              opacity: progress,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
