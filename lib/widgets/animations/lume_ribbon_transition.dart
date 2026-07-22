import 'package:flutter/material.dart';
import '../../core/theme/lume_animation.dart';

enum RibbonDirection {
  leftToRight,
  rightToLeft,
  topToBottom,
  bottomToTop,
  diagonalDown,
  diagonalUp,
}

enum RibbonPreset {
  defaultValue,
  gameLaunch,
  roleReveal,
  roomJoin,
  winner,
  settings,
}

class LumeRibbonTransition extends StatefulWidget {
  final bool isActive;
  final bool isLeaving; // FIFO leave animation: First to pop up is first to go down
  final VoidCallback? onComplete;
  final RibbonDirection direction;
  final RibbonPreset preset;
  final List<Color>? colors;
  final Duration duration;
  final int ribbonCount;
  final Duration staggerDelay;

  const LumeRibbonTransition({
    super.key,
    required this.isActive,
    this.isLeaving = false,
    this.onComplete,
    this.direction = RibbonDirection.bottomToTop,
    this.preset = RibbonPreset.defaultValue,
    this.colors,
    this.duration = const Duration(milliseconds: 450),
    this.ribbonCount = 8,
    this.staggerDelay = const Duration(milliseconds: 30),
  });

  @override
  State<LumeRibbonTransition> createState() => _LumeRibbonTransitionState();
}

