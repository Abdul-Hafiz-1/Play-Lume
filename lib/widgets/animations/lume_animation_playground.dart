import 'package:flutter/material.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_transition_timeline.dart';
import 'lume_ribbon_transition.dart';
import 'lume_welcome_overlay.dart';
import 'lume_crystal_transition.dart';
import 'lume_floating_particles.dart';
import 'lume_animated_gradient.dart';
import 'lume_spotlight_glow.dart';
import 'lume_blur_reveal_text.dart';
import 'lume_page_reveal.dart';
import 'lume_transition_sequence.dart';

class LumeAnimationPlayground extends StatefulWidget {
  const LumeAnimationPlayground({super.key});

  @override
  State<LumeAnimationPlayground> createState() => _LumeAnimationPlaygroundState();
}

class _LumeAnimationPlaygroundState extends State<LumeAnimationPlayground> {
  // Ribbon states
  bool _ribbonActive = false;
  RibbonDirection _ribbonDirection = RibbonDirection.leftToRight;
  RibbonPreset _ribbonPreset = RibbonPreset.defaultValue;

  // Welcome overlay states
  bool _welcomeActive = false;
  String _playerName = 'Alex';

  // Crystal state
  bool _crystalActive = false;

  // Particle & Gradient states
  final bool _particlesEnabled = true;
  final int _particleCount = 35;
  GradientPalette _gradientPalette = GradientPalette.deepPurple;

  // Spotlight state
  final GlowPosition _spotlightPosition = GlowPosition.center;
  final bool _spotlightPulsate = true;

  // Key state for re-triggering text/page reveals
  int _revealKey = 0;

  // Sequence Runner
  final LumeTransitionSequenceRunner _sequenceRunner = LumeTransitionSequenceRunner();

  @override
  void initState() {
    super.initState();
    _sequenceRunner.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _sequenceRunner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LumeAnimatedGradient(
        palette: _gradientPalette,
        child: Stack(
          children: [
            // Background Floating Particles
            LumeFloatingParticles(
              count: _particleCount,
              enabled: _particlesEnabled,
            ),

            // Spotlight Glow Effect
            LumeSpotlightGlow(
              position: _spotlightPosition,
              radius: 500,
              color: LumeColors.lavender,
              pulsate: _spotlightPulsate,
              interactive: _spotlightPosition == GlowPosition.touchPosition,
            ),

            // Main Content Area
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Banner
                    _buildHeader(),

                    const SizedBox(height: 20),

                    // Controls Grid
                    _buildControlsGrid(),

                    const SizedBox(height: 24),

                    // BlurRevealText & PageReveal Showcase
                    _buildShowcaseSection(),
                  ],
                ),
              ),
            ),

            // Full-Screen Render Overlays
            LumeRibbonTransition(
              isActive: _ribbonActive,
              direction: _ribbonDirection,
              preset: _ribbonPreset,
              onComplete: () {
                setState(() => _ribbonActive = false);
              },
            ),

            LumeWelcomeOverlay(
              visible: _welcomeActive,
              name: _playerName,
              onComplete: () {
                setState(() => _welcomeActive = false);
              },
            ),

