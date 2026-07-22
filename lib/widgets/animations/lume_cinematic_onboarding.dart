import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_animation.dart';
import 'lume_animated_gradient.dart';
import 'lume_floating_particles.dart';
import 'lume_spotlight_glow.dart';

class LumeCinematicOnboardingOverlay extends StatefulWidget {
  final String nickname;
  final bool isActive;
  final VoidCallback onComplete;

  const LumeCinematicOnboardingOverlay({
    super.key,
    required this.nickname,
    required this.isActive,
    required this.onComplete,
  });

  @override
  State<LumeCinematicOnboardingOverlay> createState() =>
      _LumeCinematicOnboardingOverlayState();
}

class _LumeCinematicOnboardingOverlayState
    extends State<LumeCinematicOnboardingOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _masterTimeline;

  // Master Timeline Intervals (1400ms total magic transformation)
  late Animation<double> _ribbonAnim;
  late Animation<double> _crystalBreathAnim;
  late Animation<double> _exitAnim;

  late List<_SilkRibbonSpec> _ribbonSpecs;

  @override
  void initState() {
    super.initState();

    // 1. Handcrafted Silk Ribbon Specs (16 flowing ribbons with staggered delays & varied widths)
    final rand = math.Random();
    const ribbonCount = 16;
    final ribbonColors = [
      LumeColors.deepPlum,
      LumeColors.royalPurple,
      LumeColors.vibrantPurple,
      LumeColors.lavender,
      LumeColors.crystal,
      LumeColors.roseVelvet,
      LumeColors.gold,
    ];

    _ribbonSpecs = List.generate(ribbonCount, (i) {
      final widthFactor = 0.05 + rand.nextDouble() * 0.08;
      final staggerOption = [0.0, 0.06, 0.12, 0.18][i % 4];
      final velocity = 0.8 + rand.nextDouble() * 0.2;
      return _SilkRibbonSpec(
        widthFactor: widthFactor,
        staggerDelay: staggerOption,
        velocity: velocity,
        color: ribbonColors[i % ribbonColors.length],
      );
    });

    // 2. Single Master Animation Timeline (1400ms)
    _masterTimeline = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Ribbons explode & swallow (0 -> 500ms => 0.0 to 0.35)
    _ribbonAnim = CurvedAnimation(
      parent: _masterTimeline,
      curve: const Interval(0.0, 0.35, curve: LumeAnimation.wipe),
    );

    // Crystal breathing (350ms -> 1000ms => 0.25 to 0.71)
    _crystalBreathAnim = CurvedAnimation(
      parent: _masterTimeline,
      curve: const Interval(0.25, 0.71, curve: Curves.easeInOutCubic),
    );

    // Exit transition (1000ms -> 1400ms => 0.71 to 1.0)
    _exitAnim = CurvedAnimation(
      parent: _masterTimeline,
      curve: const Interval(0.71, 1.0, curve: Curves.easeInOutCubic),
    );

    _masterTimeline.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });

    if (widget.isActive) {
      _masterTimeline.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(LumeCinematicOnboardingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _masterTimeline.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _masterTimeline.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) return const SizedBox.shrink();

    final disableAnimations = MediaQuery.of(context).disableAnimations;
    final size = MediaQuery.of(context).size;

    return Material(
      color: Colors.transparent,
      child: AnimatedBuilder(
        animation: _masterTimeline,
        builder: (context, child) {
          final exitProgress = disableAnimations ? 1.0 : _exitAnim.value;
          final overlayOpacity = (1.0 - exitProgress).clamp(0.0, 1.0);

          if (overlayOpacity <= 0.001) {
            return const SizedBox.shrink();
          }

          return Opacity(
            opacity: overlayOpacity,
            child: Stack(
              children: [
                // STEP 2: Depth-layered background (Tinted Glass + Ambient Light + Orbiting Particles)
                Positioned.fill(
                  child: LumeAnimatedGradient(
                    palette: GradientPalette.deepPurple,
                    showNoise: !disableAnimations,
                    showRadialGlow: true,
                    child: Stack(
                      children: [
                        if (!disableAnimations)
                          const LumeFloatingParticles(
                            count: 32,
                            speed: 0.9,
                            minSize: 2.0,
                            maxSize: 5.5,
                          ),

                        const LumeSpotlightGlow(
                          position: GlowPosition.center,
                          radius: 550,
                          color: LumeColors.lavender,
                          pulsate: true,
                        ),

                        // STEP 2: ONE SECOND OF MAGIC - Real Play Lume Crystal (Hero target for Home flight)
                        Center(
                          child: Transform.scale(
                            scale: disableAnimations
                                ? 1.0
                                : 0.92 + (_crystalBreathAnim.value * 0.08),
                            child: Transform.rotate(
                              angle: disableAnimations
                                  ? 0.0
                                  : (math.sin(_masterTimeline.value * math.pi * 2) * 0.06), // Subtle ~3° breathing rotation
                              child: Hero(
                                tag: 'lume-brand-hero',
                                child: Image.asset(
                                  'assets/images/lume_logo.png',
                                  width: 160,
                                  height: 140,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Image.asset(
                                    'assets/images/lume_crystal.png',
                                    width: 150,
                                    height: 130,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // STEP 1: Flowing Silk Ribbons Expanding Outward (Bottom -> Top Ink Wipe)
                if (!disableAnimations && _ribbonAnim.value < 0.99)
                  Stack(
                    children: List.generate(_ribbonSpecs.length, (index) {
                      final spec = _ribbonSpecs[index];

                      final startDelay = spec.staggerDelay;
                      final progress = CurvedAnimation(
                        parent: _masterTimeline,
                        curve: Interval(
                          startDelay.clamp(0.0, 0.25),
                          (startDelay + 0.25).clamp(0.0, 0.35),
                          curve: LumeAnimation.wipe,
                        ),
                      ).value;

                      final ribbonWidth = size.width * spec.widthFactor * 1.5;
                      final ribbonLeft = (index * (size.width / _ribbonSpecs.length));
                      final yTranslation = (1.0 - progress) * size.height;

                      return Positioned(
                        left: ribbonLeft,
                        top: 0,
                        width: ribbonWidth,
                        height: size.height,
                        child: Transform.translate(
                          offset: Offset(0, yTranslation),
                          child: Container(
                            decoration: BoxDecoration(
                              color: spec.color,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, -6),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SilkRibbonSpec {
  final double widthFactor;
  final double staggerDelay;
  final double velocity;
  final Color color;

  const _SilkRibbonSpec({
    required this.widthFactor,
    required this.staggerDelay,
    required this.velocity,
    required this.color,
  });
}