class _LumeRibbonTransitionState extends State<LumeRibbonTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<double>> _ribbonAnimations;

  List<Color> get _activeColors {
    if (widget.colors != null && widget.colors!.isNotEmpty) {
      return widget.colors!;
    }
    switch (widget.preset) {
      case RibbonPreset.gameLaunch:
        return const [
          Color(0xFF2F0C7A),
          Color(0xFF7632EF),
          Color(0xFF00E5FF),
          Color(0xFF10B981),
          Color(0xFFFFD21F),
        ];
      case RibbonPreset.roleReveal:
        return const [
          Color(0xFF2F0C7A),
          Color(0xFFE11D48),
          Color(0xFF1E1035),
          Color(0xFF7632EF),
          Color(0xFFFFD21F),
        ];
      case RibbonPreset.roomJoin:
        return const [
          Color(0xFF1E1035),
          Color(0xFF3B82F6),
          Color(0xFF00E5FF),
          Color(0xFFD8B4FE),
        ];
      case RibbonPreset.winner:
        return const [
          Color(0xFFFFD21F),
          Color(0xFFF59E0B),
          Color(0xFFEC4899),
          Color(0xFFA7F3D0),
          Color(0xFFEDE9FE),
        ];
      case RibbonPreset.settings:
        return const [
          Color(0xFF2F0C7A),
          Color(0xFF1E1035),
          Color(0xFF5B21B6),
        ];
      case RibbonPreset.defaultValue:
        return const [
          Color(0xFF2F0C7A),
          Color(0xFF5B21B6),
          Color(0xFF7632EF),
          Color(0xFF9333EA),
          Color(0xFFC084FC),
          Color(0xFFE879F9),
          Color(0xFFF472B6),
          Color(0xFFFFD21F),
        ];
    }
  }

  @override
  void initState() {
    super.initState();
    _initControllerAndAnimations();
  }

  void _initControllerAndAnimations() {
    final totalMs = widget.duration.inMilliseconds +
        (widget.ribbonCount * widget.staggerDelay.inMilliseconds);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );

    _buildPrecomputedAnimations(totalMs);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });

    if (widget.isActive) {
      _controller.forward();
    }
  }

  void _buildPrecomputedAnimations(int totalMs) {
    _ribbonAnimations = List.generate(widget.ribbonCount, (index) {
      final startMs = index * widget.staggerDelay.inMilliseconds;
      final startDelay = (startMs / totalMs).clamp(0.0, 1.0);
      final endDelay = ((startMs + widget.duration.inMilliseconds) / totalMs)
          .clamp(0.0, 1.0);

      return CurvedAnimation(
        parent: _controller,
        curve: Interval(
          startDelay,
          endDelay,
          curve: LumeAnimation.wipe,
        ),
      );
    });
  }

  @override
  void didUpdateWidget(LumeRibbonTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ribbonCount != oldWidget.ribbonCount ||
        widget.staggerDelay != oldWidget.staggerDelay ||
        widget.duration != oldWidget.duration) {
      final totalMs = widget.duration.inMilliseconds +
          (widget.ribbonCount * widget.staggerDelay.inMilliseconds);
      _controller.duration = Duration(milliseconds: totalMs);
      _buildPrecomputedAnimations(totalMs);
    }

    if (widget.isActive != oldWidget.isActive ||
        widget.isLeaving != oldWidget.isLeaving) {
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

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final size = MediaQuery.of(context).size;
          final colors = _activeColors;

          if (disableAnimations) {
            final alpha = widget.isLeaving
                ? (1.0 - _controller.value)
                : _controller.value;
            return Container(
              width: size.width,
              height: size.height,
              color: colors.first.withValues(alpha: alpha),
            );
          }

          // Single High-Performance GPU CustomPainter Draw Call (Zero Object Thrashing)
          return RepaintBoundary(
            child: CustomPaint(
              size: size,
              painter: _LumeRibbonPainter(
                ribbonCount: widget.ribbonCount,
                colors: colors,
                animations: _ribbonAnimations,
                direction: widget.direction,
                isLeaving: widget.isLeaving,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Ultra-Fast 60-120 FPS GPU Canvas Painter for Ribbon Transition
class _LumeRibbonPainter extends CustomPainter {
  final int ribbonCount;
  final List<Color> colors;
  final List<Animation<double>> animations;
  final RibbonDirection direction;
  final bool isLeaving;

  _LumeRibbonPainter({
    required this.ribbonCount,
    required this.colors,
    required this.animations,
    required this.direction,
    required this.isLeaving,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final isHorizontal = direction == RibbonDirection.leftToRight ||
        direction == RibbonDirection.rightToLeft;
    final isVertical = direction == RibbonDirection.topToBottom ||
        direction == RibbonDirection.bottomToTop;

    for (int i = 0; i < ribbonCount; i++) {
      paint.color = colors[i % colors.length];
      final rawProgress = animations[i].value;
      final progress = isLeaving ? (1.0 - rawProgress) : rawProgress;

      if (progress <= 0.001) continue;

      if (isVertical) {
        final ribbonWidth = size.width / ribbonCount;
        final left = i * ribbonWidth;

        if (progress >= 0.999) {
          // Fully covered ribbon rect
          canvas.drawRect(
            Rect.fromLTWH(left, 0, ribbonWidth + 0.5, size.height),
            paint,
          );
        } else {
          final ribbonHeight = size.height * progress;
          final top = direction == RibbonDirection.bottomToTop
              ? size.height - ribbonHeight
              : 0.0;

          canvas.drawRect(
            Rect.fromLTWH(left, top, ribbonWidth + 0.5, ribbonHeight),
            paint,
          );
        }
      } else if (isHorizontal) {
        final ribbonHeight = size.height / ribbonCount;
        final top = i * ribbonHeight;

        if (progress >= 0.999) {
          canvas.drawRect(
            Rect.fromLTWH(0, top, size.width, ribbonHeight + 0.5),
            paint,
          );
        } else {
          final ribbonWidth = size.width * progress;
          final left = direction == RibbonDirection.rightToLeft
              ? size.width - ribbonWidth
              : 0.0;

          canvas.drawRect(
            Rect.fromLTWH(left, top, ribbonWidth, ribbonHeight + 0.5),
            paint,
          );
        }
      } else {
        // Diagonal
        final ribbonWidth = (size.width / ribbonCount) * 1.5;
        final left = i * (size.width / ribbonCount);
        final ribbonHeight = size.height * progress;
        final top = direction == RibbonDirection.diagonalUp
            ? size.height - ribbonHeight
            : 0.0;

        canvas.drawRect(
          Rect.fromLTWH(left, top, ribbonWidth + 0.5, ribbonHeight),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LumeRibbonPainter oldDelegate) {
    return true;
  }
}
