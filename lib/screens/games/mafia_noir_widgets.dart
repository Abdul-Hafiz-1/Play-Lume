import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/lume_typography.dart';

class Particle {
  double x;
  double y;
  double speed;
  double size;
  double opacity;
  double angle;

  Particle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.opacity,
    required this.angle,
  });
}

class FloatingParticlesOverlay extends StatefulWidget {
  final Color color;
  const FloatingParticlesOverlay({super.key, required this.color});

  @override
  State<FloatingParticlesOverlay> createState() => _FloatingParticlesOverlayState();
}

class _FloatingParticlesOverlayState extends State<FloatingParticlesOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = [];
  final Random _rand = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
    
    // Initialize 20 floating particles
    for (int i = 0; i < 20; i++) {
      _particles.add(Particle(
        x: _rand.nextDouble(),
        y: _rand.nextDouble(),
        speed: 0.15 + _rand.nextDouble() * 0.35,
        size: 1.2 + _rand.nextDouble() * 2.8,
        opacity: 0.08 + _rand.nextDouble() * 0.42,
        angle: _rand.nextDouble() * 2 * pi,
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        for (var p in _particles) {
          p.y -= p.speed * 0.004;
          p.x += sin(p.angle + _controller.value * 2 * pi) * 0.0008;
          if (p.y < 0) {
            p.y = 1.0;
            p.x = _rand.nextDouble();
          }
        }

        return CustomPaint(
          painter: ParticlesPainter(particles: _particles, color: widget.color),
        );
      },
    );
  }
}

class ParticlesPainter extends CustomPainter {
  final List<Particle> particles;
  final Color color;

  ParticlesPainter({required this.particles, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var p in particles) {
      paint.color = color.withOpacity(p.opacity);
      canvas.drawCircle(Offset(p.x * size.width, p.y * size.height), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MafiaSmokeOverlay extends StatefulWidget {
  const MafiaSmokeOverlay({super.key});

  @override
  State<MafiaSmokeOverlay> createState() => _MafiaSmokeOverlayState();
}

class _MafiaSmokeOverlayState extends State<MafiaSmokeOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 22))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final val = _controller.value * 2 * pi;
        return Stack(
          children: [
            Positioned(
              top: -80 + sin(val) * 45,
              left: -180 + cos(val) * 35,
              child: Opacity(
                opacity: 0.04,
                child: Container(
                  width: 550,
                  height: 550,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFF8EAFF),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -80 + cos(val + pi / 2) * 55,
              right: -180 + sin(val + pi / 2) * 45,
              child: Opacity(
                opacity: 0.03,
                child: Container(
                  width: 600,
                  height: 600,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFFF1744),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class MafiaNoirScaffold extends StatelessWidget {
  final Widget child;
  final bool isNight;
  final Widget? header;

  const MafiaNoirScaffold({
    super.key,
    required this.child,
    this.isNight = true,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 600;

    final nightDecoration = const BoxDecoration(
      color: Color(0xFF0C0214), // Pure black-purple base
    );

    final dayDecoration = const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF1B0830), // Deep blue-purple top
          Color(0xFF2C0A5E),
          Color(0xFF6B2D5C), // Muted dark magenta/rose
          Color(0xFFB35940), // Dawn orange bottom
        ],
      ),
    );

    return Scaffold(
      body: Container(
        decoration: isNight ? nightDecoration : dayDecoration,
        child: Stack(
          children: [
            // Night ambient radial glows & stars
            if (isNight) ...[
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.95,
                      colors: [
                        const Color(0xFFE11D48).withOpacity(0.15),
                        const Color(0xFF0C0214).withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.35,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF06010B).withOpacity(0.65),
                        const Color(0xFF06010B).withOpacity(0.98),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: StarsPainter(),
                ),
              ),
            ],

            // Ambient smoke overlay
            const Positioned.fill(
              child: MafiaSmokeOverlay(),
            ),

            // Floating Particles overlay (crimson for night, warm gold/orange for day)
            Positioned.fill(
              child: FloatingParticlesOverlay(
                color: isNight ? const Color(0xFFE11D48) : const Color(0xFFFFB800),
              ),
            ),

            // Content Area
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40.0 : 20.0,
                      vertical: isDesktop ? 24.0 : 16.0,
                    ),
                    child: Column(
                      children: [
                        if (header != null) ...[
                          header!,
                          const SizedBox(height: 16),
                        ],
                        Expanded(child: child),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(88); // Stable seed
    final paint = Paint()..color = Colors.white.withOpacity(0.12);
    for (int i = 0; i < 35; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final radius = 0.5 + rand.nextDouble() * 1.2;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MafiaNoirCard extends StatelessWidget {
  final Widget child;
  final Color? borderGlowColor;
  final double? cornerRadius;
  final EdgeInsetsGeometry? padding;
  final bool isNight;

  const MafiaNoirCard({
    super.key,
    required this.child,
    this.borderGlowColor,
    this.cornerRadius,
    this.padding,
    this.isNight = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = cornerRadius ?? 28.0;
    final glowColor = borderGlowColor ?? (isNight ? const Color(0x2BE11D48) : Colors.white.withOpacity(0.18));
    final cardColor = isNight 
        ? const Color(0xFA11051D) // Deep matte plum-black
        : const Color(0xF4210C35); // Dark plum for day to avoid light lavender

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding ?? const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: glowColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.55),
                blurRadius: 22,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class MafiaHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isNight;
  final VoidCallback? onBack;

  const MafiaHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.isNight = true,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = const Color(0xFFF8EAFF);
    final subColor = const Color(0xFFC9A8D9);

    return Row(
      children: [
        if (onBack != null) ...[
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1B082B).withOpacity(0.8),
                border: Border.all(
                  color: const Color(0x33E11D48),
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Color(0xFFF8EAFF),
                  size: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  color: subColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontFamily: LumeTypography.headingFamily,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MafiaPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  const MafiaPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final active = onPressed != null;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: active
              ? const LinearGradient(
                  colors: [Color(0xFFFFE66D), Color(0xFFFFB800)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
          color: active ? null : Colors.white.withOpacity(0.08),
          border: active ? null : Border.all(color: Colors.white.withOpacity(0.12)),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x33FFB800),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: active ? const Color(0xFF2B0759) : const Color(0x33F8EAFF), size: 18),
              const SizedBox(width: 8),
            ],
            Text(
              label.toUpperCase(),
              style: TextStyle(
                color: active ? const Color(0xFF2B0759) : const Color(0x33F8EAFF),
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MafiaSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  const MafiaSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: const Color(0x6611051D),
          border: Border.all(color: const Color(0xFFE11D48).withOpacity(0.35), width: 1.2),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: const Color(0xFFF8EAFF), size: 16),
              const SizedBox(width: 8),
            ],
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFF8EAFF),
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MafiaDangerButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  const MafiaDangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: const Color(0xFFE11D48),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE11D48).withOpacity(0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 8),
            ],
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
