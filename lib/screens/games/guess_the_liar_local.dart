import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/firebase_service.dart';
import '../../logic/liar_engine.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';
import '../../widgets/game/lume_privacy_screen.dart';

class LocalGuessTheLiarScreen extends StatefulWidget {
  final List<String> players;
  const LocalGuessTheLiarScreen({super.key, required this.players});

  @override
  State<LocalGuessTheLiarScreen> createState() => _LocalGuessTheLiarScreenState();
}

class _LocalGuessTheLiarScreenState extends State<LocalGuessTheLiarScreen> with TickerProviderStateMixin {
  late LiarEngine engine;
  final TextEditingController _alibiController = TextEditingController();
  late AnimationController _pulseController;
  bool _isScanning = false;
  String? _selectedVote;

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
    engine = LiarEngine(players: widget.players, allQuestions: firebaseService.guessTheLiarQuestionPairs);
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _alibiController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _advance() {
    HapticFeedback.mediumImpact();
    setState(() => engine.nextState());
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 600;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF1E3FF),
              Color(0xFFD8BCFF),
              Color(0xFF9B63E8),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Ambient glows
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
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40.0 : 24.0,
                      vertical: isDesktop ? 36.0 : 24.0,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      switchInCurve: Curves.easeOutCubic,
                      child: _buildPhaseUI(),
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

  Widget _buildPhaseUI() {
    switch (engine.phase) {
      case LiarPhase.setup: return _buildSetup(key: const ValueKey("setup"));
      case LiarPhase.scanning: return _buildScanner(key: const ValueKey("scan"));
      case LiarPhase.secret: return _buildAlibiInput(key: const ValueKey("input"));
      case LiarPhase.pass: return _buildPassScreen(key: const ValueKey("pass"));
      case LiarPhase.interrogation: return _buildInterrogation(key: const ValueKey("interrogation"));
      case LiarPhase.voting: return _buildVotingGrid(key: const ValueKey("vote"));
      case LiarPhase.results: return _buildResults(key: const ValueKey("results"));
      case LiarPhase.finalLeaderboard: return _buildFinalLeaderboard(key: const ValueKey("final"));
    }
  }

