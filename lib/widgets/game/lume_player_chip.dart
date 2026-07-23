import 'package:flutter/material.dart';

import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';

class LumePlayerChip extends StatelessWidget {
  final String name;
  final int index;
  final VoidCallback? onRemove;
  final bool selected;
  final VoidCallback? onTap;

  const LumePlayerChip({
    super.key,
    required this.name,
    required this.index,
    this.onRemove,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(index);
    final emoji = _emojiFor(index);

    return SizedBox(
      width: 96,
      height: 124,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main card
          InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 96,
              height: 124,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              decoration: BoxDecoration(
                color: selected 
                    ? LumeColors.amber.withOpacity(0.18) 
                    : LumeColors.surfaceHigh.withOpacity(0.58),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: selected 
                      ? LumeColors.amber 
                      : color.withOpacity(0.45),
                  width: selected ? 2.0 : 1.2,
                ),
                boxShadow: selected ? [
                  BoxShadow(
                    color: LumeColors.amber.withOpacity(0.24),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ] : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.18),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: color.withOpacity(0.8),
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: LumeTypography.bodyFamily,
                      color: LumeColors.warmWhite,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Delete button
          if (onRemove != null)
            Positioned(
              top: -4,
              right: -4,
              child: InkWell(
                onTap: onRemove,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: LumeColors.coral,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.2),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _colorFor(int index) {
    const colors = [
      LumeColors.violet,
      LumeColors.teal,
      LumeColors.amber,
      LumeColors.coral,
      LumeColors.blue,
      LumeColors.green,
    ];
    return colors[index % colors.length];
  }

  String _emojiFor(int index) {
    const emojis = ['🤩', '😎', '😍', '😜', '😊', '🥳', '🤔', '🤠', '🦊', '🐱', '🦁', '🦖'];
    return emojis[index % emojis.length];
  }
}
