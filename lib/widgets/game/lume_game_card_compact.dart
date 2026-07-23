import 'package:flutter/material.dart';

import '../../core/lume_design.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../../models/game_model.dart';

class LumeGameCardCompact extends StatelessWidget {
  final Game game;
  final VoidCallback? onTap;

  const LumeGameCardCompact({super.key, required this.game, this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = LumeDesign.paletteFor(game);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 118,
          child: Stack(
            children: [
              Positioned.fill(
                child: LumeFantasyImage(
                  imageAsset: game.imageAsset,
                  palette: palette,
                  opacity: 0.62,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.deep.withOpacity(0.72),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: palette.primary.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: palette.primary.withOpacity(0.28),
                        ),
                      ),
                      child: Icon(
                        _iconFor(game.id),
                        color: palette.spark,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            game.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: LumeTypography.headingFamily,
                              color: LumeColors.warmWhite,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            game.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: LumeTypography.bodyFamily,
                              color: LumeColors.warmGray,
                              fontSize: 12,
                              height: 1.28,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String id) {
    return switch (id) {
      'sync' => Icons.waves_rounded,
      'guess_the_liar' => Icons.psychology_rounded,
      'most_likely_to' => Icons.groups_rounded,
      'dont_get_me_started' => Icons.record_voice_over_rounded,
      'mafia' => Icons.nightlight_round,
      'spy' => Icons.travel_explore_rounded,
      'undercover' => Icons.visibility_off_rounded,
      'chameleon' => Icons.grid_view_rounded,
      _ => Icons.extension_rounded,
    };
  }
}
