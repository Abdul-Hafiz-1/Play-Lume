import 'package:flutter/material.dart';
import 'dart:ui';
import '../../core/theme/lume_typography.dart';

class LumePrivacyScreen extends StatelessWidget {
  final String playerName;
  final int playerIndex;
  final int playerCount;
  final dynamic palette; 
  final VoidCallback onReveal;

  const LumePrivacyScreen({
    super.key,
    required this.playerName,
    required this.playerIndex,
    required this.playerCount,
    required this.palette,
    required this.onReveal,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 600;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF1E3FF),
              Color(0xFFD8BCFF),
              Color(0xFF9B63E8),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Ambient glows
            Positioned(
              top: -150,
              left: -100,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(0.30),
                      Colors.white.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                      decoration: BoxDecoration(
                        color: const Color(0x66FFFFFF),
                        borderRadius: BorderRadius.circular(34),
                        border: Border.all(
                          color: const Color(0x66FFFFFF),
                          width: 1.2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0F2F0C7A),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Transform.rotate(
                              angle: -0.08,
                              child: Container(
                                width: 110,
                                height: 146,
                                alignment: Alignment.center,
                                decoration: ShapeDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                                  ),
                                  shape: ContinuousRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                    side: const BorderSide(color: Colors.white, width: 1.5),
                                  ),
                                  shadows: [
                                    BoxShadow(
                                      color: const Color(0xFF6D28D9).withOpacity(0.24),
                                      blurRadius: 18,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.lock_rounded,
                                  color: Color(0xFFFFD43B),
                                  size: 48,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          const Text(
                            'Pass the phone to',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: LumeTypography.bodyFamily,
                              color: Color(0xFF76539B),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            playerName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: LumeTypography.headingFamily,
                              color: Color(0xFF2F0A68),
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildNote(Icons.visibility_off_rounded, 'Don\'t peek!'),
                          _buildNote(Icons.handshake_rounded, 'Pass the device to the named operative.'),
                          const SizedBox(height: 18),
                          Text(
                            'Player ${playerIndex + 1} of $playerCount',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: LumeTypography.bodyFamily,
                              color: Color(0xFF76539B),
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 20),
                          InkWell(
                            onTap: onReveal,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFFE66D), Color(0xFFFFB800)],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x33FFB800),
                                    blurRadius: 12,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.visibility_rounded,
                                    color: Color(0xFF2B0759),
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Tap to reveal',
                                    style: TextStyle(
                                      color: Color(0xFF2B0759),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

  Widget _buildNote(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF8B5CF6), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: LumeTypography.bodyFamily,
                color: Color(0xFF76539B),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
