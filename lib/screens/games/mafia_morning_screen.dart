import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:play_lumee/screens/games/mafia_result_screen.dart';
import '../../logic/mafia_engine.dart';
import '../../core/theme/lume_typography.dart';
import 'mafia_noir_widgets.dart';
import 'mafia_day_sceen.dart';

class MafiaMorningScreen extends StatefulWidget {
  final MafiaSession session;
  const MafiaMorningScreen({super.key, required this.session});

  @override
  State<MafiaMorningScreen> createState() => _MafiaMorningScreenState();
}

class _MafiaMorningScreenState extends State<MafiaMorningScreen> with TickerProviderStateMixin {
  String _morningPhase = 'sunrise'; // 'sunrise', 'saved', 'killed', 'briefing'
  int _killedIndex = 0;
  
  // Story narration steps
  int _storyStep = 0; // 0: awakens, 1: silent, 2: crowd gathers, 3: player found, 4: role reveal
  Timer? _storyTimer;

  late AnimationController _sunriseController;
  late Animation<double> _sunriseFade;

  late AnimationController _savedHeartbeatController;
  late Animation<double> _savedGlow;

  String _selectedSunriseText = "";

  @override
  void initState() {
    super.initState();
    _sunriseController = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _sunriseFade = Tween<double>(begin: 0.0, end: 1.0).animate(_sunriseController);

    _savedHeartbeatController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
    _savedGlow = Tween<double>(begin: 0.2, end: 0.8).animate(_savedHeartbeatController);

    _selectRandomSunriseText();
    _runMorningSequence();
  }

  void _selectRandomSunriseText() {
    final rand = Random.secure();
    final List<String> greetings = [
      "The town wakes to unsettling silence...",
      "Dawn breaks over anxious faces...",
      "The village gathers, fearing the worst...",
      "No one slept peacefully last night..."
    ];
    _selectedSunriseText = greetings[rand.nextInt(greetings.length)];
  }

  @override
  void dispose() {
    _sunriseController.dispose();
    _savedHeartbeatController.dispose();
    _storyTimer?.cancel();
    super.dispose();
  }

