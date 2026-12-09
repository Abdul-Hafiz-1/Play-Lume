import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/recently_played_service.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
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

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF130524) : const Color(0xFFFFF0F7),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? LumeColors.darkBackgroundGradient()
              : LumeColors.playfulBackgroundGradient(),
        ),
        child: Stack(
          children: [
            // Ambient soft glow in top corner
            Positioned(
              top: -120,
              right: -80,
              child: IgnorePointer(
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        LumeColors.primaryViolet.withOpacity(0.09),
                        Colors.transparent,
                      ],
                    ),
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
                      horizontal: isDesktop ? 40.0 : 22.0,
                      vertical: isDesktop ? 32.0 : 20.0,
                    ),
                    children: [
                      // Back Button
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: LumeColors.surfaceElevated,
                                border: Border.all(
                                  color: LumeColors.borderSubtle,
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.30),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: LumeColors.textPrimary,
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
                                  errorBuilder: (c, e, s) => Container(
                                    color: LumeColors.surface,
                                    child: Icon(Icons.sports_esports_rounded, color: LumeColors.primaryViolet, size: 48),
                                  ),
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
                                        Colors.black.withOpacity(0.40),
                                        LumeColors.surfaceElevated.withOpacity(0.96),
                                      ],
                                      stops: const [0.0, 0.45, 1.0],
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
                                        color: LumeColors.textPrimary,
                                        fontSize: isDesktop ? 36 : 28,
                                        fontWeight: FontWeight.w900,
                                        height: 1.1,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      game.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: LumeTypography.bodyFamily,
                                        color: LumeColors.textSecondary,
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
                            _buildMetaChip(
                              icon: Icons.auto_awesome_rounded,
                              label: game.vibe,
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
                                    height: 58,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      gradient: const LinearGradient(
                                        colors: [LumeColors.primaryViolet, LumeColors.deepViolet],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: LumeColors.primaryViolet.withOpacity(0.35),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Icon(Icons.phone_android_rounded, color: Colors.white, size: 20),
                                        SizedBox(width: 10),
                                        Text(
                                          'Pass & Play (Offline)',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              if (supportsOffline && supportsOnline)
                                const SizedBox(height: 14),
                              if (supportsOnline)
                                InkWell(
                                  onTap: () async {
                                    HapticFeedback.selectionClick();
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
                                    height: 54,
                                    decoration: BoxDecoration(
                                      color: LumeColors.surfaceElevated,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: LumeColors.borderAccent,
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.25),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.wifi_rounded, color: LumeColors.primaryViolet, size: 20),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Remote Play with Audio',
                                          style: TextStyle(
                                            color: LumeColors.textPrimary,
                                            fontWeight: FontWeight.w800,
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
                          color: LumeColors.surface,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: LumeColors.borderSubtle,
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.30),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'How it works',
                              style: TextStyle(
                                fontFamily: LumeTypography.headingFamily,
                                color: LumeColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _buildBriefStep(
                              number: '1',
                              title: 'Prepare Players',
                              explanation: 'Add everyone at the table or join the online room.',
                            ),
                            _buildBriefStep(
                              number: '2',
                              title: 'Vibe & Prompt',
                              explanation: _stepTwoFor(game),
                            ),
                            _buildBriefStep(
                              number: '3',
                              title: 'Secret Reveal',
                              explanation: 'Pass the device privately when roles or words appear.',
                            ),
                          ],
                        ),
                      ),

                      // Full Rules card list
                      const SizedBox(height: 14),
                      Container(
                        decoration: BoxDecoration(
                          color: LumeColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: LumeColors.borderSubtle,
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.20),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Theme(
                          data: ThemeData().copyWith(
                            dividerColor: Colors.transparent,
                            colorScheme: ColorScheme.dark(primary: LumeColors.primaryViolet),
                          ),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                            childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                            title: Text(
                              'Full rules & instructions',
                              style: TextStyle(
                                fontFamily: LumeTypography.headingFamily,
                                color: LumeColors.textPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            iconColor: LumeColors.primaryViolet,
                            collapsedIconColor: LumeColors.textSecondary,
                            children: [
                              Text(
                                game.instructions,
                                style: TextStyle(
                                  fontFamily: LumeTypography.bodyFamily,
                                  color: LumeColors.textSecondary,
                                  fontSize: 14,
                                  height: 1.55,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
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
        color: LumeColors.surfaceElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: LumeColors.borderSubtle,
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: LumeColors.primaryViolet, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: LumeColors.softLavender,
              fontSize: 12,
              fontWeight: FontWeight.w700,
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
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: LumeColors.primaryViolet.withOpacity(0.20),
              shape: BoxShape.circle,
              border: Border.all(color: LumeColors.primaryViolet.withOpacity(0.50), width: 1.0),
            ),
            child: Text(
              number,
              style: TextStyle(
                color: LumeColors.primaryViolet,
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
                  style: TextStyle(
                    color: LumeColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  explanation,
                  style: TextStyle(
                    fontFamily: LumeTypography.bodyFamily,
                    color: LumeColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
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
