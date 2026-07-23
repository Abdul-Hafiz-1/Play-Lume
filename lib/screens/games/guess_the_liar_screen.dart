import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'dart:ui';
import 'package:flutter/services.dart';

import '../../services/firebase_service.dart';
import '../../models/game_model.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';

class GuessTheLiarGameScreen extends StatefulWidget {
  final String roomCode;
  final String gameId;

  const GuessTheLiarGameScreen({super.key, required this.roomCode, required this.gameId});

  @override
  State<GuessTheLiarGameScreen> createState() => _GuessTheLiarGameScreenState();
}

class _GuessTheLiarGameScreenState extends State<GuessTheLiarGameScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _answerController = TextEditingController();
  bool _isLoading = false;
  String? _selectedPlayerToVote;
  bool _isQuestionRevealed = false;

  late AnimationController _scannerController;
  late Animation<double> _scannerAnimation;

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
    _scannerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _scannerAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scannerController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _answerController.dispose();
    _scannerController.dispose();
    super.dispose();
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
            // Ambient Glows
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
              child: StreamBuilder<DocumentSnapshot>(
                stream: firebaseService.getRoomStream(widget.roomCode),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
                  }

                  final roomData = snapshot.data!.data() as Map<String, dynamic>;
                  final String currentUserId = firebaseService.userId ?? '';
                  final List<dynamic> players = roomData['players'] ?? [];
                  final Map<String, dynamic>? me = players.firstWhereOrNull((p) => p['userId'] == currentUserId);

                  if (me == null) {
                    return const Center(
                      child: Text("RECONNECTING...", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.bold)),
                    );
                  }

                  final String phase = roomData['gamePhase'] ?? 'answering';
                  final int currentRound = roomData['currentRound'] ?? 1;
                  final int totalRounds = roomData['totalRounds'] ?? 5;

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 40.0 : 24.0,
                          vertical: isDesktop ? 36.0 : 24.0,
                        ),
                        child: Column(
                          children: [
                            _buildHeader(currentRound, totalRounds),
                            const SizedBox(height: 24),
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 400),
                                child: _buildPhaseUI(phase, roomData, me, players),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int round, int total) {
    return Row(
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
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F2F0C7A),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Icon(Icons.close_rounded, color: Color(0xFF2F0C7A), size: 18),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Guess the Liar",
                style: TextStyle(
                  color: Color(0xFF2F0A68),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontFamily: LumeTypography.headingFamily,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                "Round $round of $total",
                style: const TextStyle(
                  color: Color(0xFF76539B),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFamily: LumeTypography.bodyFamily,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhaseUI(String phase, Map<String, dynamic> roomData, Map<String, dynamic> me, List<dynamic> players) {
    switch (phase) {
      case 'answering':
        return _buildAnsweringPhase(roomData, me);
      case 'discussing':
        return _buildDiscussingPhase(roomData, players);
      case 'voting':
        return _buildVotingPhase(roomData, players, me);
      case 'reveal':
        return _buildRevealPhase(roomData, players, me);
      case 'roundResults':
        return _buildRoundResults(roomData, players, me);
      case 'gameOver':
        return _buildGameOver(roomData, players);
      default:
        return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildAnsweringPhase(Map<String, dynamic> roomData, Map<String, dynamic> me) {
    bool hasAnswered = (me['answer'] as String? ?? '').isNotEmpty;
    int round = roomData['currentRound'] ?? 1;

    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        const SizedBox(height: 20),
        GestureDetector(
          onLongPressStart: (_) {
            HapticFeedback.mediumImpact();
            setState(() => _isQuestionRevealed = true);
          },
          onLongPressEnd: (_) {
            setState(() => _isQuestionRevealed = false);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: _isQuestionRevealed ? const Color(0x99F1E3FF) : const Color(0x66FFFFFF),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _isQuestionRevealed ? const Color(0xFF8B5CF6) : const Color(0x66FFFFFF),
                width: 1.2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F2F0C7A),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  _isQuestionRevealed ? "ACCESS GRANTED" : "HOLD TO DECRYPT INTEL",
                  style: TextStyle(
                    color: _isQuestionRevealed ? const Color(0xFF8B5CF6) : const Color(0xFF76539B),
                    letterSpacing: 2,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _isQuestionRevealed
                      ? Text(
                          me['question']?.toUpperCase() ?? "",
                          key: const ValueKey("intel_visible"),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2F0A68),
                            height: 1.2,
                          ),
                        )
                      : Icon(
                          Icons.security_rounded,
                          key: const ValueKey("intel_locked"),
                          color: const Color(0xFF76539B).withOpacity(0.5),
                          size: 44,
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        if (!hasAnswered) ...[
          Container(
            key: ValueKey("GTL_Input_Round_$round"),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xEEF7EEFF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x33805AB8), width: 1.0),
            ),
            child: TextField(
              controller: _answerController,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: "TRANSMIT YOUR ALIBI...",
                hintStyle: TextStyle(color: Color(0x99805AB8)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
          const SizedBox(height: 36),
          GestureDetector(
            onLongPressStart: (_) {
              HapticFeedback.heavyImpact();
              _scannerController.repeat(reverse: true);
            },
            onLongPressEnd: (_) async {
              _scannerController.stop();
              _scannerController.reset();
              if (_answerController.text.trim().isEmpty) return;

              setState(() => _isLoading = true);
              HapticFeedback.vibrate();
              await firebaseService.submitAnswer(widget.roomCode, firebaseService.userId!, _answerController.text.trim());
              if (mounted) setState(() => _isLoading = false);
            },
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.40),
                        border: Border.all(color: Colors.white.withOpacity(0.50), width: 2),
                      ),
                      child: const Icon(Icons.fingerprint_rounded, color: Color(0xFF8B5CF6), size: 54),
                    ),
                    AnimatedBuilder(
                      animation: _scannerAnimation,
                      builder: (context, child) {
                        return Positioned(
                          top: 22 + (_scannerAnimation.value * 54),
                          child: Opacity(
                            opacity: _scannerController.isAnimating ? 1 : 0,
                            child: Container(
                              height: 3,
                              width: 54,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFB800),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFB800).withOpacity(0.8),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  "HOLD TO SCAN & TRANSMIT",
                  style: TextStyle(
                    color: Color(0xFF76539B),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ] else
          _buildStatusCard("DATA SECURED", "SIGNAL ENCRYPTED...", Icons.lock_rounded, const Color(0xFF8B5CF6)),
      ],
    );
  }

  Widget _buildDiscussingPhase(Map<String, dynamic> roomData, List<dynamic> players) {
    bool isHost = roomData['hostId'] == firebaseService.userId;

    return Column(
      children: [
        const Text(
          "INTERROGATION TRANSCRIPT",
          style: TextStyle(
            color: Color(0xFF76539B),
            letterSpacing: 1.5,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final p = players[index];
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
                      "SUBJECT: ${p['nickname'].toUpperCase()}",
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 11, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p['answer'] ?? "NO STATEMENT",
                      style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (isHost)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _buildActionBtn("INITIATE VOTING", () => firebaseService.nextPhase(widget.roomCode, 'voting')),
          ),
      ],
    );
  }

  Widget _buildVotingPhase(Map<String, dynamic> roomData, List<dynamic> players, Map<String, dynamic> me) {
    bool hasVoted = me['votedFor'] != null;
    final otherPlayers = players.where((p) => p['userId'] != firebaseService.userId).toList();

    if (hasVoted) return _buildStatusCard("VOTE CAST", "WAITING FOR JURY...", Icons.how_to_vote_rounded, const Color(0xFF8B5CF6));

    return Column(
      children: [
        const Text(
          "IDENTIFY THE EMBREACHER",
          style: TextStyle(
            color: Color(0xFF76539B),
            letterSpacing: 1.5,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemCount: otherPlayers.length,
            itemBuilder: (context, index) {
              final p = otherPlayers[index];
              bool isSelected = _selectedPlayerToVote == p['userId'];
              final emoji = _getEmojiForIndex(index);

              return GestureDetector(
                onTap: () => setState(() => _selectedPlayerToVote = p['userId']),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0x338B5CF6) : const Color(0x66FFFFFF),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF8B5CF6) : const Color(0x66FFFFFF),
                      width: 1.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F2F0C7A),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Squircle badge
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: ContinuousRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        p['nickname'].toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: _buildActionBtn("STAMP AS SUSPECT", () async {
            if (_selectedPlayerToVote == null) return;
            await firebaseService.submitVote(widget.roomCode, firebaseService.userId!, _selectedPlayerToVote!);
          }),
        ),
      ],
    );
  }

  Widget _buildRevealPhase(Map<String, dynamic> roomData, List<dynamic> players, Map<String, dynamic> me) {
    bool? liarCaught = roomData['liarCaught'];
    final actualLiar = players.firstWhereOrNull((p) => p['isLiar'] == true);
    bool isHost = roomData['hostId'] == firebaseService.userId;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          liarCaught == true ? Icons.gavel_rounded : Icons.warning_amber_rounded,
          size: 80,
          color: liarCaught == true ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        ),
        const SizedBox(height: 20),
        Text(
          liarCaught == true ? "TARGET NEUTRALIZED" : "SECURITY BREACH",
          style: TextStyle(
            color: liarCaught == true ? const Color(0xFF10B981) : const Color(0xFFEF4444),
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 32),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
          ),
          child: Column(
            children: [
              const Text(
                "THE ACTUAL EMBREACHER WAS:",
                style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5),
              ),
              const SizedBox(height: 12),
              Text(
                actualLiar?['nickname']?.toUpperCase() ?? "UNKNOWN",
                style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 30, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        if (isHost) _buildActionBtn("VIEW MISSION LOGS", () => firebaseService.nextPhase(widget.roomCode, 'roundResults')),
      ],
    );
  }

  Widget _buildRoundResults(Map<String, dynamic> roomData, List<dynamic> players, Map<String, dynamic> me) {
    bool isHost = roomData['hostId'] == firebaseService.userId;
    List<dynamic> sortedPlayers = List.from(players);
    sortedPlayers.sort((a, b) => (b['score'] ?? 0).compareTo(a['score'] ?? 0));

    return Column(
      children: [
        const Text(
          "MISSION DEBRIEF",
          style: TextStyle(
            color: Color(0xFF76539B),
            letterSpacing: 2,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: sortedPlayers.length,
            itemBuilder: (context, index) {
              final p = sortedPlayers[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.0),
                ),
                child: ListTile(
                  leading: Text(
                    "#${index + 1}",
                    style: const TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w900),
                  ),
                  title: Text(
                    p['nickname'],
                    style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900),
                  ),
                  trailing: Text(
                    "${p['score']} PTS",
                    style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900),
                  ),
                ),
              );
            },
          ),
        ),
        if (isHost)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _buildActionBtn("NEXT MISSION", () {
              if ((roomData['currentRound'] ?? 1) >= (roomData['totalRounds'] ?? 3)) {
                firebaseService.nextPhase(widget.roomCode, 'gameOver');
              } else {
                firebaseService.nextRound(widget.roomCode, widget.gameId);
              }
            }),
          ),
      ],
    );
  }

  Widget _buildGameOver(Map<String, dynamic> roomData, List<dynamic> players) {
    List<dynamic> sortedPlayers = List.from(players);
    sortedPlayers.sort((a, b) => (b['score'] ?? 0).compareTo(a['score'] ?? 0));
    final winner = sortedPlayers.first;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFB800), size: 84),
        const SizedBox(height: 20),
        const Text(
          "CAMPAIGN COMPLETE",
          style: TextStyle(color: Color(0xFF76539B), letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          winner['nickname'].toUpperCase(),
          style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 36, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 40),
        _buildActionBtn("RETURN TO BASE", () => AppNavigation.goHome(context)),
      ],
    );
  }

  Widget _buildActionBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: _isLoading ? null : onTap,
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
        child: _isLoading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF2B0759)))
            : Text(
                label,
                style: const TextStyle(color: Color(0xFF2B0759), fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1.0),
              ),
      ),
    );
  }

  Widget _buildStatusCard(String title, String sub, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2F0C7A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 44),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5),
          ),
          const SizedBox(height: 8),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
