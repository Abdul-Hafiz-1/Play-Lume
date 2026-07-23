import 'package:flutter/material.dart';

import '../core/theme/lume_colors.dart';
import '../core/theme/lume_radius.dart';
import '../core/theme/lume_typography.dart';

class LumeNavItem {
  final IconData icon;
  final String label;

  const LumeNavItem({required this.icon, required this.label});
}

class LumeBottomNav extends StatelessWidget {
  final List<LumeNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color accent;

  const LumeBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.accent = LumeColors.violet,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: LumeColors.surface.withOpacity(0.9),
          borderRadius: BorderRadius.circular(LumeRadius.lg),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(LumeRadius.md),
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 48,
                    decoration: BoxDecoration(
                      color:
                          i == selectedIndex
                              ? accent.withOpacity(0.18)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(LumeRadius.md),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          items[i].icon,
                          color:
                              i == selectedIndex ? accent : LumeColors.warmGray,
                          size: 20,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: LumeTypography.bodyFamily,
                            color:
                                i == selectedIndex
                                    ? LumeColors.warmWhite
                                    : LumeColors.mutedGray,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
