import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:play_lumee/screens/games/mafia_morning_screen.dart';
import '../../logic/mafia_engine.dart';
import '../../core/theme/lume_typography.dart';
import 'mafia_noir_widgets.dart';
import '../../services/voice_service.dart';

class MafiaNightScreen extends StatefulWidget {
  final MafiaSession session;
  const MafiaNightScreen({super.key, required this.session});

  @override
  State<MafiaNightScreen> createState() => _MafiaNightScreenState();
}

class _MafiaNightScreenState extends State<MafiaNightScreen> with TickerProviderStateMixin {
  int _actorIndex = 0;
  bool _isUnlocked = false;
  double _holdRatio = 0.0;
  Timer? _holdTimer;

  // Actors list (living survivors + dead phantoms with ability remaining)
  final List<String> _nightActors = [];

  // Countdown timer for night turn
  Timer? _nightTimer;
  int _nightSecondsRemaining = 60;

  // Temp Action states
  String? _selectedSaboteurSystem; // 'Doctor', 'Detective', 'Mimic', 'Reporter', 'Player'
  String? _saboteurTargetPlayer;

  String? _mimicCopiedPlayer;
  String? _mimicActionTarget;

  String? _collectorTarget;
  String? _collectorGuessRole;

  String? _wildcardTarget;
  String? _wildcardSpyResult;
  bool? _wildcardRevealResult;

  String? _detectiveTarget;
  bool? _detectiveResult;

