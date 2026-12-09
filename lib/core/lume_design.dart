import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/game_model.dart';
import 'theme.dart';

class LumePalette {
  final Color base;
  final Color deep;
  final Color surface;
  final Color primary;
  final Color secondary;
  final Color spark;

  const LumePalette({
    required this.base,
    required this.deep,
    required this.surface,
    required this.primary,
    required this.secondary,
    required this.spark,
  });
}

class LumeDesign {
  static LumePalette get defaultPalette =>
      paletteForPreset(ThemeController.preset.value);

  static LumePalette paletteForPreset(AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.playfulParty:
        return lumePalette;
      case AppThemePreset.midnightArcade:
        return const LumePalette(
          base: Color(0xFF140F20),
          deep: Color(0xFF0C0A13),
          surface: Color(0xFF211A2E),
          primary: Color(0xFF9B78FF),
          secondary: Color(0xFFFF2E93),
          spark: Color(0xFFFFF35A),
        );
      case AppThemePreset.neonTabletop:
        return const LumePalette(
          base: Color(0xFF101826),
          deep: Color(0xFF050A12),
          surface: Color(0xFF172238),
          primary: Color(0xFFFFD166),
          secondary: Color(0xFF47D7AC),
          spark: Color(0xFFFF6B9A),
        );
      case AppThemePreset.caseFile:
        return const LumePalette(
          base: Color(0xFF15110C),
          deep: Color(0xFF070503),
          surface: Color(0xFF241C14),
          primary: Color(0xFFE0B56B),
          secondary: Color(0xFFB85252),
          spark: Color(0xFFF4DCA4),
        );
    }
  }

  static const LumePalette lumePalette = LumePalette(
    base: Color(0xFF8B18FF),
    deep: Color(0xFF21004B),
    surface: Color(0xFFFFF3FF),
    primary: Color(0xFFFFD537),
    secondary: Color(0xFFFF4CA8),
    spark: Color(0xFF35D6FF),
  );

  static LumePalette paletteForGame(String id) {
    switch (id) {
      case 'sync':
        return const LumePalette(
          base: Color(0xFF8B18FF),
          deep: Color(0xFF22004E),
          surface: Color(0xFFFFF3FF),
          primary: Color(0xFFFFD537),
          secondary: Color(0xFF35D6FF),
          spark: Color(0xFFFF4CA8),
        );
      case 'guess_the_liar':
        return const LumePalette(
          base: Color(0xFF9D12FF),
          deep: Color(0xFF2B0058),
          surface: Color(0xFFFFF1FB),
          primary: Color(0xFFFFD537),
          secondary: Color(0xFFFF4CA8),
          spark: Color(0xFF35D6FF),
        );
      case 'dont_get_me_started':
        return const LumePalette(
          base: Color(0xFF211008),
          deep: Color(0xFF080301),
          surface: Color(0xFF2B170E),
          primary: Color(0xFFFF7A1A),
          secondary: Color(0xFFFF3D71),
          spark: Color(0xFFFFE08A),
        );
      case 'mafia':
        return const LumePalette(
          base: Color(0xFF7C10E8),
          deep: Color(0xFF240047),
          surface: Color(0xFFFFF1FB),
          primary: Color(0xFFFFD537),
          secondary: Color(0xFFFF3F7F),
          spark: Color(0xFF35D6FF),
        );
      case 'spy':
      case 'interrogation':
        return const LumePalette(
          base: Color(0xFF07111B),
          deep: Color(0xFF020609),
          surface: Color(0xFF101D2B),
          primary: Color(0xFF24E0C7),
          secondary: Color(0xFFFFD166),
          spark: Color(0xFFFFF3B0),
        );
      case 'undercover':
      case 'glitch':
        return const LumePalette(
          base: Color(0xFF12091D),
          deep: Color(0xFF04020A),
          surface: Color(0xFF1B1128),
          primary: Color(0xFFA855F7),
          secondary: Color(0xFF00E5FF),
          spark: Color(0xFFFF4D8D),
        );
      case 'informant':
        return const LumePalette(
          base: Color(0xFF061914),
          deep: Color(0xFF010806),
          surface: Color(0xFF0D241E),
          primary: Color(0xFF18D88F),
          secondary: Color(0xFF3B82F6),
          spark: Color(0xFFFFD166),
        );
      case 'dont_get_caught':
        return const LumePalette(
          base: Color(0xFF081914),
          deep: Color(0xFF010805),
          surface: Color(0xFF10231D),
          primary: Color(0xFF59E36C),
          secondary: Color(0xFFFF704D),
          spark: Color(0xFFFFE08A),
        );
      case 'heads_up':
        return const LumePalette(
          base: Color(0xFF071222),
          deep: Color(0xFF020511),
          surface: Color(0xFF0F1F37),
          primary: Color(0xFF62A8FF),
          secondary: Color(0xFFFFC857),
          spark: Color(0xFFB7FF5A),
        );
      case 'chameleon':
        return const LumePalette(
          base: Color(0xFF0B1A10),
          deep: Color(0xFF020802),
          surface: Color(0xFF132516),
          primary: Color(0xFF9BE15D),
          secondary: Color(0xFF2ED3B7),
          spark: Color(0xFFFFD166),
        );
      default:
        return defaultPalette;
    }
  }

  static LumePalette paletteFor(Game game) => paletteForGame(game.id);

  static Widget background({
    required LumePalette palette,
    String? imageAsset,
    Widget? child,
  }) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  palette.deep,
                  const Color(0xFF100D18),
                  const Color(0xFF09070E),
                ],
                stops: const [0.0, 0.50, 1.0],
              ),
            ),
          ),
        ),
        if (imageAsset != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 280,
            child: Opacity(
              opacity: 0.12,
              child: Image.asset(
                imageAsset,
                fit: BoxFit.cover,
                errorBuilder:
                    (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
          ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.7, -0.7),
                radius: 1.1,
                colors: [
                  palette.primary.withValues(alpha: 0.14),
                  Colors.transparent,
                ],
                stops: const [0, 1],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Color(0x88100D18),
                  Color(0xFF100D18),
                ],
                stops: [0.0, 0.60, 1.0],
              ),
            ),
          ),
        ),
        if (child != null) child,
      ],
    );
  }

  static Color softText(double opacity) => Colors.white.withOpacity(opacity);
}

