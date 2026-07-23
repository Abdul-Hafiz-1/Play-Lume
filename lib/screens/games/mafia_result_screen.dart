import 'dart:ui';
import 'package:flutter/material.dart';
import '../../logic/mafia_engine.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';
import 'mafia_noir_widgets.dart';

class MafiaResultScreen extends StatelessWidget {
  final String winner;
  final MafiaSession session;

  const MafiaResultScreen({
    super.key,
    required this.winner,
    required this.session,
  });

  static const List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  @override
  Widget build(BuildContext context) {
    final Color themeColor = _getThemeColor();
    final String victorySubtitle = _getSubtitle();

    String victoryVisual = 'assets/town_win.jpg';
    if (winner == "MAFIA") {
      victoryVisual = 'assets/mafia_win.jpg';
    } else if (winner == "JESTER") {
      victoryVisual = 'assets/jester_win.jpg';
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0C0214),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen winning team's illustration
          Image.asset(
            victoryVisual,
            fit: BoxFit.cover,
          ),
          // Dark vignette overlay with gold highlights
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x33000000),
                  Color(0xBB0C0214),
                  Color(0xFA0C0214),
                  Color(0xFF0C0214),
                ],
                stops: [0.0, 0.4, 0.8, 1.0],
              ),
            ),
          ),
          const FloatingParticlesOverlay(color: Color(0xFFFFB800)),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const Spacer(),
                  // Grand Victory Title
                  Text(
                    "$winner WINS",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: themeColor,
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontFamily: LumeTypography.headingFamily,
                      shadows: [
                        Shadow(color: themeColor.withOpacity(0.4), blurRadius: 16),
                        Shadow(color: Colors.black.withOpacity(0.8), offset: const Offset(0, 4)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    victorySubtitle.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFC9A8D9),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Floating overlay listing survivors & side victories
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0x9911051D), // Translucent card
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: themeColor.withOpacity(0.25), width: 1.2),
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "SURVIVORS ROSTER",
                              style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                            ),
                            const SizedBox(height: 10),
                            ...session.survivors.map((p) {
                              final pIndex = session.allPlayers.indexOf(p);
                              final emoji = _getEmojiForIndex(pIndex);
                              final role = MafiaRole.getRole(session.roles[p]!);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    Text(emoji, style: const TextStyle(fontSize: 14)),
                                    const SizedBox(width: 10),
                                    Text(
                                      p.toUpperCase(),
                                      style: const TextStyle(color: Color(0xFFF8EAFF), fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const Spacer(),
                                    Text(
                                      role.name.toUpperCase(),
                                      style: TextStyle(color: role.accentColor, fontSize: 11, fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            
                            // Side Victories
                            if (session.jesterWinners.isNotEmpty || session.collectorWinners.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const Divider(color: Color(0x33C9A8D9)),
                              const SizedBox(height: 8),
                              const Text(
                                "SIDE VICTORIES",
                                style: TextStyle(color: Color(0xFFFFB800), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                              ),
                              const SizedBox(height: 8),
                              ...session.jesterWinners.map((p) => _buildSideRow(p, "Jester Voted Out")),
                              ...session.collectorWinners.map((p) => _buildSideRow(p, "Collector Guessed 3 Roles")),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),
                  MafiaPrimaryButton(
                    label: "BACK TO LOBBY",
                    onPressed: () => AppNavigation.goHome(context),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideRow(String name, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name.toUpperCase(), style: const TextStyle(color: Color(0xFFF8EAFF), fontWeight: FontWeight.bold, fontSize: 12)),
          Text(desc, style: const TextStyle(color: Color(0xFFFFB800), fontSize: 11, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Color _getThemeColor() {
    switch (winner) {
      case "MAFIA":
        return const Color(0xFFE11D48);
      case "TOWN":
        return const Color(0xFF10B981);
      default:
        return const Color(0xFFEC4899);
    }
  }

  String _getSubtitle() {
    switch (winner) {
      case "MAFIA":
        return "The shadows have consumed the town.\nOrder is dead.";
      case "TOWN":
        return "The fog clears at last.\nPeace is restored to the valley.";
      default:
        return "The Jester fooled the town.\nChaos reigns supreme.";
    }
  }
}
