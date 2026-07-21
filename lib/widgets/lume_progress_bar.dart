import 'package:flutter/material.dart';

class LumeProgressBar extends StatelessWidget {
  final double value;
  final Color color;

  const LumeProgressBar({super.key, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) {
          return LinearProgressIndicator(
            value: animatedValue,
            minHeight: 9,
            backgroundColor: Colors.white.withOpacity(0.08),
            color: color,
          );
        },
      ),
    );
  }
}
