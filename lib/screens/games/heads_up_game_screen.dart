import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';
import 'package:wakelock_plus/wakelock_plus.dart'; 
import '../../models/heads_up_data.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';

class HeadsUpGameScreen extends StatefulWidget {
  final List<String> players;
  const HeadsUpGameScreen({super.key, required this.players});

  @override
  State<HeadsUpGameScreen> createState() => _HeadsUpGameScreenState();
}

class _HeadsUpGameScreenState extends State<HeadsUpGameScreen> with TickerProviderStateMixin {
  int _currentPlayerIndex = 0;
  int _selectedDeckIndex = 0;
  String _phase = 'selection'; 
  int _countdown = 3;
  int _timeLeft = 60;
  String _currentWord = "";
  int _score = 0;
  final List<Map<String, dynamic>> _roundLogs = [];
  final Map<String, int> _finalScores = {};

  StreamSubscription? _sensorSub;
  bool _inputLocked = false;
  double _zAxis = 0.0;
  double _yAxis = 0.0;
  late AnimationController _glowController;
  late AnimationController _orbController;
  
  Color _activeGlow = const Color(0x66FFFFFF);
  final Color _correctColor = const Color(0xFF10B981); 
  final Color _skipColor = const Color(0xFFFFB800);    
  final Color _criticalColor = const Color(0xFFEF4444);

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
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    WakelockPlus.enable(); 
    
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _orbController = AnimationController(vsync: this, duration: const Duration(seconds: 15))..repeat();
    _initSensors();
  }

  @override
  void dispose() {
    _sensorSub?.cancel();
    _glowController.dispose();
    _orbController.dispose();
    WakelockPlus.disable(); 
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _initSensors() {
    _sensorSub = accelerometerEvents.listen((event) {
      if (!mounted) return;
      if (_phase == 'playing' && !_inputLocked) {
        setState(() { _zAxis = event.z; _yAxis = event.y; });

        if (event.z > 7.0 || event.y > 7.0) {
          _handleAction(true); 
        } else if (event.z < -7.0 || event.y < -7.0) {
          _handleAction(false); 
        }
      }
    });
  }

  void _handleAction(bool correct) async {
    setState(() {
      _inputLocked = true; 
      _activeGlow = correct ? _correctColor : _skipColor;
      if (correct) _score++;
      _roundLogs.add({'word': _currentWord, 'correct': correct});
    });

    try {
      if (correct) {
        Vibration.vibrate(pattern: [0, 80, 40, 80]); 
      } else {
        Vibration.vibrate(duration: 350); 
      }
    } catch (_) {}

    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          _activeGlow = _timeLeft <= 3 ? _criticalColor : const Color(0x66FFFFFF);
          _nextWord();
          _inputLocked = false;
        });
      }
    });
  }

  void _startCountdownPhase() {
    setState(() { _phase = 'countdown'; _countdown = 3; });
    Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      if (_countdown > 1) {
        setState(() => _countdown--);
        try {
          Vibration.vibrate(duration: 80);
        } catch (_) {}
      } else {
        t.cancel();
        _startRound();
      }
    });
  }

  void _startRound() {
    setState(() { _phase = 'playing'; _timeLeft = 60; _score = 0; _roundLogs.clear(); _nextWord(); });
    Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
          if (_timeLeft <= 3) {
            try {
              Vibration.vibrate(duration: 400);
            } catch (_) {}
          }
        });
      } else {
        t.cancel();
        _finalScores[widget.players[_currentPlayerIndex]] = _score;
        setState(() => _phase = 'debrief');
      }
    });
  }

  void _moveToNextStep() {
    _finalScores[widget.players[_currentPlayerIndex]] = _score;

    if (_currentPlayerIndex < widget.players.length - 1) {
      setState(() {
        _currentPlayerIndex++;
        _phase = 'selection'; 
        _score = 0; 
        _roundLogs.clear(); 
      });
    } else {
      setState(() => _phase = 'final_leaderboard');
    }
  }

  void _nextWord() {
    List<String> deck;
    if (HeadsUpData.decks[_selectedDeckIndex].category == "RANDOM MIX") {
      deck = HeadsUpData.getAllWords();
    } else {
      deck = HeadsUpData.decks[_selectedDeckIndex].words;
    }
    setState(() => _currentWord = (List.from(deck)..shuffle()).first);
  }

  @override
  Widget build(BuildContext context) {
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
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: _buildPhaseUI(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhaseUI() {
    switch (_phase) {
      case 'selection': return _buildDossierSelection();
      case 'countdown': return Center(child: Text("$_countdown", style: const TextStyle(fontSize: 100, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68))));
      case 'playing': return _buildGameplay();
      case 'debrief': return _buildDebrief();
      case 'final_leaderboard': return _buildFinalLeaderboard();
      default: return const SizedBox();
    }
  }

  Widget _buildGameplay() {
    bool isCritical = _timeLeft <= 3;
    final width = MediaQuery.of(context).size.width;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "$_timeLeft", 
            style: TextStyle(
              fontSize: 26, 
              color: isCritical ? _criticalColor : const Color(0xFF76539B), 
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, _) => Container(
              width: width * 0.72,
              height: 150,
              decoration: BoxDecoration(
                color: const Color(0x66FFFFFF),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: _activeGlow != const Color(0x66FFFFFF) ? _activeGlow : const Color(0x66FFFFFF),
                  width: 2.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (_activeGlow != const Color(0x66FFFFFF) ? _activeGlow : const Color(0x0F2F0C7A)).withOpacity(0.30 * _glowController.value), 
                    blurRadius: 20, 
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _currentWord, 
                  textAlign: TextAlign.center, 
                  style: TextStyle(
                    fontSize: _currentWord.length > 10 ? 32 : 46, 
                    fontWeight: FontWeight.w900, 
                    color: const Color(0xFF2F0A68),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebrief() {
    var correct = _roundLogs.where((l) => l['correct']).toList();
    var skipped = _roundLogs.where((l) => !l['correct']).toList();

    return Column(
      children: [
        _buildHeader("MISSION REPORT: ${widget.players[_currentPlayerIndex]}"),
        const SizedBox(height: 6),
        Text(
          "$_score SECURED", 
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            children: [
              _buildDebriefColumn("INTEL SECURED", correct, _correctColor),
              const SizedBox(width: 14),
              _buildDebriefColumn("INTEL LOST", skipped, _skipColor),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _buildActionBtn(
          (_currentPlayerIndex < widget.players.length - 1) 
              ? "READY NEXT OPERATIVE" 
              : "VIEW FINAL RANKINGS", 
          _moveToNextStep,
        ),
      ],
    );
  }

  Widget _buildDebriefColumn(String title, List<Map<String, dynamic>> items, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0x66FFFFFF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x66FFFFFF), width: 1.0),
        ),
        child: Column(
          children: [
            Text(
              title, 
              style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, i) => Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      items[i]['word'], 
                      style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 13, fontWeight: FontWeight.w800),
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

  Widget _buildHeader(String title) {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.45),
              border: Border.all(color: Colors.white.withOpacity(0.50)),
            ),
            child: const Center(
              child: Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2F0C7A), size: 14),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: Color(0xFF76539B),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildActionBtn(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 48, 
        width: double.infinity,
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
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text, 
            style: const TextStyle(color: Color(0xFF2B0759), fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.5),
          ),
        ),
      ),
    );
  }

  Widget _buildDossierSelection() {
    return Column(
      children: [
        _buildHeader("SELECT INTEL: ${widget.players[_currentPlayerIndex]}"),
        const SizedBox(height: 10),
        Expanded(
          child: PageView.builder(
            itemCount: HeadsUpData.decks.length,
            onPageChanged: (i) => setState(() => _selectedDeckIndex = i),
            itemBuilder: (context, i) {
              final deck = HeadsUpData.decks[i];
              bool selected = _selectedDeckIndex == i;
              return AnimatedScale(
                scale: selected ? 1.0 : 0.85,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  width: 240,
                  decoration: BoxDecoration(
                    color: const Color(0x66FFFFFF),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: selected ? const Color(0xFF8B5CF6) : const Color(0x66FFFFFF),
                      width: 1.2,
                    ),
                    boxShadow: selected ? const [
                      BoxShadow(
                        color: Color(0x1F8B5CF6),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ] : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(deck.icon, style: const TextStyle(fontSize: 48)),
                      const SizedBox(height: 8),
                      Text(
                        deck.category, 
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        _buildActionBtn("INITIALIZE NEURAL LINK", () => _startCountdownPhase()),
      ],
    );
  }

  Widget _buildFinalLeaderboard() {
    final sorted = _finalScores.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      children: [
        _buildHeader("FINAL RANKINGS"),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: sorted.length,
            itemBuilder: (context, i) {
              final entry = sorted[i];
              final pIndex = widget.players.indexOf(entry.key);
              final emoji = _getEmojiForIndex(pIndex);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.0),
                ),
                child: Row(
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
                        entry.key.toUpperCase(), 
                        style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(
                      "${entry.value} PTS", 
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900),
                    )
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        _buildActionBtn("TERMINATE SESSION", () => AppNavigation.goHome(context)),
      ],
    );
  }
}
