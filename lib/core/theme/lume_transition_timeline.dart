import 'package:flutter/material.dart';
import '../../widgets/animations/lume_ribbon_transition.dart';
import '../../widgets/animations/lume_animated_gradient.dart';

enum LumeTimelinePresetName {
  loginHome,
  roomGame,
  roleReveal,
  winnerScreen,
  settingsToggle,
  quickFade,
}

enum LumeTimelineAction {
  ribbons,
  greeting,
  crystal,
  pageReveal,
  delay,
}

class LumeTimelineStep {
  final String name;
  final LumeTimelineAction action;
  final Duration duration;
  final RibbonDirection? direction;
  final RibbonPreset? preset;
  final List<Color>? colors;
  final String? playerName;
  final List<String>? greetings;
  final GradientPalette? gradientPalette;

  const LumeTimelineStep({
    required this.name,
    required this.action,
    this.duration = const Duration(milliseconds: 650),
    this.direction,
    this.preset,
    this.colors,
    this.playerName,
    this.greetings,
    this.gradientPalette,
  });
}

class LumeTimelinePresetConfig {
  final LumeTimelinePresetName id;
  final String description;
  final List<LumeTimelineStep> steps;

  const LumeTimelinePresetConfig({
    required this.id,
    required this.description,
    required this.steps,
  });
}

class LumeTransitionTimeline {
  static const Map<LumeTimelinePresetName, LumeTimelinePresetConfig> presets = {
    LumeTimelinePresetName.loginHome: LumeTimelinePresetConfig(
      id: LumeTimelinePresetName.loginHome,
      description: 'Login to Home screen transition sequence with welcome overlay and ribbon wipe',
      steps: [
        LumeTimelineStep(
          name: 'Greeting',
          action: LumeTimelineAction.greeting,
          duration: Duration(milliseconds: 1800),
          greetings: ['Welcome back \$name', 'Ready for game night?'],
        ),
        LumeTimelineStep(
          name: 'Ribbon Wipe',
          action: LumeTimelineAction.ribbons,
          duration: Duration(milliseconds: 650),
          direction: RibbonDirection.leftToRight,
          preset: RibbonPreset.defaultValue,
        ),
        LumeTimelineStep(
          name: 'Page Stagger Reveal',
          action: LumeTimelineAction.pageReveal,
          duration: Duration(milliseconds: 550),
        ),
      ],
    ),
    LumeTimelinePresetName.roomGame: LumeTimelinePresetConfig(
      id: LumeTimelinePresetName.roomGame,
      description: 'Game launch sequence from lobby into active game screen',
      steps: [
        LumeTimelineStep(
          name: 'Crystal Magic Launch',
          action: LumeTimelineAction.crystal,
          duration: Duration(milliseconds: 1000),
        ),
        LumeTimelineStep(
          name: 'Game Launch Wipes',
          action: LumeTimelineAction.ribbons,
          duration: Duration(milliseconds: 700),
          direction: RibbonDirection.diagonalDown,
          preset: RibbonPreset.gameLaunch,
        ),
        LumeTimelineStep(
          name: 'Game Screen Reveal',
          action: LumeTimelineAction.pageReveal,
          duration: Duration(milliseconds: 500),
        ),
      ],
    ),
    LumeTimelinePresetName.roleReveal: LumeTimelinePresetConfig(
      id: LumeTimelinePresetName.roleReveal,
      description: 'Secret role reveal sequence with crimson wipe',
      steps: [
        LumeTimelineStep(
          name: 'Role Alert Wipe',
          action: LumeTimelineAction.ribbons,
          duration: Duration(milliseconds: 600),
          direction: RibbonDirection.topToBottom,
          preset: RibbonPreset.roleReveal,
        ),
        LumeTimelineStep(
          name: 'Role Card Reveal',
          action: LumeTimelineAction.pageReveal,
          duration: Duration(milliseconds: 600),
        ),
      ],
    ),
    LumeTimelinePresetName.winnerScreen: LumeTimelinePresetConfig(
      id: LumeTimelinePresetName.winnerScreen,
      description: 'Victory and leaderboard celebration sequence',
      steps: [
        LumeTimelineStep(
          name: 'Golden Celebration Wipe',
          action: LumeTimelineAction.ribbons,
          duration: Duration(milliseconds: 800),
          direction: RibbonDirection.bottomToTop,
          preset: RibbonPreset.winner,
        ),
        LumeTimelineStep(
          name: 'Victory Stagger Reveal',
          action: LumeTimelineAction.pageReveal,
          duration: Duration(milliseconds: 650),
        ),
      ],
    ),
    LumeTimelinePresetName.settingsToggle: LumeTimelinePresetConfig(
      id: LumeTimelinePresetName.settingsToggle,
      description: 'Settings modal or tab toggle wipe',
      steps: [
        LumeTimelineStep(
          name: 'Settings Wipe',
          action: LumeTimelineAction.ribbons,
          duration: Duration(milliseconds: 450),
          direction: RibbonDirection.rightToLeft,
          preset: RibbonPreset.settings,
        ),
      ],
    ),
    LumeTimelinePresetName.quickFade: LumeTimelinePresetConfig(
      id: LumeTimelinePresetName.quickFade,
      description: 'Fast lightweight reveal step',
      steps: [
        LumeTimelineStep(
          name: 'Quick Page Reveal',
          action: LumeTimelineAction.pageReveal,
          duration: Duration(milliseconds: 350),
        ),
      ],
    ),
  };
}
