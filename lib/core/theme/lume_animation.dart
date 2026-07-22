import 'package:flutter/material.dart';

/// Play Lume Animation Language Families
enum LumeAnimationFamily {
  crystal, // Premium, magical (Logo, onboarding, achievements)
  ribbon,  // Scene transitions (Page changes, entering games, role reveals)
  aurora,  // Ambient motion (Backgrounds, idle screens, waiting rooms)
  spark,   // User interaction (Buttons, chips, toggles, card presses)
  pulse,   // Important events (Notifications, role reveal, turn alerts)
  float,   // Calm movement (Cards, icons, background particles)
}

/// Metadata metadata description for Animation Language
class LumeAnimationFamilyMeta {
  final LumeAnimationFamily family;
  final String name;
  final String feeling;
  final String usedFor;
  final Curve defaultCurve;
  final Duration defaultDuration;

  const LumeAnimationFamilyMeta({
    required this.family,
    required this.name,
    required this.feeling,
    required this.usedFor,
    required this.defaultCurve,
    required this.defaultDuration,
  });
}

/// Central Play Lume Animation Tokens & Family Taxonomy
class LumeAnimation {
  // --- Durations ---
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 650);
  static const Duration ultraSlow = Duration(milliseconds: 1200);

  // --- Feature-Specific Durations ---
  static const Duration ribbonDuration = Duration(milliseconds: 650);
  static const Duration greetingDuration = Duration(milliseconds: 2200);
  static const Duration crystalFlightDuration = Duration(milliseconds: 1200);
  static const Duration pageRevealDuration = Duration(milliseconds: 550);
  static const Duration gradientSpeed = Duration(seconds: 18);
  static const Duration spotlightPulseSpeed = Duration(milliseconds: 3200);

  // --- Stagger Delays ---
  static const Duration staggerFast = Duration(milliseconds: 30);
  static const Duration staggerNormal = Duration(milliseconds: 50);
  static const Duration cardStagger = Duration(milliseconds: 80);
  static const Duration wordStagger = Duration(milliseconds: 40);
  static const Duration ribbonStagger = Duration(milliseconds: 50);

  // --- Animation Curves / Easings ---
  static const Curve smooth = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve wipe = Cubic(0.76, 0.0, 0.24, 1.0);
  static const Curve sharp = Cubic(0.4, 0.0, 0.2, 1.0);
  static const Curve bounce = ElasticOutCurve(0.8);
  static const Curve fluid = Curves.easeInOutCubic;
  static const Curve springy = SpringCurve();

  // --- Animation Language Family Metadata Map ---
  static const Map<LumeAnimationFamily, LumeAnimationFamilyMeta> families = {
    LumeAnimationFamily.crystal: LumeAnimationFamilyMeta(
      family: LumeAnimationFamily.crystal,
      name: 'Crystal',
      feeling: 'Premium, magical, shiny',
      usedFor: 'Logo, onboarding, achievements, victory rewards',
      defaultCurve: bounce,
      defaultDuration: crystalFlightDuration,
    ),
    LumeAnimationFamily.ribbon: LumeAnimationFamilyMeta(
      family: LumeAnimationFamily.ribbon,
      name: 'Ribbon',
      feeling: 'Dynamic, wiping, seamless',
      usedFor: 'Page transitions, game launches, role reveals, room joins',
      defaultCurve: wipe,
      defaultDuration: ribbonDuration,
    ),
    LumeAnimationFamily.aurora: LumeAnimationFamilyMeta(
      family: LumeAnimationFamily.aurora,
      name: 'Aurora',
      feeling: 'Ambient, deep, fluid',
      usedFor: 'Backgrounds, idle screens, waiting rooms',
      defaultCurve: fluid,
      defaultDuration: gradientSpeed,
    ),
    LumeAnimationFamily.spark: LumeAnimationFamilyMeta(
      family: LumeAnimationFamily.spark,
      name: 'Spark',
      feeling: 'Snappy, responsive, tactile',
      usedFor: 'Buttons, chips, toggles, card presses',
      defaultCurve: smooth,
      defaultDuration: fast,
    ),
    LumeAnimationFamily.pulse: LumeAnimationFamilyMeta(
      family: LumeAnimationFamily.pulse,
      name: 'Pulse',
      feeling: 'Urgent, glowing, rhythmic',
      usedFor: 'Notifications, role reveal alerts, turn timers',
      defaultCurve: Curves.easeInOut,
      defaultDuration: Duration(milliseconds: 1500),
    ),
    LumeAnimationFamily.float: LumeAnimationFamilyMeta(
      family: LumeAnimationFamily.float,
      name: 'Float',
      feeling: 'Calm, weightless, continuous',
      usedFor: 'Cards, floating icons, background particles',
      defaultCurve: Curves.easeInOut,
      defaultDuration: Duration(seconds: 4),
    ),
  };
}

/// Custom Spring Curve implementation for physics-based Flutter animations
class SpringCurve extends Curve {
  final double stiffness;
  final double damping;

  const SpringCurve({this.stiffness = 260.0, this.damping = 22.0});

  @override
  double transformInternal(double t) {
    if (t == 0.0 || t == 1.0) return t;
    final w = stiffness / 10.0;
    final d = damping / 10.0;
    return 1.0 - (1.0 - t) * (1.0 - t) * (1.0 + (w - d) * t);
  }
}
