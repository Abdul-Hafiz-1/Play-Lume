import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/lume_design.dart' hide LumeButton;
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../../core/recently_played_service.dart';
import '../../models/game_model.dart';
import 'game_briefing_screen.dart';

class HomeScreen extends StatefulWidget {
  final String nickname;

  const HomeScreen({super.key, required this.nickname});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0; // 0: Home, 1: Games, 2: Table, 3: Settings

  // Shared Filter State
  String _searchQuery = "";
  String? _selectedPlayerFilter; // '2-4', '5-8', '9+'
  String? _selectedVibeFilter; // 'Funny', 'Suspense', 'Brainy', 'Family', 'Chaotic'

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    RecentlyPlayedService().loadRecentGames();
  }
  void _changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
    if (index == 0) {
      debugPrint('RecentlyPlayed: Home tab became active, refreshing list...');
      RecentlyPlayedService().loadRecentGames();
    }
  }
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Filter helpers
  bool _matchesPlayerFilter(Game game, String? filter) {
    if (filter == null) return true;
    if (filter == '2-4') {
      return game.minPlayers <= 4 && game.maxPlayers >= 2;
    } else if (filter == '5-8') {
      return game.minPlayers <= 8 && game.maxPlayers >= 5;
    } else if (filter == '9+') {
      return game.maxPlayers >= 9;
    }
    return true;
  }

  bool _matchesVibeFilter(Game game, String? filter) {
    if (filter == null) return true;
    return game.vibe.toLowerCase() == filter.toLowerCase();
  }

  bool _matchesSearchQuery(Game game, String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    return game.name.toLowerCase().contains(q) ||
        game.description.toLowerCase().contains(q);
  }

  List<Game> _getFilteredGames() {
    return games.where((game) {
      return _matchesPlayerFilter(game, _selectedPlayerFilter) &&
          _matchesVibeFilter(game, _selectedVibeFilter) &&
          _matchesSearchQuery(game, _searchQuery);
    }).toList();
  }

  void _playRandomGame() {
    final filtered = games.where((game) {
      return _matchesPlayerFilter(game, _selectedPlayerFilter) &&
          _matchesVibeFilter(game, _selectedVibeFilter);
    }).toList();

    if (filtered.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No games match your active filters!'),
          backgroundColor: Color(0xFF2F0C7A),
        ),
      );
      return;
    }

    final randomGame = (filtered..shuffle()).first;
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameBriefingScreen(game: randomGame),
      ),
    );
  }

  void _createRemoteRoom() {
    HapticFeedback.mediumImpact();
    final code = (10000000 + (DateTime.now().millisecondsSinceEpoch % 90000000)).toString();
    Navigator.pushNamed(
      context,
      '/comm_room',
      arguments: {'roomCode': code, 'isHost': true},
    );
  }

  void _showJoinCommsDialog() {
    HapticFeedback.selectionClick();
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AlertDialog(
          backgroundColor: const Color(0xFFF2E6FF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Colors.white, width: 1.5),
          ),
          title: const Text(
            'Join remote room',
            style: TextStyle(
              color: Color(0xFF2F0C7A),
              fontWeight: FontWeight.w900,
            ),
          ),
          content: TextField(
            controller: codeController,
            keyboardType: TextInputType.number,
            style: const TextStyle(
              color: Color(0xFF2F0C7A),
              letterSpacing: 3,
              fontWeight: FontWeight.w800,
            ),
            decoration: InputDecoration(
              labelText: '8 digit code',
              labelStyle: TextStyle(color: const Color(0xFF2F0C7A).withOpacity(0.56)),
              hintText: '0000 0000',
              hintStyle: TextStyle(color: const Color(0xFF2F0C7A).withOpacity(0.24)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF7A4CC2)),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF7A4CC2))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2F0C7A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final code = codeController.text.replaceAll(' ', '');
                if (code.length == 8) {
                  Navigator.pop(context);
                  Navigator.pushNamed(
                    context,
                    '/comm_room',
                    arguments: {'roomCode': code},
                  );
                }
              },
              child: const Text('Join'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Full-page base background gradient
          Positioned.fill(
            child: _LumeLightBackground(
              child: const SizedBox.shrink(),
            ),
          ),

          // 2. Full-bleed tab content IndexedStack (NO global SafeArea and NO global maxWidth!)
          Positioned.fill(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                _HomeTabContent(
                  nickname: widget.nickname,
                  selectedPlayerFilter: _selectedPlayerFilter,
                  selectedVibeFilter: _selectedVibeFilter,
                  onPlayerFilterSelected: (val) => setState(() => _selectedPlayerFilter = val),
                  onVibeFilterSelected: (val) => setState(() => _selectedVibeFilter = val),
                  onStartTable: () => _changeTab(2),
                  onRandomGame: _playRandomGame,
                  onSeeAllGames: () => _changeTab(1),
                  matchesPlayerFilter: _matchesPlayerFilter,
                  matchesVibeFilter: _matchesVibeFilter,
                ),
                SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1024),
                      child: _GamesTabContent(
                        searchController: _searchController,
                        searchQuery: _searchQuery,
                        selectedPlayerFilter: _selectedPlayerFilter,
                        selectedVibeFilter: _selectedVibeFilter,
                        onSearchChanged: (val) => setState(() => _searchQuery = val),
                        onPlayerFilterSelected: (val) => setState(() => _selectedPlayerFilter = val),
                        onVibeFilterSelected: (val) => setState(() => _selectedVibeFilter = val),
                        onCreateRoom: _createRemoteRoom,
                        onJoinRoom: _showJoinCommsDialog,
                        filteredGames: _getFilteredGames(),
                        onResetFilters: () {
                          setState(() {
                            _searchQuery = "";
                            _selectedPlayerFilter = null;
                            _selectedVibeFilter = null;
                            _searchController.clear();
                          });
                        },
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: _ComingSoonTabContent(
                        type: _ComingSoonType.table,
                        onBackHome: () => _changeTab(0),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: _ComingSoonTabContent(
                        type: _ComingSoonType.settings,
                        onBackHome: () => _changeTab(0),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Floating responsive bottom navigation bar
          _buildBottomNav(context),

          // 4. Proof marker
          const Positioned(
            bottom: 4,
            left: 0,
            right: 0,
            child: Center(
              child: Opacity(
                opacity: 0.35,
                child: Text(
                  'Home UI v2 active',
                  style: TextStyle(
                    color: Color(0xFF7A4CC2),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    final double bottomMargin = isDesktop ? 24.0 : 18.0;
    final double navHeight = isDesktop ? 70.0 : 64.0;
    final double sideMargin = isDesktop ? 48.0 : 20.0;

    Widget navContent = SizedBox(
      height: navHeight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xDDEAD7FF), // Frosted lavender fill
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: const Color(0x66FFFFFF), // Subtle border
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x1F2F0C7A), // Soft purple shadow, low opacity
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(0, Icons.home_rounded, 'Home'),
                _buildNavItem(1, Icons.sports_esports_rounded, 'Games'),
                _buildNavItem(2, Icons.people_rounded, 'Table'),
                _buildNavItem(3, Icons.settings_rounded, 'Settings'),
              ],
            ),
          ),
        ),
      ),
    );

    if (isDesktop) {
      return Positioned(
        bottom: bottomMargin,
        left: 0,
        right: 0,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: sideMargin),
              child: navContent,
            ),
          ),
        ),
      );
    } else {
      return Positioned(
        bottom: bottomMargin,
        left: sideMargin,
        right: sideMargin,
        child: navContent,
      );
    }
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;
    final color = isActive ? const Color(0xFF2F0C7A) : const Color(0xFF8B5BD6);
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        _changeTab(index);
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xEEF5EAFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            if (isActive) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  fontFamily: LumeTypography.bodyFamily,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}



