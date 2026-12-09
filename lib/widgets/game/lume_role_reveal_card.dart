import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';

class LumeRoleRevealCard extends StatelessWidget {
  final String role;
  final String? heroTitle;
  final String description;
  final String imageAsset;
  final Color color;
  final bool revealed;
  final VoidCallback? onRevealStart;
  final VoidCallback? onRevealEnd;

  const LumeRoleRevealCard({
    super.key,
    required this.role,
    this.heroTitle,
    required this.description,
    required this.imageAsset,
    required this.color,
    required this.revealed,
    this.onRevealStart,
    this.onRevealEnd,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => onRevealStart?.call(),
      onLongPressEnd: (_) => onRevealEnd?.call(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutBack,
        width: 310,
        height: 480,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: revealed
                ? [color.withOpacity(0.85), const Color(0xFF1E0A38)]
                : [const Color(0xFF2B0A4E), const Color(0xFF130424)],
          ),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: revealed ? color : Colors.white.withOpacity(0.2),
            width: revealed ? 2.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (revealed ? color : const Color(0xFF2B0A4E)).withOpacity(0.35),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: revealed ? 0.30 : 0.08,
                  child: Image.asset(
                    imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
              Positioned.fill(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                  color: revealed
                      ? const Color(0xFF16062A).withOpacity(0.65)
                      : Colors.black.withOpacity(0.35),
                  child: revealed ? _revealedContent() : _hiddenContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hiddenContent() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.08),
              border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
            ),
            child: const Icon(
              Icons.fingerprint_rounded,
              size: 68,
              color: Color(0xFFFFF35A),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'HOLD TO DECRYPT',
            style: TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 16,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Keep your card hidden from table view.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: LumeTypography.bodyFamily,
              color: Colors.white.withOpacity(0.65),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _revealedContent() {
    final displayHero = heroTitle ?? role.toUpperCase();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Role pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.25),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color, width: 1.2),
          ),
          child: Text(
            role.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Hero Word / Role Name
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            displayHero,
            style: const TextStyle(
              fontFamily: LumeTypography.headingFamily,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.0,
              shadows: [
                Shadow(color: Colors.black54, blurRadius: 14),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 44,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(height: 24),

        // Description Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.18)),
          ),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: LumeTypography.bodyFamily,
              color: Color(0xFFF6F1FF),
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
