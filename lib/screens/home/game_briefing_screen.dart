import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/lume_typography.dart';
import '../../core/recently_played_service.dart';
import '../../models/game_model.dart';

class GameBriefingScreen extends StatelessWidget {
  final Game game;

  const GameBriefingScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      RecentlyPlayedService().addRecentlyPlayed(game.id);
    });

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 800;

    final supportsOffline = game.id != 'most_likely_to';
    final supportsOnline = game.isOnline;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEEDCFF), // Soft top lavender
              Color(0xFFD7B7FF), // Soft middle purple
              Color(0xFF9C63E6), // Soft bottom violet
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Glowing backdrop blobs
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
            Positioned(
              bottom: -100,
              right: -100,
              child: Container(
                width: 500,
                height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF6F32E2).withOpacity(0.25),
                      const Color(0xFF6F32E2).withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Scrollable Content
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40.0 : 24.0,
                      vertical: isDesktop ? 36.0 : 24.0,
                    ),
                    children: [
                      // Back Button
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.45),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.50),
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0x0F2F0C7A),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Color(0xFF2F0C7A),
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Game Hero Card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: AspectRatio(
                          aspectRatio: isDesktop ? 16 / 7.5 : 1.75,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Image.asset(
                                  game.imageAsset,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                ),
                              ),
                              // Vignette Overlay
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        const Color(0x441E0638),
                                        const Color(0xDD1E0638),
                                      ],
                                      stops: const [0.0, 0.50, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: isDesktop ? 32 : 20,
                                right: isDesktop ? 32 : 20,
                                bottom: isDesktop ? 32 : 20,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      game.name,
                                      style: TextStyle(
                                        fontFamily: LumeTypography.headingFamily,
                                        color: Colors.white,
                                        fontSize: isDesktop ? 36 : 28,
                                        fontWeight: FontWeight.w900,
                                        height: 1.1,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      game.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: LumeTypography.bodyFamily,
                                        color: Colors.white.withOpacity(0.90),
                                        fontSize: isDesktop ? 15 : 13,
                                        height: 1.35,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Metadata Row
                      Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _buildMetaChip(
                              icon: Icons.people_alt_rounded,
                              label: '${game.minPlayers}-${game.maxPlayers} players',
                            ),
                            _buildMetaChip(
                              icon: Icons.timer_rounded,
                              label: _durationFor(game),
                            ),
                            _buildMetaChip(
                              icon: Icons.speed_rounded,
                              label: _difficultyFor(game),
                            ),
                          ],
                        ),
                      ),

                      // CTA Actions Box
                      const SizedBox(height: 32),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 540),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (supportsOffline)
                                InkWell(
                                  onTap: () async {
                                    HapticFeedback.mediumImpact();
                                    debugPrint('GAME PLAY OFFLINE TAPPED: ${game.id}');
                                    await RecentlyPlayedService().addRecentlyPlayed(game.id);
                                    if (context.mounted) {
                                      Navigator.pushNamed(
                                        context,
                                        '/setup/pass_and_play',
                                        arguments: game,
                                      );
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    height: 60,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0x33FFB300),
                                          blurRadius: 14,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Icon(Icons.groups_rounded, color: Color(0xFF2F0C7A), size: 20),
                                        SizedBox(width: 8),
                                        Text(
                                          'Play Offline',
                                          style: TextStyle(
                                            color: Color(0xFF2F0C7A),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              if (supportsOffline && supportsOnline)
                                const SizedBox(height: 16),
                              if (supportsOnline)
                                InkWell(
                                  onTap: () async {
                                    HapticFeedback.selectionClick();
                                    debugPrint('GAME REMOTE PLAY TAPPED: ${game.id}');
                                    await RecentlyPlayedService().addRecentlyPlayed(game.id);
                                    if (context.mounted) {
                                      Navigator.pushNamed(
                                        context,
                                        '/game_lobby',
                                        arguments: game,
                                      );
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.35),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.50),
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0x0A2B0B45),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Icon(Icons.hub_rounded, color: Color(0xFF2F0C7A), size: 20),
                                        SizedBox(width: 8),
                                        Text(
                                          'Remote Play',
                                          style: TextStyle(
                                            color: Color(0xFF2F0C7A),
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

                      // Instruction Cards (How it works)
                      const SizedBox(height: 36),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.38),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.50),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x0A2B0B45),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'How it works',
                              style: TextStyle(
                                fontFamily: LumeTypography.headingFamily,
                                color: Color(0xFF2F0C7A),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _buildBriefStep(
                              number: '1',
                              title: 'Prepare Players',
                              explanation: 'Add everyone who is playing.',
                            ),
                            _buildBriefStep(
                              number: '2',
                              title: 'Vibe & Prompt',
                              explanation: _stepTwoFor(game),
                            ),
                            _buildBriefStep(
                              number: '3',
                              title: 'Secret Reveal',
                              explanation: 'Pass the phone privately when secrets appear.',
                            ),
                          ],
                        ),
                      ),

                      // Full Rules card list
                      const SizedBox(height: 14),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.24),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.40),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x082B0B45),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Theme(
                          data: ThemeData().copyWith(
                            dividerColor: Colors.transparent,
                            colorScheme: const ColorScheme.light(primary: Color(0xFF2F0C7A)),
                          ),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                            childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                            title: const Text(
                              'Full rules',
                              style: TextStyle(
                                fontFamily: LumeTypography.headingFamily,
                                color: Color(0xFF2F0C7A),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            iconColor: const Color(0xFF2F0C7A),
                            collapsedIconColor: const Color(0xFF6F3F96),
                            children: [
                              Text(
                                game.instructions,
                                style: const TextStyle(
                                  fontFamily: LumeTypography.bodyFamily,
                                  color: Color(0xFF6F3F96),
                                  fontSize: 14,
                                  height: 1.5,
                                  fontWeight: FontWeight.w600,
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
          ],
        ),
      ),
    );
  }

  Widget _buildMetaChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.38),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withOpacity(0.50),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x082F0C7A),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF2F0C7A), size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF2F0C7A),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBriefStep({
    required String number,
    required String title,
    required String explanation,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFF2F0C7A),
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF2F0C7A),
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  explanation,
                  style: const TextStyle(
                    fontFamily: LumeTypography.bodyFamily,
                    color: Color(0xFF6F3F96),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _durationFor(Game game) {
    if (game.id == 'mafia') return '35 min';
    if (game.maxPlayers >= 10) return '20 min';
    return '12 min';
  }

  static String _difficultyFor(Game game) {
    if (game.id == 'mafia' || game.id == 'interrogation') return 'Hard';
    if (game.id == 'spy' || game.id == 'undercover' || game.id == 'informant') {
      return 'Medium';
    }
    return 'Easy';
  }

  static String _stepTwoFor(Game game) {
    if (game.id == 'mafia') return 'Receive secret roles one player at a time.';
    if (game.id == 'heads_up') return 'Let each player take a turn guessing.';
    return 'Follow the short prompt and talk it out together.';
  }
}
