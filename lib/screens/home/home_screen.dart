import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/lume_avatars.dart';
import '../../core/recently_played_service.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../../models/game_model.dart';
import '../../widgets/animations/lume_bouncy.dart';
import 'game_briefing_screen.dart';
import 'nickname_screen.dart';
import 'pass_and_play_setup_screen.dart';

class HomeScreen extends StatefulWidget {
  final String nickname;

  const HomeScreen({super.key, required this.nickname});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0; // 0: Home, 1: Games, 2: Settings
  late String _currentNickname;

  // Shared Filter State
  String _searchQuery = "";
  String? _selectedPlayerFilter; // '2-4', '5-8', '9+'
  String? _selectedVibeFilter; // 'Funny', 'Suspense', 'Brainy', 'Family', 'Chaotic'

  // Settings State
  bool _hapticsEnabled = true;
  bool _soundEnabled = true;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentNickname = widget.nickname;
    RecentlyPlayedService().loadRecentGames();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentNickname = prefs.getString('nickname') ?? widget.nickname;
      _hapticsEnabled = prefs.getBool('pref_haptics') ?? true;
      _soundEnabled = prefs.getBool('pref_sound') ?? true;
    });
  }

  Future<void> _updateNickname(String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nickname', trimmed);
    setState(() {
      _currentNickname = trimmed;
    });
  }

  Future<void> _toggleHaptics(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pref_haptics', value);
    setState(() => _hapticsEnabled = value);
    if (value) HapticFeedback.mediumImpact();
  }

  Future<void> _toggleSound(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pref_sound', value);
    setState(() => _soundEnabled = value);
  }

  void _changeTab(int index) {
    if (_hapticsEnabled) HapticFeedback.selectionClick();
    setState(() {
      _currentIndex = index;
    });
    if (index == 0) {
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
        SnackBar(
          content: const Text('No games match your active filters!'),
          backgroundColor: LumeColors.surfaceElevated,
        ),
      );
      return;
    }

    final randomGame = (filtered..shuffle()).first;
    if (_hapticsEnabled) HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameBriefingScreen(game: randomGame),
      ),
    );
  }

  void _createRemoteRoom() {
    if (_hapticsEnabled) HapticFeedback.mediumImpact();
    final code = (10000000 + (DateTime.now().millisecondsSinceEpoch % 90000000)).toString();
    Navigator.pushNamed(
      context,
      '/comm_room',
      arguments: {'roomCode': code, 'isHost': true},
    );
  }

  void _showJoinCommsDialog() {
    if (_hapticsEnabled) HapticFeedback.selectionClick();
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AlertDialog(
          backgroundColor: LumeColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: LumeColors.borderAccent, width: 1.2),
          ),
          title: Text(
            'Join Remote Room',
            style: TextStyle(
              color: LumeColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontFamily: LumeTypography.headingFamily,
            ),
          ),
          content: TextField(
            controller: codeController,
            keyboardType: TextInputType.number,
            style: TextStyle(
              color: LumeColors.textPrimary,
              letterSpacing: 3,
              fontWeight: FontWeight.w800,
              fontFamily: LumeTypography.monoFamily,
            ),
            decoration: InputDecoration(
              labelText: '8-Digit Code',
              labelStyle: TextStyle(color: LumeColors.textSecondary),
              hintText: '0000 0000',
              hintStyle: TextStyle(color: LumeColors.textMuted),
              filled: true,
              fillColor: LumeColors.surfaceElevated,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: LumeColors.borderSubtle),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: LumeColors.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: LumeColors.primaryViolet, width: 1.5),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: LumeColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LumeColors.primaryViolet,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
              child: const Text('Join Room', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  void _showStartTableSheet() {
    if (_hapticsEnabled) HapticFeedback.mediumImpact();
    final featuredGame = games.firstWhere((g) => g.id == 'mafia', orElse: () => games.first);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            decoration: BoxDecoration(
              color: LumeColors.surfaceElevated,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              border: Border.all(color: LumeColors.borderAccent, width: 1.2),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: LumeColors.textMuted.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Sheet Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: LumeColors.primaryViolet.withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.table_restaurant_rounded, color: LumeColors.primaryViolet, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Start Game Night',
                              style: TextStyle(
                                fontFamily: LumeTypography.headingFamily,
                                color: LumeColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Choose how your party connects',
                              style: TextStyle(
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
                  const SizedBox(height: 24),

                  // Option 1: Pass & Play Setup
                  _buildStartOptionTile(
                    icon: Icons.phone_android_rounded,
                    title: 'Pass & Play (Same Room)',
                    subtitle: 'Pass one phone around the circle. Great for Mafia & party games.',
                    badge: 'Local',
                    badgeColor: LumeColors.primaryViolet,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PassAndPlaySetupScreen(game: featuredGame),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Option 2: Host Remote Online Room
                  _buildStartOptionTile(
                    icon: Icons.wifi_rounded,
                    title: 'Host Online Room',
                    subtitle: 'Generate an 8-digit code with live audio chat for remote friends.',
                    badge: 'Online Voice',
                    badgeColor: LumeColors.softLavender,
                    onTap: () {
                      Navigator.pop(context);
                      _createRemoteRoom();
                    },
                  ),
                  const SizedBox(height: 12),

                  // Option 3: Join Remote Room
                  _buildStartOptionTile(
                    icon: Icons.login_rounded,
                    title: 'Join Existing Room',
                    subtitle: 'Enter an 8-digit code from your host to enter their table.',
                    badge: 'Join',
                    badgeColor: LumeColors.textSecondary,
                    onTap: () {
                      Navigator.pop(context);
                      _showJoinCommsDialog();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStartOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LumeColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LumeColors.borderSubtle, width: 1.0),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: LumeColors.surfaceElevated,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: LumeColors.primaryViolet, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: LumeColors.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: badgeColor.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            color: badgeColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: LumeColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: LumeColors.textMuted, size: 14),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LumeColors.background,
      body: Stack(
        children: [
          // 1. Unified Dark Background Canvas
          Positioned.fill(
            child: _LumeDarkBackground(
              child: const SizedBox.shrink(),
            ),
          ),

          // 2. Full-bleed tab content IndexedStack
          Positioned.fill(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                _HomeTabContent(
                  nickname: _currentNickname,
                  selectedPlayerFilter: _selectedPlayerFilter,
                  selectedVibeFilter: _selectedVibeFilter,
                  onPlayerFilterSelected: (val) => setState(() => _selectedPlayerFilter = val),
                  onVibeFilterSelected: (val) => setState(() => _selectedVibeFilter = val),
                  onStartTable: _showStartTableSheet,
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
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: _SettingsTabContent(
                        nickname: _currentNickname,
                        hapticsEnabled: _hapticsEnabled,
                        soundEnabled: _soundEnabled,
                        onUpdateNickname: _updateNickname,
                        onToggleHaptics: _toggleHaptics,
                        onToggleSound: _toggleSound,
                        onSwitchUser: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const NicknameScreen()),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Floating responsive bottom navigation bar
          _buildBottomNav(context),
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
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              color: LumeColors.backgroundElevated.withOpacity(0.85),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: LumeColors.borderAccent,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.40),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(0, Icons.home_rounded, 'Home'),
                _buildNavItem(1, Icons.sports_esports_rounded, 'Games'),
                _buildNavItem(2, Icons.tune_rounded, 'Settings'),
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
            constraints: const BoxConstraints(maxWidth: 580),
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
    final color = isActive ? LumeColors.textPrimary : LumeColors.textMuted;
    return InkWell(
      onTap: () => _changeTab(index),
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? LumeColors.primaryViolet.withOpacity(0.22) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: isActive
              ? Border.all(color: LumeColors.primaryViolet.withOpacity(0.4), width: 1.0)
              : Border.all(color: Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? LumeColors.primaryViolet : LumeColors.textMuted,
              size: 20,
            ),
            if (isActive) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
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

/// Unified background with subtle atmospheric ambient gradients
class _LumeDarkBackground extends StatelessWidget {
  final Widget child;

  const _LumeDarkBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? LumeColors.background : const Color(0xFFFBF7FD),
        gradient: isDark
            ? LumeColors.darkBackgroundGradient()
            : LumeColors.playfulBackgroundGradient(),
      ),
      child: Stack(
        children: [
          // Ambient soft glow in upper right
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
                      (isDark ? LumeColors.primaryViolet : LumeColors.partyPink)
                          .withOpacity(isDark ? 0.08 : 0.15),
                      Colors.transparent,
                    ],
                  ),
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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fadeBaseColor = isDark ? LumeColors.background : const Color(0xFFFBF7FD);

    final double topPadding = isDesktop ? 64.0 : 44.0;
    final double leftPadding = isDesktop ? 96.0 : 22.0;
    final double rightPadding = isDesktop ? 48.0 : 22.0;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Hero Artwork
          Image.asset(
            assetPath,
            fit: BoxFit.cover,
            alignment: isDesktop ? Alignment.center : Alignment.topCenter,
          ),

          // 2. Seamless fade into background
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
                      fadeBaseColor.withOpacity(0.15),
                      fadeBaseColor.withOpacity(0.50),
                      fadeBaseColor.withOpacity(0.85),
                      fadeBaseColor,
                    ],
                    stops: const [0.0, 0.40, 0.60, 0.78, 0.90, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // 3. Readability gradient for headline text
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      (isDark ? LumeColors.background : Colors.white).withOpacity(isDark ? 0.65 : 0.85),
                      (isDark ? LumeColors.background : Colors.white).withOpacity(isDark ? 0.30 : 0.45),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 0.85],
                  ),
                ),
              ),
            ),
          ),

          // 4. Hero UI Content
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
                    maxWidth: isDesktop ? 580.0 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Play Lume Logo
                      Image.asset(
                        'assets/images/lume_logo.png',
                        height: 74,
                        fit: BoxFit.contain,
                        errorBuilder: (c, e, s) => Text(
                          'PLAY LUME',
                          style: TextStyle(
                            fontFamily: LumeTypography.headingFamily,
                            color: LumeColors.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Greeting
                      Row(
                        children: [
                          Text(
                            'Hey $nickname ',
                            style: TextStyle(
                              fontFamily: LumeTypography.bodyFamily,
                              color: isDark ? LumeColors.softLavender : LumeColors.royalPlum,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Text('👋', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Heading
                      Text(
                        'Ready for game night?',
                        style: TextStyle(
                          fontFamily: LumeTypography.headingFamily,
                          color: isDark ? LumeColors.textPrimary : LumeColors.partyTextDark,
                          fontSize: isDesktop ? 40 : 34,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Action Buttons
                      LayoutBuilder(
                        builder: (context, buttonConstraints) {
                          if (isDesktop || buttonConstraints.maxWidth >= 460) {
                            return Row(
                              children: [
                                SizedBox(
                                  width: 220,
                                  child: _buildStartTableButton(onStartTable),
                                ),
                                const SizedBox(width: 16),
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
    return LumeBouncy(
      onTap: onTap,
      child: Container(
        height: 82,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [LumeColors.electricYellow, LumeColors.partyYellow],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(0.50), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: LumeColors.yellowGlow.withOpacity(0.38),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: LumeColors.partyTextDark.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.table_restaurant_rounded, color: LumeColors.partyTextDark, size: 22),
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
                      color: LumeColors.partyTextDark,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Local or Remote play',
                    style: TextStyle(
                      color: Color(0xFF3B2A10),
                      fontWeight: FontWeight.w700,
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
    return LumeBouncy(
      onTap: onTap,
      child: Container(
        height: 82,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: LumeColors.surfaceElevated.withOpacity(0.75),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: LumeColors.borderSubtle,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: LumeColors.primaryViolet.withOpacity(0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.casino_rounded, color: LumeColors.primaryViolet, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Random Game',
                    style: TextStyle(
                      color: LumeColors.textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Surprise me!',
                    style: TextStyle(
                      color: LumeColors.textSecondary,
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
      margin: EdgeInsets.fromLTRB(horizontalMargin, 0.0, horizontalMargin, 32),
      constraints: const BoxConstraints(maxWidth: 1040),
      decoration: BoxDecoration(
        color: LumeColors.surfaceElevated,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: LumeColors.borderAccent,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.40),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth;

            double aspectRatio;
            double padding;
            double titleFontSize;
            double descFontSize;
            double textWidthFactor;
            double spaceBetween;

            if (cardWidth >= 800) {
              aspectRatio = 3.0;
              padding = 32.0;
              titleFontSize = 30.0;
              descFontSize = 14.5;
              textWidthFactor = 0.44;
              spaceBetween = 12.0;
            } else if (cardWidth >= 550) {
              aspectRatio = 2.3;
              padding = 24.0;
              titleFontSize = 24.0;
              descFontSize = 13.0;
              textWidthFactor = 0.52;
              spaceBetween = 10.0;
            } else {
              aspectRatio = 1.75;
              padding = 18.0;
              titleFontSize = 20.0;
              descFontSize = 11.5;
              textWidthFactor = 0.68;
              spaceBetween = 8.0;
            }

            return AspectRatio(
              aspectRatio: aspectRatio,
              child: Stack(
                children: [
                  // Artwork
                  Positioned.fill(
                    child: Image.asset(
                      'assets/mafia_banner.jpg',
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                      errorBuilder: (c, e, s) => const SizedBox.shrink(),
                    ),
                  ),

                  // Vignette overlay
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: const [0.0, 0.45, 0.78, 1.0],
                          colors: [
                            LumeColors.surfaceElevated.withOpacity(0.95),
                            LumeColors.surfaceElevated.withOpacity(0.85),
                            LumeColors.surfaceElevated.withOpacity(0.40),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Content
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
                                    // Featured Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: LumeColors.gold.withOpacity(0.18),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: LumeColors.gold.withOpacity(0.40),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.star_rounded, color: LumeColors.gold, size: 12),
                                          const SizedBox(width: 4),
                                          Text(
                                            'FEATURED GAME',
                                            style: TextStyle(
                                              color: LumeColors.gold,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 9,
                                              letterSpacing: 0.6,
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
                                        color: LumeColors.textPrimary,
                                        fontSize: titleFontSize,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),

                                    // Description
                                    Text(
                                      'Find the hidden mafia before they eliminate the townspeople.',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: LumeColors.textSecondary,
                                        fontSize: descFontSize,
                                        fontWeight: FontWeight.w500,
                                        height: 1.3,
                                      ),
                                    ),
                                    SizedBox(height: spaceBetween),

                                    // Metadata
                                    Text(
                                      '5–16 Players  ·  15 min  ·  Suspense',
                                      style: TextStyle(
                                        color: LumeColors.softLavender,
                                        fontSize: descFontSize - 1.0,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: spaceBetween + 2.0),

                                    // Play Now Button
                                    InkWell(
                                      onTap: onTap,
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        height: cardWidth >= 550 ? 38 : 34,
                                        padding: const EdgeInsets.symmetric(horizontal: 20),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [LumeColors.primaryViolet, LumeColors.deepViolet],
                                          ),
                                          borderRadius: BorderRadius.circular(999),
                                          boxShadow: [
                                            BoxShadow(
                                              color: LumeColors.primaryViolet.withOpacity(0.35),
                                              blurRadius: 12,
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
                                                color: Colors.white,
                                                fontWeight: FontWeight.w900,
                                                fontSize: cardWidth >= 550 ? 13 : 11,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              color: Colors.white,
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

    double heroHeight = isDesktop ? 560.0 : (width < 700 ? 580.0 : 570.0);

    final featuredGame = games.firstWhere((game) => game.id == 'mafia', orElse: () => games.first);
    final topPicks = games.where((game) => game.id != 'mafia').toList();

    return SingleChildScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Top Hero Section
          _HomeHeroSection(
            height: heroHeight,
            useMobileBg: useMobileBg,
            nickname: widget.nickname,
            onStartTable: widget.onStartTable,
            onRandomGame: widget.onRandomGame,
          ),

          // 2. Main Content Surface
          Container(
            color: LumeColors.background,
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
                            await RecentlyPlayedService().addRecentlyPlayed(featuredGame.id);
                            if (context.mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GameBriefingScreen(game: featuredGame),
                                ),
                              ).then((_) {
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
                                color: LumeColors.surface,
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(
                                  color: LumeColors.borderSubtle,
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.35),
                                    blurRadius: 30,
                                    offset: const Offset(0, 10),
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
          final gameIndex = games.indexWhere((g) => g.id == recent.gameId);
          if (gameIndex == -1) continue;
          final game = games[gameIndex];
          final relativeTime = _getRelativeTimeString(recent.lastPlayedAt);
          cards.add(_buildRecentGameCard(context, game, relativeTime));
        }

        if (cards.isEmpty) {
          return _buildRecentGamesEmptyState();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recently Played',
              style: TextStyle(
                fontFamily: LumeTypography.headingFamily,
                color: LumeColors.textPrimary,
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
      return now.day == dt.day ? 'Played today' : 'Yesterday';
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
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: LumeColors.surfaceElevated.withOpacity(0.50),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: LumeColors.borderSubtle,
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LumeColors.primaryViolet.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history_rounded, color: LumeColors.primaryViolet, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No recent games yet',
                  style: TextStyle(
                    color: LumeColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Start your first game to see it here.',
                  style: TextStyle(
                    color: LumeColors.textSecondary,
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
              foregroundColor: LumeColors.textPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              backgroundColor: LumeColors.primaryViolet.withOpacity(0.25),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: const Text('Explore', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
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
          await RecentlyPlayedService().addRecentlyPlayed(game.id);
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GameBriefingScreen(game: game),
              ),
            ).then((_) {
              RecentlyPlayedService().loadRecentGames();
            });
          }
        },
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 240,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: LumeColors.surfaceElevated,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: LumeColors.borderSubtle,
              width: 1.0,
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: Image.asset(
                    game.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      color: LumeColors.surface,
                      child: Icon(Icons.sports_esports_rounded, color: LumeColors.primaryViolet),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      game.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: LumeColors.textPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lastPlayed,
                      style: TextStyle(
                        color: LumeColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: LumeColors.primaryViolet.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.people_alt_rounded, color: LumeColors.primaryViolet, size: 10),
                          const SizedBox(width: 4),
                          Text(
                            '${game.minPlayers}-${game.maxPlayers}',
                            style: TextStyle(
                              color: LumeColors.softLavender,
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
        Text(
          'Top Picks for You',
          style: TextStyle(
            fontFamily: LumeTypography.headingFamily,
            color: LumeColors.textPrimary,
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
              children: [
                Text(
                  'See all',
                  style: TextStyle(
                    color: LumeColors.primaryViolet,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.arrow_forward_ios_rounded, color: LumeColors.primaryViolet, size: 11),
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
            Icon(Icons.search_off_rounded, color: LumeColors.textMuted, size: 44),
            const SizedBox(height: 10),
            Text(
              'No games found for this vibe.',
              style: TextStyle(
                color: LumeColors.textSecondary,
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
          return Padding(
            padding: const EdgeInsets.only(right: 16),
            child: SizedBox(
              width: 170,
              child: _buildTopPickCard(context, game),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopPickCard(BuildContext context, Game game) {
    return InkWell(
      onTap: () async {
        HapticFeedback.selectionClick();
        await RecentlyPlayedService().addRecentlyPlayed(game.id);
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GameBriefingScreen(game: game),
            ),
          ).then((_) {
            RecentlyPlayedService().loadRecentGames();
          });
        }
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: LumeColors.surfaceElevated,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _borderColorFor(game.id),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.30),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                game.imageAsset,
                fit: BoxFit.cover,
                alignment: _alignmentFor(game.id),
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.35, 0.70, 1.0],
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.55),
                      LumeColors.surfaceElevated.withOpacity(0.95),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.60),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.20),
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
                      style: TextStyle(
                        fontFamily: LumeTypography.headingFamily,
                        color: LumeColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${game.duration} · ${game.difficulty}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: LumeColors.textSecondary,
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
    'mafia' => LumeColors.primaryViolet.withOpacity(0.60),
    'guess_the_liar' => LumeColors.softLavender.withOpacity(0.40),
    'sync' => const Color(0xFF00E5FF).withOpacity(0.40),
    'undercover' => const Color(0xFF7C4DFF).withOpacity(0.40),
    'dont_get_caught' => LumeColors.danger.withOpacity(0.50),
    _ => LumeColors.borderAccent,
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

    final topPadding = isDesktop ? 36.0 : 20.0;
    final horizPadding = isDesktop ? 40.0 : 20.0;

    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: horizPadding),
        children: [
          // Header: Games Title & Remote Play quick action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Games Catalog',
                style: TextStyle(
                  fontFamily: LumeTypography.headingFamily,
                  color: LumeColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              InkWell(
                onTap: onCreateRoom,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [LumeColors.primaryViolet, LumeColors.deepViolet],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: LumeColors.primaryViolet.withOpacity(0.30),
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
                        'Host Online',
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
          const SizedBox(height: 18),

          // Search Bar
          Container(
            height: 54,
            decoration: BoxDecoration(
              color: LumeColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: LumeColors.borderSubtle,
                width: 1.2,
              ),
            ),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              style: TextStyle(
                color: LumeColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: LumeColors.primaryViolet),
                hintText: 'Search by title or description...',
                hintStyle: TextStyle(
                  color: LumeColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Quick Action Cards
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onCreateRoom,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: 80,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: LumeColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: LumeColors.borderSubtle,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: LumeColors.primaryViolet.withOpacity(0.18),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.add_rounded, color: LumeColors.primaryViolet, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Create Room',
                                style: TextStyle(
                                  color: LumeColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'With audio chat',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: LumeColors.textSecondary,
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
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: 80,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: LumeColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: LumeColors.borderSubtle,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: LumeColors.softLavender.withOpacity(0.18),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.login_rounded, color: LumeColors.softLavender, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Join Room',
                                style: TextStyle(
                                  color: LumeColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Enter 8-digit code',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: LumeColors.textSecondary,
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
          const SizedBox(height: 24),

          // Player Count Filter
          Text(
            'How many players?',
            style: TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: LumeColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 20),

          // Vibe Filter
          Text(
            'Pick a vibe',
            style: TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: LumeColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildFilterChip('All vibes', selectedVibeFilter == null, () => onVibeFilterSelected(null)),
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
          const SizedBox(height: 28),

          // Catalog Grid Header
          Text(
            'All Games (${filteredGames.length})',
            style: TextStyle(
              fontFamily: LumeTypography.headingFamily,
              color: LumeColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),

          if (filteredGames.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 50),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.search_off_rounded, color: LumeColors.textMuted, size: 50),
                  const SizedBox(height: 12),
                  Text(
                    'No games match your selected filters.',
                    style: TextStyle(
                      color: LumeColors.textSecondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LumeColors.primaryViolet,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                    onPressed: onResetFilters,
                    child: const Text('Reset Filters', style: TextStyle(fontWeight: FontWeight.w800)),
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
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 220,
                  ),
                  itemBuilder: (context, index) {
                    final game = filteredGames[index];
                    return _buildGameGridCard(context, game);
                  },
                );
              },
            ),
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? LumeColors.primaryViolet : LumeColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? Colors.transparent : LumeColors.borderSubtle,
            width: 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: LumeColors.primaryViolet.withOpacity(0.30),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : LumeColors.textSecondary,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }

  Widget _buildGameGridCard(BuildContext context, Game game) {
    return InkWell(
      onTap: () async {
        HapticFeedback.selectionClick();
        await RecentlyPlayedService().addRecentlyPlayed(game.id);
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GameBriefingScreen(game: game),
            ),
          ).then((_) {
            RecentlyPlayedService().loadRecentGames();
          });
        }
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _borderColorFor(game.id),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                game.imageAsset,
                fit: BoxFit.cover,
                alignment: _alignmentFor(game.id),
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.40, 0.72, 1.0],
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.60),
                      LumeColors.surfaceElevated.withOpacity(0.95),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.20),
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
                      style: TextStyle(
                        fontFamily: LumeTypography.headingFamily,
                        color: LumeColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${game.duration} · ${game.difficulty}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: LumeColors.textSecondary,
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
    );
  }
}

/// Fully functional, production-ready Settings tab replacing previous placeholder
class _SettingsTabContent extends StatelessWidget {
  final String nickname;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final ValueChanged<String> onUpdateNickname;
  final ValueChanged<bool> onToggleHaptics;
  final ValueChanged<bool> onToggleSound;
  final VoidCallback onSwitchUser;

  const _SettingsTabContent({
    required this.nickname,
    required this.hapticsEnabled,
    required this.soundEnabled,
    required this.onUpdateNickname,
    required this.onToggleHaptics,
    required this.onToggleSound,
    required this.onSwitchUser,
  });

  void _showEditNicknameDialog(BuildContext context) {
    final controller = TextEditingController(text: nickname);
    showDialog(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AlertDialog(
          backgroundColor: LumeColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: LumeColors.borderAccent, width: 1.2),
          ),
          title: Text(
            'Change Nickname',
            style: TextStyle(
              color: LumeColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontFamily: LumeTypography.headingFamily,
            ),
          ),
          content: TextField(
            controller: controller,
            maxLength: 16,
            style: TextStyle(color: LumeColors.textPrimary, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: 'New Nickname',
              labelStyle: TextStyle(color: LumeColors.textSecondary),
              filled: true,
              fillColor: LumeColors.surfaceElevated,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: LumeColors.borderSubtle),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: LumeColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LumeColors.primaryViolet,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  onUpdateNickname(text);
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        // Title
        Text(
          'Settings',
          style: TextStyle(
            fontFamily: LumeTypography.headingFamily,
            color: LumeColors.textPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 20),

        // Profile Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: LumeColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: LumeColors.borderSubtle, width: 1.0),
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: LumeColors.primaryViolet.withOpacity(0.18),
                  shape: BoxShape.circle,
                  border: Border.all(color: LumeColors.primaryViolet.withOpacity(0.50), width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  LumeAvatars.emojiForName(nickname),
                  style: const TextStyle(fontSize: 28),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nickname,
                      style: TextStyle(
                        fontFamily: LumeTypography.headingFamily,
                        color: LumeColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ready to play',
                      style: TextStyle(
                        color: LumeColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showEditNicknameDialog(context),
                icon: Icon(Icons.edit_rounded, color: LumeColors.primaryViolet),
                tooltip: 'Edit Nickname',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Preferences Group
        Text(
          'Preferences',
          style: TextStyle(
            fontFamily: LumeTypography.headingFamily,
            color: LumeColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: LumeColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: LumeColors.borderSubtle, width: 1.0),
          ),
          child: Column(
            children: [
              SwitchListTile(
                value: hapticsEnabled,
                onChanged: onToggleHaptics,
                activeColor: LumeColors.primaryViolet,
                title: Text(
                  'Haptic Feedback',
                  style: TextStyle(color: LumeColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: Text(
                  'Tactile clicks on tap and game events',
                  style: TextStyle(color: LumeColors.textSecondary, fontSize: 12),
                ),
              ),
              Divider(color: LumeColors.borderSubtle, height: 1),
              SwitchListTile(
                value: soundEnabled,
                onChanged: onToggleSound,
                activeColor: LumeColors.primaryViolet,
                title: Text(
                  'In-Game Audio',
                  style: TextStyle(color: LumeColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: Text(
                  'Enable sound cues and game chimes',
                  style: TextStyle(color: LumeColors.textSecondary, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Voice Comms Status Card
        Text(
          'Voice Chat Service',
          style: TextStyle(
            fontFamily: LumeTypography.headingFamily,
            color: LumeColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: LumeColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: LumeColors.borderSubtle, width: 1.0),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: LumeColors.success.withOpacity(0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.mic_rounded, color: LumeColors.success, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Agora RTC Voice Engine',
                      style: TextStyle(
                        color: LumeColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ready for low-latency party voice rooms',
                      style: TextStyle(
                        color: LumeColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: LumeColors.success.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Online',
                  style: TextStyle(
                    color: LumeColors.success,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // App Information
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: LumeColors.surfaceElevated.withOpacity(0.40),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: LumeColors.borderSubtle, width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Play Lume',
                    style: TextStyle(
                      fontFamily: LumeTypography.headingFamily,
                      color: LumeColors.textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    'v1.2 Luminous',
                    style: TextStyle(
                      fontFamily: LumeTypography.monoFamily,
                      color: LumeColors.primaryViolet,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Crafted for unforgettable social game nights, with full offline pass-and-play and live online voice rooms.',
                style: TextStyle(
                  color: LumeColors.textSecondary,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onSwitchUser,
                style: OutlinedButton.styleFrom(
                  foregroundColor: LumeColors.danger,
                  side: BorderSide(color: LumeColors.danger.withOpacity(0.40)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                icon: const Icon(Icons.logout_rounded, size: 16),
                label: const Text('Switch Nickname / Reset Profile', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
