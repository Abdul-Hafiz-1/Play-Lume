import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:play_lumee/logic/mafia_engine.dart';
import 'package:play_lumee/screens/games/mafia_night_screen.dart';
import '../../core/theme/lume_typography.dart';
import 'mafia_noir_widgets.dart';

class MafiaGameScreen extends StatefulWidget {
  final List<String> players;

  const MafiaGameScreen({super.key, required this.players});

  @override
  State<MafiaGameScreen> createState() => _MafiaGameScreenState();
}

class _MafiaGameScreenState extends State<MafiaGameScreen> {
  String _gamePhase = 'setup'; // 'setup', 'handover', 'revealing'
  int _currentPlayerIndex = 0;
  bool _showRole = false;

  // Selected Preset
  String _selectedPreset = 'Classic Mafia';

  // Deck counts
  final Map<String, int> _roleCounts = {};
  
  // Host settings
  int _discussionTime = 180;
  int _votingTime = 60;
  int _nightTime = 60;
  bool _revealEliminatedRoles = true;
  bool _selfHealEnabled = true;
  bool _anonymousVoting = false;
  bool _sideVictoriesEnabled = true;

  late Map<String, String> _playerRoles;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  @override
  void initState() {
    super.initState();
    _applyPreset(_selectedPreset);
  }

  void _applyPreset(String preset) {
    final count = widget.players.length;
    for (var role in MafiaRole.allRoles) {
      _roleCounts[role.id] = 0;
    }

    if (preset == 'Classic Mafia') {
      int mafia = count >= 6 ? (count >= 12 ? 3 : 2) : 1;
      int doc = 1;
      int det = count >= 5 ? 1 : 0;
      int villagers = count - (mafia + doc + det);
      if (villagers < 0) {
        villagers = 0;
        doc = 1;
        mafia = 1;
        det = 0;
      }
      _roleCounts['MAFIA'] = mafia;
      _roleCounts['DOCTOR'] = doc;
      if (det > 0) _roleCounts['DETECTIVE'] = det;
      _roleCounts['VILLAGER'] = villagers;
    } else if (preset == 'Beginner') {
      int mafia = count >= 6 ? 2 : 1;
      int doc = 1;
      int villagers = count - (mafia + doc);
      if (villagers < 0) {
        villagers = 0;
        mafia = 1;
        doc = 1;
      }
      _roleCounts['MAFIA'] = mafia;
      _roleCounts['DOCTOR'] = doc;
      _roleCounts['VILLAGER'] = villagers;
    } else if (preset == 'Competitive') {
      int mafia = count >= 8 ? 2 : 1;
      int silencer = count >= 6 ? 1 : 0;
      int doc = 1;
      int det = 1;
      int rep = count >= 7 ? 1 : 0;
      int villagers = count - (mafia + silencer + doc + det + rep);
      if (villagers < 0) villagers = 0;
      _roleCounts['MAFIA'] = mafia;
      if (silencer > 0) _roleCounts['SILENCER'] = silencer;
      _roleCounts['DOCTOR'] = doc;
      _roleCounts['DETECTIVE'] = det;
      if (rep > 0) _roleCounts['REPORTER'] = rep;
      _roleCounts['VILLAGER'] = villagers;
    } else if (preset == 'Chaos') {
      int mafia = 1;
      int silencer = count >= 8 ? 1 : 0;
      int saboteur = count >= 6 ? 1 : 0;
      int doc = 1;
      int det = 1;
      int mimic = count >= 7 ? 1 : 0;
      int jester = count >= 8 ? 1 : 0;
      int collector = count >= 9 ? 1 : 0;
      int wildcard = count >= 10 ? 1 : 0;
      int villagers = count - (mafia + silencer + saboteur + doc + det + mimic + jester + collector + wildcard);
      if (villagers < 0) villagers = 0;
      _roleCounts['MAFIA'] = mafia;
      if (silencer > 0) _roleCounts['SILENCER'] = silencer;
      if (saboteur > 0) _roleCounts['SABOTEUR'] = saboteur;
      _roleCounts['DOCTOR'] = doc;
      _roleCounts['DETECTIVE'] = det;
      if (mimic > 0) _roleCounts['MIMIC'] = mimic;
      if (jester > 0) _roleCounts['JESTER'] = jester;
      if (collector > 0) _roleCounts['COLLECTOR'] = collector;
      if (wildcard > 0) _roleCounts['WILD_CARD'] = wildcard;
      _roleCounts['VILLAGER'] = villagers;
    } else if (preset == 'Social') {
      int mafia = count >= 6 ? 2 : 1;
      int jester = count >= 5 ? 1 : 0;
      int gossip = count >= 6 ? 1 : 0;
      int loudmouth = count >= 7 ? 1 : 0;
      int villagers = count - (mafia + jester + gossip + loudmouth);
      if (villagers < 0) villagers = 0;
      _roleCounts['MAFIA'] = mafia;
      if (jester > 0) _roleCounts['JESTER'] = jester;
      if (gossip > 0) _roleCounts['GOSSIP'] = gossip;
      if (loudmouth > 0) _roleCounts['LOUDMOUTH'] = loudmouth;
      _roleCounts['VILLAGER'] = villagers;
    }
  }

