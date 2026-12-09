import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/lume_avatars.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../../widgets/animations/lume_bouncy.dart';

class SpyScreen extends StatefulWidget {
  final List<String> players;
  const SpyScreen({super.key, required this.players});

  @override
  State<SpyScreen> createState() => _SpyScreenState();
}

class _SpyScreenState extends State<SpyScreen> with SingleTickerProviderStateMixin {
  String _gamePhase = 'reveal'; // 'reveal', 'gameplay', 'vote', 'result'
  int _currentPlayerIndex = 0;
  bool _isRoleRevealed = false;

  late String _spy;
  late String _location;
  String? _votedPlayer;

  Timer? _timer;
  int _timeLeft = 480;
  bool _isTimerPaused = false;

  final List<String> _locations = [
    "Restaurant", "Hospital", "Space Station", "School", "Beach", "Airplane",
    "Submarine", "Movie Studio", "Police Station", "Cruise Ship", "Museum", "Zoo",
    "Military Base", "Library", "Bank Vault", "Casino", "Embassy", "Subway Station",
    "Amusement Park", "Hotel Lobby", "Airport Hangar", "Skyscraper Roof", "Underground Lab",
    "Ski Resort", "Train Station", "Opera House", "Art Gallery", "Fire Station",
    "Construction Site", "Shopping Mall", "Harbor", "Desert Oasis", "Rainforest",
    "Volcano Observatory", "Nuclear Power Plant", "Football Stadium", "Concert Hall",
    "Recording Studio", "Data Center", "Prison", "Courthouse", "Farm", "Vineyard",
    "Lighthouse", "Aquarium", "Ice Rink", "Nightclub", "Bowling Alley", "Hardware Store",
    "Flower Shop", "Bakery", "Gym", "Gas Station", "Post Office", "Cemetery",
    "Castle", "Temple", "Monastery", "Treehouse", "Penthouse", "Basement",
    "Attic", "Garage", "Workshop", "Secret Tunnel", "Sewer", "Junkyard",
    "Car Wash", "Dentist Office", "Pharmacy", "Cyber Cafe", "Tattoo Parlor",
    "Bus Depot", "Ferry Terminal", "Clock Tower", "Windmill", "Oil Rig",
    "Safari Park", "National Park", "Golf Course", "Tennis Court", "University",
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initializeGame() {
    final random = Random();
    List<String> shuffledList = List.from(widget.players)..shuffle(random);
    _spy = shuffledList.first;
    _location = _locations[random.nextInt(_locations.length)];
    _gamePhase = 'reveal';
    _timeLeft = 480;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && !_isTimerPaused) {
        setState(() {
          if (_timeLeft > 0) {
            _timeLeft--;
            if (_timeLeft <= 10) {
              HapticFeedback.selectionClick();
            }
          } else {
            _timer?.cancel();
            _gamePhase = 'vote';
          }
        });
      }
    });
  }

  void _toggleTimer() {
    HapticFeedback.selectionClick();
    setState(() {
      _isTimerPaused = !_isTimerPaused;
    });
  }

  void _addTimerSeconds(int seconds) {
    HapticFeedback.selectionClick();
    setState(() {
      _timeLeft += seconds;
    });
  }

  void _showLocationsDossier() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _LocationsDossierSheet(locations: _locations),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_gamePhase == 'reveal') {
      return _buildRevealPhase();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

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
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: _buildCurrentPhase(isDark),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentPhase(bool isDark) {
    switch (_gamePhase) {
      case 'gameplay':
        return _buildGameplayPhase(isDark);
      case 'vote':
        return _buildVotePhase(isDark);
      case 'result':
        return _buildResultPhase(isDark);
      default:
        return const Center(child: CircularProgressIndicator(color: LumeColors.hotPink));
    }
  }

  Widget _buildRevealPhase() {
    final currentPlayer = widget.players[_currentPlayerIndex];
    final isSpy = currentPlayer == _spy;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!_isRoleRevealed) {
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Handover Emblem
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF2E93), Color(0xFFFF85FF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF2E93).withOpacity(0.35),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.phonelink_lock_rounded,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        "SECRET DOSSIER HANDOVER",
                        style: TextStyle(
                          color: isDark ? LumeColors.partyYellow : const Color(0xFF76539B),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                          fontFamily: LumeTypography.headingFamily,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Pass device to",
                        style: TextStyle(
                          color: isDark ? Colors.white70 : const Color(0xFF5A387E),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currentPlayer,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF240A42),
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          fontFamily: LumeTypography.headingFamily,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isDark ? Colors.white12 : const Color(0x33FF2E93),
                          ),
                        ),
                        child: Text(
                          "Player ${_currentPlayerIndex + 1} of ${widget.players.length}",
                          style: TextStyle(
                            color: isDark ? LumeColors.textSecondary : const Color(0xFF76539B),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      LumeBouncy(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          setState(() => _isRoleRevealed = true);
                        },
                        child: Container(
                          height: 60,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFF35A), Color(0xFFFFD21F)],
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x40FFD21F),
                                blurRadius: 18,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.lock_open_rounded, color: Color(0xFF240A42), size: 22),
                              SizedBox(width: 10),
                              Text(
                                "I AM READY • REVEAL DOSSIER",
                                style: TextStyle(
                                  color: Color(0xFF240A42),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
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
      );
    }

    // Role is Revealed: SHOW THE WORLD-CLASS DOSSIER CARD!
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "$currentPlayer, your classified dossier:",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? LumeColors.softLavender : const Color(0xFF76539B),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // THE CLASSIFIED CARD (Hero Location or Spy Identity)
                    _buildDossierCard(isSpy: isSpy, isDark: isDark),

                    const SizedBox(height: 20),
                    Text(
                      "Memorize your role, then tap Hide to pass the phone.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? LumeColors.textMuted : const Color(0xFF8C6FA8),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Finish Peek / Next Player Button
                    LumeBouncy(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        setState(() {
                          _isRoleRevealed = false;
                          if (_currentPlayerIndex < widget.players.length - 1) {
                            _currentPlayerIndex++;
                          } else {
                            _gamePhase = 'gameplay';
                            _startTimer();
                          }
                        });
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.visibility_off_rounded, color: Color(0xFF240A42), size: 22),
                            const SizedBox(width: 10),
                            Text(
                              _currentPlayerIndex < widget.players.length - 1
                                  ? "HIDE & PASS TO NEXT PLAYER"
                                  : "ALL PLAYERS READY • START MISSION",
                              style: const TextStyle(
                                color: Color(0xFF240A42),
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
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
    );
  }

  Widget _buildDossierCard({required bool isSpy, required bool isDark}) {
    if (isSpy) {
      // SPY CLASSIFIED DOSSIER CARD
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: const Color(0xFF1F0814),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFFFF2E63), width: 2.0),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF2E63).withOpacity(0.35),
              blurRadius: 32,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top Secret Stamp
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF2E63).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFF2E63), width: 1.5),
              ),
              child: const Text(
                "TOP SECRET • CLASSIFIED",
                style: TextStyle(
                  color: Color(0xFFFF2E63),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.0,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Spy Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF2E63).withOpacity(0.15),
                border: Border.all(color: const Color(0xFFFF2E63), width: 2),
              ),
              child: const Center(
                child: Icon(Icons.person_off_rounded, color: Color(0xFFFF2E63), size: 44),
              ),
            ),
            const SizedBox(height: 20),

            // Hero Title: YOU ARE THE SPY
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                "YOU ARE THE SPY",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFFF2E63),
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  fontFamily: LumeTypography.headingFamily,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Redacted Location Box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.help_outline_rounded, color: Color(0xFFFFB800), size: 18),
                  SizedBox(width: 8),
                  Text(
                    "LOCATION: UNKNOWN",
                    style: TextStyle(
                      color: Color(0xFFFFB800),
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tactical Advice
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                "Blend in with the group. Listen closely to everyone's questions and answers to deduce where you are without revealing your identity!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      // INNOCENT AGENT DOSSIER CARD (HERO IS THE LOCATION!)
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF180A2E) : Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: const Color(0xFF00E5FF).withOpacity(0.8),
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E5FF).withOpacity(0.25),
              blurRadius: 32,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Eyebrow
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF00E5FF).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
              ),
              child: const Text(
                "SECRET LOCATION CONFIRMED",
                style: TextStyle(
                  color: Color(0xFF00B4D8),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.0,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Location Pin Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00E5FF).withOpacity(0.12),
                border: Border.all(color: const Color(0xFF00E5FF), width: 2),
              ),
              child: const Center(
                child: Icon(Icons.location_on_rounded, color: Color(0xFF00B4D8), size: 44),
              ),
            ),
            const SizedBox(height: 20),

            // THE HERO: THE SECRET LOCATION IN MASSIVE TEXT!
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _location.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF240A42),
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  fontFamily: LumeTypography.headingFamily,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Agent Status Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF10B981), width: 1.2),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shield_rounded, color: Color(0xFF10B981), size: 18),
                  SizedBox(width: 8),
                  Text(
                    "INNOCENT AGENT",
                    style: TextStyle(
                      color: Color(0xFF10B981),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tactical Advice
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                "You are at the $_location. Do NOT say this location directly! Ask clever questions to find out who is faking knowledge.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white70 : const Color(0xFF5A387E),
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildGameplayPhase(bool isDark) {
    final minutes = _timeLeft ~/ 60;
    final seconds = (_timeLeft % 60).toString().padLeft(2, '0');
    final isUrgent = _timeLeft <= 60;
    final isCritical = _timeLeft <= 10;

    return Column(
      children: [
        _buildHeader("INTERROGATION PHASE", "QUESTION & DISCUSS", isDark),
        const SizedBox(height: 16),

        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Timer Pod
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1D0B38) : Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: isCritical
                          ? const Color(0xFFFF2E63)
                          : (isUrgent ? const Color(0xFFFFB800) : const Color(0x33FF2E93)),
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isCritical
                            ? const Color(0xFFFF2E63).withOpacity(0.3)
                            : (isUrgent ? const Color(0xFFFFB800).withOpacity(0.2) : const Color(0x1A240A42)),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        "$minutes:$seconds",
                        style: TextStyle(
                          fontSize: 68,
                          fontWeight: FontWeight.w900,
                          fontFamily: LumeTypography.headingFamily,
                          color: isCritical
                              ? const Color(0xFFFF2E63)
                              : (isUrgent ? const Color(0xFFFFB800) : (isDark ? Colors.white : const Color(0xFF240A42))),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isTimerPaused ? "MISSION TIMER PAUSED" : "MISSION TIME REMAINING",
                        style: TextStyle(
                          color: isDark ? LumeColors.textMuted : const Color(0xFF76539B),
                          letterSpacing: 2.0,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Quick Timer Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          LumeBouncy(
                            onTap: _toggleTimer,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withOpacity(0.08) : const Color(0xFFF0E5FF),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _isTimerPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                                    size: 18,
                                    color: isDark ? Colors.white : const Color(0xFF240A42),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _isTimerPaused ? "Resume" : "Pause",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: isDark ? Colors.white : const Color(0xFF240A42),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          LumeBouncy(
                            onTap: () => _addTimerSeconds(60),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withOpacity(0.08) : const Color(0xFFF0E5FF),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.add_rounded,
                                    size: 18,
                                    color: isDark ? Colors.white : const Color(0xFF240A42),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "+1 Min",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: isDark ? Colors.white : const Color(0xFF240A42),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Interactive Locations Dossier Button
                LumeBouncy(
                  onTap: _showLocationsDossier,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF281048) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? Colors.white12 : const Color(0x33FF2E93),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00E5FF).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.map_rounded, color: Color(0xFF00B4D8), size: 20),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "LOCATIONS DOSSIER",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                    color: isDark ? Colors.white : const Color(0xFF240A42),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Inspect all ${_locations.length} secret locations",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? LumeColors.textMuted : const Color(0xFF76539B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: isDark ? Colors.white54 : const Color(0xFF76539B),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        // Primary Action
        LumeBouncy(
          onTap: () {
            _timer?.cancel();
            setState(() => _gamePhase = 'vote');
          },
          child: Container(
            height: 60,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF35A), Color(0xFFFFD21F)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40FFD21F),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.how_to_vote_rounded, color: Color(0xFF240A42), size: 22),
                SizedBox(width: 10),
                Text(
                  "CALL TRIBUNAL • EXPOSE THE SPY",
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
    );
  }

  Widget _buildVotePhase(bool isDark) {
    return Column(
      children: [
        _buildHeader("WHO IS THE SPY?", "CAST YOUR NOMINATION", isDark),
        const SizedBox(height: 16),
        Text(
          "Select the suspect the majority believes is the Spy:",
          style: TextStyle(
            color: isDark ? LumeColors.softLavender : const Color(0xFF76539B),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),

        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 500 ? 3 : 2;
              return GridView.builder(
                physics: const BouncingScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                ),
                itemCount: widget.players.length,
                itemBuilder: (context, index) {
                  final player = widget.players[index];
                  final emoji = LumeAvatars.emojiForIndex(index);

                  return LumeBouncy(
                    onTap: () {
                      HapticFeedback.heavyImpact();
                      setState(() {
                        _votedPlayer = player;
                        _gamePhase = 'result';
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E0A38) : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark ? Colors.white12 : const Color(0x33FF2E93),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14240A42),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF2E93), Color(0xFFFF85FF)],
                              ),
                            ),
                            child: Center(
                              child: Text(emoji, style: const TextStyle(fontSize: 22)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              player.toUpperCase(),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isDark ? Colors.white : const Color(0xFF240A42),
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                fontFamily: LumeTypography.headingFamily,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResultPhase(bool isDark) {
    final win = _votedPlayer == _spy;

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Victory or Defeat Icon
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: win ? const Color(0xFF10B981).withOpacity(0.15) : const Color(0xFFFF2E63).withOpacity(0.15),
                border: Border.all(
                  color: win ? const Color(0xFF10B981) : const Color(0xFFFF2E63),
                  width: 3,
                ),
              ),
              child: Center(
                child: Icon(
                  win ? Icons.verified_user_rounded : Icons.cancel_rounded,
                  size: 56,
                  color: win ? const Color(0xFF10B981) : const Color(0xFFFF2E63),
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              win ? "SPY EXPOSED!" : "SPY ESCAPED!",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : const Color(0xFF240A42),
                fontFamily: LumeTypography.headingFamily,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              win ? "The innocent agents identified the infiltrator!" : "The spy fooled the town and remains undercover!",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? LumeColors.softLavender : const Color(0xFF76539B),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 28),

            // Identities Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E0A38) : Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isDark ? Colors.white12 : const Color(0x33FF2E93),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14240A42),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "OFFICIAL MISSION REPORT",
                    style: TextStyle(
                      color: Color(0xFF76539B),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "INFILTRATOR SPY:",
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF76539B)),
                      ),
                      Text(
                        _spy.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFFFF2E63),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Colors.black12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "SECRET LOCATION:",
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF76539B)),
                      ),
                      Text(
                        _location.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFF00B4D8),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Colors.black12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "SUSPECT ACCUSED:",
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF76539B)),
                      ),
                      Text(
                        _votedPlayer?.toUpperCase() ?? "NONE",
                        style: TextStyle(
                          color: win ? const Color(0xFF10B981) : const Color(0xFFFF2E63),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Return Button
            LumeBouncy(
              onTap: () => AppNavigation.goHome(context),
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
                alignment: Alignment.center,
                child: const Text(
                  "RETURN TO HEADQUARTERS",
                  style: TextStyle(
                    color: Color(0xFF240A42),
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String title, String sub, bool isDark) {
    return Row(
      children: [
        LumeBouncy(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.85),
              border: Border.all(color: isDark ? Colors.white12 : const Color(0x33FF2E93)),
            ),
            child: Center(
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: isDark ? Colors.white : const Color(0xFF240A42),
                size: 18,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFFFF2E93),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF240A42),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontFamily: LumeTypography.headingFamily,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LocationsDossierSheet extends StatefulWidget {
  final List<String> locations;
  const _LocationsDossierSheet({required this.locations});

  @override
  State<_LocationsDossierSheet> createState() => _LocationsDossierSheetState();
}

class _LocationsDossierSheetState extends State<_LocationsDossierSheet> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = widget.locations
        .where((l) => l.toLowerCase().contains(_filter.toLowerCase()))
        .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E0A38) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: isDark ? Colors.white12 : const Color(0x33FF2E93)),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "POSSIBLE LOCATIONS (${filtered.length})",
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF240A42),
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  fontFamily: LumeTypography.headingFamily,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            onChanged: (val) => setState(() => _filter = val),
            decoration: InputDecoration(
              hintText: "Search location...",
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              filled: true,
              fillColor: isDark ? Colors.white.withOpacity(0.06) : const Color(0xFFF6EEFF),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3.2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final loc = filtered[index];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.04) : const Color(0xFFFAF4FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Colors.white10 : const Color(0x1AFF2E93),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_pin, size: 16, color: Color(0xFF00B4D8)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          loc,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white70 : const Color(0xFF240A42),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
