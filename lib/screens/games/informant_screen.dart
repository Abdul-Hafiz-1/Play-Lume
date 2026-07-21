import 'package:flutter/material.dart';
import '../../core/navigation.dart';
import 'dart:math';
import 'dart:async';
import '../../core/theme/lume_typography.dart';
import '../../widgets/game/lume_privacy_screen.dart';
import '../../widgets/game/lume_role_reveal_card.dart';

class InformantScreen extends StatefulWidget {
  final List<String> players;

  const InformantScreen({super.key, required this.players});

  @override
  State<InformantScreen> createState() => _InformantScreenState();
}

class _InformantScreenState extends State<InformantScreen> {
  String _gamePhase = 'reveal'; 
  int _currentPlayerIndex = 0;
  bool _isRoleRevealed = false;
  
  late String _witness;
  late String _informant;
  late String _secretWord;
  late String _secretTell;
  String? _selectedPlayerToArrest;
  bool _wordWasGuessed = false;

  Timer? _timer;
  int _timeLeft = 180; 

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  final List<String> _words = [
    "A Roomba (Robot Vacuum)",
    "A Venus Flytrap",
    "A Sizzling Fajita Plate",
    "A Polaroid Camera",
    "An Electric Eel",
    "A Lava Lamp",
    "A Rickshaw (Auto)",
    "A Durian Fruit",
    "A Time Capsule",
    "A Weighted Blanket",
    "A Popcorn Machine",
    "A VR Headset",
    "A Pufferfish",
    "A Hot Air Balloon",
    "A Leaky Faucet",
    "A Magic Lamp",
    "A Rubik's Cube",
    "A Solar Panel",
    "A Squeaky Floorboard",
    "A Bermuda Triangle",
    "A Trojan Horse",
    "A Crystal Ball",
    "A Stick of Cotton Candy",
    "An Origami Crane",
    "A Sourdough Starter",
    "A Pothole",
    "A Trampoline",
    "A Cuckoo Clock",
    "A Wind Chime",
    "A Hammerhead Shark",
    "A Megaphone",
    "A Firefly",
    "A Cactus",
    "A Sloth",
    "A Venus de Milo",
    "A Sarcophagus",
    "A Newton's Cradle",
    "A Kaleidoscope",
    "A Hoverboard",
    "A Mechanical Pencil",
    "A Fidget Spinner",
    "A Walkie-Talkie",
    "A Metal Detector",
    "A Smoke Machine",
    "A Disco Ball",
    "A Jack-in-the-Box",
    "A Pogo Stick",
    "A Gumball Machine",
    "A Harmonica",
    "A Swiss Army Knife",
    "A Sandcastle",
    "A Giant Sequoia Tree",
    "A Glacier",
    "A Coral Reef",
    "A Black Hole",
    "A Satellite Dish",
    "A Morse Code Key",
    "A Typewriter",
    "A Sundial",
    "A Hourglass",
    "A Compass",
    "A Weather Vane",
    "A Lightning Rod",
    "A Tesla Coil",
    "A Microscope",
    "A Stethoscope",
    "A Geiger Counter",
    "A 3D Printer",
    "A Drone",
    "A Spaceship Console",
    "A Submarine Periscope",
    "A Vault Door",
    "A Guillotine (Paper Cutter)",
    "A Mechanical Bull",
    "A Water Fountain",
    "A Treadmill",
    "A Pinball Machine",
    "A Claw Machine",
    "A Jukebox",
    "A Grand Piano",
    "A Bagpipe",
    "A Didgeridoo",
    "A Boombox",
    "A Record Player",
    "A Megaphone",
    "A Flare Gun",
    "A Smoke Signal",
    "A carrier Pigeon",
    "A Message in a Bottle",
    "A Scarecrow",
    "A Totem Pole",
    "A Gargoyle",
    "A Moai Statue (Easter Island)",
    "A Great Wall",
    "A Drawbridge",
    "A Portcullis",
    "A Guillotine",
    "A Guillotine (Paper Cutter)",
    "A Swiss Army Knife",
    "A Pocket Watch",
    "A Fountain Pen",
    "A Wax Seal",
    "A Quill",
    "A Parchment Scroll",
    "A Rosetta Stone",
    "A Fossil",
    "A Meteorite",
    "A Moon Rock"
  ];

