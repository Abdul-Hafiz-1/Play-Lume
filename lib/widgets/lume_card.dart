import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/lume_design.dart';
import '../core/theme/lume_colors.dart';
import '../core/theme/lume_radius.dart';
import '../core/theme/lume_shadows.dart';

class LumeCard extends StatelessWidget {
  final Widget child;
  final LumePalette? palette;
  final EdgeInsets padding;
  final double radius;
  final Color? borderColor;
  final VoidCallback? onTap;

  const LumeCard({
    super.key,
    required this.child,
    this.palette,
    this.padding = const EdgeInsets.all(18),
    this.radius = LumeRadius.md,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activePalette = palette ?? LumeDesign.defaultPalette;
    final content = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                LumeColors.surfaceHigh.withOpacity(0.94),
                LumeColors.surface.withOpacity(0.88),
              ],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: borderColor ?? Colors.white.withOpacity(0.6),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: activePalette.secondary.withOpacity(0.18),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
              ...LumeShadows.panel,
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(radius),
      onTap: onTap,
      child: content,
    );
  }
}
