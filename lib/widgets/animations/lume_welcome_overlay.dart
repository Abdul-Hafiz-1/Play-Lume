import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_animation.dart';

class LumeWelcomeOverlay extends StatefulWidget {
  final String name;
  final bool visible;
  final Duration duration;
  final List<String>? greetings;
  final VoidCallback? onComplete;
  final Widget? child;

  const LumeWelcomeOverlay({
    super.key,
    this.name = 'Player',
    required this.visible,
    this.duration = LumeAnimation.greetingDuration,
    this.greetings,
    this.onComplete,
    this.child,
  });

  @override
  State<LumeWelcomeOverlay> createState() => _LumeWelcomeOverlayState();
}

class _LumeWelcomeOverlayState extends State<LumeWelcomeOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _blurAnimation;

  String _selectedGreeting = '';

  static const List<String> _defaultGreetings = [
    'Hello \$name',
    'Welcome \$name',
    'Welcome back \$name',
    'Ready for game night?',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35, curve: LumeAnimation.smooth),
    );

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: LumeAnimation.smooth),
      ),
    );

    _blurAnimation = Tween<double>(begin: 16.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });

    if (widget.visible) {
      _pickGreeting();
      _controller.forward();
    }
  }

  void _pickGreeting() {
    final pool = (widget.greetings != null && widget.greetings!.isNotEmpty)
        ? widget.greetings!
        : _defaultGreetings;
    final randomIndex = Random().nextInt(pool.length);
    setState(() {
      _selectedGreeting = pool[randomIndex].replaceAll('\$name', widget.name);
    });
  }

  @override
  void didUpdateWidget(LumeWelcomeOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) {
      if (widget.visible) {
        _pickGreeting();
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
    if (!widget.visible && _controller.isDismissed) {
      return const SizedBox.shrink();
    }

    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final opacity = disableAnimations ? 1.0 : _fadeAnimation.value;
        final scale = disableAnimations ? 1.0 : _scaleAnimation.value;
        final blur = disableAnimations ? 0.0 : _blurAnimation.value;

        return Opacity(
          opacity: opacity,
          child: Stack(
            children: [
              // Glassmorphic Backdrop Blur
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20.0 + blur, sigmaY: 20.0 + blur),
                  child: Container(
                    color: LumeColors.overlayBackdrop,
                  ),
                ),
              ),

              // Radial Ambient Glow Spotlight
              Positioned.fill(
                child: Center(
                  child: Container(
                    width: 450,
                    height: 450,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          LumeColors.lavender.withValues(alpha: 0.25),
                          LumeColors.deepPlum.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Foreground Content
              Center(
                child: Transform.scale(
                  scale: scale,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_selectedGreeting.isNotEmpty)
                          Text(
                            _selectedGreeting,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w800,
                              color: LumeColors.lightLavender,
                              letterSpacing: -0.5,
                              shadows: [
                                Shadow(
                                  color: LumeColors.neonPink.withValues(alpha: 0.6),
                                  blurRadius: 30,
                                ),
                                Shadow(
                                  color: LumeColors.lavender.withValues(alpha: 0.4),
                                  blurRadius: 60,
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 16),

                        // Glowing Accent Divider
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          width: _controller.value > 0.2 ? 120 : 0,
                          height: 4,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            gradient: LumeColors.goldSparkGradient,
                            boxShadow: [
                              BoxShadow(
                                color: LumeColors.gold.withValues(alpha: 0.8),
                                blurRadius: 15,
                              ),
                            ],
                          ),
                        ),

                        if (widget.child != null) ...[
                          const SizedBox(height: 24),
                          widget.child!,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
