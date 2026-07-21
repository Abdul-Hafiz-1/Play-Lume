import 'package:flutter/material.dart';

import '../core/theme/lume_colors.dart';
import '../core/theme/lume_radius.dart';
import '../core/theme/lume_typography.dart';

class LumeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback? onTap;

  const LumeChip({
    super.key,
    required this.label,
    this.selected = false,
    this.color = LumeColors.violet,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(LumeRadius.pill),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        constraints: const BoxConstraints(minHeight: 42),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color:
              selected
                  ? LumeColors.amber
                  : LumeColors.surfaceHigh.withOpacity(0.78),
          borderRadius: BorderRadius.circular(LumeRadius.pill),
          border: Border.all(
            color:
                selected
                    ? Colors.white.withOpacity(0.72)
                    : Colors.white.withOpacity(0.5),
          ),
          boxShadow:
              selected
                  ? [
                    BoxShadow(
                      color: LumeColors.amber.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ]
                  : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: LumeTypography.bodyFamily,
            color: selected ? const Color(0xFF4A166C) : LumeColors.warmGray,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
