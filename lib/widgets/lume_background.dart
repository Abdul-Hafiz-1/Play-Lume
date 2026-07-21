import 'package:flutter/material.dart';

import '../core/lume_design.dart';
import '../core/theme/lume_colors.dart';

class LumeBackground extends StatelessWidget {
  final Widget child;
  final LumePalette? palette;
  final String? imageAsset;
  final bool warmWash;
  final EdgeInsets padding;

  const LumeBackground({
    super.key,
    required this.child,
    this.palette,
    this.imageAsset,
    this.warmWash = true,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final activePalette = palette ?? LumeDesign.defaultPalette;
    return LumeDesign.background(
      palette: activePalette,
      imageAsset: imageAsset,
      child: Stack(
        children: [
          if (warmWash)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.45, -0.74),
                    radius: 1.15,
                    colors: [
                      LumeColors.amber.withOpacity(0.09),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}
