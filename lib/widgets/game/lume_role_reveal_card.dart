import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/lume_typography.dart';

class LumeRoleRevealCard extends StatelessWidget {
  final String role;
  final String description;
  final String imageAsset;
  final Color color;
  final bool revealed;
  final VoidCallback? onRevealStart;
  final VoidCallback? onRevealEnd;

  const LumeRoleRevealCard({
    super.key,
    required this.role,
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
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
        width: 310,
        height: 480,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
          ),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: revealed ? const Color(0xFFFFD43B) : Colors.white.withOpacity(0.30),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (revealed ? const Color(0xFFFFB800) : const Color(0xFF6D28D9)).withOpacity(0.20),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: revealed ? 0.35 : 0.08,
                  child: Image.asset(imageAsset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                ),
              ),
              Positioned.fill(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  color: revealed
                      ? const Color(0xFF2B0759).withOpacity(0.40)
                      : Colors.black.withOpacity(0.15),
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
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.10),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: const Icon(
              Icons.fingerprint_rounded,
              size: 72,
              color: Color(0xFFFFD43B),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Hold to decrypt role',
            style: TextStyle(
              fontFamily: LumeTypography.bodyFamily,
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Keep your role hidden from others.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: LumeTypography.bodyFamily,
              color: Colors.white.withOpacity(0.60),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _revealedContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            role.toUpperCase(),
            style: const TextStyle(
              fontFamily: LumeTypography.headingFamily,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: Color(0xFFFFD43B),
              shadows: [
                Shadow(color: Color(0xFF2B0759), blurRadius: 12),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 50,
          height: 3,
          decoration: BoxDecoration(
            color: const Color(0xFFFFD43B),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xEEF7EEFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.50)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F2F0C7A),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: LumeTypography.bodyFamily,
              color: Color(0xFF76539B),
              fontSize: 14,
              height: 1.45,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
