import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart'; 
import 'package:flutter/services.dart';

import '../../services/firebase_service.dart';
import '../../models/game_model.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';

class MostLikelyToScreen extends StatefulWidget {
  final String roomCode;
  final String gameId;

  const MostLikelyToScreen({super.key, required this.roomCode, required this.gameId});

  @override
  State<MostLikelyToScreen> createState() => _MostLikelyToScreenState();
}

class _MostLikelyToScreenState extends State<MostLikelyToScreen> {
  String? _selectedPlayerId;
  bool _isLoading = false;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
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

                  final String phase = roomData['gamePhase'] ?? 'votingMLT';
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
                            _buildHeader(currentRound, totalRounds, me['score'] ?? 0),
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

  Widget _buildHeader(int round, int total, int score) {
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
                "Most Likely To...",
                style: TextStyle(
                  color: Color(0xFF2F0A68),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontFamily: LumeTypography.headingFamily,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                "Round $round of $total  •  $score PTS",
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
      case 'votingMLT': return _buildVotingPhase(roomData, me, players);
      case 'revealMLT': return _buildRevealPhase(roomData, players);
      case 'gameOver': return _buildGameOver(players);
      default: return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildVotingPhase(Map<String, dynamic> roomData, Map<String, dynamic> me, List<dynamic> players) {
    bool hasVoted = me['votedFor'] != null;
    int round = roomData['currentRound'] ?? 1;

    if (hasVoted) return _buildStatusCard("VOTE ENCRYPTED", "WAITING FOR SOCIAL CONSENSUS...", Icons.radar_rounded, const Color(0xFF8B5CF6));

    return Column(
      key: ValueKey("MLT_Input_Round_$round"),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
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
              const Text("INQUIRY", style: TextStyle(color: Color(0xFF8B5CF6), letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.w900)),
              const SizedBox(height: 18),
              Text(
                roomData['currentQuestionText']?.toUpperCase() ?? "LOADING...",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68), height: 1.2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final p = players[index];
              bool isSelected = _selectedPlayerId == p['userId'];
              final emoji = _getEmojiForIndex(index);

              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _selectedPlayerId = p['userId']);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0x338B5CF6) : const Color(0x66FFFFFF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF8B5CF6) : const Color(0x66FFFFFF),
                      width: 1.2,
                    ),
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
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          p['nickname'].toUpperCase(), 
                          style: TextStyle(
                            color: const Color(0xFF2F0A68), 
                            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700, 
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Icon(
                        isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, 
                        color: isSelected ? const Color(0xFF8B5CF6) : const Color(0x99805AB8), 
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn("LOCK IN NOMINATION", () async {
          if (_selectedPlayerId == null) return;
          setState(() => _isLoading = true);
          await firebaseService.submitVoteMLT(widget.roomCode, firebaseService.userId!, _selectedPlayerId!);
          setState(() => _isLoading = false);
        }),
      ],
    );
  }

  Widget _buildRevealPhase(Map<String, dynamic> roomData, List<dynamic> players) {
    bool isHost = roomData['hostId'] == firebaseService.userId;
    var sorted = List.from(players);
    sorted.sort((a, b) => (b['votesReceived'] ?? 0).compareTo(a['votesReceived'] ?? 0));
    int maxVotes = sorted.first['votesReceived'] ?? 0;
    String winnerNames = sorted.where((p) => p['votesReceived'] == maxVotes).map((p) => p['nickname']).join(" & ");

    return Column(
      children: [
        const Text("GROUP CONSENSUS", style: TextStyle(color: Color(0xFF76539B), letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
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
              Text(
                winnerNames.toUpperCase(), 
                textAlign: TextAlign.center, 
                style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Text(
                "$maxVotes VOTES RECEIVED", 
                style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text("DISTRIBUTION LOGS", style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final p = players[index];
              double percent = players.isEmpty ? 0 : (p['votesReceived'] ?? 0) / players.length;
              final emoji = _getEmojiForIndex(index);

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                            ),
                            shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text(emoji, style: const TextStyle(fontSize: 14)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            p['nickname'].toUpperCase(), 
                            style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 13, fontWeight: FontWeight.w900),
                          ),
                        ),
                        Text(
                          "${p['votesReceived'] ?? 0} Votes", 
                          style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 13, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: percent,
                        backgroundColor: Colors.white.withOpacity(0.40),
                        color: const Color(0xFF8B5CF6),
                        minHeight: 6,
                      ),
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
            child: _buildActionBtn("CONTINUE", () async {
              if ((roomData['currentRound'] ?? 1) >= (roomData['totalRounds'] ?? 5)) {
                await firebaseService.nextPhase(widget.roomCode, 'gameOver');
              } else {
                await firebaseService.nextRound(widget.roomCode, widget.gameId);
              }
            }),
          ),
      ],
    );
  }

  Widget _buildGameOver(List<dynamic> players) {
    players.sort((a, b) => (b['score'] ?? 0).compareTo(a['score'] ?? 0));
    return Column(
      children: [
        const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFB800), size: 84),
        const SizedBox(height: 16),
        const Text("FINAL PROFILE", style: TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2)),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final emoji = _getEmojiForIndex(index);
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
                        players[index]['nickname'].toUpperCase(), 
                        style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(
                      "${players[index]['score']} PTS", 
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900),
                    )
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn("TERMINATE SESSION", () => AppNavigation.goHome(context)),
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
    return Center(
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: const Color(0x66FFFFFF),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 54), 
            const SizedBox(height: 16),
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
            const SizedBox(height: 8),
            Text(sub, style: const TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