  int get _totalSelectedRoles => _roleCounts.values.fold(0, (sum, count) => sum + count);

  List<String> _getValidationErrors() {
    final errors = <String>[];
    final total = _totalSelectedRoles;
    final target = widget.players.length;

    if (total != target) {
      errors.add("Deck size ($total) must match player count ($target). Tap Auto-Balance to fill.");
    }

    final mafiaCount = _roleCounts['MAFIA'] ?? 0;
    final silencerCount = _roleCounts['SILENCER'] ?? 0;
    final disguiserCount = _roleCounts['DISGUISER'] ?? 0;
    final saboteurCount = _roleCounts['SABOTEUR'] ?? 0;
    final totalMafia = mafiaCount + silencerCount + disguiserCount + saboteurCount;

    if (totalMafia == 0) {
      errors.add("At least one Mafia family role is required.");
    }

    // Role dependency rules
    final missingDeps = MafiaRole.checkMissingDependencies(_roleCounts);
    errors.addAll(missingDeps);

    return errors;
  }

  List<String> _getValidationWarnings() {
    final warnings = <String>[];
    final target = widget.players.length;

    final mafiaCount = _roleCounts['MAFIA'] ?? 0;
    final silencerCount = _roleCounts['SILENCER'] ?? 0;
    final disguiserCount = _roleCounts['DISGUISER'] ?? 0;
    final saboteurCount = _roleCounts['SABOTEUR'] ?? 0;
    final totalMafia = mafiaCount + silencerCount + disguiserCount + saboteurCount;

    if (totalMafia > (target * 0.35)) {
      warnings.add("High Mafia ratio may disadvantage Town.");
    }

    if ((_roleCounts['DOCTOR'] ?? 0) == 0) {
      warnings.add("No Doctor enabled: Town has no nightly protection.");
    }

    return warnings;
  }

  void _autoBalanceDeck() {
    final target = widget.players.length;
    setState(() {
      final balanced = MafiaRole.autoFixDependencies(_roleCounts, target);
      _roleCounts.clear();
      _roleCounts.addAll(balanced);
    });
    HapticFeedback.mediumImpact();
  }