class _LumeLightBackground extends StatelessWidget {
  final Widget child;

  const _LumeLightBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF1E6FF),
            Color(0xFFE4CBFF),
            Color(0xFFD5BAFF),
          ],
          stops: [0.0, 0.38, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Subtle overlay for readability
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.03),
                    Colors.white.withOpacity(0.00),
                    Colors.deepPurple.withOpacity(0.04),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _HomeHeroSection extends StatelessWidget {
  final double height;
  final bool useMobileBg;
  final String nickname;
  final VoidCallback onStartTable;
  final VoidCallback onRandomGame;

  const _HomeHeroSection({
    required this.height,
    required this.useMobileBg,
    required this.nickname,
    required this.onStartTable,
    required this.onRandomGame,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;
    final assetPath = useMobileBg
        ? 'assets/images/home/MobHome.png'
        : 'assets/images/home/DekHome.png';

    // Content padding (reduced slightly to prevent bottom action buttons clipping)
    final double topPadding = isDesktop ? 70.0 : 50.0;
    final double leftPadding = isDesktop ? 108.0 : 22.0;
    final double rightPadding = isDesktop ? 48.0 : 22.0;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Responsive background image (fully static, zero scroll-based opacity)
          Image.asset(
            assetPath,
            fit: BoxFit.cover,
            alignment: isDesktop ? Alignment.center : Alignment.topCenter,
          ),

          // 2. Static bottom blending gradient (visually melts image into Color(0xFFF1E6FF) page background)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      const Color(0xFFF1E6FF).withOpacity(0.10),
                      const Color(0xFFF1E6FF).withOpacity(0.28),
                      const Color(0xFFF1E6FF).withOpacity(0.50),
                      const Color(0xFFF1E6FF).withOpacity(0.78),
                      const Color(0xFFF1E6FF),
                    ],
                    stops: const [0.0, 0.42, 0.58, 0.72, 0.84, 0.93, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // 3. Static readability overlay on the left side only
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.white.withOpacity(0.22),
                      Colors.white.withOpacity(0.08),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.35, 0.75],
                  ),
                ),
              ),
            ),
          ),

          // 4. Hero UI Content on top (constrained to 560px max width on desktop)
          Align(
            alignment: Alignment.topLeft,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.only(
                  top: topPadding,
                  left: leftPadding,
                  right: rightPadding,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 560.0 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Play Lume logo
                      Image.asset(
                        'assets/images/lume_logo.png',
                        height: 82,
                        fit: BoxFit.contain,
                        errorBuilder: (c, e, s) => const Text(
                          'LUME',
                          style: TextStyle(
                            color: Color(0xFF2F0C7A),
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Greeting
                      Row(
                        children: [
                          Text(
                            'Hey $nickname ',
                            style: const TextStyle(
                              color: Color(0xFF2F0C7A),
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Text(
                            '👋',
                            style: TextStyle(fontSize: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Heading
                      const Text(
                        'Ready for game night?',
                        style: TextStyle(
                          fontFamily: LumeTypography.headingFamily,
                          color: Color(0xFF2F0C7A),
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Action buttons
                      LayoutBuilder(
                        builder: (context, buttonConstraints) {
                          if (isDesktop || buttonConstraints.maxWidth >= 450) {
                            return Row(
                              children: [
                                SizedBox(
                                  width: 220,
                                  child: _buildStartTableButton(onStartTable),
                                ),
                                const SizedBox(width: 20),
                                SizedBox(
                                  width: 220,
                                  child: _buildRandomGameButton(onRandomGame),
                                ),
                              ],
                            );
                          } else {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildStartTableButton(onStartTable),
                              const SizedBox(height: 12),
                              _buildRandomGameButton(onRandomGame),
                            ],
                          );
                        }
                      },
                    ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartTableButton(VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 84,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE054), Color(0xFFFFC107)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFC107).withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.people_alt_rounded, color: Color(0xFF4A166C), size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Start a Table',
                    style: TextStyle(
                      color: Color(0xFF4A166C),
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Invite friends & play',
                    style: TextStyle(
                      color: Color(0xFF6F3F96),
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRandomGameButton(VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 84,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.35),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withOpacity(0.60),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2F0C7A).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.casino_rounded, color: Color(0xFF2F0C7A), size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Random Game',
                    style: TextStyle(
                      color: Color(0xFF2F0C7A),
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Surprise me!',
                    style: TextStyle(
                      color: Color(0xFF7A4CC2),
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedGameCard extends StatelessWidget {
  final Game game;
  final VoidCallback onTap;

  const _FeaturedGameCard({required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;
    final horizontalMargin = isDesktop ? 64.0 : 20.0;

    return Container(
      margin: EdgeInsets.fromLTRB(
        horizontalMargin,
        0.0,
        horizontalMargin,
        32,
      ),
      constraints: const BoxConstraints(
        maxWidth: 1040,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1E0638),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: const Color(0xFFE91E63).withOpacity(0.25),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x332B0B45),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth;

            // Determine aspect ratio and layout parameters based on cardWidth
            double aspectRatio;
            double padding;
            double titleFontSize;
            double descFontSize;
            double textWidthFactor;
            double spaceBetween;

            if (cardWidth >= 800) {
              // Desktop: wide cinematic banner
              aspectRatio = 3.0;
              padding = 32.0;
              titleFontSize = 28.0;
              descFontSize = 14.0;
              textWidthFactor = 0.42;
              spaceBetween = 12.0;
            } else if (cardWidth >= 550) {
              // Tablet: slightly taller
              aspectRatio = 2.3;
              padding = 24.0;
              titleFontSize = 24.0;
              descFontSize = 12.5;
              textWidthFactor = 0.50;
              spaceBetween = 10.0;
            } else {
              // Mobile: still wide but not too tall
              aspectRatio = 1.75;
              padding = 16.0;
              titleFontSize = 18.0;
              descFontSize = 11.0;
              textWidthFactor = 0.65;
              spaceBetween = 8.0;
            }

            return AspectRatio(
              aspectRatio: aspectRatio,
              child: Stack(
                children: [
                  // 1. Full background image cropped responsively
                  Positioned.fill(
                    child: Image.asset(
                      'assets/mafia_banner.jpg',
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                      errorBuilder: (c, e, s) => const SizedBox.shrink(),
                    ),
                  ),

                  // 2. Readability gradient overlay
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: [0.0, 0.45, 0.75, 1.0],
                          colors: [
                            Color(0xF31E0638), // mostly opaque on left
                            Color(0xD91E0638), // semi-transparent
                            Color(0x662A0A3F), // transparent-ish
                            Color(0x102A0A3F), // mostly transparent
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. Subtle bottom vignette
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.70, 1.0],
                          colors: [
                            Colors.transparent,
                            Color(0x551E0638),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 4. Content overlaid on top
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.all(padding),
                      child: Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: textWidthFactor,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // "Featured Game" Pill
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xAA1E0638),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: const Color(0x44FFC107),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(Icons.star_rounded, color: Color(0xFFFFD54F), size: 12),
                                          SizedBox(width: 4),
                                          Text(
                                            'FEATURED GAME',
                                            style: TextStyle(
                                              color: Color(0xFFFFD54F),
                                              fontWeight: FontWeight.w900,
                                              fontSize: 9,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: spaceBetween),

                                    // Title
                                    Text(
                                      'Mafia',
                                      style: TextStyle(
                                        fontFamily: LumeTypography.headingFamily,
                                        color: Colors.white,
                                        fontSize: titleFontSize,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),

                                    // Description
                                    Text(
                                      'Find the hidden mafia before they take over the table.',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.85),
                                        fontSize: descFontSize,
                                        fontWeight: FontWeight.w500,
                                        height: 1.3,
                                      ),
                                    ),
                                    SizedBox(height: spaceBetween),

                                    // Metadata row
                                    Text(
                                      '5–16 Players  ·  15 min  ·  Suspense',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.90),
                                        fontSize: descFontSize - 1.0,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: spaceBetween + 2.0),

                                    // CTA Play Now Button
                                    InkWell(
                                      onTap: onTap,
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        height: cardWidth >= 550 ? 38 : 34,
                                        padding: const EdgeInsets.symmetric(horizontal: 20),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFFFFE054), Color(0xFFFFC107)],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                          borderRadius: BorderRadius.circular(999),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFFC107).withOpacity(0.35),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Play Now',
                                              style: TextStyle(
                                                color: const Color(0xFF4A166C),
                                                fontWeight: FontWeight.w900,
                                                fontSize: cardWidth >= 550 ? 13 : 11,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              color: const Color(0xFF4A166C),
                                              size: cardWidth >= 550 ? 10 : 8,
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
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HomeTabContent extends StatefulWidget {
  final String nickname;
  final String? selectedPlayerFilter;
  final String? selectedVibeFilter;
  final ValueChanged<String?> onPlayerFilterSelected;
  final ValueChanged<String?> onVibeFilterSelected;
  final VoidCallback onStartTable;
  final VoidCallback onRandomGame;
  final VoidCallback onSeeAllGames;
  final bool Function(Game, String?) matchesPlayerFilter;
  final bool Function(Game, String?) matchesVibeFilter;

  const _HomeTabContent({
    required this.nickname,
    required this.selectedPlayerFilter,
    required this.selectedVibeFilter,
    required this.onPlayerFilterSelected,
    required this.onVibeFilterSelected,
    required this.onStartTable,
    required this.onRandomGame,
    required this.onSeeAllGames,
    required this.matchesPlayerFilter,
    required this.matchesVibeFilter,
  });

  @override
  State<_HomeTabContent> createState() => _HomeTabContentState();
}

class _HomeTabContentState extends State<_HomeTabContent> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final isPortrait = height >= width;
    final isMobile = width < 700;
    final useMobileBg = isMobile || isPortrait;
    final isDesktop = width >= 900;

    // Responsive fixed heights for hero section (increased to ensure buttons are fully visible)
    double heroHeight;
    if (isDesktop) {
      heroHeight = 560.0;
    } else if (width < 700) {
      heroHeight = 580.0;
    } else {
      heroHeight = 570.0;
    }

    // Find featured game: Mafia
    final featuredGame = games.firstWhere(
      (game) => game.id == 'mafia',
      orElse: () => games.first,
    );

    // Curated recommendations (excluding the featured game Mafia to avoid duplicates)
    final topPicks = games.where((game) => game.id != 'mafia').toList();

    return SingleChildScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Full-width top hero image section
          _HomeHeroSection(
            height: heroHeight,
            useMobileBg: useMobileBg,
            nickname: widget.nickname,
            onStartTable: widget.onStartTable,
            onRandomGame: widget.onRandomGame,
          ),

          // 2. Lower section container decorated with a lighter, more elegant vertical gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF1E6FF), // EXACT MATCH to new hero fade end color
                  Color(0xFFE4CBFF),
                  Color(0xFFD5BAFF),
                ],
                stops: [0.0, 0.38, 1.0],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Transform.translate(
                  offset: Offset(0, isDesktop ? -28.0 : -20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: _FeaturedGameCard(
                          game: featuredGame,
                          onTap: () async {
                            HapticFeedback.lightImpact();
                            debugPrint('GAME TAPPED: ${featuredGame.id}');
                            await RecentlyPlayedService().addRecentlyPlayed(featuredGame.id);
                            if (context.mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GameBriefingScreen(game: featuredGame),
                                ),
                              ).then((_) {
                                debugPrint('RecentlyPlayed: Returned to Home from Featured briefing, reloading...');
                                RecentlyPlayedService().loadRecentGames();
                              });
                            }
                          },
                        ),
                      ),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1040),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.42),
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.65),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0x0C2B0B45),
                                    blurRadius: 32,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildRecentlyPlayedSection(),
                                  const SizedBox(height: 28),
                                  _buildTopPicksHeader(),
                                  const SizedBox(height: 14),
                                  _buildTopPicksList(topPicks),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // 3. Clearance bottom spacer for floating bottom nav (compensated for the translate shift)
                SizedBox(height: isDesktop ? 130.0 : 110.0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentlyPlayedSection() {
    return AnimatedBuilder(
      animation: RecentlyPlayedService(),
      builder: (context, _) {
        final recentGames = RecentlyPlayedService().items;
        if (recentGames.isEmpty) {
          return _buildRecentGamesEmptyState();
        }

        final List<Widget> cards = [];
        for (final recent in recentGames) {
          // Find matching game from global registry
          final gameIndex = games.indexWhere((g) => g.id == recent.gameId);
          if (gameIndex == -1) {
            debugPrint('RecentlyPlayed UI: Skipped non-existent gameId: ${recent.gameId}');
            continue; // Skip safely
          }
          final game = games[gameIndex];
          final relativeTime = _getRelativeTimeString(recent.lastPlayedAt);
          
          debugPrint('RecentlyPlayed UI: Mapped gameId ${recent.gameId} to title "${game.name}"');
          
          cards.add(_buildRecentGameCard(context, game, relativeTime));
        }

        if (cards.isEmpty) {
          return _buildRecentGamesEmptyState();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recently Played',
              style: TextStyle(
                fontFamily: LumeTypography.headingFamily,
                color: Color(0xFF2F0C7A),
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 104,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: cards,
              ),
            ),
          ],
        );
      },
    );
  }

  String _getRelativeTimeString(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    if (difference.inMinutes < 60) {
      return 'Played just now';
    } else if (difference.inHours < 24) {
      if (now.day == dt.day) {
        return 'Played today';
      } else {
        return 'Yesterday';
      }
    } else if (difference.inDays < 2) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return 'Last week';
    }
  }

  Widget _buildRecentGamesEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.20),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.35),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF2F0C7A).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.history_rounded, color: Color(0xFF2F0C7A), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'No recent games yet',
                  style: TextStyle(
                    color: Color(0xFF2F0C7A),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Start a game and it will appear here.',
                  style: TextStyle(
                    color: const Color(0xFF2F0C7A).withOpacity(0.70),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: widget.onSeeAllGames,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF6F32E2),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              backgroundColor: Colors.white.withOpacity(0.50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: const Text(
              'Explore Games',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentGameCard(BuildContext context, Game game, String lastPlayed) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: InkWell(
        onTap: () async {
          HapticFeedback.selectionClick();
          debugPrint('GAME TAPPED: ${game.id}');
          // Update order by moving it to the front of list
          await RecentlyPlayedService().addRecentlyPlayed(game.id);
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GameBriefingScreen(game: game),
              ),
            ).then((_) {
              debugPrint('RecentlyPlayed: Returned to Home from Recents card briefing, reloading...');
              RecentlyPlayedService().loadRecentGames();
            });
          }
        },
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 240,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.38),
            borderRadius: BorderRadius.circular(24),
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
          child: Row(
            children: [
              // Artwork Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: Image.asset(
                    game.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      color: const Color(0xFF2F0C7A),
                      child: const Icon(Icons.videogame_asset_rounded, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Game Title & Metadata
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      game.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF2F0C7A),
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lastPlayed,
                      style: const TextStyle(
                        color: Color(0xFF6F3F96),
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Optional player count badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2F0C7A).withOpacity(0.06),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.people_alt_rounded, color: const Color(0xFF2F0C7A).withOpacity(0.60), size: 10),
                          const SizedBox(width: 4),
                          Text(
                            '${game.minPlayers}-${game.maxPlayers}',
                            style: TextStyle(
                              color: const Color(0xFF2F0C7A).withOpacity(0.80),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopPicksHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Top Picks for You',
          style: TextStyle(
            fontFamily: LumeTypography.headingFamily,
            color: Color(0xFF2F0C7A),
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
          ),
        ),
        InkWell(
          onTap: widget.onSeeAllGames,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'See all',
                  style: TextStyle(
                    color: Color(0xFF6F32E2),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 2),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Color(0xFF6F32E2),
                  size: 11,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopPicksList(List<Game> topPicks) {
    if (topPicks.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        alignment: Alignment.center,
        child: Column(
          children: [
            const Icon(Icons.search_off_rounded, color: Color(0xFF7A4CC2), size: 44),
            const SizedBox(height: 10),
            const Text(
              'No games found for this vibe.',
              style: TextStyle(
                color: Color(0xFF7A4CC2),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: topPicks.length,
        itemBuilder: (context, index) {
          final game = topPicks[index];
          return _buildTopPickCard(context, game);
        },
      ),
    );
  }



  Widget _buildTopPickCard(BuildContext context, Game game) {
    final palette = LumeDesign.paletteFor(game);
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: InkWell(
        onTap: () async {
          HapticFeedback.selectionClick();
          debugPrint('GAME TAPPED: ${game.id}');
          await RecentlyPlayedService().addRecentlyPlayed(game.id);
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GameBriefingScreen(game: game),
              ),
            ).then((_) {
              debugPrint('RecentlyPlayed: Returned to Home from Top Pick briefing, reloading...');
              RecentlyPlayedService().loadRecentGames();
            });
          }
        },
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: _borderColorFor(game.id),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0x332B0B45),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26.8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: Image.asset(
                    game.imageAsset,
                    fit: BoxFit.cover,
                    alignment: _alignmentFor(game.id),
                    errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.45, 0.72, 1.0],
                        colors: [
                          Colors.transparent,
                          const Color(0x662B0B45),
                          const Color(0xDD240833),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xAA1B082B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0x44FFFFFF),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.people_rounded, color: Colors.white, size: 10),
                        const SizedBox(width: 4),
                        Text(
                          '${game.minPlayers}-${game.maxPlayers}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Text(
                    game.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: LumeTypography.headingFamily,
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        Shadow(
                          color: Color(0x99000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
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
    );
  }
}

Alignment _alignmentFor(String id) {
  return switch (id) {
    'guess_the_liar' => Alignment.center,
    'sync' => Alignment.center,
    'dont_get_me_started' => Alignment.center,
    'most_likely_to' => Alignment.center,
    'undercover' => Alignment.center,
    'dont_get_caught' => Alignment.center,
    _ => Alignment.center,
  };
}

Color _borderColorFor(String id) {
  return switch (id) {
    'mafia' => const Color(0xFFE91E63).withOpacity(0.55),
    'guess_the_liar' => const Color(0xFFE040FB).withOpacity(0.45),
    'sync' => const Color(0xFF00E5FF).withOpacity(0.45),
    'undercover' => const Color(0xFF7C4DFF).withOpacity(0.45),
    'dont_get_caught' => const Color(0xFFFF5252).withOpacity(0.45),
    _ => const Color(0xFF9C27B0).withOpacity(0.45),
  };
}

class _GamesTabContent extends StatelessWidget {
  final TextEditingController searchController;
  final String searchQuery;
  final String? selectedPlayerFilter;
  final String? selectedVibeFilter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onPlayerFilterSelected;
  final ValueChanged<String?> onVibeFilterSelected;
  final VoidCallback onCreateRoom;
  final VoidCallback onJoinRoom;
  final List<Game> filteredGames;
  final VoidCallback onResetFilters;

  const _GamesTabContent({
    required this.searchController,
    required this.searchQuery,
    required this.selectedPlayerFilter,
    required this.selectedVibeFilter,
    required this.onSearchChanged,
    required this.onPlayerFilterSelected,
    required this.onVibeFilterSelected,
    required this.onCreateRoom,
    required this.onJoinRoom,
    required this.filteredGames,
    required this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 800;
    
    final topPadding = isDesktop ? 40.0 : 28.0;
    final horizPadding = isDesktop ? 40.0 : 22.0;

    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: horizPadding),
        children: [
          // A. Header Row: Games Title + Remote Play Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Games',
                style: TextStyle(
                  fontFamily: LumeTypography.headingFamily,
                  color: Color(0xFF2F0C7A),
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
              // Compact & Premium Remote Play Indicator / button
              InkWell(
                onTap: onCreateRoom,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7B35E8), Color(0xFF531E83)],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0x337B35E8),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.wifi_rounded, color: Colors.white, size: 14),
                      SizedBox(width: 6),
                      Text(
                        'Remote Play',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // B. Search Bar: softer purple glass background
          Container(
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0x556B35B6),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0x33FFFFFF),
                width: 1.2,
              ),
            ),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF8B5BD6)),
                hintText: 'Search games...',
                hintStyle: const TextStyle(
                  color: Color(0x998B5BD6),
                  fontWeight: FontWeight.w600,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // C. Create Room / Join Room boxes: compact & clean
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onCreateRoom,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    height: 84,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0x226B35B6),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0x22FFFFFF),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFF6F32E2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Create Room',
                                style: TextStyle(
                                  color: Color(0xFF2F0C7A),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Host a new game',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Color(0xFF7A4CC2),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: onJoinRoom,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    height: 84,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.24),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.40),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2F0C7A).withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.login_rounded, color: Color(0xFF2F0C7A), size: 16),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Join Room',
                                style: TextStyle(
                                  color: Color(0xFF2F0C7A),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Enter code & play',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Color(0xFF7A4CC2),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // D. Filters (synchronized layout with precise spacing)
          const SizedBox(height: 30), // Gap after create/join row: 28-32px
          const Text(
            'How many players?',
            style: TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: Color(0xFF2F0C7A),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12), // Gap between title and chips: 12px
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildFilterChip('All', selectedPlayerFilter == null, () => onPlayerFilterSelected(null)),
                const SizedBox(width: 8),
                _buildFilterChip('2-4', selectedPlayerFilter == '2-4', () => onPlayerFilterSelected('2-4')),
                const SizedBox(width: 8),
                _buildFilterChip('5-8', selectedPlayerFilter == '5-8', () => onPlayerFilterSelected('5-8')),
                const SizedBox(width: 8),
                _buildFilterChip('9+', selectedPlayerFilter == '9+', () => onPlayerFilterSelected('9+')),
              ],
            ),
          ),
          const SizedBox(height: 24), // Gap between player chips and Pick a vibe: 24px

          const Text(
            'Pick a vibe',
            style: TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: Color(0xFF2F0C7A),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12), // Gap between title and chips: 12px
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildFilterChip('All vibe', selectedVibeFilter == null, () => onVibeFilterSelected(null)),
                const SizedBox(width: 8),
                _buildFilterChip('😂 Funny', selectedVibeFilter == 'Funny', () => onVibeFilterSelected('Funny')),
                const SizedBox(width: 8),
                _buildFilterChip('😈 Suspense', selectedVibeFilter == 'Suspense', () => onVibeFilterSelected('Suspense')),
                const SizedBox(width: 8),
                _buildFilterChip('💡 Brainy', selectedVibeFilter == 'Brainy', () => onVibeFilterSelected('Brainy')),
                const SizedBox(width: 8),
                _buildFilterChip('👥 Family', selectedVibeFilter == 'Family', () => onVibeFilterSelected('Family')),
                const SizedBox(width: 8),
                _buildFilterChip('💥 Chaotic', selectedVibeFilter == 'Chaotic', () => onVibeFilterSelected('Chaotic')),
              ],
            ),
          ),
          const SizedBox(height: 32), // Gap between vibe chips and All Games title: 32px

          // E. All Games grid (cards are fully visible, not hidden behind bottom nav)
          Text(
            'All Games (${filteredGames.length})',
            style: const TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: Color(0xFF2F0C7A),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),

          if (filteredGames.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 60),
              alignment: Alignment.center,
              child: Column(
                children: [
                  const Icon(Icons.search_off_rounded, color: Color(0xFF7A4CC2), size: 54),
                  const SizedBox(height: 12),
                  const Text(
                    'No games found for this vibe.',
                    style: TextStyle(
                      color: Color(0xFF7A4CC2),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2F0C7A),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                    onPressed: onResetFilters,
                    child: const Text('Reset Filters', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 750 ? 3 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredGames.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 220,
                  ),
                  itemBuilder: (context, index) {
                    final game = filteredGames[index];
                    return _buildGameGridCard(context, game);
                  },
                );
              },
            ),
          // Clearance bottom padding so grid elements are not overlapped/blocked by bottom nav
          SizedBox(height: isDesktop ? 140.0 : 120.0),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2F0C7A) : Colors.white.withOpacity(0.35),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.60),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF2F0C7A),
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildGameGridCard(BuildContext context, Game game) {
    final palette = LumeDesign.paletteFor(game);
    return InkWell(
      onTap: () async {
        HapticFeedback.selectionClick();
        debugPrint('GAME TAPPED: ${game.id}');
        await RecentlyPlayedService().addRecentlyPlayed(game.id);
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GameBriefingScreen(game: game),
            ),
          ).then((_) {
            debugPrint('RecentlyPlayed: Returned to Home from Grid briefing, reloading...');
            RecentlyPlayedService().loadRecentGames();
          });
        }
      },
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: _borderColorFor(game.id),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x332B0B45),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26.8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: Image.asset(
                  game.imageAsset,
                  fit: BoxFit.cover,
                  alignment: _alignmentFor(game.id),
                  errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.45, 0.72, 1.0],
                      colors: [
                        Colors.transparent,
                        const Color(0x662B0B45),
                        const Color(0xDD240833),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xAA1B082B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0x44FFFFFF),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.people_rounded, color: Colors.white, size: 10),
                      const SizedBox(width: 4),
                      Text(
                        '${game.minPlayers}-${game.maxPlayers}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      game.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: LumeTypography.headingFamily,
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(
                            color: Color(0x99000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${game.duration} | ${game.difficulty}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      shadows: const [
                        Shadow(
                          color: Color(0x77000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}

enum _ComingSoonType { table, settings }

class _ComingSoonTabContent extends StatefulWidget {
  final _ComingSoonType type;
  final VoidCallback onBackHome;

  const _ComingSoonTabContent({
    required this.type,
    required this.onBackHome,
  });

  @override
  State<_ComingSoonTabContent> createState() => _ComingSoonTabContentState();
}

class _ComingSoonTabContentState extends State<_ComingSoonTabContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40), // slow spin (40s full loop)
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.type == _ComingSoonType.table ? 'Table' : 'Settings';
    final subtitle = widget.type == _ComingSoonType.table
        ? "We're crafting something special."
        : "We're tuning things up to give you the best experience.";

    return Stack(
      alignment: Alignment.center,
      children: [
        // Background spirograph circular watermark with rotation transition
        Positioned(
          child: RotationTransition(
            turns: _rotationController,
            child: Opacity(
              opacity: 0.18, // soft pink velvet watermark
              child: CustomPaint(
                size: const Size(320, 320),
                painter: const SpirographPainter(
                  color: Color(0xFF9F52FF), // Violet color to contrast nicely with light background
                ),
              ),
            ),
          ),
        ),

        // Content Layout
        SafeArea(
          child: Column(
            children: [
              // Title Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: LumeTypography.headingFamily,
                      color: Color(0xFF2F0C7A),
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Coming Soon',
                      style: TextStyle(
                        fontFamily: LumeTypography.headingFamily,
                        color: Color(0xFF2F0C7A),
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF7A4CC2),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Frosted Back to Home button
                    InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        widget.onBackHome();
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        height: 54,
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.70),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.home_rounded, color: Color(0xFF2F0C7A), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Back to Home',
                              style: TextStyle(
                                color: Color(0xFF2F0C7A),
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
              const Spacer(),
              // Version label
              const Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: Text(
                  "PINK VELVET UPDATE",
                  style: TextStyle(
                    color: Color(0xFFFF6FAE),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SpirographPainter extends CustomPainter {
  final Color color;
  const SpirographPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;

    // Standard Spirograph maths (overlapping circles rotated around center)
    final r = 0.625 * radius;
    final d = 0.375 * radius;
    final count = 30;

    for (int i = 0; i < count; i++) {
      final angle = i * (2 * pi / count);
      final cx = center.dx + d * cos(angle);
      final cy = center.dy + d * sin(angle);
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
