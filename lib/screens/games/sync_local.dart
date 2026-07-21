import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/navigation.dart';
import 'package:flutter/services.dart';
import '../../services/firebase_service.dart';
import '../../core/theme/lume_typography.dart';
import '../../widgets/game/lume_privacy_screen.dart';

class LocalSyncGameScreen extends StatefulWidget {
  final List<String> players;

  const LocalSyncGameScreen({super.key, required this.players});

  @override
  State<LocalSyncGameScreen> createState() => _LocalSyncGameScreenState();
}

class _LocalSyncGameScreenState extends State<LocalSyncGameScreen> with TickerProviderStateMixin {
  int _currentRound = 1;
  double _totalRounds = 3.0;
  int _currentPlayerIndex = 0;
  bool _isSetupPhase = true;
  bool _isRevealed = false;
  bool _isGameOver = false;
  bool _isScanning = false;
  bool _waitingForPass = false;

  final List<String> _currentRoundAnswers = [];
  final Map<String, int> _totalScores = {};
  final TextEditingController _controller = TextEditingController();
  late AnimationController _scanLineController;
  late AnimationController _bgPulseController;
  String _currentCategory = "";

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
    for (var p in widget.players) _totalScores[p] = 0;
    
    _scanLineController = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _bgPulseController = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);
    
    _pullCategoryFromService();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scanLineController.dispose();
    _bgPulseController.dispose();
    super.dispose();
  }

  void _pullCategoryFromService() {
    setState(() {
      _currentCategory = (FirebaseService().syncQuestions..shuffle()).first;
    });
  }

  Future<void> _handleFingerprintScan() async {
    if (_controller.text.trim().isEmpty) return;
    setState(() => _isScanning = true);
    _scanLineController.repeat(reverse: true);
    
    HapticFeedback.heavyImpact(); 
    await Future.delayed(const Duration(milliseconds: 1200)); 
    
    if (mounted) {
      _scanLineController.stop();
      _submitData();
      setState(() => _isScanning = false);
    }
  }

  void _submitData() {
    _currentRoundAnswers.add(_controller.text.trim().toUpperCase());
    _controller.clear();
    
    setState(() {
      if (_currentPlayerIndex < widget.players.length - 1) {
        _waitingForPass = true;
      } else {
        _calculateScores();
        _isRevealed = true;
      }
    });
  }

  void _calculateScores() {
    Map<String, int> counts = {};
    for (var ans in _currentRoundAnswers) counts[ans] = (counts[ans] ?? 0) + 1;
    for (int i = 0; i < widget.players.length; i++) {
      String ans = _currentRoundAnswers[i];
      if (counts[ans]! > 1) {
        _totalScores[widget.players[i]] = (_totalScores[widget.players[i]] ?? 0) + (counts[ans]! * 10);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 600;

    return Scaffold(
      resizeToAvoidBottomInset: false,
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
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40.0 : 24.0,
                      vertical: isDesktop ? 36.0 : 24.0,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: _buildBody(),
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

  Widget _buildBody() {
    if (_isSetupPhase) return _buildSetupUI();
    if (_isGameOver) return _buildGameOverUI();
    if (_isRevealed) return _buildRevealUI();
    if (_waitingForPass) return _buildPassScreen();
    return _buildInputUI();
  }

  // --- SETUP UI ---
  Widget _buildSetupUI() {
    return Column(
      key: const ValueKey('setup'),
      children: [
        _buildHeader("NEURAL INITIALIZATION", "SETUP GAME"),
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
                    "Total rounds",
                    style: TextStyle(color: Color(0xFF2F0A68), fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    "${_totalRounds.toInt()} rounds",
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
                  value: _totalRounds,
                  min: 1, max: 10, divisions: 9,
                  onChanged: (v) => setState(() => _totalRounds = v),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        _buildActionBtn("ESTABLISH LINK", () => setState(() => _isSetupPhase = false)),
      ],
    );
  }

  // --- INPUT UI ---
  Widget _buildInputUI() {
    return ListView(
      key: const ValueKey('input'),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildHeader(
          "ROUND ${_currentRound} OF ${_totalRounds.toInt()}",
          "NODE: ${widget.players[_currentPlayerIndex].toUpperCase()}",
        ),
        const SizedBox(height: 24),
        Container(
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
                "SYNC TARGET",
                style: TextStyle(color: Color(0xFF8B5CF6), letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 20),
              Text(
                _currentCategory,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 24, fontWeight: FontWeight.w900, height: 1.2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xEEF7EEFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x33805AB8), width: 1.0),
          ),
          child: TextField(
            controller: _controller,
            obscureText: true,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 18, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: "TYPE RESPONSE...",
              hintStyle: TextStyle(color: Color(0x99805AB8), fontSize: 14),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 20),
            ),
          ),
        ),
        const SizedBox(height: 36),
        GestureDetector(
          onLongPressStart: (_) => _handleFingerprintScan(),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  if (_isScanning)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 1200),
                      builder: (context, value, child) => SizedBox(
                        width: 104, height: 104,
                        child: CircularProgressIndicator(value: value, color: const Color(0xFF8B5CF6), strokeWidth: 3),
                      ),
                    ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 84, width: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isScanning ? const Color(0xFF8B5CF6).withOpacity(0.15) : Colors.white.withOpacity(0.40),
                      border: Border.all(color: _isScanning ? const Color(0xFF8B5CF6) : Colors.white.withOpacity(0.50), width: 2),
                    ),
                    child: Icon(Icons.fingerprint_rounded, color: _isScanning ? const Color(0xFF8B5CF6) : const Color(0x99805AB8), size: 48),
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
      ],
    );
  }

  // --- PASS SCREEN ---
  Widget _buildPassScreen() {
    final nextPlayerName = widget.players[_currentPlayerIndex + 1];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LumePrivacyScreen(
        playerName: nextPlayerName.toUpperCase(),
        playerIndex: _currentPlayerIndex + 1,
        playerCount: widget.players.length,
        palette: null,
        onReveal: () {
          setState(() {
            _currentPlayerIndex++;
            _waitingForPass = false;
          });
        },
      ),
    );
  }

  // --- REVEAL UI ---
  Widget _buildRevealUI() {
    return Column(
      key: const ValueKey('reveal'),
      children: [
        _buildHeader("COHERENCE ANALYSIS", "ROUND MATCHES"),
        const SizedBox(height: 20),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: _currentRoundAnswers.asMap().entries.map((e) {
              final pIndex = e.key;
              final emoji = _getEmojiForIndex(pIndex);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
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
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.players[e.key], style: const TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(
                            e.value, 
                            style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn(
          _currentRound >= _totalRounds.toInt() ? "FINAL SUMMARY" : "NEXT ROUND", 
          () {
            if (_currentRound >= _totalRounds.toInt()) {
              setState(() => _isGameOver = true);
            } else {
              setState(() {
                _currentRound++;
                _currentPlayerIndex = 0;
                _currentRoundAnswers.clear();
                _isRevealed = false;
                _pullCategoryFromService();
              });
            }
          }
        ),
      ],
    );
  }

  // --- GAME OVER ---
  Widget _buildGameOverUI() {
    var sortedPlayers = widget.players.toList()..sort((a, b) => _totalScores[b]!.compareTo(_totalScores[a]!));
    return Column(
      key: const ValueKey('over'),
      children: [
        _buildHeader("NEURAL MASTERY", "FINAL RESULTS"),
        const SizedBox(height: 24),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: sortedPlayers.map((p) {
              final pIndex = widget.players.indexOf(p);
              final emoji = _getEmojiForIndex(pIndex);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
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
                        const SizedBox(width: 14),
                        Text(
                          p, 
                          style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 16),
                        ),
                      ],
                    ),
                    Text(
                      "${_totalScores[p]} PTS", 
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn("TERMINATE LINK", () => AppNavigation.goHome(context)),
      ],
    );
  }

  // --- HELPERS ---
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