  // --- 🏆 FINAL LEADERBOARD ---
  Widget _buildFinalLeaderboard({required Key key}) {
    var sortedPlayers = List.from(widget.players);
    sortedPlayers.sort((a, b) => (engine.scores[b] ?? 0).compareTo(engine.scores[a] ?? 0));
    String winner = sortedPlayers.first;

    return Column(
      key: key,
      children: [
        _buildHeader("CAMPAIGN COMPLETE", "ULTIMATE OPERATIVE"),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
          ),
          child: Column(
            children: [
              const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFB800), size: 64),
              const SizedBox(height: 16),
              Text(
                winner.toUpperCase(),
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)),
              ),
              const SizedBox(height: 6),
              Text(
                "${engine.scores[winner]} TOTAL POINTS",
                style: const TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: sortedPlayers.length,
            itemBuilder: (context, i) {
              String p = sortedPlayers[i];
              final emoji = _getEmojiForIndex(i);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.0),
                ),
                child: Row(
                  children: [
                    Text("#${i + 1}", style: const TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w900)),
                    const SizedBox(width: 14),
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                        ),
                        shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        p.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)),
                      ),
                    ),
                    Text(
                      "${engine.scores[p]} PTS",
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900),
                    )
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn("RETURN TO HQ", () => AppNavigation.goHome(context)),
      ],
    );
  }

  // --- 🛠️ SETUP ---
  Widget _buildSetup({required Key key}) {
    return Column(
      key: key,
      children: [
        _buildHeader("NEURAL LINK", "SETUP GAME"),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total rounds',
                    style: TextStyle(color: Color(0xFF2F0A68), fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    '${engine.totalRounds} rounds',
                    style: const TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFFFFB800),
                  inactiveTrackColor: const Color(0x33805AB8),
                  trackHeight: 6,
                  thumbColor: const Color(0xFFFFB800),
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                ),
                child: Slider(
                  value: engine.totalRounds.toDouble(),
                  min: 1, max: 10, divisions: 9,
                  onChanged: (v) => setState(() => engine.totalRounds = v.toInt()),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        _buildActionBtn("ESTABLISH CONNECTION", () => setState(() => engine.startNewRound())),
      ],
    );
  }

  // --- 👁️ SCANNER ---
  Widget _buildScanner({required Key key}) {
    return Column(
      key: key,
      children: [
        _buildHeader("IDENTITY CHECK", "SCAN OPERATIVE"),
        const Spacer(),
        Text(
          widget.players[engine.currentPlayerIndex].toUpperCase(),
          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68), letterSpacing: 2),
        ),
        const SizedBox(height: 48),
        GestureDetector(
          onLongPressStart: (_) {
            HapticFeedback.heavyImpact();
            setState(() => _isScanning = true);
          },
          onLongPressEnd: (_) {
            setState(() => _isScanning = false);
            _advance();
          },
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) => Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.40),
                border: Border.all(color: _isScanning ? const Color(0xFF8B5CF6) : Colors.white.withOpacity(0.50), width: 2),
                boxShadow: [
                  if (_isScanning)
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withOpacity(0.24 * _pulseController.value),
                      blurRadius: 40,
                      spreadRadius: 10,
                    )
                ],
              ),
              child: Icon(
                Icons.fingerprint_rounded,
                size: 80,
                color: _isScanning ? const Color(0xFF8B5CF6) : const Color(0x99805AB8),
              ),
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  // --- 📝 ALIBI INPUT ---
  Widget _buildAlibiInput({required Key key}) {
    bool isLiar = engine.currentPlayerIndex == engine.liarIndex;
    return ListView(
      key: key,
      physics: const BouncingScrollPhysics(),
      children: [
        _buildHeader("MISSION BRIEF", "ENCRYPTED DATA"),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isLiar ? const Color(0xFFEF4444).withOpacity(0.50) : const Color(0x66FFFFFF),
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              Text(
                isLiar ? "INFILTRATOR OBJECTIVE" : "INTEL SUBJECT",
                style: TextStyle(
                  color: isLiar ? const Color(0xFFEF4444) : const Color(0xFF8B5CF6),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isLiar ? engine.currentPair.liar.toUpperCase() : engine.currentPair.original.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xEEF7EEFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x33805AB8), width: 1.0),
          ),
          child: TextField(
            controller: _alibiController,
            style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: "TYPE YOUR ALIBI...",
              hintStyle: TextStyle(color: Color(0x99805AB8)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 18),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildActionBtn("UPLOAD & PURGE", () {
          if (_alibiController.text.trim().isEmpty) return;
          engine.playerAnswers[widget.players[engine.currentPlayerIndex]] = _alibiController.text.trim();
          _alibiController.clear();
          _advance();
        }),
      ],
    );
  }

  // --- 🕵️ INTERROGATION ---
  Widget _buildInterrogation({required Key key}) {
    return Column(
      key: key,
      children: [
        _buildHeader("FIELD REPORT", "VOTING SOON"),
        const SizedBox(height: 20),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: engine.playerAnswers.entries.map((e) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.key.toUpperCase(),
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      e.value,
                      style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn("INITIATE VOTE", _advance),
      ],
    );
  }

  // --- 🗳️ VOTING GRID ---
  Widget _buildVotingGrid({required Key key}) {
    final selfIndex = engine.currentPlayerIndex;
    final otherPlayers = widget.players.where((p) => p != widget.players[selfIndex]).toList();

    return Column(
      key: key,
      children: [
        _buildHeader("IDENTIFY TARGET", "VOTER: ${widget.players[selfIndex].toUpperCase()}"),
        const SizedBox(height: 24),
        Expanded(
          child: GridView.count(
            physics: const BouncingScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: otherPlayers.map((p) {
              bool isSelected = _selectedVote == p;
              final pIndex = widget.players.indexOf(p);
              final emoji = _getEmojiForIndex(pIndex);

              return GestureDetector(
                onTap: () => setState(() => _selectedVote = p),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0x338B5CF6) : const Color(0x66FFFFFF),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF8B5CF6) : const Color(0x66FFFFFF),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                          ),
                          shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(emoji, style: const TextStyle(fontSize: 20)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        p.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2F0A68), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: _buildActionBtn("CAST VOTE", () {
            if (_selectedVote != null) {
              engine.votes[widget.players[selfIndex]] = _selectedVote!;
              _selectedVote = null;
              _advance();
            }
          }),
        ),
      ],
    );
  }

  // --- 📊 ROUND RESULTS ---
  Widget _buildResults({required Key key}) {
    return Column(
      key: key,
      children: [
        _buildHeader("DEBRIEFING", "THE LIAR WAS ${widget.players[engine.liarIndex].toUpperCase()}"),
        const SizedBox(height: 24),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: widget.players.map((p) {
              final pIndex = widget.players.indexOf(p);
              final emoji = _getEmojiForIndex(pIndex);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.0),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                        ),
                        shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        p.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)),
                      ),
                    ),
                    Text(
                      "${engine.scores[p]} PTS",
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900),
                    )
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn(
          engine.currentRound < engine.totalRounds ? "NEXT MISSION" : "VIEW FINAL STANDINGS",
          () {
            if (engine.currentRound < engine.totalRounds) {
              setState(() {
                engine.currentRound++;
                engine.startNewRound();
              });
            } else {
              setState(() => engine.phase = LiarPhase.finalLeaderboard);
            }
          },
        ),
      ],
    );
  }

  // --- ✋ PASS SCREEN ---
  Widget _buildPassScreen({required Key key}) {
    final nextPlayerName = widget.players[engine.currentPlayerIndex + 1];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LumePrivacyScreen(
        playerName: nextPlayerName.toUpperCase(),
        playerIndex: engine.currentPlayerIndex + 1,
        playerCount: widget.players.length,
        palette: null,
        onReveal: _advance,
      ),
    );
  }

  Widget _buildHeader(String title, String sub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.45),
                  border: Border.all(color: Colors.white.withOpacity(0.50)),
                ),
                child: const Center(
                  child: Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2F0C7A), size: 18),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF76539B),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    sub,
                    style: const TextStyle(
                      color: Color(0xFF2F0A68),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      fontFamily: LumeTypography.headingFamily,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE66D), Color(0xFFFFB800)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33FFB800),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFF2B0759), fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1.0),
        ),
      ),
    );
  }
}
