import 'package:flutter/material.dart';

import 'lume_gradular_background.dart';

/// Reusable Gradular Blur background widget.
/// Faithful port of the React Bits Gradular Blur component, maintaining
/// soft radial blending, multi-color depth layers, and slow breathing movement.
class LumeGradularBlur extends StatelessWidget {
  final Widget? child;
  final List<Color>? backgroundPalette;
  final Color? accentColor;
  final Brightness themeBrightness;
  final double ambientSpotlightRadius;

  const LumeGradularBlur({
    super.key,
    this.child,
    this.backgroundPalette,
    this.accentColor,
    this.themeBrightness = Brightness.dark,
    this.ambientSpotlightRadius = 700.0,
  });

  @override
  Widget build(BuildContext context) {
    return LumeGradularBackground(
      backgroundPalette: backgroundPalette,
      accentColor: accentColor,
      themeBrightness: themeBrightness,
      ambientSpotlightRadius: ambientSpotlightRadius,
      child: child,
    );
  }
}
