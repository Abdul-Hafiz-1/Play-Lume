import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/lume_design.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../../models/game_model.dart';
import '../lume_meta_pill.dart';

class LumeGameBoxCard extends StatefulWidget {
  final Game game;
  final String hook;
  final String duration;
  final String difficulty;
  final String vibe;
  final VoidCallback onTap;

  const LumeGameBoxCard({
    super.key,
    required this.game,
    required this.hook,
    required this.duration,
    required this.difficulty,
    required this.vibe,
    required this.onTap,
  });

  @override
  State<LumeGameBoxCard> createState() => _LumeGameBoxCardState();
}

class _LumeGameBoxCardState extends State<LumeGameBoxCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = LumeDesign.paletteFor(widget.game);
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.secondary.withOpacity(0.94),
                  palette.primary.withOpacity(0.9),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.7),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.secondary.withOpacity(0.34),
                  blurRadius: 28,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: LumeFantasyImage(
                    imageAsset: widget.game.imageAsset,
                    palette: palette,
                    opacity: 0.8,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.transparent,
                          palette.secondary.withOpacity(0.22),
                          palette.deep.withOpacity(0.7),
                        ],
                        stops: const [0, 0.46, 1],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: LumeColors.amber,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: LumeColors.amber.withOpacity(0.36),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: const Text(
                      'OFFLINE',
                      style: TextStyle(
                        fontFamily: LumeTypography.bodyFamily,
                        color: Color(0xFF3B125B),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.game.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: LumeTypography.headingFamily,
                          color: LumeColors.warmWhite,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          height: 1.04,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.hook,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: LumeTypography.bodyFamily,
                          color: Color(0xFFFFE8FF),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          LumeMetaPill(
                            label:
                                '${widget.game.minPlayers}-${widget.game.maxPlayers}',
                            icon: Icons.people_alt_rounded,
                            color: palette.spark,
                          ),
                          LumeMetaPill(
                            label: widget.duration,
                            icon: Icons.timer_rounded,
                            color: palette.secondary,
                          ),
                          LumeMetaPill(
                            label: widget.difficulty,
                            icon: Icons.speed_rounded,
                            color: palette.primary,
                          ),
                          LumeMetaPill(
                            label: widget.vibe,
                            icon: Icons.local_fire_department_rounded,
                            color: LumeColors.amber,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
