import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/lume_typography.dart';
import '../../main.dart';
import '../../services/firebase_service.dart' hide snackbarKey;
import 'home_screen.dart';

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

  Future<void> _continueToHome() async {
    final enteredName = _nicknameController.text.trim();

    if (enteredName.isEmpty) {
      HapticFeedback.vibrate();
      snackbarKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Enter your nickname to continue.')),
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
    return LumeNicknameScreen(
      nicknameController: _nicknameController,
      introController: _introController,
      floatController: _floatController,
      exitController: _exitController,
      isLoading: _isLoading,
      onEnter: _continueToHome,
      onSkip: _skipForNow,
    );
  }
}

class LumeNicknameScreen extends StatelessWidget {
  final TextEditingController nicknameController;
  final AnimationController introController;
  final AnimationController floatController;
  final AnimationController exitController;
  final bool isLoading;
  final VoidCallback onEnter;
  final VoidCallback onSkip;

  const LumeNicknameScreen({
    super.key,
    required this.nicknameController,
    required this.introController,
    required this.floatController,
    required this.exitController,
    required this.isLoading,
    required this.onEnter,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: exitController,
        builder: (context, child) {
          final exit = Curves.easeOut.transform(exitController.value);
          return Opacity(
            opacity: 1 - (exit * 0.3),
            child: Transform.scale(scale: 1 - (exit * 0.012), child: child),
          );
        },
        child: Stack(
          children: [
            _LumeLightBackground(
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;
                    final isDesktop = width >= 900;

                    if (isDesktop) {
                      // A. Desktop Layout: Two columns (vertically centered content shell, no scrolling if h >= 720)
                      final desktopContent = Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1180),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 64),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // LEFT SIDE: Brand/Hero section
                                Expanded(
                                  flex: 48,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Natively painted Lume brand lockup (aligned left)
                                      AnimatedBuilder(
                                        animation: floatController,
                                        builder: (context, child) {
                                          final lift =
                                              (floatController.value - 0.5) * 8;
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
                                      const SizedBox(height: 56),
                                      const SizedBox(
                                        width: 440,
                                        child: Text(
                                          'Game night, made simple.',
                                          style: TextStyle(
                                            fontFamily:
                                                LumeTypography.headingFamily,
                                            color: Color(0xFF2F0C7A),
                                            fontSize: 48,
                                            fontWeight: FontWeight.w800,
                                            height: 1.05,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      const SizedBox(
                                        width: 480,
                                        child: Text(
                                          'Pick a name, enter the table, and start playing with your friends.',
                                          style: TextStyle(
                                            color: Color(0xFF7A4CC2),
                                            fontSize: 20,
                                            fontWeight: FontWeight.w500,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 36),
                                      Row(
                                        children: const [
                                          _FeaturePill(text: 'No account'),
                                          SizedBox(width: 12),
                                          _FeaturePill(text: 'Offline first'),
                                          SizedBox(width: 12),
                                          _FeaturePill(text: 'Made for groups'),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 96),
                                // RIGHT SIDE: Frosted form card
                                SizedBox(
                                  width: 470,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'Pick your nickname',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily:
                                              LumeTypography.headingFamily,
                                          color: Color(0xFF2F0C7A),
                                          fontSize: 36,
                                          fontWeight: FontWeight.w800,
                                          height: 1.1,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'This is how you’ll appear at the table.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF7A4CC2),
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                          height: 1.35,
                                        ),
                                      ),
                                      const SizedBox(height: 46),
                                      _NicknameInputCapsule(
                                        controller: nicknameController,
                                        onSubmitted: onEnter,
                                      ),
                                      const SizedBox(height: 28),
                                      _LumeYellowButton(
                                        isLoading: isLoading,
                                        onPressed: onEnter,
                                      ),
                                      const SizedBox(height: 38),
                                      _SkipDivider(onPressed: onSkip),
                                      const SizedBox(height: 34),
                                      const _NoAccountFooter(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );

                      if (height >= 720) {
                        return SizedBox.expand(child: desktopContent);
                      } else {
                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: height - 48),
                            child: desktopContent,
                          ),
                        );
                      }
                    } else {
                      // B. Mobile Layout: Centered column
                      final isShort = height < 760;
                      final spacingAfterLogo = isShort ? 32.0 : 64.0;
                      final spacingBetweenInputAndButton =
                          isShort ? 18.0 : 24.0;
                      final spacingBeforeSkip = isShort ? 36.0 : 52.0;
                      final spacingBeforeFooter = isShort ? 44.0 : 80.0;

                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 430),
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 20,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(height: isShort ? 12 : 24),
                                Center(
                                  child: AnimatedBuilder(
                                    animation: floatController,
                                    builder: (context, child) {
                                      final lift =
                                          (floatController.value - 0.5) * 8;
                                      return Transform.translate(
                                        offset: Offset(0, lift),
                                        child: child,
                                      );
                                    },
                                    child: _LumeBrandLockup(
                                      scale: isShort ? 0.82 : 1.0,
                                      compact: true,
                                    ),
                                  ),
                                ),
                                SizedBox(height: spacingAfterLogo),
                                const Text(
                                  'Pick your nickname',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: LumeTypography.headingFamily,
                                    color: Color(0xFF2F0C7A),
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                    shadows: [
                                      Shadow(
                                        color: Color(0xFFC38CFF),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'This is how you’ll appear at the table.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFF7A4CC2),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    height: 1.35,
                                    shadows: [
                                      Shadow(
                                        color: Colors.white,
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 38),
                                _NicknameInputCapsule(
                                  controller: nicknameController,
                                  onSubmitted: onEnter,
                                ),
                                SizedBox(height: spacingBetweenInputAndButton),
                                _LumeYellowButton(
                                  isLoading: isLoading,
                                  onPressed: onEnter,
                                ),
                                SizedBox(height: spacingBeforeSkip),
                                _SkipDivider(onPressed: onSkip),
                                SizedBox(height: spacingBeforeFooter),
                                const _NoAccountFooter(),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
            // Position proof marker as a fixed floating layer at the bottom center to prevent scrolling
            const Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Center(
                child: Opacity(
                  opacity: 0.35,
                  child: Text(
                    'Nickname UI v3 active',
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
    // The cropped image size is 624x550, meaning width / height aspect ratio is 1.135
    final width = (compact ? 180.0 : 230.0) * scale;
    final height = width / 1.135;

    final imageWidget = Image.asset(
      'assets/images/lume_logo.png',
      width: width,
      height: height,
      fit: BoxFit.contain,
      alignment: compact ? Alignment.center : Alignment.centerLeft,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
          Icons.diamond_rounded,
          color: Color(0xFF2F0C7A),
          size: 72,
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
  const _FeaturePill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.62), width: 1.2),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF3A167C),
          fontSize: 15,
          fontWeight: FontWeight.w600,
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
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        // 1. Light Lavender Base Gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFF8D8FF), // Top
                Color(0xFFE6B8FF), // Upper middle
                Color(0xFFC894FF), // Middle
                Color(0xFF9B63FF), // Lower middle
                Color(0xFF7632EF), // Bottom
              ],
            ),
          ),
        ),
        // 2. Full-Screen Positioned Orbs & Blooms
        // Top-left large pale orb
        Positioned(
          left: -180,
          top: -170,
          child: Container(
            width: 440,
            height: 440,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.35),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.45),
                  blurRadius: 90,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
        ),
        // Right-side orb
        Positioned(
          right: -100,
          top: screenHeight * 0.25,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF2C8FF), Color(0xFFB971FF)],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.50), // #FFFFFF80
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.31), // #FFFFFF50
                  blurRadius: 30,
                ),
              ],
            ),
          ),
        ),
        // Bottom-right huge purple orb
        Positioned(
          right: -190,
          bottom: -170,
          child: Container(
            width: 420,
            height: 420,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFC478FF), Color(0xFF7134EF)],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.44), // #FFFFFF70
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.25), // #FFFFFF40
                  blurRadius: 45,
                ),
              ],
            ),
          ),
        ),
        // Soft white bloom behind center-left
        Positioned(
          top: screenHeight * 0.35,
          left: screenWidth * 0.15 - 130,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.20),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.20),
                  blurRadius: 80,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
        ),
        // Soft purple glow behind form (on right side on desktop, center on mobile)
        Positioned(
          bottom: screenHeight * 0.20,
          right:
              screenWidth >= 900
                  ? (screenWidth * 0.25 - 210)
                  : (screenWidth / 2 - 210),
          child: Container(
            width: 420,
            height: 420,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.05),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.05),
                  blurRadius: 90,
                  spreadRadius: 30,
                ),
              ],
            ),
          ),
        ),
        // 3. Subtle Sparkles
        // Sparkle 1: left 8%, top 24%
        Positioned(
          left: screenWidth * 0.08,
          top: screenHeight * 0.24,
          child: const Opacity(
            opacity: 0.85,
            child: Icon(Icons.star_rounded, color: Colors.white, size: 14),
          ),
        ),
        // Sparkle 2: left 20%, top 16%
        Positioned(
          left: screenWidth * 0.20,
          top: screenHeight * 0.16,
          child: const Opacity(
            opacity: 0.75,
            child: Icon(Icons.star_rounded, color: Colors.white, size: 10),
          ),
        ),
        // Sparkle 3: right 12%, top 18%
        Positioned(
          right: screenWidth * 0.12,
          top: screenHeight * 0.18,
          child: const Opacity(
            opacity: 0.80,
            child: Icon(Icons.star_rounded, color: Colors.white, size: 12),
          ),
        ),
        // Sparkle 4: right 8%, top 45%
        Positioned(
          right: screenWidth * 0.08,
          top: screenHeight * 0.45,
          child: const Opacity(
            opacity: 0.90,
            child: Icon(Icons.star_rounded, color: Colors.white, size: 16),
          ),
        ),
        // Sparkle 5: left 12%, bottom 35%
        Positioned(
          left: screenWidth * 0.12,
          bottom: screenHeight * 0.35,
          child: const Opacity(
            opacity: 0.78,
            child: Icon(Icons.star_rounded, color: Colors.white, size: 11),
          ),
        ),
        // Sparkle 6: safely placed in the center horizontal gap
        Positioned(
          right: screenWidth * 0.45,
          bottom: screenHeight * 0.24,
          child: const Opacity(
            opacity: 0.65,
            child: Icon(Icons.star_rounded, color: Colors.white, size: 9),
          ),
        ),
        // Main Content Child
        child,
      ],
    );
  }
}