  // Role visual animators
  late AnimationController _scannerController;
  late AnimationController _pulseController;
  late AnimationController _glitchController;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  @override
  void initState() {
    super.initState();
    _buildNightActors();
    widget.session.nightTargets.clear();
    widget.session.mimicActionTargets.clear();
    widget.session.collectorGuesses.clear();
    widget.session.loudmouthClue = null;

    // Initialize animation controllers
    _scannerController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _glitchController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300))..repeat();
  }

  @override
  void dispose() {
    _nightTimer?.cancel();
    _holdTimer?.cancel();
    _scannerController.dispose();
    _pulseController.dispose();
    _glitchController.dispose();
    super.dispose();
  }

  void _buildNightActors() {
    _nightActors.clear();
    _nightActors.addAll(widget.session.survivors);
    for (var p in widget.session.allPlayers) {
      if (widget.session.deceased.contains(p) &&
          widget.session.roles[p] == 'PHANTOM' &&
          !widget.session.phantomVoteUsed.contains(p)) {
        _nightActors.add(p);
      }
    }
  }

  void _startNightTimer() {
    _nightTimer?.cancel();
    _nightSecondsRemaining = widget.session.nightTime;
    _nightTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_nightSecondsRemaining > 0) {
        setState(() {
          _nightSecondsRemaining--;
        });
        if (_nightSecondsRemaining <= 5) HapticFeedback.vibrate();
      } else {
        _nightTimer?.cancel();
        _submitAction(null);
      }
    });
  }

  void _submitAction(String? target) {
    _nightTimer?.cancel();
    final actor = _nightActors[_actorIndex];

    if (target != null) {
      widget.session.nightTargets[actor] = target;
    }

    setState(() {
      if (_actorIndex < _nightActors.length - 1) {
        _actorIndex++;
        _isUnlocked = false;
        _holdRatio = 0.0;
        _clearTempState();
      } else {
        widget.session.resolveNight();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MafiaMorningScreen(session: widget.session),
          ),
        );
      }
    });
    HapticFeedback.lightImpact();
  }

  void _clearTempState() {
    _selectedSaboteurSystem = null;
    _saboteurTargetPlayer = null;
    _mimicCopiedPlayer = null;
    _mimicActionTarget = null;
    _collectorTarget = null;
    _collectorGuessRole = null;
    _wildcardTarget = null;
    _wildcardSpyResult = null;
    _wildcardRevealResult = null;
    _detectiveTarget = null;
    _detectiveResult = null;
  }

  void _onPressStart() {
    HapticFeedback.heavyImpact();
    _holdTimer?.cancel();
    _holdTimer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      if (!mounted) return;
      setState(() {
        if (_holdRatio < 1.0) {
          _holdRatio += 0.045; // ~0.9 seconds hold
          if (_holdRatio >= 1.0) {
            _holdRatio = 1.0;
            _isUnlocked = true;
            _holdTimer?.cancel();
            HapticFeedback.vibrate();
            _startNightTimer();
          } else {
            HapticFeedback.lightImpact();
          }
        }
      });
    });
  }

  void _onPressEnd() {
    _holdTimer?.cancel();
    if (!_isUnlocked) {
      setState(() {
        _holdRatio = 0.0;
      });
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_nightActors.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final actor = _nightActors[_actorIndex];
    final roleId = widget.session.roles[actor]!;
    final role = MafiaRole.getRole(roleId);
    final isDead = widget.session.deceased.contains(actor);

    // Dynamic voice stage permission mapping
    if (!_isUnlocked) {
      voiceService.setMicActive(false);
    } else {
      voiceService.handleGameStateChange('MAFIA', 'night', localRole: role.id);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0C0214),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen atmospheric Night artwork base
          Image.asset(
            'assets/mafia_banner.jpg',
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black.withOpacity(0.85)),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xCC0C0214), Color(0x770C0214), Color(0xFF0C0214)],
              ),
            ),
          ),
          const FloatingParticlesOverlay(color: Color(0xFFE11D48)),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: !_isUnlocked
                    ? _buildHandoffScreen(actor, _actorIndex, _nightActors.length)
                    : _buildActorTurnScreen(actor, role, isDead),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandoffScreen(String actorName, int index, int total) {
    return Column(
      key: ValueKey("handoff-$actorName"),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        const Icon(Icons.nightlight_round, color: Color(0xFF8B5CF6), size: 64),
        const SizedBox(height: 16),
        Text(
          "NIGHT ${widget.session.currentRound}",
          style: const TextStyle(
            color: Color(0xFFF8EAFF),
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            fontFamily: LumeTypography.headingFamily,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          "\"Darkness falls on the valley...\"",
          style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 14, fontStyle: FontStyle.italic),
        ),
        const Spacer(),
        GestureDetector(
          onTapDown: (_) => _onPressStart(),
          onTapUp: (_) => _onPressEnd(),
          onTapCancel: () => _onPressEnd(),
          child: MafiaNoirCard(
            borderGlowColor: _holdRatio > 0.0 ? const Color(0xFFE11D48).withOpacity(_holdRatio * 0.5) : const Color(0x33E11D48),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: 1.0 - _holdRatio,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.fingerprint_rounded, color: Color(0xFFE11D48), size: 56),
                      const SizedBox(height: 12),
                      const Text(
                        "PASS DEVICE TO",
                        style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        actorName.toUpperCase(),
                        style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Hold fingerprint to access channel",
                        style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (_holdRatio > 0.0)
                  Positioned.fill(
                    child: Container(color: Colors.black.withOpacity(1.0 - _holdRatio)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "Operative ${index + 1} of $total",
          style: const TextStyle(color: Color(0xFFC9A8D9), fontSize: 12, fontWeight: FontWeight.w800),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildActorTurnScreen(String actor, MafiaRole role, bool isDead) {
    return Column(
      key: ValueKey("action-$actor"),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isDead ? "PHANTOM LINK ACTIVE" : "NIGHT DIRECTIVE",
              style: const TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "${_nightSecondsRemaining}s",
                style: TextStyle(
                  color: _nightSecondsRemaining <= 10 ? const Color(0xFFE11D48) : const Color(0xFFFFB800),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 60/40 Split: Top 60% Hero Card with visual identity overlay
        Expanded(
          flex: 6,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: role.accentColor.withOpacity(0.35), width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(role.assetPath, fit: BoxFit.cover),
                  
                  // Role Specific Visual Overlays (Glitch, Scan line, Teal pulse)
                  _buildRoleVisualOverlay(role.id),

                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x770C0214), Color(0xFF0C0214)],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          role.name.toUpperCase(),
                          style: TextStyle(color: role.accentColor, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                        ),
                        Text(
                          role.summary,
                          style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 40% Action overlay details
        Expanded(
          flex: 4,
          child: MafiaNoirCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                _buildActiveInstructionBanner(role),
                const SizedBox(height: 8),
                Expanded(child: _buildRoleActionForm(actor, role)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleVisualOverlay(String roleId) {
    if (roleId == 'DOCTOR') {
      return AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            color: const Color(0xFF00CED1).withOpacity(_pulseController.value * 0.12),
          );
        },
      );
    }
    if (roleId == 'DETECTIVE') {
      return AnimatedBuilder(
        animation: _scannerController,
        builder: (context, child) {
          return Stack(
            children: [
              Positioned(
                top: _scannerController.value * 280,
                left: 0,
                right: 0,
                child: Container(
                  height: 3,
                  decoration: const BoxDecoration(
                    color: Color(0xFF3B82F6),
                    boxShadow: [BoxShadow(color: Color(0xFF3B82F6), blurRadius: 12, spreadRadius: 2)],
                  ),
                ),
              ),
            ],
          );
        },
      );
    }
    if (roleId == 'SABOTEUR') {
      return AnimatedBuilder(
        animation: _glitchController,
        builder: (context, child) {
          final rand = Random();
          if (rand.nextDouble() < 0.15) {
            return Container(
              color: const Color(0xFFFF7F50).withOpacity(0.25),
            );
          }
          return const SizedBox.shrink();
        },
      );
    }
    if (roleId == 'MAFIA' || roleId == 'SILENCER' || roleId == 'DISGUISER') {
      return const FloatingParticlesOverlay(color: Color(0xFFE11D48));
    }
    if (roleId == 'JESTER') {
      return const FloatingParticlesOverlay(color: Color(0xFFEC4899));
    }
    return const SizedBox.shrink();
  }

  Widget _buildRoleActionForm(String actor, MafiaRole role) {
    final survivors = widget.session.survivors;
    final round = widget.session.currentRound;

    if (role.id == 'DISGUISER') {
      final charges = widget.session.disguiserCharges[actor] ?? 2;
      final lastUsed = widget.session.disguiserLastUsed[actor] ?? 0;
      if (charges <= 0) return _buildPassiveFeedback("All Disguise protection charges spent.");
      if (lastUsed > 0 && (round - lastUsed) < 2) {
        return _buildPassiveFeedback("Disguiser ability is recharging (2-night cooldown).");
      }
    }

    if (role.id == 'SABOTEUR') {
      final charges = widget.session.saboteurCharges[actor] ?? 2;
      final lastUsed = widget.session.saboteurLastUsed[actor] ?? 0;
      if (charges <= 0) return _buildPassiveFeedback("All Saboteur payload charges spent.");
      if (lastUsed > 0 && (round - lastUsed) < 3) {
        return _buildPassiveFeedback("Saboteur ability is recharging (3-night cooldown).");
      }
    }

    if (role.id == 'MIMIC') {
      final lastUsed = widget.session.mimicLastUsed[actor] ?? 0;
      if (lastUsed > 0 && (round - lastUsed) < 2) {
        return _buildPassiveFeedback("Mimic ability is recharging (2-night cooldown).");
      }
    }

    if (role.id == 'VOTE_BLOCKER') {
      final lastUsed = widget.session.voteBlockerLastUsed[actor] ?? 0;
      if (lastUsed > 0 && (round - lastUsed) < 2) {
        return _buildPassiveFeedback("Vote Blocker is recharging (2-night cooldown).");
      }
    }

    if (role.id == 'WILD_CARD') {
      final charges = widget.session.wildcardCharges[actor] ?? 2;
      final lastUsed = widget.session.wildcardLastUsed[actor] ?? 0;
      if (charges <= 0) return _buildPassiveFeedback("All Wild Card mini-power charges spent.");
      if (lastUsed > 0 && (round - lastUsed) < 2) {
        return _buildPassiveFeedback("Wild Card power is recharging (1-night cooldown).");
      }
    }

    switch (role.id) {
      case 'MAFIA':
        final mafiaMembers = survivors.where((p) {
          final r = widget.session.roles[p]!;
          return r == 'MAFIA' || r == 'SILENCER' || r == 'DISGUISER' || r == 'SABOTEUR';
        }).toList();
        return _buildTargetSelectionList(
          targets: survivors.where((p) => !mafiaMembers.contains(p)).toList(),
          onSelected: (target) => _showConfirmationDialog(target, () => _submitAction(target)),
        );
      case 'SILENCER':
        return _buildTargetSelectionList(
          targets: survivors.where((p) => p != widget.session.previousSilencedPlayer).toList(),
          onSelected: (target) => _showConfirmationDialog(target, () => _submitAction(target)),
        );
      case 'DISGUISER':
        final mafiaMembers = survivors.where((p) {
          final r = widget.session.roles[p]!;
          return r == 'MAFIA' || r == 'SILENCER' || r == 'DISGUISER' || r == 'SABOTEUR';
        }).toList();
        final hasDetective = widget.session.roles.values.contains('DETECTIVE');
        return _buildTargetSelectionList(
          targets: mafiaMembers,
          subtitle: hasDetective
              ? "SELECT MAFIA MEMBER TO SHIELD FROM DETECTIVE"
              : "SELECT MAFIA ALLY TO RECEIVE COVER (NO DETECTIVE IN VALLEY)",
          onSelected: (target) => _showConfirmationDialog(target, () => _submitAction(target)),
        );
      case 'SABOTEUR':
        if (_selectedSaboteurSystem == null) {
          return _buildSaboteurSystemSelector();
        } else if (_selectedSaboteurSystem == 'Player' && _saboteurTargetPlayer == null) {
          return _buildTargetSelectionList(
            targets: survivors.where((p) => p != actor).toList(),
            subtitle: "SELECT PLAYER TO JAM TONIGHT",
            onSelected: (target) {
              setState(() {
                _saboteurTargetPlayer = target;
              });
              HapticFeedback.lightImpact();
            },
          );
        } else {
          final targetText = _selectedSaboteurSystem == 'Player' ? _saboteurTargetPlayer! : _selectedSaboteurSystem!;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Confirm Jamming: $targetText",
                style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              MafiaPrimaryButton(
                label: "CONFIRM JAMMING",
                onPressed: () {
                  widget.session.saboteurTargetSystem[actor] = _selectedSaboteurSystem!;
                  if (_selectedSaboteurSystem == 'Player') {
                    widget.session.saboteurTargetPlayer[actor] = _saboteurTargetPlayer!;
                  }
                  _submitAction("ACTIVATE");
                },
              ),
              const SizedBox(height: 6),
              MafiaSecondaryButton(
                label: "BACK",
                onPressed: () {
                  setState(() {
                    _selectedSaboteurSystem = null;
                    _saboteurTargetPlayer = null;
                  });
                },
              ),
            ],
          );
        }
      case 'DOCTOR':
        final prevTarget = widget.session.previousDoctorTargets[actor];
        final doctargets = survivors.where((p) => p != prevTarget).toList();
        if (!widget.session.selfHealEnabled) {
          doctargets.remove(actor);
        }
        return _buildTargetSelectionList(
          targets: doctargets,
          onSelected: (target) => _showConfirmationDialog(target, () => _submitAction(target)),
        );
      case 'DETECTIVE':
        if (_detectiveTarget != null) {
          return _buildInvestigationReveal();
        }
        return _buildTargetSelectionList(
          targets: survivors.where((p) => p != actor).toList(),
          onSelected: (target) {
            final disguised = widget.session.nightTargets.values.contains(target);
            final targetRole = widget.session.roles[target]!;
            bool susp = targetRole == 'MAFIA' || targetRole == 'SILENCER' || targetRole == 'DISGUISER' || targetRole == 'SABOTEUR';
            if (disguised) susp = false;

            setState(() {
              _detectiveTarget = target;
              _detectiveResult = susp;
            });
            HapticFeedback.mediumImpact();
          },
        );
      case 'MIMIC':
        if (_mimicCopiedPlayer == null) {
          return _buildTargetSelectionList(
            targets: survivors.where((p) => p != actor).toList(),
            subtitle: "SELECT OPERATIVE TO DUPLICATE ABILITY",
            onSelected: (target) {
              final targetRole = widget.session.roles[target]!;
              final requiresAction = targetRole == 'DOCTOR' ||
                  targetRole == 'DETECTIVE' ||
                  targetRole == 'SILENCER' ||
                  targetRole == 'VOTE_BLOCKER';

              if (!requiresAction) {
                widget.session.mimicLastUsed.remove(actor); // Reset cooldown
                _submitAction("NONE");
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Nothing to imitate. Cooldown refunded.")),
                );
              } else {
                setState(() {
                  _mimicCopiedPlayer = target;
                });
                HapticFeedback.lightImpact();
              }
            },
          );
        } else {
          final copiedRole = widget.session.roles[_mimicCopiedPlayer!]!;
          return _buildTargetSelectionList(
            targets: survivors,
            subtitle: "CHOOSE TARGET FOR COPIED ${copiedRole.toUpperCase()} ABILITY",
            onSelected: (target) {
              widget.session.mimicActionTargets[actor] = target;
              _submitAction(_mimicCopiedPlayer);
            },
          );
        }
      case 'VOTE_BLOCKER':
        return _buildTargetSelectionList(
          targets: survivors,
          onSelected: (target) => _showConfirmationDialog(target, () => _submitAction(target)),
        );
      case 'COLLECTOR':
        if (_collectorTarget == null) {
          final history = widget.session.collectorDecrypted[actor] ?? {};
          final allowedTargets = survivors.where((p) => p != actor && !history.contains(p)).toList();
          return Column(
            children: [
              _buildCollectorDossier(actor),
              const SizedBox(height: 6),
              Expanded(
                child: _buildTargetSelectionList(
                  targets: allowedTargets,
                  subtitle: "CHOOSE AN OPERATIVE TO ANALYZE",
                  onSelected: (target) {
                    setState(() {
                      _collectorTarget = target;
                    });
                    HapticFeedback.lightImpact();
                  },
                ),
              ),
            ],
          );
        } else {
          return _buildRoleGuessDropdown(actor);
        }
      case 'PHANTOM':
        return _buildTargetSelectionList(
          targets: survivors,
          subtitle: "CAST A HIDDEN VOTE FOR THE DAY PHASE",
          onSelected: (target) => _showConfirmationDialog(target, () => _submitAction(target)),
        );
      case 'WILD_CARD':
        final power = widget.session.wildcardPowers[actor] ?? 'Shield';
        if (power == 'Shield') {
          return _buildPassiveFeedback("Active power: SHIELD. Protected tonight.");
        } else if (power == 'Spy') {
          if (_wildcardTarget != null) {
            return _buildSpyReveal();
          }
          return _buildTargetSelectionList(
            targets: survivors.where((p) => p != actor).toList(),
            subtitle: "SPY: DETECT THIS PLAYER'S NIGHT SELECTION",
            onSelected: (target) {
              final targetAction = widget.session.nightTargets[target] ?? 'NONE';
              setState(() {
                _wildcardTarget = target;
                _wildcardSpyResult = targetAction;
              });
              HapticFeedback.mediumImpact();
            },
          );
        } else {
          if (_wildcardTarget != null) {
            return _buildRevealPowerReveal();
          }
          return _buildTargetSelectionList(
            targets: survivors.where((p) => p != actor).toList(),
            subtitle: "REVEAL: SCAN ALIGNMENT OF THIS PLAYER",
            onSelected: (target) {
              final targetRole = widget.session.roles[target]!;
              final susp = targetRole == 'MAFIA' || targetRole == 'SILENCER' || targetRole == 'DISGUISER' || targetRole == 'SABOTEUR';
              setState(() {
                _wildcardTarget = target;
                _wildcardRevealResult = susp;
              });
              HapticFeedback.mediumImpact();
            },
          );
        }
      default:
        return _buildPassiveFeedback("No night abilities available. Stay silent.");
    }
  }

  Widget _buildSaboteurSystemSelector() {
    final sessionRoles = widget.session.roles.values.toSet();
    final systemOptions = [
      {'id': 'Doctor', 'name': 'Jam Doctor Network', 'active': sessionRoles.contains('DOCTOR')},
      {'id': 'Detective', 'name': 'Jam Detective Channel', 'active': sessionRoles.contains('DETECTIVE')},
      {'id': 'Mimic', 'name': 'Jam Mimic Frequency', 'active': sessionRoles.contains('MIMIC')},
      {'id': 'Reporter', 'name': 'Jam Reporter Wire', 'active': sessionRoles.contains('REPORTER')},
      {'id': 'Player', 'name': 'Jam Specific Operative', 'active': true},
    ];

    return Column(
      children: [
        const Text(
          "SELECT SYSTEM TO JAM TONIGHT",
          style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: systemOptions.map((opt) {
              final sys = opt['id'] as String;
              final name = opt['name'] as String;
              final isActive = opt['active'] as bool;

              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedSaboteurSystem = sys;
                    });
                    HapticFeedback.lightImpact();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF11051D).withOpacity(0.65),
                      border: Border.all(
                        color: isActive ? const Color(0x66E11D48) : const Color(0x1FBAA1D4),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isActive ? Icons.wifi_tethering_error_rounded : Icons.signal_cellular_off_rounded,
                              color: isActive ? const Color(0xFFE11D48) : const Color(0xFF7E7394),
                              size: 16,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              name,
                              style: TextStyle(
                                color: isActive ? const Color(0xFFF8EAFF) : const Color(0xFF8E7D9E),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        if (!isActive && sys != 'Player')
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              "Not In Game",
                              style: TextStyle(color: Color(0xFF7E7394), fontSize: 9, fontWeight: FontWeight.w600),
                            ),
                          )
                        else
                          const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFC9A8D9), size: 12),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCollectorDossier(String actor) {
    final decrypted = widget.session.collectorDecrypted[actor] ?? {};
    final log = widget.session.collectorHypothesesLog[actor] ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF11051D).withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("ANALYSIS DOSSIER", style: TextStyle(color: Color(0xFF10B981), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
              Text("${decrypted.length} / 3 Decrypted", style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 10, fontWeight: FontWeight.w900)),
            ],
          ),
          if (log.isNotEmpty) ...[
            const SizedBox(height: 4),
            ...log.take(2).map((line) => Text("• $line", style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 9))),
          ],
        ],
      ),
    );
  }

  void _showConfirmationDialog(String target, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF11051D),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0x33E11D48))),
          title: const Text("CONFIRM SELECTION", style: TextStyle(color: Color(0xFFF8EAFF), fontWeight: FontWeight.bold)),
          content: Text("Are you sure you want to target ${target.toUpperCase()} tonight?", style: const TextStyle(color: Color(0xFFC9A8D9))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("CANCEL", style: TextStyle(color: Color(0xFFC9A8D9))),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                onConfirm();
              },
              child: const Text("CONFIRM", style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPassiveFeedback(String desc) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.shield_moon_rounded, color: Color(0xFFC9A8D9), size: 48),
        const SizedBox(height: 12),
        Text(
          desc,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 16),
        MafiaPrimaryButton(
          label: "COMPLETE TURN",
          onPressed: () => _submitAction(null),
        ),
      ],
    );
  }

  Widget _buildInvestigationReveal() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("INTELLIGENCE DOSSIER", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, letterSpacing: 1.5)),
        const SizedBox(height: 6),
        Text(
          _detectiveTarget!.toUpperCase(),
          style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        Text(
          _detectiveResult! ? "SUSPICIOUS" : "NOT SUSPICIOUS",
          style: TextStyle(
            color: _detectiveResult! ? const Color(0xFFE11D48) : const Color(0xFF10B981),
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 20),
        MafiaPrimaryButton(
          label: "CONFIRM INTEL",
          onPressed: () => _submitAction(null),
        ),
      ],
    );
  }

  Widget _buildSpyReveal() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("SPY ACTION LOG", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, letterSpacing: 1.5)),
        const SizedBox(height: 6),
        Text(
          _wildcardTarget!.toUpperCase(),
          style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        const Text("TARGETED TONIGHT:", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          _wildcardSpyResult!.toUpperCase(),
          style: const TextStyle(color: Color(0xFFFFB800), fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 20),
        MafiaPrimaryButton(
          label: "CONFIRM INTEL",
          onPressed: () => _submitAction(null),
        ),
      ],
    );
  }

  Widget _buildRevealPowerReveal() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("ALIGNMENT VERDICT", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, letterSpacing: 1.5)),
        const SizedBox(height: 6),
        Text(
          _wildcardTarget!.toUpperCase(),
          style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        Text(
          _wildcardRevealResult! ? "SUSPICIOUS" : "NOT SUSPICIOUS",
          style: TextStyle(
            color: _wildcardRevealResult! ? const Color(0xFFE11D48) : const Color(0xFF10B981),
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 20),
        MafiaPrimaryButton(
          label: "CONFIRM INTEL",
          onPressed: () => _submitAction(null),
        ),
      ],
    );
  }

  Widget _buildRoleGuessDropdown(String actor) {
    final list = MafiaRole.allRoles.map((r) => r.id).toList();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Guessing role of ${_collectorTarget!.toUpperCase()}",
          style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 13),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFF11051D).withOpacity(0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x33E11D48)),
          ),
          child: DropdownButton<String>(
            dropdownColor: const Color(0xFF11051D),
            value: _collectorGuessRole,
            hint: const Text("Select Role Guess", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 13)),
            isExpanded: true,
            underline: const SizedBox(),
            items: list.map((id) {
              return DropdownMenuItem<String>(
                value: id,
                child: Text(
                  MafiaRole.getRole(id).name,
                  style: const TextStyle(color: Color(0xFFF8EAFF), fontWeight: FontWeight.w700, fontSize: 13),
                ),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _collectorGuessRole = val;
              });
            },
          ),
        ),
        const SizedBox(height: 20),
        MafiaPrimaryButton(
          label: "SUBMIT GUESS",
          onPressed: () {
            if (_collectorGuessRole != null) {
              widget.session.collectorGuesses[actor] = _collectorGuessRole!;
              _submitAction(_collectorTarget);
            }
          },
        ),
      ],
    );
  }

  Widget _buildTargetSelectionList({
    required List<String> targets,
    String? subtitle,
    required ValueChanged<String> onSelected,
  }) {
    return Column(
      children: [
        if (subtitle != null) ...[
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
        ],
        Expanded(
          child: targets.isEmpty
              ? const Center(child: Text("No viable targets in this cycle.", style: TextStyle(color: Color(0xFFC9A8D9))))
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: targets.length,
                  itemBuilder: (context, index) {
                    final target = targets[index];
                    final pIndex = widget.session.allPlayers.indexOf(target);
                    final emoji = _getEmojiForIndex(pIndex);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        onTap: () => onSelected(target),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF11051D).withOpacity(0.65),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0x1FBAA1D4)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    alignment: Alignment.center,
                                    decoration: ShapeDecoration(
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                                      ),
                                      shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    child: Text(emoji, style: const TextStyle(fontSize: 12)),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    target.toUpperCase(),
                                    style: const TextStyle(color: Color(0xFFF8EAFF), fontWeight: FontWeight.w800, fontSize: 13),
                                  ),
                                ],
                              ),
                              const Icon(Icons.gps_fixed_rounded, size: 14, color: Color(0xFFC9A8D9)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildActiveInstructionBanner(MafiaRole role) {
    String directive = "STAY VIGILANT";
    
    switch (role.id) {
      case 'MAFIA':
        directive = "ELIMINATE A CITIZEN";
        break;
      case 'SILENCER':
        directive = "SILENCE AN OPERATIVE";
        break;
      case 'DISGUISER':
        directive = "SHIELD ALIGNMENT";
        break;
      case 'SABOTEUR':
        directive = "JAM TRANSMISSIONS";
        break;
      case 'DOCTOR':
        directive = "SECURE A TARGET";
        break;
      case 'DETECTIVE':
        directive = "INVESTIGATE SUSPECT";
        break;
      case 'MIMIC':
        directive = "DUPLICATE ABILITY";
        break;
      case 'VOTE_BLOCKER':
        directive = "DISRUPT BALLOTS";
        break;
      case 'COLLECTOR':
        directive = "GUESS OPERATIVE ROLE";
        break;
      case 'PHANTOM':
        directive = "CAST SHADOW VOTE";
        break;
      case 'WILD_CARD':
        directive = "USE ASSIGNED POWER";
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: role.accentColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: role.accentColor.withOpacity(0.20), width: 1.0),
      ),
      child: Row(
        children: [
          Icon(Icons.assignment_turned_in_rounded, color: role.accentColor, size: 18),
          const SizedBox(width: 8),
          Text(
            "DIRECTIVE: $directive",
            style: TextStyle(
              color: role.accentColor,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}