            if (_crystalActive)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: LumeCrystalTransition(
                      isActive: _crystalActive,
                      onComplete: () {
                        setState(() => _crystalActive = false);
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x2EFFFFFF))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '💎 Play Lume Animation Sandbox',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: LumeColors.lightLavender,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LumeColors.vibrantPurple.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: LumeColors.lavender.withValues(alpha: 0.4)),
                ),
                child: const Text(
                  'Flutter Studio',
                  style: TextStyle(fontSize: 11, color: LumeColors.crystal, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Native GPU-accelerated Flutter animation architecture, tokens, timeline presets & debug playground.',
            style: TextStyle(fontSize: 13, color: LumeColors.mutedLavender),
          ),
          const SizedBox(height: 12),
          // Palette Switcher
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: GradientPalette.values.map((p) {
                final isSelected = _gradientPalette == p;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(p.name, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : LumeColors.mutedLavender)),
                    selected: isSelected,
                    selectedColor: LumeColors.vibrantPurple,
                    backgroundColor: Colors.black38,
                    onSelected: (_) => setState(() => _gradientPalette = p),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsGrid() {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        // 1. Ribbon Controls
        _buildCardContainer(
          title: '🎗️ Ribbon Wipe (ANY ➔ ANY)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Direction:', style: TextStyle(fontSize: 11, color: LumeColors.mutedLavender)),
              DropdownButton<RibbonDirection>(
                value: _ribbonDirection,
                dropdownColor: LumeColors.deepPlum,
                isExpanded: true,
                style: const TextStyle(fontSize: 12, color: Colors.white),
                items: RibbonDirection.values
                    .map((d) => DropdownMenuItem(value: d, child: Text(d.name)))
                    .toList(),
                onChanged: (v) => setState(() => _ribbonDirection = v!),
              ),
              const SizedBox(height: 8),
              const Text('Preset Theme:', style: TextStyle(fontSize: 11, color: LumeColors.mutedLavender)),
              DropdownButton<RibbonPreset>(
                value: _ribbonPreset,
                dropdownColor: LumeColors.deepPlum,
                isExpanded: true,
                style: const TextStyle(fontSize: 12, color: Colors.white),
                items: RibbonPreset.values
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                    .toList(),
                onChanged: (v) => setState(() => _ribbonPreset = v!),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LumeColors.vibrantPurple,
                  minimumSize: const Size.fromHeight(40),
                ),
                onPressed: () => setState(() => _ribbonActive = true),
                child: const Text('PLAY RIBBON WIPE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),

        // 2. Welcome Overlay Controls
        _buildCardContainer(
          title: '👋 Welcome Overlay',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Player Name',
                  labelStyle: TextStyle(fontSize: 12, color: LumeColors.mutedLavender),
                ),
                style: const TextStyle(fontSize: 12, color: Colors.white),
                controller: TextEditingController(text: _playerName),
                onChanged: (v) => _playerName = v,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LumeColors.royalPurple,
                  minimumSize: const Size.fromHeight(40),
                ),
                onPressed: () => setState(() => _welcomeActive = true),
                child: const Text('PLAY WELCOME OVERLAY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),

        // 3. Crystal Flight Controls
        _buildCardContainer(
          title: '✨ Crystal Flight',
          child: Column(
            children: [
              const SizedBox(height: 8),
              SizedBox(
                height: 70,
                child: LumeCrystalTransition(
                  isActive: _crystalActive,
                  size: 60,
                  onComplete: () => setState(() => _crystalActive = false),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LumeColors.amber,
                  minimumSize: const Size.fromHeight(40),
                ),
                onPressed: () => setState(() => _crystalActive = true),
                child: const Text('PLAY CRYSTAL FLIGHT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)),
              ),
            ],
          ),
        ),

        // 4. Timeline Presets Master Engine
        _buildCardContainer(
          title: '🎬 Master Transition Timeline',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_sequenceRunner.state.isSequencing)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8.0),
                  child: Text('● Playing Sequence...', style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => _sequenceRunner.playPreset(LumeTimelinePresetName.loginHome, _playerName),
                    child: const Text('play(loginHome)', style: TextStyle(fontSize: 11)),
                  ),
                  OutlinedButton(
                    onPressed: () => _sequenceRunner.playPreset(LumeTimelinePresetName.roomGame),
                    child: const Text('play(roomGame)', style: TextStyle(fontSize: 11)),
                  ),
                  OutlinedButton(
                    onPressed: () => _sequenceRunner.playPreset(LumeTimelinePresetName.roleReveal),
                    child: const Text('play(roleReveal)', style: TextStyle(fontSize: 11)),
                  ),
                  OutlinedButton(
                    onPressed: () => _sequenceRunner.playPreset(LumeTimelinePresetName.winnerScreen),
                    child: const Text('play(winnerScreen)', style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShowcaseSection() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: LumeColors.glassBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('BLUR REVEAL TEXT SHOWCASE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: LumeColors.gold)),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
                    onPressed: () => setState(() => _revealKey++),
                  ),
                ],
              ),
              LumeBlurRevealText(
                key: ValueKey('blur-\$_revealKey'),
                text: 'Experience the next evolution of Play Lume game night animations.',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: LumeColors.glassBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PAGE REVEAL STAGGERED CHILDREN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: LumeColors.neonPink)),
              const SizedBox(height: 12),
              LumePageReveal(
                key: ValueKey('page-\$_revealKey'),
                children: [
                  _buildSampleCard('🎴 Item 1: Staggered Header & Hero Unit', LumeColors.vibrantPurple),
                  _buildSampleCard('🎮 Item 2: Play Lume Multiplayer Cards Grid', LumeColors.royalPurple),
                  _buildSampleCard('⚡ Item 3: Quick Action Buttons & Navigation Dock', LumeColors.midnightPlum),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSampleCard(String title, Color bgColor) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }

  Widget _buildCardContainer({required String title, required Widget child}) {
    return Container(
      width: 340,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LumeColors.surfaceHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LumeColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: LumeColors.lightLavender)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
