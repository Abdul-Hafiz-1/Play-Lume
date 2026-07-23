import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/lume_design.dart';
import '../core/theme/lume_colors.dart';
import '../core/theme/lume_typography.dart';

enum LumeButtonVariant { primary, secondary, ghost, danger }

class LumeButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final LumePalette? palette;
  final LumeButtonVariant variant;
  final bool fullWidth;
  final bool isLoading;
  final double height;

  const LumeButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.palette,
    this.variant = LumeButtonVariant.primary,
    this.fullWidth = true,
    this.isLoading = false,
    this.height = 58,
  });

  const LumeButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.palette,
    this.fullWidth = true,
    this.isLoading = false,
    this.height = 58,
  }) : variant = LumeButtonVariant.secondary;

  const LumeButton.ghost({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.palette,
    this.fullWidth = true,
    this.isLoading = false,
    this.height = 52,
  }) : variant = LumeButtonVariant.ghost;

  @override
  State<LumeButton> createState() => _LumeButtonState();
}

class _LumeButtonState extends State<LumeButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final isPrimary = widget.variant == LumeButtonVariant.primary;
    final isDanger = widget.variant == LumeButtonVariant.danger;
    final accent = isDanger ? LumeColors.coral : LumeColors.amber;
    final textColor =
        isPrimary || isDanger ? const Color(0xFF3B125B) : LumeColors.warmWhite;

    final decoration = BoxDecoration(
      gradient:
          isPrimary || isDanger
              ? LinearGradient(colors: [accent, accent.withOpacity(0.76)])
              : LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.white.withOpacity(0.035),
                ],
              ),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(
        color:
            isPrimary || isDanger
                ? Colors.white.withOpacity(0.42)
                : accent.withOpacity(0.34),
      ),
      boxShadow:
          enabled && (isPrimary || isDanger)
              ? [
                BoxShadow(
                  color: accent.withOpacity(0.36),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ]
              : null,
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTapUp:
            enabled
                ? (_) {
                  setState(() => _pressed = false);
                  HapticFeedback.selectionClick();
                  widget.onPressed?.call();
                }
                : null,
        child: AnimatedScale(
          scale: _pressed ? 0.975 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutCubic,
          child: Opacity(
            opacity: enabled ? 1 : 0.48,
            child: Container(
              width: widget.fullWidth ? double.infinity : null,
              height: widget.height,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: decoration,
              child: Row(
                mainAxisSize:
                    widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isLoading)
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  else ...[
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: textColor, size: 21),
                      const SizedBox(width: 9),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: LumeTypography.bodyFamily,
                          color: Color(0xFF3B125B),
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ).copyWith(color: textColor),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