class _NicknameInputCapsule extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmitted;

  const _NicknameInputCapsule({
    required this.controller,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.50), // Frosted white fill (#FFFFFF80)
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withOpacity(
            0.85,
          ), // White with 85% opacity (#FFFFFFD9)
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.31), // #FFFFFF50
            blurRadius: 22,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: const Color(0xFF7B35E8).withOpacity(0.12),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.person_outline_rounded,
            color: Color(0xFF9B6BE8),
            size: 32,
          ),
          const SizedBox(width: 16),
          // Vertical divider
          Container(width: 1.5, height: 38, color: const Color(0xFFCBA8F3)),
          const SizedBox(width: 18),
          Expanded(
            child: TextField(
              controller: controller,
              textAlignVertical: TextAlignVertical.center,
              onSubmitted: (_) => onSubmitted(),
              style: const TextStyle(
                color: Color(0xFF2F0C7A),
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
              decoration: const InputDecoration(
                hintText: 'Enter your nickname',
                hintStyle: TextStyle(
                  color: Color(0xFFB08BDF),
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                fillColor: Colors.transparent,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LumeYellowButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const _LumeYellowButton({required this.isLoading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFF35A), // Left
            Color(0xFFFFD21F), // Right
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB800).withOpacity(0.40),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.30),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: isLoading ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                if (isLoading)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF1B1230),
                      ),
                    ),
                  )
                else
                  const Text(
                    'Enter the table',
                    style: TextStyle(
                      color: Color(0xFF1B1230),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                const Spacer(flex: 1),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF1B1230),
                  size: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkipDivider extends StatelessWidget {
  final VoidCallback onPressed;

  const _SkipDivider({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(height: 1, color: Colors.white.withOpacity(0.70)),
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
                    color: Colors.white.withOpacity(0.92),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    shadows: [
                      Shadow(
                        color: const Color(0xFF7B35E8).withOpacity(0.60),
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
          child: Container(height: 1, color: Colors.white.withOpacity(0.70)),
        ),
      ],
    );
  }
}

class _NoAccountFooter extends StatelessWidget {
  const _NoAccountFooter();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.verified_user_outlined,
          color: Colors.white.withOpacity(0.90),
          size: 24,
          shadows: [
            Shadow(
              color: const Color(0xFF7B35E8).withOpacity(0.50),
              blurRadius: 8,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Text(
          'No account needed.',
          style: TextStyle(
            color: Colors.white.withOpacity(0.90),
            fontSize: 18,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(
                color: const Color(0xFF7B35E8).withOpacity(0.50),
                blurRadius: 8,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        ),
      ],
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

      // Highlight lines
      final strokePaint =
          Paint()
            ..color = Colors.white.withOpacity(0.26)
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

class LumeAssets {
  static const crystal = 'assets/images/lume_crystal.png';
}
