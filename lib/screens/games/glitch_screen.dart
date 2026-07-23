import 'package:flutter/material.dart';
import '../../core/navigation.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'dart:ui';
import '../../core/theme/lume_typography.dart';
import '../../widgets/game/lume_privacy_screen.dart';
import '../../widgets/game/lume_role_reveal_card.dart';

class GlitchScreen extends StatefulWidget {
  final List<String> players;
  const GlitchScreen({super.key, required this.players});

  @override
  State<GlitchScreen> createState() => _GlitchScreenState();
}

class _GlitchScreenState extends State<GlitchScreen> {
  String _phase = 'reveal'; 
  int _playerIndex = 0;
  bool _isDataVisible = false;
  
  late String _glitchPlayer;
  late Map<String, String> _currentLogic;
  String? _votedPlayer;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  final List<Map<String, String>> _logicBank = [
    {"cat": "NATURE", "rule": "Must be able to survive underwater"},
    {"cat": "FOOD", "rule": "Typically served hot"},
    {"cat": "OBJECTS", "rule": "Made primarily of metal"},
    {"cat": "ACTION", "rule": "Something you do at a gym"},
    {"cat": "BRANDS", "rule": "They sell food or drinks"},
    {"cat": "PLACES", "rule": "Places where you must be quiet"},
    {"cat": "CLOTHING", "rule": "Items worn on your feet"},
    {"cat": "TECH", "rule": "Devices that have a screen"},
    {"cat": "EXCUSES", "rule": "Something people say when they are running late"},
    {"cat": "SOCIAL MEDIA", "rule": "Something people do just to look cool in photos"},
    {"cat": "PETTY", "rule": "Something that isn't illegal but is very annoying"},
    {"cat": "AWKWARD", "rule": "Something you do when you forget someone's name"},
    {"cat": "LIES", "rule": "A 'white lie' people tell to avoid hurting feelings"},
    {"cat": "MORNINGS", "rule": "The first thing you do when you wake up"},
    {"cat": "LAZINESS", "rule": "Something you do to avoid cleaning your room"},
    {"cat": "FORGOTTEN", "rule": "Something you always lose inside your own house"},
    {"cat": "GROCERIES", "rule": "Something you always buy but never finish eating"},
    {"cat": "FRIDGE", "rule": "Something that stays in the fridge way too long"},
    {"cat": "CHORES", "rule": "The most boring household task"},
    {"cat": "BEDTIME", "rule": "Something that keeps you awake when you should be sleeping"},
    {"cat": "BATTERY", "rule": "Something you do when your phone hits 5%"},
    {"cat": "GUILTY PLEASURES", "rule": "A food you love that others think is weird"},
    {"cat": "FAST FOOD", "rule": "Something you eat when you are in a rush"},
    {"cat": "SPICY", "rule": "A food that makes your eyes water"},
    {"cat": "DINING OUT", "rule": "Something that makes a restaurant great"},
    {"cat": "SNACKS", "rule": "Something you can't stop eating once you start"},
    {"cat": "BREAKFAST", "rule": "Something you only eat in the morning"},
    {"cat": "CHEAP EATS", "rule": "Something that tastes amazing even if it's cheap"},
    {"cat": "VACATION", "rule": "The first thing you do when you get to a hotel"},
    {"cat": "AIRPORTS", "rule": "Something that always causes a delay at security"},
    {"cat": "ROAD TRIPS", "rule": "The most annoying habit of a passenger"},
    {"cat": "SIGHTSEEING", "rule": "A place tourists go that is actually a bit boring"},
    {"cat": "SOUVENIRS", "rule": "Something you buy on holiday that stays on a shelf forever"},
    {"cat": "PACKING", "rule": "Something you always pack but never actually use"},
    {"cat": "MOVIES", "rule": "A movie trope that everyone is tired of"},
    {"cat": "SPOILERS", "rule": "A movie that has a very famous surprise ending"},
    {"cat": "CONCERTS", "rule": "Something people do at a live show that is annoying"},
    {"cat": "VILLAINS", "rule": "A movie villain that is actually kind of cool"},
    {"cat": "NOSTALGIA", "rule": "A toy from your childhood that you still have"},
    {"cat": "CELEBRITIES", "rule": "Someone who is famous for a very specific talent"},
    {"cat": "USELESS", "rule": "A gadget that was a total waste of money"},
    {"cat": "SMARTPHONES", "rule": "An app that you use every single day"},
    {"cat": "OFFICE", "rule": "Something you keep on a desk for decoration"},
    {"cat": "LUXURY", "rule": "Something people buy just to show off"},
    {"cat": "RETRO", "rule": "Something your parents used that is now 'old school'"},
    {"cat": "SUPERPOWERS", "rule": "A superpower that would actually be very inconvenient"},
    {"cat": "NIGHTMARES", "rule": "A common fear like spiders or heights"},
    {"cat": "WEALTH", "rule": "The first thing you would buy if you won the lottery"},
    {"cat": "TIME TRAVEL", "rule": "A time period you would hate to live in"},
    {"cat": "SURVIVAL", "rule": "The most important item for a desert island"},
    {"cat": "WISHES", "rule": "Something you would ask a genie for that isn't money"},
    {"cat": "FASHION", "rule": "A clothing trend that looks ridiculous now"},
    {"cat": "SCHOOL", "rule": "A subject you think is actually useful in real life"},
    {"cat": "SKILLS", "rule": "Something you wish you could learn instantly"},
    {"cat": "DEBATES", "rule": "A topic that will divide a room of friends in seconds"},
    {"cat": "DREAMS", "rule": "A job that sounds fun but is actually hard work"},
    {"cat": "MYSTERY", "rule": "Something that is still a secret to most people"},
    {"cat": "WEATHER", "rule": "Something you do only when it's raining outside"},
    {"cat": "HOBBIES", "rule": "A hobby that is very expensive to start"},
    {"cat": "TRANSPORT", "rule": "The most uncomfortable way to travel"},
    {"cat": "ANIMALS", "rule": "An animal that would make a terrible pet"},
    {"cat": "SPACE", "rule": "Something you would find on another planet"},
    {"cat": "CELEBRATIONS", "rule": "Something that happens at every birthday party"},
    {"cat": "KITCHEN", "rule": "The most dangerous tool in the kitchen"},
    {"cat": "MESSY", "rule": "Something that is impossible to keep clean"},
    {"cat": "SOUNDS", "rule": "A noise that is extremely satisfying to hear"},
    {"cat": "SMELLS", "rule": "A smell that reminds you of your childhood"},
    {"cat": "STATIONERY", "rule": "Something you find in a pencil case"},
    {"cat": "GAMES", "rule": "A game that always ends in an argument"},
    {"cat": "GIFTS", "rule": "The worst gift you could receive for your birthday"},
    {"cat": "WINTER", "rule": "Something you wear only when it's freezing"},
    {"cat": "SUMMER", "rule": "The best way to stay cool on a hot day"},
    {"cat": "FEARS", "rule": "Something people are afraid of for no reason"},
    {"cat": "TALENTS", "rule": "A party trick that always impresses people"},
    {"cat": "DESSERT", "rule": "A sweet treat that is better than the main meal"},
    {"cat": "SHOPPING", "rule": "Something you buy and immediately regret"},
    {"cat": "CLEANING", "rule": "Something you only clean when guests are coming"},
    {"cat": "RELAXING", "rule": "The best way to spend a Sunday afternoon"},
    {"cat": "LUCK", "rule": "Something people do for good luck"},
    {"cat": "BOTTLES", "rule": "Something you would find a message in"},
    {"cat": "COLLECTIONS", "rule": "Something people collect as a hobby"},
    {"cat": "DANGER", "rule": "Something you are told 'never to touch'"},
    {"cat": "MUSIC", "rule": "A musical instrument that is very hard to play"},
    {"cat": "FRUITS", "rule": "A fruit that is very hard to peel"},
    {"cat": "VEGETABLES", "rule": "A vegetable that kids usually hate"},
    {"cat": "DENTIST", "rule": "Something you do to avoid going to the dentist"},
    {"cat": "LIBRARY", "rule": "Something you are not allowed to do in a library"},
    {"cat": "MUSEUM", "rule": "Something you would see in a history museum"},
    {"cat": "CAMPING", "rule": "The most important thing to bring on a camping trip"},
    {"cat": "STREETS", "rule": "Something you see in a busy city center"},
    {"cat": "GARDEN", "rule": "Something you find under a rock"},
    {"cat": "PICNIC", "rule": "A food that is perfect for a picnic"},
    {"cat": "FAIRYTALES", "rule": "A character found in most bedtime stories"},
    {"cat": "CIRCUS", "rule": "Something you would see at a circus performance"},
    {"cat": "RECORDS", "rule": "A world record that sounds impossible to break"},
    {"cat": "INVENTIONS", "rule": "An invention that changed the world forever"},
    {"cat": "DREAMS", "rule": "Something that only happens in your dreams"},
    {"cat": "OCEAN", "rule": "Something you find at the very bottom of the sea"},
    {"cat": "ART", "rule": "Something a famous painter would use"},
    {"cat": "ROBOTS", "rule": "A task you wish a robot could do for you"}
  ];

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    final rand = Random();
    _glitchPlayer = widget.players[rand.nextInt(widget.players.length)];
    _currentLogic = _logicBank[rand.nextInt(_logicBank.length)];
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
    switch (_phase) {
      case 'reveal': return _buildRevealPhase();
      case 'action': return _buildActionPhase();
      case 'result': return _buildResultPhase();
      default: return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildRevealPhase() {
    String currentPlayer = widget.players[_playerIndex];
    bool isGlitch = currentPlayer == _glitchPlayer;

    if (!_isDataVisible) {
      return LumePrivacyScreen(
        playerName: currentPlayer,
        playerIndex: _playerIndex,
        playerCount: widget.players.length,
        palette: null,
        onReveal: () {
          HapticFeedback.mediumImpact();
          setState(() => _isDataVisible = true);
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
                role: isGlitch ? "GLITCH" : "NORMAL",
                description: isGlitch 
                    ? "CATEGORY: ${_currentLogic['cat']}\n\nCORRUPTED! You are the glitch. Blend in and guess the logic rule." 
                    : "CATEGORY: ${_currentLogic['cat']}\n\nLOGIC RULE: ${_currentLogic['rule']}",
                imageAsset: isGlitch ? 'assets/images/games/mafia.png' : 'assets/images/games/agent.png',
                color: isGlitch ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                revealed: true,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Player ${_playerIndex + 1} of ${widget.players.length}',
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
              onTap: () {
                setState(() {
                  _isDataVisible = false;
                  if (_playerIndex < widget.players.length - 1) {
                    _playerIndex++;
                  } else {
                    _phase = 'action';
                  }
                });
              },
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
                      'Encrypt & Continue',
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

  Widget _buildActionPhase() {
    return Column(
      children: [
        _buildHeader("GLITCH ACTIVE", "IDENTIFY THE ANOMALY"),
        const Spacer(),
        Container(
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
            children: const [
              Icon(Icons.radar_rounded, size: 64, color: Color(0xFFEF4444)),
              SizedBox(height: 18),
              Text(
                "All Systems share your data word. Go around and say a word matching the rule. Spot the Glitch!",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF2F0A68), fontSize: 16, height: 1.4, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const Spacer(),
        Expanded(
          flex: 2,
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemCount: widget.players.length,
            itemBuilder: (context, index) {
              final player = widget.players[index];
              final emoji = _getEmojiForIndex(index);

              return GestureDetector(
                onTap: () => setState(() { _votedPlayer = player; _phase = 'result'; }),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0x66FFFFFF),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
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
      ],
    );
  }

  Widget _buildResultPhase() {
    bool win = _votedPlayer == _glitchPlayer;
    Color resultColor = win ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          win ? Icons.verified_user_rounded : Icons.cancel_rounded,
          size: 84,
          color: resultColor,
        ),
        const SizedBox(height: 20),
        Text(
          win ? "GLITCH PURGED" : "SYSTEM CRASH",
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: resultColor,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          win ? "The corrupted player has been isolated." : "The Glitch successfully bypassed the system.",
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF76539B), fontSize: 15, fontWeight: FontWeight.w800),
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
              const Text("DECRYPTED DATA", style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              const Divider(height: 24, color: Color(0x33805AB8)),
              Text(
                "THE GLITCH: $_glitchPlayer", 
                style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w900, fontSize: 18),
              ),
              const SizedBox(height: 12),
              Text(
                "THE RULE: ${_currentLogic['rule']}", 
                style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.w900, fontSize: 18),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),
        _buildActionBtn("RETURN TO HQ", () => AppNavigation.goHome(context)),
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

  Widget _buildActionBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 60,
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
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFF2B0759), fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 0.5),
        ),
      ),
    );
  }
}
