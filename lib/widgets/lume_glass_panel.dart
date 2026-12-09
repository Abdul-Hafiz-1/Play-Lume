import 'package:flutter/material.dart';

import '../core/lume_glass.dart';
import 'lume_fluid_glass.dart';

/// Reusable Glass Panel component styled for main panels, settings, and prominent modals.
class LumeGlassPanel extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const LumeGlassPanel({
    super.key,
    required this.child,
    this.borderRadius = LumeRadiusTokens.large,
    this.padding = const EdgeInsets.all(24.0),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return LumeFluidGlass(
      style: LumeGlassStyle.prominent,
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
