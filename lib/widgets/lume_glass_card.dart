import 'package:flutter/material.dart';

import '../core/lume_glass.dart';
import 'lume_fluid_glass.dart';

/// Reusable Glass Card component styled for listing items and layout cards.
class LumeGlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const LumeGlassCard({
    super.key,
    required this.child,
    this.borderRadius = LumeRadiusTokens.medium,
    this.padding = const EdgeInsets.all(16.0),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return LumeFluidGlass(
      style: LumeGlassStyle.medium,
      borderRadius: borderRadius,
      padding: padding,
      margin: margin,
      onTap: onTap,
      width: width,
      height: height,
      child: child,
    );
  }
}