  void _beginGame() {
    final errors = _getValidationErrors();
    if (errors.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errors.first)));
      return;
    }

    _playerRoles = _assignRoles();
    setState(() {
      _gamePhase = 'handover';
      _currentPlayerIndex = 0;
      _showRole = false;
    });
  }

  Map<String, String> _assignRoles() {
    final rolesList = <String>[];
    _roleCounts.forEach((roleId, count) {
      for (var i = 0; i < count; i++) {
        rolesList.add(roleId);
      }
    });
    final secureRand = Random.secure();
    for (var i = rolesList.length - 1; i > 0; i--) {
      var n = secureRand.nextInt(i + 1);
      var temp = rolesList[i];
      rolesList[i] = rolesList[n];
      rolesList[n] = temp;
    }
    return Map<String, String>.fromIterables(widget.players, rolesList);
  }

  void _finishCurrentReveal() {
    HapticFeedback.selectionClick();
    final isLast = _currentPlayerIndex == widget.players.length - 1;
    if (isLast) {
      final session = MafiaSession(
        allPlayers: widget.players,
        roles: _playerRoles,
        revealEliminatedRoles: _revealEliminatedRoles,
        selfHealEnabled: _selfHealEnabled,
        anonymousVoting: _anonymousVoting,
        sideVictoriesEnabled: _sideVictoriesEnabled,
        discussionTime: _discussionTime,
        votingTime: _votingTime,
        nightTime: _nightTime,
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MafiaNightScreen(session: session)),
      );
      return;
    }

    setState(() {
      _currentPlayerIndex++;
      _showRole = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_gamePhase == 'setup') {
      return _buildSetupScreen();
    }

    final player = widget.players[_currentPlayerIndex];
    final roleId = _playerRoles[player]!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _showRole
            ? _RoleRevealStage(
                key: ValueKey('role-$player'),
                player: player,
                role: roleId,
                playerIndex: _currentPlayerIndex,
                playerCount: widget.players.length,
                onDone: _finishCurrentReveal,
              )
            : _buildPrivacyHandoverScreen(player),
      ),
    );
  }

  Widget _buildSetupScreen() {
    final errors = _getValidationErrors();
    final warnings = _getValidationWarnings();
    final canStart = errors.isEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF0C0214),
      body: SafeArea(
        child: Column(
          children: [
            // Immersive Header (No AppBar)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "MAFIA SETUP",
                    style: TextStyle(
                      color: Color(0xFFF8EAFF),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontFamily: LumeTypography.headingFamily,
                    ),
                  ),
                  DropdownButton<String>(
                    dropdownColor: const Color(0xFF11051D),
                    value: _selectedPreset,
                    underline: const SizedBox(),
                    items: ['Classic Mafia', 'Beginner', 'Competitive', 'Chaos', 'Social'].map((preset) {
                      return DropdownMenuItem<String>(
                        value: preset,
                        child: Text(
                          preset.toUpperCase(),
                          style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.w900, fontSize: 11),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedPreset = val;
                          _applyPreset(val);
                        });
                        HapticFeedback.mediumImpact();
                      }
                    },
                  ),
                ],
              ),
            ),

            // Responsive Player Avatars Row (Replaces Excel List)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 52,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: widget.players.length,
                  itemBuilder: (context, index) {
                    final name = widget.players[index];
                    final emoji = _emojiPool[index % _emojiPool.length];
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF210C35),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0x33C9A8D9)),
                      ),
                      child: Row(
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text(
                            name.toUpperCase(),
                            style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 10, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Validation Telemetry warning banner
            if (errors.isNotEmpty || warnings.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: InkWell(
                  onTap: _autoBalanceDeck,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: errors.isNotEmpty ? const Color(0xFFE11D48).withOpacity(0.08) : const Color(0xFFFFB800).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: errors.isNotEmpty ? const Color(0xFFE11D48).withOpacity(0.3) : const Color(0xFFFFB800).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            errors.isNotEmpty ? errors.first : warnings.first,
                            style: TextStyle(
                              color: errors.isNotEmpty ? const Color(0xFFE11D48) : const Color(0xFFFFB800),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (errors.isNotEmpty)
                          const Icon(Icons.flash_on_rounded, color: Color(0xFFFFB800), size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),

            // Horizontal Collectible cards builder (deck config list)
            Expanded(
              child: PageView.builder(
                controller: PageController(viewportFraction: 0.8),
                physics: const BouncingScrollPhysics(),
                itemCount: MafiaRole.allRoles.length,
                itemBuilder: (context, index) {
                  final role = MafiaRole.allRoles[index];
                  final count = _roleCounts[role.id] ?? 0;
                  final isTown = role.alignment == 'TOWN ALLIANCE';
                  final isMafia = role.alignment == 'MAFIA FAMILY';
                  final diff = role.id == 'VILLAGER' || role.id == 'MAFIA' || role.id == 'DOCTOR' ? 'BEGINNER' : (role.id == 'COLLECTOR' || role.id == 'MIMIC' ? 'ADVANCED' : 'INTERMEDIATE');

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF11051D).withOpacity(0.85),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: count > 0 ? role.accentColor.withOpacity(0.4) : const Color(0x33C9A8D9),
                        width: 1.5,
                      ),
                      boxShadow: [
                        if (count > 0)
                          BoxShadow(color: role.accentColor.withOpacity(0.12), blurRadius: 16),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Column(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(role.assetPath, fit: BoxFit.cover),
                                Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [Colors.transparent, Color(0x990C0214), Color(0xFF0C0214)],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 12,
                                  left: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isMafia ? const Color(0xFFE11D48) : (isTown ? const Color(0xFF00CED1) : const Color(0xFFFFB800)),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      diff,
                                      style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    role.name.toUpperCase(),
                                    style: TextStyle(
                                      color: role.accentColor,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      fontFamily: LumeTypography.headingFamily,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    role.summary,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, height: 1.3),
                                  ),
                                  Builder(builder: (context) {
                                    String? missingDep;
                                    VoidCallback? fixAction;
                                    if (count > 0) {
                                      if (role.id == 'DISGUISER' && (_roleCounts['DETECTIVE'] ?? 0) == 0) {
                                        missingDep = 'Needs Detective';
                                        fixAction = () {
                                          setState(() {
                                            _roleCounts['DETECTIVE'] = 1;
                                            _autoBalanceDeck();
                                          });
                                        };
                                      } else if (role.id == 'MIMIC') {
                                        final hasTownNight = (_roleCounts['DOCTOR'] ?? 0) > 0 || (_roleCounts['DETECTIVE'] ?? 0) > 0 || (_roleCounts['REPORTER'] ?? 0) > 0;
                                        if (!hasTownNight) {
                                          missingDep = 'Needs Doctor';
                                          fixAction = () {
                                            setState(() {
                                              _roleCounts['DOCTOR'] = 1;
                                              _autoBalanceDeck();
                                            });
                                          };
                                        }
                                      } else if (role.id == 'SABOTEUR') {
                                        final hasSys = (_roleCounts['DOCTOR'] ?? 0) > 0 || (_roleCounts['DETECTIVE'] ?? 0) > 0 || (_roleCounts['MIMIC'] ?? 0) > 0;
                                        if (!hasSys) {
                                          missingDep = 'Needs Doctor';
                                          fixAction = () {
                                            setState(() {
                                              _roleCounts['DOCTOR'] = 1;
                                              _autoBalanceDeck();
                                            });
                                          };
                                        }
                                      }
                                    }
                                    if (missingDep != null) {
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: InkWell(
                                          onTap: fixAction,
                                          borderRadius: BorderRadius.circular(12),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFB800).withOpacity(0.18),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: const Color(0xFFFFB800), width: 1.0),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.warning_amber_rounded, size: 12, color: Color(0xFFFFB800)),
                                                const SizedBox(width: 4),
                                                Text(
                                                  "$missingDep • Tap to add",
                                                  style: const TextStyle(
                                                    color: Color(0xFFFFB800),
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  }),
                                  const Spacer(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(Icons.remove_circle_outline_rounded, color: Color(0xFFC9A8D9), size: 24),
                                        onPressed: count > 0
                                            ? () {
                                                setState(() {
                                                  _roleCounts[role.id] = count - 1;
                                                });
                                                HapticFeedback.lightImpact();
                                              }
                                            : null,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        "$count",
                                        style: TextStyle(
                                          color: count > 0 ? role.accentColor : const Color(0xFFC9A8D9),
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFC9A8D9), size: 24),
                                        onPressed: _totalSelectedRoles < widget.players.length
                                            ? () {
                                                setState(() {
                                                  _roleCounts[role.id] = count + 1;
                                                });
                                                HapticFeedback.lightImpact();
                                              }
                                            : null,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Setup Launch CTA button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: MafiaPrimaryButton(
                label: canStart ? "LAUNCH SESSION" : "DECK DEBALANCED",
                onPressed: canStart ? _beginGame : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  Widget _buildPrivacyHandoverScreen(String playerName) {
    final emoji = _getEmojiForIndex(_currentPlayerIndex);

    return Scaffold(
      backgroundColor: const Color(0xFF0C0214),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF240A42), Color(0xFF130524), Color(0xFF090114)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A0A2E),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: const Color(0x33FF2E93), width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x18240A42),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF2E93), Color(0xFFFF85FF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF2E93).withOpacity(0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(emoji, style: const TextStyle(fontSize: 40)),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        "TOP SECRET ROLE HANDOVER",
                        style: TextStyle(
                          color: Color(0xFFFFB800),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Pass device to",
                        style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        playerName.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          fontFamily: LumeTypography.headingFamily,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          "Player ${_currentPlayerIndex + 1} of ${widget.players.length}",
                          style: const TextStyle(color: Color(0xFFC9A8D9), fontSize: 12, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 28),
                      MafiaPrimaryButton(
                        label: "I AM READY • REVEAL ROLE",
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          setState(() => _showRole = true);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleRevealStage extends StatefulWidget {
  final String player;
  final String role;
  final int playerIndex;
  final int playerCount;
  final VoidCallback onDone;

  const _RoleRevealStage({
    super.key,
    required this.player,
    required this.role,
    required this.playerIndex,
    required this.playerCount,
    required this.onDone,
  });

  @override
  State<_RoleRevealStage> createState() => _RoleRevealStageState();
}

class _RoleRevealStageState extends State<_RoleRevealStage> with TickerProviderStateMixin {
  double _holdRatio = 0.0;
  bool _revealThresholdMet = false;
  Timer? _holdTimer;

  late AnimationController _fadeController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOutBack);
    _slideAnimation = Tween<double>(begin: 30, end: 0).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic));

    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    _holdTimer?.cancel();
    super.dispose();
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
            _revealThresholdMet = true;
            _holdTimer?.cancel();
            HapticFeedback.vibrate();
          } else {
            HapticFeedback.lightImpact();
          }
        }
      });
    });
  }

  void _onPressEnd() {
    _holdTimer?.cancel();
    if (!_revealThresholdMet) {
      setState(() {
        _holdRatio = 0.0;
      });
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = MafiaRole.getRole(widget.role);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.player.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFF8EAFF),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    'Player ${widget.playerIndex + 1} of ${widget.playerCount}',
                    style: const TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),

            // Card Reveal viewport
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTapDown: (_) => _onPressStart(),
                  onTapUp: (_) => _onPressEnd(),
                  onTapCancel: () => _onPressEnd(),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: _holdRatio > 0.0 ? role.accentColor.withOpacity(0.1 + _holdRatio * 0.4) : const Color(0x1FA291C2),
                        width: 1.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildRevealedContent(role),
                          // Overlay that fades out as holdRatio increases
                          Opacity(
                            opacity: 1.0 - _holdRatio,
                            child: _buildHiddenContent(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Primary Action Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: MafiaPrimaryButton(
                label: _revealThresholdMet ? "DONE / HIDE & PASS" : "HOLD TO REVEAL FIRST",
                onPressed: _revealThresholdMet ? widget.onDone : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevealedContent(MafiaRole role) {
    return Column(
      children: [
        // Top 60% Character Artwork
        Expanded(
          flex: 6,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(role.assetPath, fit: BoxFit.cover),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x66000000), Colors.black],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Bottom 40% Action overlay details
        Expanded(
          flex: 4,
          child: Container(
            color: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: role.teamColor.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    role.teamName,
                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 2.0),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  role.name.toUpperCase(),
                  style: TextStyle(
                    color: role.accentColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    fontFamily: LumeTypography.headingFamily,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  role.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 11, height: 1.35, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  "OBJECTIVE: ${role.summary}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFFFB800), fontSize: 10, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHiddenContent() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/mafia_banner.jpg', fit: BoxFit.cover),
        Container(color: Colors.black.withOpacity(0.95)),
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFE11D48).withOpacity(0.08 + _pulseController.value * 0.08),
                      border: Border.all(
                        color: const Color(0xFFE11D48).withOpacity(0.15 + _pulseController.value * 0.22),
                        width: 1.5,
                      ),
                    ),
                    child: child,
                  );
                },
                child: const Icon(Icons.fingerprint_rounded, color: Color(0xFFE11D48), size: 48),
              ),
              const SizedBox(height: 16),
              const Text(
                "HOLD TO UNLOCK CHANNEL",
                style: TextStyle(color: Color(0xFFE11D48), fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 6),
              const Text(
                "Fingerprint fills, character artwork sharpens, and card emerges from darkness.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
