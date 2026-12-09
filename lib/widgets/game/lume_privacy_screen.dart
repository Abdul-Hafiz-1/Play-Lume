import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/lume_avatars.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../animations/lume_bouncy.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final emoji = LumeAvatars.emojiForIndex(playerIndex);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF130524) : const Color(0xFFFFF0F7),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF240A42), Color(0xFF130524), Color(0xFF090114)],
                )
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFF0F7), Color(0xFFF9E8FC), Color(0xFFEADBFF)],
                ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1F0B38) : Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: isDark ? Colors.white12 : const Color(0x33FF2E93),
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x18240A42),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Lock Emblem
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF2E93), Color(0xFFFF85FF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF2E93).withOpacity(0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(emoji, style: const TextStyle(fontSize: 40)),
                        ),
                      ),
                      const SizedBox(height: 24),

                      Text(
                        "DEVICE HANDOVER",
                        style: TextStyle(
                          color: isDark ? LumeColors.partyYellow : const Color(0xFFFF2E93),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                          fontFamily: LumeTypography.headingFamily,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Pass the phone to",
                        style: TextStyle(
                          color: isDark ? Colors.white70 : const Color(0xFF76539B),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        playerName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF240A42),
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          fontFamily: LumeTypography.headingFamily,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.08) : const Color(0xFFF3E8FF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          "Player ${playerIndex + 1} of $playerCount",
                          style: TextStyle(
                            color: isDark ? LumeColors.textSecondary : const Color(0xFF76539B),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFFBF7FF),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.shield_outlined, color: Color(0xFFFF2E93), size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "Make sure other players cannot see the screen before revealing.",
                                style: TextStyle(
                                  color: isDark ? Colors.white60 : const Color(0xFF76539B),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      LumeBouncy(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          onReveal();
                        },
                        child: Container(
                          height: 58,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFF35A), Color(0xFFFFD21F)],
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33FFD21F),
                                blurRadius: 16,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.visibility_rounded, color: Color(0xFF240A42), size: 22),
                              SizedBox(width: 10),
                              Text(
                                "I'M READY • REVEAL",
                                style: TextStyle(
                                  color: Color(0xFF240A42),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  letterSpacing: 0.5,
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
    );
  }
}
