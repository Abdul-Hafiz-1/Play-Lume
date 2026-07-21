import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart'; 
import 'dart:ui'; 

import '../../services/firebase_service.dart';
import '../../models/game_model.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';

class SyncGameScreen extends StatefulWidget {
  final String roomCode;
  final String gameId;

  const SyncGameScreen({super.key, required this.roomCode, required this.gameId});

  @override
  State<SyncGameScreen> createState() => _SyncGameScreenState();
}

class _SyncGameScreenState extends State<SyncGameScreen> {
  final TextEditingController _answerController = TextEditingController();
  bool _isLoading = false;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentGame = games.firstWhere((g) => g.id == widget.gameId, orElse: () => games.first);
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
              child: StreamBuilder<DocumentSnapshot>(
                stream: firebaseService.getRoomStream(widget.roomCode),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
                  }

                  final roomData = snapshot.data!.data() as Map<String, dynamic>;
                  final String currentUserId = firebaseService.userId ?? '';
                  final String gamePhase = roomData['gamePhase'] ?? 'answering'; 
                  final int currentRound = roomData['currentRound'] ?? 1;
                  final int totalRounds = roomData['totalRounds'] ?? 5;

                  final List<dynamic> players = roomData['players'] ?? [];
                  final Map<String, dynamic>? currentPlayer = players.firstWhereOrNull((p) => p['userId'] == currentUserId);

