import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../logic/dont_get_me_started_engine.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';

class LocalRantScreen extends StatefulWidget {
  final List<String> players;
  const LocalRantScreen({super.key, required this.players});

  @override
  State<LocalRantScreen> createState() => _LocalRantScreenState();
}

class _LocalRantScreenState extends State<LocalRantScreen> with TickerProviderStateMixin {
  late RantEngine engine;
  final TextEditingController _topicController = TextEditingController();
  final List<TextEditingController> _guessControllers = List.generate(3, (_) => TextEditingController());
  
  Timer? _timer;
  int _secondsRemaining = 75;
  int _currentGuesserIndex = 0;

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
    engine = RantEngine(players: widget.players);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _topicController.dispose();
    for (var c in _guessControllers) c.dispose();
    super.dispose();
  }

  void _startTimer() {
    _secondsRemaining = 75;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            _timer?.cancel();
            _advance();
          }
        });
      }
    });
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
      case RantPhase.setup: return _buildSetup(key: const ValueKey("setup"));
      case RantPhase.topicInput: return _buildTopicInput(key: const ValueKey("topic"));
      case RantPhase.groupGuessing: return _buildGuessingLoop(key: const ValueKey("guess"));
      case RantPhase.ranting: return _buildRantTimer(key: const ValueKey("rant"));
      case RantPhase.ranterReview: return _buildRanterReview(key: const ValueKey("review"));
      case RantPhase.results: return _buildResults(key: const ValueKey("results"));
    }
  }

  // --- 1. SETUP ---
  Widget _buildSetup({required Key key}) {
    return Column(
      key: key,
      children: [
        _buildHeader("NEURAL PARAMETERS", "SETUP GAME"),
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
                    "${engine.totalRounds} rounds",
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
        _buildActionBtn("INITIALIZE LINK", () => setState(() => engine.startNewRound())),
      ],
    );
  }

  // --- 2. TOPIC INPUT ---
  Widget _buildTopicInput({required Key key}) {
    final ranterName = widget.players[engine.ranterIndex];

    return Column(
      key: key,
      children: [
        _buildHeader("SECRET PROTOCOL", "RANTER: ${ranterName.toUpperCase()}"),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(24),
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
              const Text(
                "SELECT SOAPBOX TOPIC",
                style: TextStyle(color: Color(0xFF8B5CF6), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xEEF7EEFF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x33805AB8), width: 1.0),
                ),
                child: TextField(
                  controller: _topicController,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(
                    hintText: "WHAT IS THE TOPIC?", 
                    hintStyle: TextStyle(color: Color(0x99805AB8)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        _buildActionBtn("CONFIRM TOPIC", () {
          if (_topicController.text.trim().isEmpty) return;
          engine.currentTopic = _topicController.text.trim();
          _advance();
        }),
      ],
    );
  }

  // --- 3. GUESSING LOOP ---
  Widget _buildGuessingLoop({required Key key}) {
    List<String> guessers = widget.players.where((p) => p != widget.players[engine.ranterIndex]).toList();
    String currentGuesser = guessers[_currentGuesserIndex];

    return Column(
      key: key,
      children: [
        _buildHeader("GUESSING PHASE", "GUESSER: ${currentGuesser.toUpperCase()}"),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
          ),
          child: Text(
            "TOPIC: ${(engine.currentTopic ?? '').toUpperCase()}", 
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 16),
          ),
        ),
        const SizedBox(height: 20),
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
                    hintText: "GUESS KEYWORD ${i+1}", 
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
        _buildActionBtn("ENCRYPT GUESSES", () {
          engine.playerGuesses[currentGuesser] = _guessControllers.map((c) => c.text.trim()).toList();
          for (var c in _guessControllers) c.clear();
          if (_currentGuesserIndex < guessers.length - 1) {
            setState(() => _currentGuesserIndex++);
          } else {
            _currentGuesserIndex = 0;
            _startTimer();
            _advance();
          }
        }),
      ],
    );
  }

  // --- 4. RANT TIMER ---
  Widget _buildRantTimer({required Key key}) {
    final ranterName = widget.players[engine.ranterIndex];

    return Column(
      key: key,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "LIVE RANT",
          style: TextStyle(color: Color(0xFF76539B), letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        Text(
          ranterName.toUpperCase(), 
          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)),
        ),
        const SizedBox(height: 48),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(34),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "$_secondsRemaining", 
                style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: Color(0xFFEF4444)),
              ),
              const SizedBox(height: 8),
              const Text(
                "SECONDS REMAINING", 
                style: TextStyle(color: Color(0xFFEF4444), letterSpacing: 1.5, fontSize: 10, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),
        _buildActionBtn("STOP & REVIEW", () {
          _timer?.cancel();
          _advance();
        }),
      ],
    );
  }

  // --- 5. RANTER REVIEW ---
  Widget _buildRanterReview({required Key key}) {
    final ranterName = widget.players[engine.ranterIndex];

    return Column(
      key: key,
      children: [
        _buildHeader("JUDGMENT PHASE", "JUDGE: ${ranterName.toUpperCase()}"),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
          ),
          child: Text(
            "TOPIC: ${(engine.currentTopic ?? '').toUpperCase()}", 
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 15),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: engine.playerGuesses.entries.map((entry) {
              engine.correctGuesses.putIfAbsent(entry.key, () => [false, false, false]);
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
                    Text(
                      entry.key.toUpperCase(), 
                      style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.0),
                    ),
                    const SizedBox(height: 6),
                    ...List.generate(3, (i) => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        entry.value[i].isEmpty ? "NO GUESS" : entry.value[i], 
                        style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      value: engine.correctGuesses[entry.key]![i],
                      activeColor: const Color(0xFF8B5CF6),
                      onChanged: (val) => setState(() => engine.correctGuesses[entry.key]![i] = val!),
                    )),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn("FINALIZE ROUND", _advance),
      ],
    );
  }

  // --- 6. RESULTS ---
  Widget _buildResults({required Key key}) {
    return Column(
      key: key,
      children: [
        _buildHeader("ROUND DEBRIEF", "STANDINGS"),
        const SizedBox(height: 20),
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
          engine.currentRound < engine.totalRounds ? "NEXT MISSION" : "TERMINATE", 
          () {
            if (engine.currentRound < engine.totalRounds) {
              engine.currentRound++;
              engine.startNewRound();
              setState(() {});
            } else {
              AppNavigation.goHome(context);
            }
          },
        ),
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
