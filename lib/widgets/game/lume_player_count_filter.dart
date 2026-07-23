import 'package:flutter/material.dart';

import '../../core/theme/lume_colors.dart';
import '../lume_chip.dart';

class LumePlayerCountFilter extends StatelessWidget {
  final int? selectedCount;
  final ValueChanged<int?> onChanged;

  const LumePlayerCountFilter({
    super.key,
    required this.selectedCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final items = <(String, int?)>[
      ('All', null),
      ('2-4', 4),
      ('5-8', 8),
      ('9+', 9),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (final item in items) ...[
            LumeChip(
              label: item.$1,
              selected: selectedCount == item.$2,
              color: LumeColors.violet,
              onTap: () => onChanged(item.$2),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
