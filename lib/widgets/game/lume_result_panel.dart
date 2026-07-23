import 'package:flutter/material.dart';

import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../lume_card.dart';

class LumeResultPanel extends StatelessWidget {
  final String title;
  final String body;
  final Color color;
  final Widget? footer;

  const LumeResultPanel({
    super.key,
    required this.title,
    required this.body,
    this.color = LumeColors.teal,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return LumeCard(
      borderColor: color.withOpacity(0.36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(
              fontFamily: LumeTypography.bodyFamily,
              color: LumeColors.warmGray,
              height: 1.45,
            ),
          ),
          if (footer != null) ...[const SizedBox(height: 18), footer!],
        ],
      ),
    );
  }
}
