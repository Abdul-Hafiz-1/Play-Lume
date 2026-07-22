import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/lume_colors.dart';

class LumeFloatingParticles extends StatefulWidget {
  final int count;
  final double speed;
  final double minSize;
  final double maxSize;
  final double minOpacity;
  final double maxOpacity;
  final bool enabled;
  final List<Color>? colors;

  const LumeFloatingParticles({
    Key? key,
    this.count = 35,
    this.speed = 1.0,
    this.minSize = 2.0,
    this.maxSize = 6.0,
    this.minOpacity = 0.15,
    this.maxOpacity = 0.7,
    this.enabled = true,
    this.colors,
  }) : super(key: key);

  @override
  State<LumeFloatingParticles> createState() => _LumeFloatingParticlesState();
}

class _LumeFloatingParticlesState extends State<LumeFloatingParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_ParticleData> _particles;

  static const List<Color> _defaultColors = [
    LumeColors.lavender,
    LumeColors.neonPink,
    LumeColors.gold,
    LumeColors.emerald,
    LumeColors.blue,
    LumeColors.crystal,
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _generateParticles();
  }

  void _generateParticles() {
    final rand = Random();
    final colors = widget.colors ?? _defaultColors;

    _particles = List.generate(widget.count, (i) {
      return _ParticleData(
        x: rand.nextDouble(),
        y: rand.nextDouble(),
        size: widget.minSize +
            rand.nextDouble() * (widget.maxSize - widget.minSize),
        opacity: widget.minOpacity +
            rand.nextDouble() * (widget.maxOpacity - widget.minOpacity),
        color: colors[i % colors.length],
        speed: (0.3 + rand.nextDouble() * 0.7) * widget.speed,
        sway: (rand.nextDouble() - 0.5) * 0.05,
      );
    });
  }

  @override
  void didUpdateWidget(LumeFloatingParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count || widget.speed != oldWidget.speed) {
      _generateParticles();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();

    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: Size.infinite,
            painter: _ParticlePainter(
              particles: _particles,
              progress: disableAnimations ? 0.0 : _controller.value,
            ),
          );
        },
      ),
    );
  }
}

class _ParticleData {
  final double x;
  final double y;
  final double size;
  final double opacity;
  final Color color;
  final double speed;
  final double sway;

  const _ParticleData({
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
    required this.color,
    required this.speed,
    required this.sway,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_ParticleData> particles;
  final double progress;

  _ParticlePainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final currentY = (p.y - progress * p.speed) % 1.0;
      final currentX = (p.x + sin(progress * 2 * pi) * p.sway) % 1.0;

      final dx = currentX * size.width;
      final dy = currentY * size.height;

      final paint = Paint()
        ..color = p.color.withOpacity(p.opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(dx, dy), p.size / 2, paint);

      if (p.size > 4.0) {
        final glowPaint = Paint()
          ..color = p.color.withOpacity(p.opacity * 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
        canvas.drawCircle(Offset(dx, dy), p.size * 0.8, glowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
