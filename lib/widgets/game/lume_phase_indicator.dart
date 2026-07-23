import 'package:flutter/material.dart';

import '../../core/theme/lume_colors.dart';
import '../lume_chip.dart';

class LumePhaseIndicator extends StatelessWidget {
  final List<String> phases;
  final int activeIndex;
  final Color color;

  const LumePhaseIndicator({
    super.key,
    required this.phases,
    required this.activeIndex,
    this.color = LumeColors.violet,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < phases.length; i++) ...[
          Expanded(
            child: LumeChip(
              label: phases[i],
              selected: i == activeIndex,
              color: color,
            ),
          ),
          if (i != phases.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
