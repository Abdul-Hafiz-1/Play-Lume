import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../../widgets/animations/lume_animated_gradient.dart';
import '../../widgets/animations/lume_floating_particles.dart';
import '../../widgets/animations/lume_spotlight_glow.dart';
import '../../widgets/animations/lume_crystal_transition.dart';
import 'home_screen.dart';

/// Cinematic TransitionScene
/// Motion Designer Choreography Timeline:
/// 0.60s - 0.85s: Phase 3 - Silence (Subtle gradient + tiny particles only)
/// 0.85s - 1.15s: Phase 4 - Crystal Light Materialization (Soft glow + crystal gem)
/// 1.15s - 1.45s: Phase 5 - Typography & Greeting ("Welcome," + HUGE 72px username)
/// 1.45s - 2.10s: Phase 6 - Atmosphere Hold
/// 2.10s - 2.60s: Phase 7 - Morph Flight to HomeScreen (Hero translation of Crystal & Greeting)
class TransitionScene extends StatefulWidget {
  final String nickname;

  const TransitionScene({
    super.key,
    required this.nickname,
  });

  @override
  State<TransitionScene> createState() => _TransitionSceneState();
}

class _TransitionSceneState extends State<TransitionScene>
    with SingleTickerProviderStateMixin {
  late AnimationController _timelineController;

  late Animation<double> _silenceFade;
  late Animation<double> _glowIntensity;
  late Animation<double> _crystalMaterialize;
  late Animation<double> _greetingFade;

  late String _prefixGreeting;

  @override
  void initState() {
    super.initState();

    final prefixes = ['Welcome,', 'Hello,', 'Welcome back,', 'Ready for game night,'];
    final rand = math.Random();
    _prefixGreeting = prefixes[rand.nextInt(prefixes.length)];

    _timelineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    );

    // Phase 3: Silence (0.0 - 0.25 on local timeline = 0.60s - 0.85s global)
    _silenceFade = CurvedAnimation(
      parent: _timelineController,
      curve: const Interval(0.0, 0.20, curve: Curves.easeOut),
    );

    // Phase 4: Crystal Light Materialization (0.20 - 0.45 = 0.85s - 1.15s)
    _glowIntensity = CurvedAnimation(
      parent: _timelineController,
      curve: const Interval(0.20, 0.50, curve: Curves.easeInOut),
    );
    _crystalMaterialize = CurvedAnimation(
      parent: _timelineController,
      curve: const Interval(0.25, 0.55, curve: Curves.easeOutCubic),
    );

    // Phase 5: Typography Reveal (0.45 - 0.70 = 1.15s - 1.45s)
    _greetingFade = CurvedAnimation(
      parent: _timelineController,
      curve: const Interval(0.45, 0.75, curve: Curves.easeOutCubic),
    );

    _timelineController.forward();

    _timelineController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _triggerMorphFlightToHome();
      }
    });
  }

  void _triggerMorphFlightToHome() {
    if (!mounted) return;

    debugPrint('[TransitionScene] Phase 7: Morph Flight to HomeScreen Triggered');

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 650),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) =>
            HomeScreen(nickname: widget.nickname),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _timelineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: LumeColors.deepPlum,
      body: Stack(
        children: [
          // 1. Phase 3 & Beyond: Subtle Moving Gradient Backdrop
          Positioned.fill(
            child: LumeAnimatedGradient(
              palette: GradientPalette.deepPurple,
              showNoise: !disableAnimations,
              showRadialGlow: true,
              child: const SizedBox.expand(),
            ),
          ),

          // 2. Phase 3 & Beyond: Ambient Floating Particles
          if (!disableAnimations)
            const Positioned.fill(
              child: LumeFloatingParticles(
                count: 32,
                speed: 0.6,
                minSize: 1.5,
                maxSize: 4.5,
              ),
            ),

          // 3. Phase 4: Materializing Spotlight Glow
          AnimatedBuilder(
            animation: _glowIntensity,
            builder: (context, child) {
              final opacity = disableAnimations ? 1.0 : _glowIntensity.value;
              return Opacity(
                opacity: opacity,
                child: const Positioned.fill(
                  child: LumeSpotlightGlow(
                    position: GlowPosition.center,
                    radius: 600,
                    color: LumeColors.lavender,
                    pulsate: true,
                  ),
                ),
              );
            },
          ),

          // 4. Center Content: Only Crystal Gem & Elegant Typography
          Center(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Phase 4: Crystal Gem Materialization (Only Crystal, NO logo text!)
                  AnimatedBuilder(
                    animation: _crystalMaterialize,
                    builder: (context, child) {
                      final val = disableAnimations ? 1.0 : _crystalMaterialize.value;
                      return Opacity(
                        opacity: val,
                        child: Transform.scale(
                          scale: 0.85 + (val * 0.20),
                          child: child,
                        ),
                      );
                    },
                    child: LumeCrystalTransition(
                      heroTag: 'lume-brand-hero',
                      isActive: true,
                      size: 130.0,
                      glowColor: LumeColors.lavender,
                      rotationAngle: disableAnimations ? 0.0 : 12.0,
                      scale: 1.0,
                      assetPath: 'assets/images/lume_crystal.png',
                    ),
                  ),

                  const SizedBox(height: 38),

                  // Phase 5: Typography Reveal (Welcome, + HUGE Username)
                  AnimatedBuilder(
                    animation: _greetingFade,
                    builder: (context, child) {
                      final val = disableAnimations ? 1.0 : _greetingFade.value;
                      return Opacity(
                        opacity: val,
                        child: Transform.translate(
                          offset: Offset(0, (1.0 - val) * 20),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Subtitle Prefix
                        Text(
                          _prefixGreeting,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: LumeTypography.headingFamily,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD8B4FE),
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                color: Color(0x997C3AED),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Hero Username in HUGE 72px bold font
                        Hero(
                          tag: 'lume-user-greeting',
                          child: Material(
                            color: Colors.transparent,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24.0),
                              child: Text(
                                widget.nickname,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: LumeTypography.headingFamily,
                                  fontSize: 72,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -1.5,
                                  height: 1.05,
                                  shadows: [
                                    Shadow(
                                      color: Color(0xCC8B5CF6),
                                      blurRadius: 35,
                                    ),
                                    Shadow(
                                      color: Color(0x66EC4899),
                                      blurRadius: 60,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
