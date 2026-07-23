import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'dart:async';
import 'package:flutter/services.dart';

import '../../services/firebase_service.dart';
import '../../models/game_model.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';

class DontGetMeStartedGameScreen extends StatefulWidget {
  final String roomCode;
  final String gameId;

  const DontGetMeStartedGameScreen({super.key, required this.roomCode, required this.gameId});

  @override
  State<DontGetMeStartedGameScreen> createState() => _DontGetMeStartedGameScreenState();
}

class _DontGetMeStartedGameScreenState extends State<DontGetMeStartedGameScreen> {
  final List<TextEditingController> _guessControllers = List.generate(3, (_) => TextEditingController());
  final TextEditingController _rantTextController = TextEditingController();
  final TextEditingController _topicController = TextEditingController();

  Timer? _timer;
  int _secondsRemaining = 0;
  bool _isLoading = false;
  static const int _rantingTimeSeconds = 75;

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
    firebaseService.getRoomStream(widget.roomCode).listen((snapshot) {
      if (snapshot.exists) {
        Map<String, dynamic> roomData = snapshot.data() as Map<String, dynamic>;
        String gamePhase = roomData['gamePhase'] as String? ?? '';
        Timestamp? timerStartTimeStamp = roomData['timerEndTime'] as Timestamp?;

        if (gamePhase == 'guessingAndRanting' && timerStartTimeStamp != null) {
          DateTime timerEndTime = timerStartTimeStamp.toDate().add(const Duration(seconds: _rantingTimeSeconds));
          _startTimer(timerEndTime);
        } else {
          _stopTimer();
          if (_secondsRemaining != 0) setState(() => _secondsRemaining = 0);
        }
      }
    });
  }

  void _startTimer(DateTime endTime) {
    _stopTimer();
    final now = DateTime.now();
    int initialSeconds = endTime.difference(now).inSeconds;
    if (initialSeconds < 0) initialSeconds = 0;

    if (_secondsRemaining != initialSeconds) setState(() => _secondsRemaining = initialSeconds);

    if (_secondsRemaining > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) { timer.cancel(); return; }
        if (_secondsRemaining > 0) setState(() => _secondsRemaining--);
        if (_secondsRemaining <= 0) { _stopTimer(); _handleTimerEnd(); }
      });
    } else {
      _handleTimerEnd();
    }
  }

  void _stopTimer() => _timer?.cancel();

  Future<void> _handleTimerEnd() async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentReference roomRef = FirebaseFirestore.instance.collection('rooms').doc(widget.roomCode);
        DocumentSnapshot roomSnap = await transaction.get(roomRef);
        if (!roomSnap.exists) return;

        Map<String, dynamic> roomData = roomSnap.data() as Map<String, dynamic>;
        List<dynamic> players = List<dynamic>.from(roomData['players'] ?? []);
        Map<String, dynamic>? me = players.firstWhereOrNull((p) => (p as Map)['userId'] == firebaseService.userId) as Map<String, dynamic>?;

        if (me != null && (me['isRantingPlayer'] == true) && roomData['gamePhase'] == 'guessingAndRanting') {
          transaction.update(roomRef, {'gamePhase': 'reviewingGuesses'});
        }
      });
    } catch (e) {
      print("DGMS: Timer Error: $e");
    }
  }

  @override
  void dispose() {
    _stopTimer();
    for (var c in _guessControllers) { c.dispose(); }
    _rantTextController.dispose();
    _topicController.dispose();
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

                  Map<String, dynamic> roomData = snapshot.data!.data() as Map<String, dynamic>;
                  String phase = roomData['gamePhase'] ?? 'loading';
                  List<dynamic> players = List<dynamic>.from(roomData['players'] ?? []);
                  Map<String, dynamic>? me = players.firstWhereOrNull((p) => p['userId'] == firebaseService.userId);

                  if (me == null) {
                    return const Center(
                      child: Text("RECONNECTING...", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.bold)),
                    );
                  }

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
                "Don't Get Me Started",
                style: TextStyle(
                  color: Color(0xFF2F0A68),
                  fontSize: 20,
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
      case 'waitingForTopicSelection': return _buildTopicSelectionUI(roomData, me, players);
      case 'rantingPlayerSetup': return _buildSetupUI(roomData, me, players);
      case 'guessingAndRanting': return _buildRantingUI(roomData, me, players);
      case 'reviewingGuesses': return _buildReviewUI(roomData, me, players);
      case 'roundResults': return _buildRoundResultsUI(roomData, me, players);
      case 'gameOver': return _buildGameOverUI(roomData, players);
      default: return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildTopicSelectionUI(Map<String, dynamic> roomData, Map<String, dynamic> me, List<dynamic> players) {
    bool isRanter = me['isRantingPlayer'] ?? false;
    String ranterName = players.firstWhereOrNull((p) => p['userId'] == roomData['currentRantingPlayerId'])?['nickname'] ?? 'Someone';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(isRanter ? Icons.settings_voice_rounded : Icons.hearing_rounded, size: 64, color: const Color(0xFF8B5CF6)),
        const SizedBox(height: 24),
        if (isRanter) ...[
          const Text("YOU ARE ON THE SOAPBOX", style: TextStyle(color: Color(0xFF2F0A68), fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text("WHAT IS GRINDING YOUR GEARS?", style: TextStyle(color: Color(0xFF76539B), fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xEEF7EEFF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x33805AB8), width: 1.0),
            ),
            child: TextField(
              controller: _topicController,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 16, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: "ENTER RANT TOPIC...",
                hintStyle: TextStyle(color: Color(0x99805AB8)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildActionBtn("ANNOUNCE TOPIC", () async {
             if (_topicController.text.trim().isEmpty) return;
             await firebaseService.setRanterTopic(widget.roomCode, firebaseService.userId!, _topicController.text.trim());
          }),
        ] else ...[
          Text("$ranterName IS CHOOSING...", style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text("PREPARE YOUR GUESSES", style: TextStyle(color: Color(0xFF76539B), fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ],
    );
  }

  Widget _buildSetupUI(Map<String, dynamic> roomData, Map<String, dynamic> me, List<dynamic> players) {
    bool isRanter = me['isRantingPlayer'] ?? false;
    bool isReady = me['isReadyInSetupPhase'] ?? false;

    if (isReady) return _buildStatusCard("DATA TRANSMITTED", "WAITING FOR OTHERS...", Icons.cloud_done_rounded, const Color(0xFF8B5CF6));

    return Column(
      children: [
        _buildTopicBanner(roomData['topic'] ?? "UNKNOWN"),
        const SizedBox(height: 24),
        if (isRanter) ...[
          const Text("PERSONAL RANT NOTES", style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xEEF7EEFF),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0x33805AB8), width: 1.0),
              ),
              child: TextField(
                controller: _rantTextController,
                maxLines: null,
                expands: true,
                style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 15, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  hintText: "BULLET POINTS FOR YOUR RANT...",
                  hintStyle: TextStyle(color: Color(0x99805AB8)),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildActionBtn("READY TO BROADCAST", () async {
            await firebaseService.setRanterPersonalReferenceAndReady(widget.roomCode, firebaseService.userId!, _rantTextController.text.trim());
          }),
        ] else ...[
          const Text("PREDICT THEIR RANT keywords", style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xEEF7EEFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0x33805AB8), width: 1.0),
                  ),
                  child: TextField(
                    controller: _guessControllers[i],
                    style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: "GUESS KEYWORD ${i+1}...",
                      hintStyle: const TextStyle(color: Color(0x99805AB8)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildActionBtn("LOCK IN GUESSES", () async {
            List<String> g = _guessControllers.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
            if (g.isEmpty) return;
            await firebaseService.submitGuessesAndSetReady(widget.roomCode, firebaseService.userId!, g);
          }),
        ]
      ],
    );
  }

  Widget _buildRantingUI(Map<String, dynamic> roomData, Map<String, dynamic> me, List<dynamic> players) {
    bool isRanter = me['isRantingPlayer'] ?? false;
    String ranterName = players.firstWhereOrNull((p) => p['userId'] == roomData['currentRantingPlayerId'])?['nickname'] ?? 'Someone';

    return Column(
      children: [
        _buildTopicBanner(roomData['topic'] ?? "UNKNOWN"),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildPulseDot(),
            const SizedBox(width: 8),
            Text(
              _secondsRemaining > 0 ? "LIVE: $_secondsRemaining S" : "SIGNAL LOST", 
              style: TextStyle(
                color: _secondsRemaining < 10 ? const Color(0xFFEF4444) : const Color(0xFF10B981), 
                fontWeight: FontWeight.w900, 
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (isRanter) ...[
          const Text("YOUR NOTES:", style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              width: double.infinity, 
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0x66FFFFFF), 
                borderRadius: BorderRadius.circular(22), 
                border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Text(
                  roomData['rantText'] ?? "", 
                  style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 16, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic),
                ),
              ),
            ),
          ),
        ] else ...[
          Text("$ranterName IS ON THE AIR", style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          const Text("CROSS-REFERENCE YOUR GUESSES:", style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Expanded(child: _buildGuessList(me['guesses'] ?? [])),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildReviewUI(Map<String, dynamic> roomData, Map<String, dynamic> me, List<dynamic> players) {
    bool isRanter = me['isRantingPlayer'] ?? false;

    return Column(
      children: [
        const Text("POST-BROADCAST REVIEW", style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: players.length,
            itemBuilder: (context, i) {
              final p = players[i];
              if (p['isRantingPlayer'] == true) return const SizedBox.shrink();
              List<dynamic> guesses = p['guesses'] ?? [];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF), 
                  borderRadius: BorderRadius.circular(22), 
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p['nickname'].toUpperCase(), style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900, fontSize: 13)),
                    const SizedBox(height: 8),
                    ...guesses.asMap().entries.map((entry) {
                      bool isCorrect = entry.value['isCorrect'] ?? false;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          entry.value['text'], 
                          style: TextStyle(
                            color: isCorrect ? const Color(0xFF10B981) : const Color(0xFF2F0A68),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        trailing: isRanter ? IconButton(
                          icon: Icon(
                            isCorrect ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, 
                            color: isCorrect ? const Color(0xFF10B981) : const Color(0xFF76539B).withOpacity(0.5),
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            firebaseService.toggleGuessCorrectness(widget.roomCode, p['userId'], entry.key, !isCorrect);
                          },
                        ) : Icon(
                          isCorrect ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, 
                          color: isCorrect ? const Color(0xFF10B981) : const Color(0xFF76539B).withOpacity(0.5),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              );
            },
          ),
        ),
        if (isRanter)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _buildActionBtn("FINALIZE DEBRIEF", () => firebaseService.calculateAndApplyScoresDGMS(widget.roomCode)),
          ),
      ],
    );
  }

  Widget _buildTopicBanner(String topic) {
    return Container(
      width: double.infinity, 
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF), 
        borderRadius: BorderRadius.circular(22), 
        border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
      ),
      child: Column(
        children: [
          const Text("TOPIC DETECTED", style: TextStyle(color: Color(0xFF8B5CF6), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text(
            topic.toUpperCase(), 
            textAlign: TextAlign.center, 
            style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 20, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _buildPulseDot() {
    return Container(
      width: 10, 
      height: 10, 
      decoration: const BoxDecoration(
        color: Color(0xFFEF4444), 
        shape: BoxShape.circle, 
        boxShadow: [BoxShadow(color: Color(0xFFEF4444), blurRadius: 8)],
      ),
    );
  }

  Widget _buildGuessList(List<dynamic> guesses) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: guesses.length,
      itemBuilder: (context, i) => Container(
        margin: const EdgeInsets.only(bottom: 8), 
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0x66FFFFFF), 
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x66FFFFFF), width: 1.0),
        ),
        child: Text(
          guesses[i]['text'], 
          style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w700),
        ),
      ),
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

  Widget _buildRoundResultsUI(Map<String, dynamic> roomData, Map<String, dynamic> me, List<dynamic> players) {
    players.sort((a, b) => (b['score'] ?? 0).compareTo(a['score'] ?? 0));
    return Column(
      children: [
        const Text("ROUND DEBRIEF", style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: players.length, 
            itemBuilder: (context, i) {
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
                        players[i]['nickname'], 
                        style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(
                      "${players[i]['score']} PTS", 
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (me['isHost'] == true)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _buildActionBtn("NEXT ROUND", () => firebaseService.nextRound(widget.roomCode, widget.gameId)),
          ),
      ],
    );
  }

  Widget _buildGameOverUI(Map<String, dynamic> roomData, List<dynamic> players) {
    players.sort((a, b) => (b['score'] ?? 0).compareTo(a['score'] ?? 0));
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFB800), size: 84),
        const SizedBox(height: 16),
        const Text("BROADCAST OVER", style: TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2)),
        const SizedBox(height: 8),
        Text(
          players.first['nickname'].toUpperCase(), 
          style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 34, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 48),
        _buildActionBtn("EXIT", () => AppNavigation.goHome(context)),
      ],
    );
  }
}