  void _runMorningSequence() {
    _sunriseController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (!mounted) return;
        _advanceSequence();
      });
    });
  }

  void _advanceSequence() {
    if (_morningPhase == 'sunrise') {
      if (widget.session.lastDoctorSavedTarget) {
        setState(() {
          _morningPhase = 'saved';
        });
        HapticFeedback.heavyImpact();
      } else if (widget.session.lastKilledPlayers.isNotEmpty) {
        setState(() {
          _morningPhase = 'killed';
          _killedIndex = 0;
          _storyStep = 0;
        });
        _runStoryTimeline();
      } else {
        setState(() {
          _morningPhase = 'briefing';
        });
      }
    } else if (_morningPhase == 'saved') {
      if (widget.session.lastKilledPlayers.isNotEmpty) {
        setState(() {
          _morningPhase = 'killed';
          _killedIndex = 0;
          _storyStep = 0;
        });
        _runStoryTimeline();
      } else {
        setState(() {
          _morningPhase = 'briefing';
        });
      }
    } else if (_morningPhase == 'killed') {
      if (_killedIndex < widget.session.lastKilledPlayers.length - 1) {
        setState(() {
          _killedIndex++;
          _storyStep = 0;
        });
        _runStoryTimeline();
      } else {
        setState(() {
          _morningPhase = 'briefing';
        });
      }
    }
  }

  void _runStoryTimeline() {
    _storyTimer?.cancel();
    _storyTimer = Timer.periodic(const Duration(milliseconds: 1400), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_storyStep < 4) {
          _storyStep++;
          if (_storyStep == 3) {
            // Player name revealed with vibration trigger
            HapticFeedback.vibrate();
          } else if (_storyStep == 4) {
            // Identity revealed
            HapticFeedback.heavyImpact();
            timer.cancel();
          }
        } else {
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0214),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildMorningBackground(),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: _buildPhaseContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMorningBackground() {
    if (_morningPhase == 'sunrise' || _morningPhase == 'briefing') {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Color(0xFFB35940), // Dawn Orange
              Color(0xFF6B2D5C), // Purple sunrise
              Color(0xFF0C0214),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
      );
    }
    return Container(
      color: const Color(0xFF0C0214),
    );
  }

  Widget _buildPhaseContent() {
    switch (_morningPhase) {
      case 'sunrise':
        return _buildSunriseUI();
      case 'saved':
        return _buildSavedUI();
      case 'killed':
        return _buildKilledUI();
      case 'briefing':
      default:
        return _buildBriefingUI();
    }
  }

  Widget _buildSunriseUI() {
    return FadeTransition(
      opacity: _sunriseFade,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wb_twilight_rounded, color: Color(0xFFFFB800), size: 72),
            const SizedBox(height: 18),
            Text(
              "THE DAWN BREAKS",
              style: TextStyle(
                color: const Color(0xFFFFB800),
                fontSize: 26,
                fontWeight: FontWeight.w900,
                fontFamily: LumeTypography.headingFamily,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                _selectedSunriseText,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedUI() {
    final docRole = MafiaRole.getRole('DOCTOR');

    return Stack(
      fit: StackFit.expand,
      children: [
        // 60/40 Split: Top 60% Doctor Character artwork
        Column(
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(docRole.assetPath, fit: BoxFit.cover),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x660C0214), Color(0xFF0C0214)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(flex: 4, child: SizedBox.shrink()),
          ],
        ),
        Positioned.fill(child: const FloatingParticlesOverlay(color: Color(0xFF00CED1))),

        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AnimatedBuilder(
                animation: _savedHeartbeatController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 0.9 + _savedGlow.value * 0.15,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF00CED1).withOpacity(0.08),
                        border: Border.all(color: const Color(0xFF00CED1).withOpacity(_savedGlow.value)),
                      ),
                      child: child,
                    ),
                  );
                },
                child: const Icon(Icons.favorite_rounded, color: Color(0xFF00CED1), size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                "Someone survived tonight.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFF8EAFF), fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              const Text(
                "No one died.",
                style: TextStyle(color: Color(0xFF00CED1), fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 24),
              MafiaPrimaryButton(
                label: "PROCEED",
                onPressed: _advanceSequence,
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKilledUI() {
    final killedPlayerName = widget.session.lastKilledPlayers[_killedIndex];
    final roleId = widget.session.roles[killedPlayerName]!;
    final role = MafiaRole.getRole(roleId);

    // 60/40 Split backdrop
    return Stack(
      fit: StackFit.expand,
      children: [
        Column(
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_storyStep == 4 && widget.session.revealEliminatedRoles) ...[
                    Image.asset(role.assetPath, fit: BoxFit.cover),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0x770C0214), Color(0xFF0C0214)],
                        ),
                      ),
                    ),
                  ] else ...[
                    Container(color: Colors.black),
                    Opacity(
                      opacity: 0.12,
                      child: Image.asset(role.assetPath, fit: BoxFit.cover),
                    ),
                  ],
                ],
              ),
            ),
            const Expanded(flex: 4, child: SizedBox.shrink()),
          ],
        ),
        const Positioned.fill(child: FloatingParticlesOverlay(color: Color(0xFFE11D48))),

        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Sequential Narration Display
              if (_storyStep == 0)
                const Text(
                  "The village awakens...",
                  style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 18, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic),
                ),
              if (_storyStep == 1)
                const Text(
                  "...The streets are silent.",
                  style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 18, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic),
                ),
              if (_storyStep == 2)
                const Text(
                  "A crowd gathers near the square...",
                  style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 18, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic),
                ),
              if (_storyStep >= 3) ...[
                Text(
                  killedPlayerName.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFF8EAFF),
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontFamily: LumeTypography.headingFamily,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "WAS ELIMINATED",
                  style: TextStyle(color: Color(0xFFE11D48), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2.0),
                ),
              ],

              const SizedBox(height: 20),

              // Final revealed role step
              if (_storyStep == 4) ...[
                if (widget.session.revealEliminatedRoles) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: role.accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      role.alignment,
                      style: TextStyle(color: role.accentColor, fontSize: 10, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    role.name.toUpperCase(),
                    style: TextStyle(color: role.accentColor, fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                ] else ...[
                  const Text(
                    "Their role remains hidden in the shadows.",
                    style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 13),
                  ),
                ],
                const SizedBox(height: 24),
                MafiaPrimaryButton(
                  label: "CONTINUE",
                  onPressed: _advanceSequence,
                ),
              ] else ...[
                const SizedBox(height: 60),
              ],
              const SizedBox(height: 10),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBriefingUI() {
    final winner = widget.session.checkWinner();
    final sabotaged = widget.session.saboteurActiveLastNight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          MafiaHeader(
            title: "MORNING SUMMARY",
            subtitle: "SURVIVORS BRIEFING",
            isNight: false,
          ),
          const SizedBox(height: 12),

          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                if (sabotaged) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7F50).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFF7F50).withOpacity(0.20)),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.wifi_off_rounded, color: Color(0xFFFF7F50), size: 22),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Something interfered with Town capabilities during the night...",
                            style: TextStyle(color: Color(0xFFFF7F50), fontSize: 13, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (widget.session.loudmouthClue != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF97316).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFF97316).withOpacity(0.20)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.campaign_rounded, color: Color(0xFFF97316), size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.session.loudmouthClue!,
                            style: const TextStyle(color: Color(0xFFF97316), fontSize: 13, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (widget.session.morningClues.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Text("REPORTER INTELLIGENCE", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  ),
                  ...widget.session.morningClues.map((clue) => _buildParchmentCard(clue, const Color(0xFFFFB800))),
                  const SizedBox(height: 12),
                ],

                if (widget.session.morningRumors.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Text("GOSSIP WHISPERS", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  ),
                  ...widget.session.morningRumors.map((rumor) => _buildParchmentCard(rumor, const Color(0xFFD946EF))),
                  const SizedBox(height: 12),
                ],

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text("NIGHT ELIMINATIONS", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                ),
                if (widget.session.lastKilledPlayers.isEmpty)
                  _buildParchmentCard("A quiet night brings temporary relief to the valley.", const Color(0xFF10B981))
                else
                  ...widget.session.lastKilledPlayers.map((p) => _buildParchmentCard("$p has left the valley.", const Color(0xFFE11D48))),
              ],
            ),
          ),
          const SizedBox(height: 12),

          MafiaPrimaryButton(
            label: winner != null ? "FINAL VERDICT" : "PROCEED TO SQUARE",
            onPressed: () {
              if (winner != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MafiaResultScreen(winner: winner, session: widget.session)),
                );
              } else {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MafiaDayScreen(session: widget.session)),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildParchmentCard(String desc, Color accent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xAA11051D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withOpacity(0.3), width: 1.2),
          boxShadow: [
            BoxShadow(color: accent.withOpacity(0.06), blurRadius: 10),
          ],
        ),
        child: Text(
          desc,
          style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 13, height: 1.45, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}