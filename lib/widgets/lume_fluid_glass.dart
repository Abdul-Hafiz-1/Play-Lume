import 'package:flutter/material.dart';

import '../core/lume_glass.dart';
import 'lume_glass_container.dart';

/// Reusable Fluid Glass component.
/// Faithful port of the React Bits Fluid Glass surface, maintaining frosted glass density,
/// subtle highlights, hairline edges, and soft reflection sheen.
class LumeFluidGlass extends StatelessWidget {
  final Widget child;
  final LumeGlassStyle style;
  final double? width;
  final double? height;
  final double? customOpacity;
  final double? customBlurSigma;
  final double? customBorderWidth;
  final double borderRadius;
  final Color? customBorderColor;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final VoidCallback? onTap;
  final Alignment? alignment;

  const LumeFluidGlass({
    super.key,
    required this.child,
    this.style = LumeGlassStyle.medium,
    this.width,
    this.height,
    this.customOpacity,
    this.customBlurSigma,
    this.customBorderWidth,
    this.borderRadius = LumeRadiusTokens.medium,
    this.customBorderColor,
    this.padding = const EdgeInsets.all(18.0),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return LumeGlassContainer(
      style: style,
      width: width,
      height: height,
      customOpacity: customOpacity,
      customBlurSigma: customBlurSigma,
      customBorderWidth: customBorderWidth,
      borderRadius: borderRadius,
      customBorderColor: customBorderColor,
      padding: padding,
      margin: margin,
      onTap: onTap,
      alignment: alignment,
      child: child,
    );
  }
}