                  if (currentPlayer == null) {
                    return const Center(
                      child: Text("Reconnecting...", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.bold)),
                    );
                  }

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
                            _buildHeader(currentGame.name, currentRound, totalRounds),
                            const SizedBox(height: 16),
                            _buildTopStats(widget.roomCode, currentPlayer['score'] ?? 0),
                            const SizedBox(height: 24),
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 400),
                                child: _buildPhaseUI(gamePhase, roomData, currentPlayer),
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

  Widget _buildHeader(String title, int round, int total) {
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
              Text(
                title,
                style: const TextStyle(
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

  Widget _buildTopStats(String code, int score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2F0C7A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "DATA STREAM",
                style: TextStyle(color: Color(0xFF76539B), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
              ),
              const SizedBox(height: 2),
              Text(
                code,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF2F0A68)),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                "SYNC RATE",
                style: TextStyle(color: Color(0xFF76539B), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
              ),
              const SizedBox(height: 2),
              Text(
                '$score PTS',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF8B5CF6)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseUI(String phase, Map<String, dynamic> roomData, Map<String, dynamic> currentPlayer) {
    switch (phase) {
      case 'answering':
        return _buildAnsweringSyncUI(roomData, currentPlayer);
      case 'revealingAnswersSync':
        return _buildRevealingAnswersSyncUI(roomData, currentPlayer);
      case 'roundResults':
        return _buildRoundResultsSyncUI(roomData, currentPlayer);
      case 'gameOver':
        return _buildGameOverUI(context, roomData);
      default:
        return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildAnsweringSyncUI(Map<String, dynamic> roomData, Map<String, dynamic> currentPlayer) {
    String currentQuestion = roomData['currentQuestionText'] ?? 'INITIALIZING CATEGORY...';
    bool hasAnswered = currentPlayer['isReadyInSyncPhase'] ?? false;

    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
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
              const Text(
                "INPUT CATEGORY", 
                style: TextStyle(color: Color(0xFF8B5CF6), letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 20),
              Text(
                currentQuestion.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24, 
                  fontWeight: FontWeight.w900, 
                  color: Color(0xFF2F0A68),
                  letterSpacing: 0.5,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        if (!hasAnswered) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xEEF7EEFF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x33805AB8), width: 1.0),
            ),
            child: TextField(
              controller: _answerController,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 18, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: "TYPE YOUR RESPONSE...",
                hintStyle: TextStyle(color: Color(0x99805AB8), fontSize: 14),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 20),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildActionBtn("SUBMIT TO NEURAL LINK", _submitAnswerSync),
        ] else 
          _buildStatusCard("RESPONSE ENCRYPTED", "WAITING FOR OTHER DATA NODES...", Icons.check_circle_outline_rounded, const Color(0xFF10B981)),
      ],
    );
  }

  Widget _buildRevealingAnswersSyncUI(Map<String, dynamic> roomData, Map<String, dynamic> currentPlayer) {
    List<dynamic> players = List<dynamic>.from(roomData['players'] ?? []);
    bool isHost = roomData['hostId'] == firebaseService.userId;

    Map<String, List<String>> groups = {};
    for (var p in players) {
      String ans = (p['answerSync'] ?? "No Answer").toString().toLowerCase().trim();
      if(ans.isNotEmpty) groups.putIfAbsent(ans, () => []).add(p['nickname']);
    }

    return Column(
      children: [
        const Text(
          "NEURAL COHERENCE", 
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF76539B), letterSpacing: 2),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: groups.entries.map((entry) {
              bool isMatch = entry.value.length > 1;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: isMatch ? const Color(0x3310B981) : const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isMatch ? const Color(0xFF10B981).withOpacity(0.50) : const Color(0x66FFFFFF),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '"${entry.key.toUpperCase()}"', 
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF2F0A68)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isMatch ? const Color(0xFF10B981).withOpacity(0.12) : Colors.white.withOpacity(0.40),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "${entry.value.length} NODES", 
                        style: TextStyle(
                          color: isMatch ? const Color(0xFF10B981) : const Color(0xFF76539B), 
                          fontSize: 10, 
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        if (isHost)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _buildActionBtn("CONTINUE TO LOGS", () => firebaseService.nextPhase(widget.roomCode, 'roundResults')),
          ),
      ],
    );
  }

  Widget _buildRoundResultsSyncUI(Map<String, dynamic> roomData, Map<String, dynamic> currentPlayer) {
    List<dynamic> players = List<dynamic>.from(roomData['players'] ?? []);
    bool isHost = roomData['hostId'] == firebaseService.userId;
    players.sort((a, b) => (b['score'] ?? 0).compareTo(a['score'] ?? 0));

    return Column(
      children: [
        const Text(
          "SYNC RANKINGS", 
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF76539B), letterSpacing: 2),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final pIndex = index;
              final emoji = _getEmojiForIndex(pIndex);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.0),
                ),
                child: ListTile(
                  leading: Text(
                    "#${index + 1}", 
                    style: const TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w900),
                  ),
                  title: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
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
                          players[index]['nickname'], 
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                  trailing: Text(
                    "${players[index]['score']} PTS", 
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
            child: _buildActionBtn(
              (roomData['currentRound'] ?? 1) >= (roomData['totalRounds'] ?? 3) ? "FINAL RESULTS" : "NEXT ROUND",
              () {
                if ((roomData['currentRound'] ?? 1) >= (roomData['totalRounds'] ?? 3)) {
                  firebaseService.nextPhase(widget.roomCode, 'gameOver');
                } else {
                  firebaseService.nextRound(widget.roomCode, widget.gameId);
                }
              },
            ),
          ),
      ],
    );
  }

  Widget _buildGameOverUI(BuildContext context, Map<String, dynamic> roomData) {
    List<dynamic> players = List<dynamic>.from(roomData['players'] ?? []);
    players.sort((a, b) => (b['score'] ?? 0).compareTo(a['score'] ?? 0));
    final winner = players.first;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.emoji_events_rounded, size: 84, color: Color(0xFFFFB800)),
        const SizedBox(height: 24),
        const Text(
          "NEURAL SYNC COMPLETE", 
          style: TextStyle(color: Color(0xFF76539B), letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          winner['nickname'].toUpperCase(), 
          style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 36, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        const Text(
          "HIGHEST COHERENCE RATE", 
          style: TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900, fontSize: 13),
        ),
        const SizedBox(height: 48),
        _buildActionBtn("DISCONNECT LINK", () => AppNavigation.goHome(context)),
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

  Future<void> _submitAnswerSync() async {
    if (_answerController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await firebaseService.submitAnswerSync(
        widget.roomCode,
        firebaseService.userId ?? '',
        _answerController.text.trim(),
      );
      _answerController.clear();
    } catch (e) {
      print("Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
