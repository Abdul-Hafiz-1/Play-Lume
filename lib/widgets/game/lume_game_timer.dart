import 'package:flutter/material.dart';

import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';

class LumeGameTimer extends StatelessWidget {
  final Duration remaining;
  final double progress;
  final Color color;

  const LumeGameTimer({
    super.key,
    required this.remaining,
    required this.progress,
    this.color = LumeColors.violet,
  });

  @override
  Widget build(BuildContext context) {
    final minutes = remaining.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    final seconds = remaining.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    return SizedBox(
      width: 190,
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 190,
            height: 190,
            child: CircularProgressIndicator(
              value: progress.clamp(0, 1),
              strokeWidth: 10,
              backgroundColor: Colors.white.withOpacity(0.08),
              color: color,
              strokeCap: StrokeCap.round,
            ),
          ),
          Text(
            '$minutes:$seconds',
            style: const TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: LumeColors.warmWhite,
              fontSize: 42,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
