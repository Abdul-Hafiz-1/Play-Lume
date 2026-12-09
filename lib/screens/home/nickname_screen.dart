import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../../main.dart';
import '../../services/firebase_service.dart' hide snackbarKey;
import 'home_screen.dart';

enum NicknameThemeMode {
  daylightParty,
  midnightArcade,
}

class NicknameScreen extends StatefulWidget {
  const NicknameScreen({super.key});

  @override
  State<NicknameScreen> createState() => _NicknameScreenState();
}

class _NicknameScreenState extends State<NicknameScreen>
    with TickerProviderStateMixin {
  final TextEditingController _nicknameController = TextEditingController();
  late final AnimationController _introController;
  late final AnimationController _floatController;
  late final AnimationController _exitController;
  final math.Random _random = math.Random();
  bool _isLoading = false;
  NicknameThemeMode _themeMode = NicknameThemeMode.daylightParty;
  double _diceTurns = 0.0;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _introController.dispose();
    _floatController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    HapticFeedback.selectionClick();
    setState(() {
      _themeMode = _themeMode == NicknameThemeMode.daylightParty
          ? NicknameThemeMode.midnightArcade
          : NicknameThemeMode.daylightParty;
    });
  }

  void _rollDiceNickname() {
    HapticFeedback.selectionClick();
    setState(() {
      _diceTurns += 1.0;
    });
    final nickname = _generateRandomNickname();
    _nicknameController
      ..text = nickname
      ..selection = TextSelection.collapsed(offset: nickname.length);
  }

  Future<void> _continueToHome() async {
    final enteredName = _nicknameController.text.trim();

    if (enteredName.isEmpty) {
      HapticFeedback.vibrate();
      snackbarKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text('Enter your nickname or tap 🎲 to roll one!'),
          backgroundColor: Color(0xFF2F0C7A),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();
    await _exitController.forward();
    await firebaseService.loginOrSetNickname(enteredName);

    if (!mounted) return;

    if (firebaseService.isLoggedIn) {
      Navigator.of(context).pushReplacement(_homeRoute(enteredName));
    } else {
      await _exitController.reverse();
      if (!mounted) return;
      setState(() => _isLoading = false);
      snackbarKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text('Could not save your name. Check your connection.'),
          backgroundColor: LumeColors.danger,
        ),
      );
    }
  }

  Future<void> _skipForNow() async {
    if (_isLoading) return;

    final nickname = _generateRandomNickname();
    _nicknameController
      ..text = nickname
      ..selection = TextSelection.collapsed(offset: nickname.length);

    HapticFeedback.selectionClick();
    await _continueToHome();
  }

  String _generateRandomNickname() {
    const fruits = [
      'Mango',
      'Peach',
      'Kiwi',
      'Berry',
      'Papaya',
      'Cherry',
      'Melon',
      'Fig',
    ];
    const planets = [
      'Mars',
      'Venus',
      'Jupiter',
      'Saturn',
      'Neptune',
      'Pluto',
      'Luna',
      'Nova',
    ];
    const names = ['Ava', 'Riley', 'Milo', 'Zara', 'Leo', 'Nia', 'Kai', 'Ivy'];
    const vibes = [
      'Cosmic',
      'Sunny',
      'Lucky',
      'Party',
      'Golden',
      'Sneaky',
      'Happy',
      'Magic',
    ];

    final pattern = _random.nextInt(5);
    final suffix = _random.nextBool() ? '${_random.nextInt(90) + 10}' : '';

    switch (pattern) {
      case 0:
        return '${vibes[_random.nextInt(vibes.length)]}${fruits[_random.nextInt(fruits.length)]}$suffix';
      case 1:
        return '${planets[_random.nextInt(planets.length)]}${names[_random.nextInt(names.length)]}$suffix';
      case 2:
        return '${names[_random.nextInt(names.length)]}${fruits[_random.nextInt(fruits.length)]}$suffix';
      case 3:
        return '${vibes[_random.nextInt(vibes.length)]}${planets[_random.nextInt(planets.length)]}$suffix';
      default:
        return '${fruits[_random.nextInt(fruits.length)]}${planets[_random.nextInt(planets.length)]}$suffix';
    }
  }

  PageRouteBuilder<void> _homeRoute(String nickname) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder:
          (context, animation, secondaryAnimation) =>
              HomeScreen(nickname: nickname),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - curved.value)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _exitController,
        builder: (context, child) {
          final exit = Curves.easeOut.transform(_exitController.value);
          return Opacity(
            opacity: 1 - (exit * 0.3),
            child: Transform.scale(scale: 1 - (exit * 0.012), child: child),
          );
        },
        child: Stack(
          children: [
            // Responsive background based on active theme mode
            Positioned.fill(
              child: _LumePartyBackground(
                themeMode: _themeMode,
              ),
            ),

            // Top Header: Theme Mode Switcher
            Positioned(
              top: 16,
              right: 20,
              child: SafeArea(
                child: _ThemeTogglePill(
                  themeMode: _themeMode,
                  onToggle: _toggleTheme,
                ),
              ),
            ),

            // Main Content Area
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = constraints.maxHeight;
                  final isDesktop = width >= 900;
                  final isShort = height < 760;

                  if (isDesktop) {
                    return _buildDesktopLayout(context, isShort);
                  } else {
                    return _buildMobileLayout(context, isShort);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, bool isShort) {
    final isDark = _themeMode == NicknameThemeMode.midnightArcade;
    final primaryTextColor =
        isDark ? LumeColors.textPrimary : const Color(0xFF2F0C7A);
    final secondaryTextColor =
        isDark ? LumeColors.softLavender : const Color(0xFF7A4CC2);

    final desktopContent = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 64),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // LEFT: Brand & Party Vibe Intro
              Expanded(
                flex: 48,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _floatController,
                      builder: (context, child) {
                        final lift = (_floatController.value - 0.5) * 8;
                        return Transform.translate(
                          offset: Offset(0, lift),
                          child: child,
                        );
                      },
                      child: const _LumeBrandLockup(
                        scale: 1.0,
                        compact: false,
                      ),
                    ),
                    const SizedBox(height: 48),
                    Text(
                      'Game night,\nmade simple.',
                      style: TextStyle(
                        fontFamily: LumeTypography.headingFamily,
                        color: primaryTextColor,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                        letterSpacing: -1.0,
                        shadows: isDark
                            ? [
                                const Shadow(
                                  color: Color(0x669B78FF),
                                  blurRadius: 16,
                                  offset: Offset(0, 4),
                                ),
                              ]
                            : [
                                const Shadow(
                                  color: Color(0x33C38CFF),
                                  blurRadius: 12,
                                  offset: Offset(0, 3),
                                ),
                              ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Pick a name, enter the table, and start playing word & social games with friends.',
                      style: TextStyle(
                        fontFamily: LumeTypography.bodyFamily,
                        color: secondaryTextColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 36),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        _FeaturePill(
                          text: 'No account needed',
                          isDark: isDark,
                        ),
                        _FeaturePill(
                          text: '100% Offline first',
                          isDark: isDark,
                        ),
                        _FeaturePill(
                          text: 'Made for groups',
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 80),
              // RIGHT: Frosted Form Card
              SizedBox(
                width: 460,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 40,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0x331E1238)
                        : Colors.white.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: isDark
                          ? const Color(0x4D9B78FF)
                          : Colors.white.withValues(alpha: 0.75),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? const Color(0x40000000)
                            : const Color(0x227B35E8),
                        blurRadius: 36,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: _buildFormCard(isDesktop: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: desktopContent,
    );
  }

  Widget _buildMobileLayout(BuildContext context, bool isShort) {
    final spacingAfterLogo = isShort ? 24.0 : 44.0;
    final spacingBetweenInputAndButton = isShort ? 16.0 : 22.0;
    final spacingBeforeSkip = isShort ? 24.0 : 36.0;
    final spacingBeforeFooter = isShort ? 28.0 : 44.0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: isShort ? 8 : 16),
              Center(
                child: AnimatedBuilder(
                  animation: _floatController,
                  builder: (context, child) {
                    final lift = (_floatController.value - 0.5) * 8;
                    return Transform.translate(
                      offset: Offset(0, lift),
                      child: child,
                    );
                  },
                  child: _LumeBrandLockup(
                    scale: isShort ? 0.85 : 1.0,
                    compact: true,
                  ),
                ),
              ),
              SizedBox(height: spacingAfterLogo),
              _buildFormCard(isDesktop: false),
              SizedBox(height: spacingBetweenInputAndButton),
              _LumeYellowButton(
                isLoading: _isLoading,
                onPressed: _continueToHome,
              ),
              SizedBox(height: spacingBeforeSkip),
              _SkipDivider(
                isDark: _themeMode == NicknameThemeMode.midnightArcade,
                onPressed: _skipForNow,
              ),
              SizedBox(height: spacingBeforeFooter),
              _NoAccountFooter(
                isDark: _themeMode == NicknameThemeMode.midnightArcade,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard({required bool isDesktop}) {
    final isDark = _themeMode == NicknameThemeMode.midnightArcade;
    final primaryTextColor =
        isDark ? LumeColors.textPrimary : const Color(0xFF2F0C7A);
    final secondaryTextColor =
        isDark ? LumeColors.softLavender : const Color(0xFF7A4CC2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Pick your nickname',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: LumeTypography.headingFamily,
            color: primaryTextColor,
            fontSize: isDesktop ? 34 : 30,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            shadows: isDark
                ? [
                    const Shadow(
                      color: Color(0x669B78FF),
                      blurRadius: 12,
                      offset: Offset(0, 2),
                    ),
                  ]
                : [
                    const Shadow(
                      color: Color(0x33C38CFF),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'This is how you’ll appear at the table.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: LumeTypography.bodyFamily,
            color: secondaryTextColor,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 32),
        _NicknameInputCapsule(
          controller: _nicknameController,
          isDark: isDark,
          diceTurns: _diceTurns,
          onDiceTap: _rollDiceNickname,
          onSubmitted: _continueToHome,
        ),
        if (isDesktop) ...[
          const SizedBox(height: 24),
          _LumeYellowButton(
            isLoading: _isLoading,
            onPressed: _continueToHome,
          ),
          const SizedBox(height: 28),
          _SkipDivider(
            isDark: isDark,
            onPressed: _skipForNow,
          ),
          const SizedBox(height: 24),
          _NoAccountFooter(isDark: isDark),
        ],
      ],
    );
  }
}

class _ThemeTogglePill extends StatelessWidget {
  final NicknameThemeMode themeMode;
  final VoidCallback onToggle;

  const _ThemeTogglePill({
    required this.themeMode,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = themeMode == NicknameThemeMode.midnightArcade;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0x339B78FF)
                : Colors.white.withValues(alpha: 0.40),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isDark
                  ? const Color(0x669B78FF)
                  : Colors.white.withValues(alpha: 0.80),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? const Color(0x339B78FF)
                    : Colors.white.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isDark ? '🌙 Midnight Arcade' : '☀️ Party Daylight',
                style: TextStyle(
                  fontFamily: LumeTypography.bodyFamily,
                  color: isDark ? Colors.white : const Color(0xFF2F0C7A),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LumeBrandLockup extends StatelessWidget {
  final double scale;
  final bool compact;

  const _LumeBrandLockup({required this.scale, required this.compact});

  @override
  Widget build(BuildContext context) {
    final width = (compact ? 190.0 : 240.0) * scale;
    final height = width / 1.135;

    final imageWidget = Image.asset(
      'assets/images/lume_logo.png',
      width: width,
      height: height,
      fit: BoxFit.contain,
      alignment: compact ? Alignment.center : Alignment.centerLeft,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: CrystalPainter(),
          ),
        );
      },
    );

    if (compact) {
      return Center(child: imageWidget);
    } else {
      return imageWidget;
    }
  }
}

class _FeaturePill extends StatelessWidget {
  final String text;
  final bool isDark;

  const _FeaturePill({
    required this.text,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0x2E9B78FF)
            : Colors.white.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDark
              ? const Color(0x4D9B78FF)
              : Colors.white.withValues(alpha: 0.70),
          width: 1.2,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: LumeTypography.bodyFamily,
          color: isDark ? LumeColors.textPrimary : const Color(0xFF3A167C),
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _LumePartyBackground extends StatelessWidget {
  final NicknameThemeMode themeMode;

  const _LumePartyBackground({required this.themeMode});

  @override
  Widget build(BuildContext context) {
    final isDark = themeMode == NicknameThemeMode.midnightArcade;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        // 1. Base Gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? const [
                      Color(0xFF0F0728),
                      Color(0xFF160B35),
                      Color(0xFF1D0E44),
                      Color(0xFF110729),
                    ]
                  : const [
                      Color(0xFFF8D8FF), // Top
                      Color(0xFFE6B8FF), // Upper middle
                      Color(0xFFC894FF), // Middle
                      Color(0xFF9B63FF), // Lower middle
                      Color(0xFF7632EF), // Bottom
                    ],
            ),
          ),
        ),

        // 2. Large ambient glowing orbs
        // Top-left large orb
        Positioned(
          left: -180,
          top: -170,
          child: Container(
            width: 440,
            height: 440,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? const Color(0xFF6B42E8).withValues(alpha: 0.28)
                  : Colors.white.withValues(alpha: 0.38),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? const Color(0xFF9B78FF).withValues(alpha: 0.25)
                      : Colors.white.withValues(alpha: 0.45),
                  blurRadius: 90,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
        ),

        // Right side vibrant orb
        Positioned(
          right: -100,
          top: screenHeight * 0.25,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [Color(0xFF6B42E8), Color(0xFF38148C)]
                    : const [Color(0xFFF2C8FF), Color(0xFFB971FF)],
              ),
              border: Border.all(
                color: isDark
                    ? const Color(0x669B78FF)
                    : Colors.white.withValues(alpha: 0.50),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? const Color(0x446B42E8)
                      : Colors.white.withValues(alpha: 0.32),
                  blurRadius: 32,
                ),
              ],
            ),
          ),
        ),

        // Bottom-right huge orb
        Positioned(
          right: -190,
          bottom: -170,
          child: Container(
            width: 420,
            height: 420,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [Color(0xFF4A1E9E), Color(0xFF1F0B4A)]
                    : const [Color(0xFFC478FF), Color(0xFF7134EF)],
              ),
              border: Border.all(
                color: isDark
                    ? const Color(0x4D9B78FF)
                    : Colors.white.withValues(alpha: 0.45),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? const Color(0x334A1E9E)
                      : Colors.white.withValues(alpha: 0.25),
                  blurRadius: 45,
                ),
              ],
            ),
          ),
        ),

        // 3. Twinkle Stars
        Positioned(
          left: screenWidth * 0.08,
          top: screenHeight * 0.22,
          child: Opacity(
            opacity: 0.85,
            child: Icon(
              Icons.star_rounded,
              color: isDark ? const Color(0xFFFFE66D) : Colors.white,
              size: 14,
            ),
          ),
        ),
        Positioned(
          left: screenWidth * 0.22,
          top: screenHeight * 0.14,
          child: Opacity(
            opacity: 0.75,
            child: Icon(
              Icons.star_rounded,
              color: isDark ? const Color(0xFF9B78FF) : Colors.white,
              size: 11,
            ),
          ),
        ),
        Positioned(
          right: screenWidth * 0.12,
          top: screenHeight * 0.18,
          child: Opacity(
            opacity: 0.80,
            child: Icon(
              Icons.star_rounded,
              color: isDark ? const Color(0xFF48B8FF) : Colors.white,
              size: 13,
            ),
          ),
        ),
        Positioned(
          right: screenWidth * 0.08,
          top: screenHeight * 0.45,
          child: Opacity(
            opacity: 0.90,
            child: Icon(
              Icons.star_rounded,
              color: isDark ? const Color(0xFFFFE66D) : Colors.white,
              size: 16,
            ),
          ),
        ),
        Positioned(
          left: screenWidth * 0.12,
          bottom: screenHeight * 0.32,
          child: Opacity(
            opacity: 0.78,
            child: Icon(
              Icons.star_rounded,
              color: isDark ? const Color(0xFF9B78FF) : Colors.white,
              size: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _NicknameInputCapsule extends StatelessWidget {
  final TextEditingController controller;
  final bool isDark;
  final double diceTurns;
  final VoidCallback onDiceTap;
  final VoidCallback onSubmitted;

  const _NicknameInputCapsule({
    required this.controller,
    required this.isDark,
    required this.diceTurns,
    required this.onDiceTap,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0x33170B30)
            : Colors.white.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDark
              ? const Color(0x669B78FF)
              : Colors.white.withValues(alpha: 0.85),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? const Color(0x40000000)
                : Colors.white.withValues(alpha: 0.32),
            blurRadius: 22,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: isDark
                ? const Color(0x339B78FF)
                : const Color(0xFF7B35E8).withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.person_outline_rounded,
            color: isDark ? LumeColors.primaryViolet : const Color(0xFF9B6BE8),
            size: 30,
          ),
          const SizedBox(width: 14),
          Container(
            width: 1.5,
            height: 36,
            color: isDark ? const Color(0x4D9B78FF) : const Color(0xFFCBA8F3),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: controller,
              textAlignVertical: TextAlignVertical.center,
              onSubmitted: (_) => onSubmitted(),
              style: TextStyle(
                fontFamily: LumeTypography.bodyFamily,
                color: isDark ? LumeColors.textPrimary : const Color(0xFF2F0C7A),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your nickname',
                hintStyle: TextStyle(
                  fontFamily: LumeTypography.bodyFamily,
                  color: isDark
                      ? LumeColors.textMuted
                      : const Color(0xFFB08BDF),
                  fontSize: 19,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          // Interactive Dice Shuffle Button
          Semantics(
            button: true,
            label: 'Roll random nickname',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onDiceTap,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: AnimatedRotation(
                    turns: diceTurns,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0x449B78FF)
                            : Colors.white.withValues(alpha: 0.60),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? const Color(0x809B78FF)
                              : Colors.white,
                          width: 1.2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '🎲',
                        style: TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LumeYellowButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const _LumeYellowButton({
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<_LumeYellowButton> createState() => _LumeYellowButtonState();
}

class _LumeYellowButtonState extends State<_LumeYellowButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: Container(
        height: 78,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFFF35A), // Left electric yellow
              Color(0xFFFFD21F), // Right warm gold
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFB800).withValues(alpha: 0.45),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onHighlightChanged: (val) => setState(() => _isPressed = val),
            onTap: widget.isLoading ? null : widget.onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isLoading)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.0,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF1B1230),
                        ),
                      ),
                    )
                  else
                    const Flexible(
                      child: Text(
                        'Enter the table',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: LumeTypography.headingFamily,
                          color: Color(0xFF1B1230),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF1B1230),
                    size: 28,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SkipDivider extends StatelessWidget {
  final bool isDark;
  final VoidCallback onPressed;

  const _SkipDivider({
    required this.isDark,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: isDark
                ? const Color(0x339B78FF)
                : Colors.white.withValues(alpha: 0.70),
          ),
        ),
        Semantics(
          button: true,
          label: 'Skip for now and use a random nickname',
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                child: Text(
                  'Skip for now',
                  style: TextStyle(
                    fontFamily: LumeTypography.bodyFamily,
                    color: isDark
                        ? LumeColors.softLavender
                        : Colors.white.withValues(alpha: 0.94),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    shadows: [
                      Shadow(
                        color: const Color(0xFF7B35E8).withValues(alpha: 0.60),
                        blurRadius: 10,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: isDark
                ? const Color(0x339B78FF)
                : Colors.white.withValues(alpha: 0.70),
          ),
        ),
      ],
    );
  }
}

class _NoAccountFooter extends StatelessWidget {
  final bool isDark;

  const _NoAccountFooter({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark
        ? LumeColors.textMuted
        : Colors.white.withValues(alpha: 0.92);

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: textColor,
            size: 20,
            shadows: isDark
                ? null
                : [
                    Shadow(
                      color: const Color(0xFF7B35E8).withValues(alpha: 0.50),
                      blurRadius: 8,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          Text(
            'No account needed · Play instantly',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: LumeTypography.bodyFamily,
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              shadows: isDark
                  ? null
                  : [
                      Shadow(
                        color: const Color(0xFF7B35E8).withValues(alpha: 0.50),
                        blurRadius: 8,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
          ),
        ],
      ),
    );
  }
}

class CrystalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    final pTop = Offset(cx, 0);
    final pBottom = Offset(cx, h);
    final pLeft = Offset(w * 0.12, cy);
    final pRight = Offset(w * 0.88, cy);
    final pCenter = Offset(cx, cy * 0.94);
    final pFL = Offset(w * 0.36, cy * 1.05);
    final pFR = Offset(w * 0.64, cy * 1.05);

    void drawFace(List<Offset> points, List<Color> colors) {
      final path = Path()..moveTo(points[0].dx, points[0].dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      path.close();

      final paint =
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ).createShader(path.getBounds())
            ..style = PaintingStyle.fill;

      canvas.drawPath(path, paint);

      final strokePaint =
          Paint()
            ..color = Colors.white.withValues(alpha: 0.26)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8;
      canvas.drawPath(path, strokePaint);
    }

    // Top faces
    drawFace(
      [pTop, pFL, pCenter],
      [const Color(0xFFE2B4FF), const Color(0xFFB16BFF)],
    );
    drawFace(
      [pTop, pFR, pCenter],
      [const Color(0xFFFFC0F5), const Color(0xFFC75DFF)],
    );
    drawFace(
      [pTop, pLeft, pFL],
      [const Color(0xFF905AFF), const Color(0xFF6232D1)],
    );
    drawFace(
      [pTop, pRight, pFR],
      [const Color(0xFFFF85FF), const Color(0xFFBB32D1)],
    );

    // Bottom faces
    drawFace(
      [pBottom, pFL, pCenter],
      [const Color(0xFF7E3FF2), const Color(0xFF995CFF)],
    );
    drawFace(
      [pBottom, pFR, pCenter],
      [const Color(0xFF5E1AD1), const Color(0xFF863EFF)],
    );
    drawFace(
      [pBottom, pLeft, pFL],
      [const Color(0xFF511AB1), const Color(0xFF6F35D1)],
    );
    drawFace(
      [pBottom, pRight, pFR],
      [const Color(0xFF3B0B8C), const Color(0xFF5616A3)],
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
