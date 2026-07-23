import 'package:flutter/material.dart';

import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../lume_card.dart';

class LumeVoteReveal extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;

  const LumeVoteReveal({
    super.key,
    required this.title,
    required this.subtitle,
    this.color = LumeColors.coral,
  });

  @override
  Widget build(BuildContext context) {
    return LumeCard(
      borderColor: color.withOpacity(0.38),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.how_to_vote_rounded, color: color, size: 54),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: LumeTypography.bodyFamily,
              color: LumeColors.warmGray,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