  final List<String> _tells = [
    "You must cough slightly every time someone says the word 'Liar'.",
    "You must check your watch (or wrist) at least three times in one minute.",
    "You must slowly rotate your phone on the table until it's perfectly straight.",
    "You must lean back and put both hands behind your head for ten seconds.",
    "You must yawn, but try to hide it poorly with your hand.",
    "You must nod aggressively while someone is giving a really bad explanation.",
    "You must wipe your phone screen on your shirt very intensely.",
    "You must squint at one player like you can't see them clearly.",
    "You must fix your hair using the phone screen as a mirror.",
    "You must tap a rhythm on the table with your fingers until someone looks at you.",
    "You must take a very long, loud sip of your drink.",
    "You must suddenly sit up very straight as if you just remembered something.",
    "You must point at someone else's shoes and then quickly look away.",
    "You must pick up an object near you and inspect it like it's a museum artifact.",
    "You must clear your throat loudly before you start speaking.",
    "You must end one of your sentences by saying '...allegedly'.",
    "You must repeat the last three words of whatever the person before you said.",
    "You must start your explanation with 'To be perfectly honest with you...'",
    "You must use a person's full name (e.g., 'Okay, Salman...') instead of just a nickname.",
    "You must say 'Interesting...' after every time the Informant speaks.",
    "You must answer a question by saying 'That is a very technical question.'",
    "You must try to fit the word 'Pineapple' into a sentence without it sounding weird.",
    "You must whisper your answer first, then say it at normal volume.",
    "You must sigh deeply before answering any question.",
    "You must say 'Wait, what was the question again?' at least twice.",
    "You must laugh at a joke that wasn't actually funny.",
    "You must use a very fancy word that doesn't quite fit the conversation.",
    "You must start a sentence with 'Back in my day...' (even if you're a kid).",
    "You must say 'I read about this online' to justify one of your hints.",
    "You must high-five the person next to you for no reason.",
    "You must mirror the exact sitting posture of the person sitting opposite you.",
    "You must look at the door every time you hear a faint noise.",
    "You must clap your hands once and say 'Right then!' before you speak.",
    "You must give a 'thumbs up' to the Informant after they give a hint.",
    "You must whisper something to the person next to you that is totally irrelevant.",
    "You must act like you have a very itchy eyebrow for the whole round.",
    "You must try to get everyone to do a 'fist bump' at some point.",
    "You must pretend to forget the name of the game you are currently playing.",
    "You must look at someone's forehead instead of their eyes while talking to them.",
    "You must mention a specific Gulf city (Dubai/Riyadh/Jeddah) in a hint.",
    "You must complain about the 'Mangalore heat' regardless of where you actually are.",
    "You must ask someone else if they can smell something burning.",
    "You must stand up for 5 seconds to 'stretch' and then sit back down.",
    "You must hum a tiny bit of a song while you are 'thinking'.",
    "You must close one eye while listening to someone else's alibi.",
    "You must look at the ceiling and count to three out loud.",
    "You must touch both your ears at the exact same time.",
    "You must touch your chin into your shirt for a second.",
    "You must pretend to have a sudden, silent sneeze.",
    "You must adjust your chair loudly.",
    "You must say 'That's exactly what a Liar would say' to the person on your left.",
    "You must blink very rapidly for five seconds.",
    "You must try to count how many buttons are on someone else's shirt.",
    "You must cover your mouth with both hands while someone else is talking.",
    "You must snap your fingers and say 'I knew it!'",
    "You must ask 'Is it my turn?' even when it clearly isn't.",
    "You must pretend to be out of breath for one sentence.",
    "You must use your hands to describe the size of something invisible.",
    "You must mention a 'friend of a friend' who told you a secret.",
    "You must finish your turn by saying 'Over and out.'"
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initializeGame() {
    if (widget.players.length < 4) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("The Informant requires at least 4 players!")));
        Navigator.pop(context);
      });
      return;
    }

    final random = Random();
    List<String> shuffledPlayers = List.from(widget.players)..shuffle(random);
    _witness = shuffledPlayers[0];
    _informant = shuffledPlayers[1];
    _secretWord = _words[random.nextInt(_words.length)];
    _secretTell = _tells[random.nextInt(_tells.length)];

    _gamePhase = 'reveal';
    _currentPlayerIndex = 0;
    _isRoleRevealed = false;
    _selectedPlayerToArrest = null;
    _wordWasGuessed = false;
    _timeLeft = 180;
  }

  void _nextPlayerOrPhase() {
    setState(() {
      _isRoleRevealed = false;
      if (_currentPlayerIndex < widget.players.length - 1) {
        _currentPlayerIndex++;
      } else {
        _gamePhase = 'interrogation';
        _startTimer();
      }
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_timeLeft > 0) {
            _timeLeft--;
          } else {
            _timer?.cancel();
          }
        });
      }
    });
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40.0 : 24.0,
                      vertical: isDesktop ? 36.0 : 24.0,
                    ),
                    child: _buildCurrentPhase(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPhase() {
    switch (_gamePhase) {
      case 'reveal': return _buildRevealPhase();
      case 'interrogation': return _buildInterrogationPhase();
      case 'vote': return _buildVotePhase();
      case 'result': return _buildResultPhase();
      default: return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildRevealPhase() {
    String currentPlayer = widget.players[_currentPlayerIndex];
    
    String roleName = "Detective";
    String roleDescription = "You do not know the secret word. Ask the Witness questions to guess it. Watch out for the Informant trying to guide you!";
    Color roleColor = const Color(0xFF10B981);

    if (currentPlayer == _witness) {
      roleName = "The Witness";
      roleDescription = "The Secret Word is:\n\n'$_secretWord'\n\nYou can only answer 'Yes', 'No', or 'I don't know' to the Detectives' questions.";
      roleColor = const Color(0xFF3B82F6);
    } else if (currentPlayer == _informant) {
      roleName = "The Informant";
      roleDescription = "The Secret Word is:\n\n'$_secretWord'\n\nSubtly help the Detectives guess it. BUT you must do this secret action during the round:\n\n$_secretTell\n\nDon't get caught!";
      roleColor = const Color(0xFFEF4444);
    }

    if (!_isRoleRevealed) {
      return LumePrivacyScreen(
        playerName: currentPlayer,
        playerIndex: _currentPlayerIndex,
        playerCount: widget.players.length,
        palette: null,
        onReveal: () {
          setState(() => _isRoleRevealed = true);
        },
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$currentPlayer, your role is',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: LumeTypography.bodyFamily,
                color: Color(0xFF76539B),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: LumeRoleRevealCard(
                role: roleName.toUpperCase(),
                description: roleDescription,
                imageAsset: currentPlayer == _witness
                    ? 'assets/images/games/witness.png'
                    : (currentPlayer == _informant
                        ? 'assets/images/games/spy.png'
                        : 'assets/images/games/agent.png'),
                color: roleColor,
                revealed: true,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Player ${_currentPlayerIndex + 1} of ${widget.players.length}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: LumeTypography.bodyFamily,
                color: Color(0xFF76539B),
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: _nextPlayerOrPhase,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 56,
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
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.visibility_off_rounded,
                      color: Color(0xFF2B0759),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Hide Identity & Continue',
                      style: TextStyle(
                        color: Color(0xFF2B0759),
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInterrogationPhase() {
    int minutes = _timeLeft ~/ 60;
    int seconds = _timeLeft % 60;
    String timeString = "$minutes:${seconds.toString().padLeft(2, '0')}";

    return Column(
      children: [
        _buildHeader("INTERROGATION", "QUESTION THE WITNESS"),
        const Spacer(),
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
                timeString, 
                style: TextStyle(
                  fontSize: 72, 
                  fontWeight: FontWeight.w900, 
                  color: _timeLeft <= 30 ? const Color(0xFFEF4444) : const Color(0xFF2F0A68),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "TIME REMAINING", 
                style: TextStyle(color: Color(0xFF76539B), letterSpacing: 1.5, fontSize: 10, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.0),
          ),
          child: Column(
            children: [
              Text(
                "$_witness is The Witness.", 
                style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 18, fontWeight: FontWeight.w900), 
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                "Detectives: Ask them Yes/No questions to figure out the secret word!", 
                style: TextStyle(color: Color(0xFF76539B), height: 1.4, fontWeight: FontWeight.w700), 
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const Spacer(),
        if (_timeLeft > 0)
          _buildActionBtn('We Guessed The Word!', () {
            _timer?.cancel();
            setState(() {
              _wordWasGuessed = true;
              _gamePhase = 'vote';
            });
          })
        else
          _buildActionBtn('Time is Up!', () {
            setState(() {
              _wordWasGuessed = false;
              _gamePhase = 'result';
            });
          }),
      ],
    );
  }

  Widget _buildVotePhase() {
    List<String> suspects = widget.players.where((p) => p != _witness).toList();

    return Column(
      children: [
        _buildHeader("WHO IS INFORMANT?", "CAST ARREST WARRANT"),
        const SizedBox(height: 12),
        const Text(
          "The word was guessed! Now the Detectives must discuss and vote. Who was secretly guiding you?", 
          style: TextStyle(color: Color(0xFF76539B), height: 1.4, fontWeight: FontWeight.w700), 
          textAlign: TextAlign.center,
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
            itemCount: suspects.length,
            itemBuilder: (context, index) {
              String player = suspects[index];
              bool isSelected = _selectedPlayerToArrest == player;
              final pIndex = widget.players.indexOf(player);
              final emoji = _getEmojiForIndex(pIndex);

              return GestureDetector(
                onTap: () => setState(() => _selectedPlayerToArrest = player),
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
                        player.toUpperCase(),
                        style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn(
          'Arrest Suspect',
          _selectedPlayerToArrest == null ? null : () {
            setState(() => _gamePhase = 'result');
          },
        ),
      ],
    );
  }

  Widget _buildResultPhase() {
    bool informantCaught = _selectedPlayerToArrest == _informant;
    
    String titleText = "";
    Color titleColor = Colors.white;
    String subtitleText = "";

    if (!_wordWasGuessed) {
      titleText = "Detectives Failed!";
      titleColor = const Color(0xFFEF4444);
      subtitleText = "You ran out of time. The secret word was '$_secretWord'.";
    } else if (informantCaught) {
      titleText = "Informant Caught!";
      titleColor = const Color(0xFF10B981);
      subtitleText = "The Detectives successfully guessed the word AND caught the Informant!";
    } else {
      titleText = "The Perfect Heist!";
      titleColor = const Color(0xFFEF4444);
      subtitleText = "The Detectives arrested $_selectedPlayerToArrest, an innocent civilian!\n\nThe Informant escapes!";
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _wordWasGuessed && informantCaught ? Icons.task_alt_rounded : Icons.warning_amber_rounded, 
          size: 84, 
          color: titleColor,
        ),
        const SizedBox(height: 20),
        Text(
          titleText, 
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: titleColor), 
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(24),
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
                subtitleText, 
                style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 16, height: 1.4, fontWeight: FontWeight.w900), 
                textAlign: TextAlign.center,
              ),
              const Divider(color: Color(0x33805AB8), height: 30),
              const Text("The Informant was:", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                _informant, 
                style: const TextStyle(color: Color(0xFFEF4444), fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 16),
              const Text("Their Secret Tell was:", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                _secretTell, 
                style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 15, fontStyle: FontStyle.italic, fontWeight: FontWeight.w700), 
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),
        _buildActionBtn('Play Again', () => setState(() => _initializeGame())),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => AppNavigation.goHome(context),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 54,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: Colors.white.withOpacity(0.40),
              border: Border.all(color: Colors.white.withOpacity(0.50)),
            ),
            child: const Text(
              'Return to Home', 
              style: TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
        ),
      ],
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

  Widget _buildActionBtn(String label, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: onTap == null
              ? null
              : const LinearGradient(
                  colors: [Color(0xFFFFE66D), Color(0xFFFFB800)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
          color: onTap == null ? const Color(0x33805AB8) : null,
          boxShadow: onTap == null
              ? null
              : const [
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
          style: TextStyle(
            color: onTap == null ? const Color(0xFF76539B) : const Color(0xFF2B0759), 
            fontWeight: FontWeight.w900, 
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