class LumeConfettiPainter extends CustomPainter {
  final List<Color> colors;

  LumeConfettiPainter({
    this.colors = const [
      Color(0xFFFFD537),
      Color(0xFFFF4CA8),
      Color(0xFF35D6FF),
      Color(0xFFFF7A39),
      Color(0xFFB946FF),
    ],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    const count = 62;
    for (var i = 0; i < count; i++) {
      final x = ((i * 97) % 1000) / 1000 * size.width;
      final y = ((i * 149) % 1000) / 1000 * size.height;
      final w = 5.0 + (i % 4) * 2.0;
      final h = 10.0 + (i % 3) * 3.0;
      paint.color = colors[i % colors.length].withOpacity(0.72);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate((i % 12) * math.pi / 9);
      final radius = Radius.circular(i.isEven ? 2 : 999);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          radius,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant LumeConfettiPainter oldDelegate) => false;
}

class LumeFantasyImage extends StatelessWidget {
  final String imageAsset;
  final LumePalette palette;
  final double opacity;
  final Alignment alignment;

  const LumeFantasyImage({
    super.key,
    required this.imageAsset,
    required this.palette,
    this.opacity = 1.0,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            imageAsset,
            fit: BoxFit.cover,
            alignment: alignment,
            errorBuilder:
                (context, error, stackTrace) => const SizedBox.shrink(),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.primary.withOpacity(0.24),
                  Colors.transparent,
                  palette.secondary.withOpacity(0.20),
                ],
              ),
              backgroundBlendMode: BlendMode.screen,
            ),
          ),
        ),
      ],
    );
  }
}

class LumePanel extends StatelessWidget {
  final Widget child;
  final LumePalette palette;
  final EdgeInsets padding;
  final Color? borderColor;
  final double radius;

  const LumePanel({
    super.key,
    required this.child,
    required this.palette,
    this.padding = const EdgeInsets.all(18),
    this.borderColor,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.surface.withOpacity(0.78),
                palette.deep.withOpacity(0.66),
              ],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: borderColor ?? Colors.white.withOpacity(0.12),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.16),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class LumeButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final LumePalette palette;
  final bool secondary;

  const LumeButton({
    super.key,
    required this.label,
    required this.palette,
    this.icon,
    this.onPressed,
    this.secondary = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fg =
        secondary
            ? Colors.white.withOpacity(enabled ? 0.86 : 0.32)
            : Colors.white;
    final colors =
        secondary
            ? [Colors.white.withOpacity(0.07), Colors.white.withOpacity(0.035)]
            : [palette.primary, palette.primary.withOpacity(0.78)];

    return Opacity(
      opacity: enabled ? 1 : 0.56,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    secondary
                        ? Colors.white.withOpacity(0.13)
                        : Colors.white.withOpacity(0.16),
                width: 1.2,
              ),
              boxShadow:
                  enabled
                      ? [
                        BoxShadow(
                          color: (secondary ? Colors.black : palette.primary)
                              .withOpacity(0.18),
                          blurRadius: 14,
                          offset: const Offset(0, 7),
                        ),
                      ]
                      : [],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: fg, size: 22),
                  const SizedBox(width: 9),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: fg,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.1,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
