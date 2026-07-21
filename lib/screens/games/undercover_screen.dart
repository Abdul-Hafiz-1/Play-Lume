import 'package:flutter/material.dart';
import '../../core/navigation.dart';
import 'dart:math';
import '../../core/theme/lume_typography.dart';
import '../../widgets/game/lume_privacy_screen.dart';
import '../../widgets/game/lume_role_reveal_card.dart';

class UndercoverScreen extends StatefulWidget {
  final List<String> players;

  const UndercoverScreen({super.key, required this.players});

  @override
  State<UndercoverScreen> createState() => _UndercoverScreenState();
}

class _UndercoverScreenState extends State<UndercoverScreen> {
  String _gamePhase = 'reveal'; 
  int _currentPlayerIndex = 0;
  bool _isWordRevealed = false;
  String? _selectedPlayerToEliminate;

  late int _undercoverIndex;
  late String _civilianWord;
  late String _undercoverWord;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  final List<List<String>> _wordPairs = [
    ["Pizza", "Burger"],
    ["Hospital", "Clinic"],
    ["Movie", "Play"],
    ["Coffee", "Tea"],
    ["Apple", "Pear"],
    ["Sushi", "Sashimi"],
    ["Chocolate", "Vanilla"],
    ["Steak", "Chop"],
    ["Bread", "Toast"],
    ["Milk", "Cream"],
    ["Juice", "Soda"],
    ["Pasta", "Rice"],
    ["Donut", "Bagel"],
    ["Honey", "Syrup"],
    ["Cereal", "Oatmeal"],
    ["Taco", "Burrito"],
    ["Butter", "Cheese"],
    ["Cookie", "Brownie"],
    ["Watermelon", "Melon"],
    ["Mango", "Papaya"],
    ["Onion", "Garlic"],
    ["Salt", "Pepper"],
    ["Cake", "Cupcake"],
    ["Ice Cream", "Sorbet"],
    ["Wine", "Beer"],
    ["Soup", "Stew"],
    ["Strawberry", "Raspberry"],
    ["Ketchup", "Mustard"],
    ["Omelette", "Pancake"],
    ["Muffin", "Scone"],
    ["Laptop", "Tablet"],
    ["Phone", "Radio"],
    ["Camera", "Video"],
    ["Battery", "Charger"],
    ["Mouse", "Keyboard"],
    ["Clock", "Watch"],
    ["Mirror", "Window"],
    ["Pencil", "Pen"],
    ["Hammer", "Wrench"],
    ["Needle", "Thread"],
    ["Candle", "Lamp"],
    ["Bucket", "Bowl"],
    ["Ladder", "Stairs"],
    ["Bottle", "Flask"],
    ["Briefcase", "Backpack"],
    ["Wallet", "Purse"],
    ["Key", "Lock"],
    ["Soap", "Shampoo"],
    ["Towel", "Blanket"],
    ["Pillow", "Cushion"],
    ["Helmet", "Cap"],
    ["Spoon", "Fork"],
    ["Plate", "Tray"],
    ["Guitar", "Violin"],
    ["Piano", "Organ"],
    ["Trumpet", "Flute"],
    ["Drums", "Cymbals"],
    ["Speaker", "Headphone"],
    ["Remote", "Switch"],
    ["Compass", "Map"],
    ["Dog", "Wolf"],
    ["Cat", "Tiger"],
    ["Lion", "Leopard"],
    ["Horse", "Zebra"],
    ["Elephant", "Mammoth"],
    ["Eagle", "Falcon"],
    ["Shark", "Dolphin"],
    ["Whale", "Orca"],
    ["Snake", "Lizard"],
    ["Frog", "Toad"],
    ["Bee", "Wasp"],
    ["Spider", "Scorpion"],
    ["Forest", "Jungle"],
    ["Mountain", "Hill"],
    ["Ocean", "Sea"],
    ["River", "Stream"],
    ["Lake", "Pond"],
    ["Desert", "Dunes"],
    ["Rain", "Snow"],
    ["Thunder", "Lightning"],
    ["Sun", "Star"],
    ["Moon", "Planet"],
    ["Flower", "Bush"],
    ["Tree", "Plant"],
    ["Grass", "Moss"],
    ["Cloud", "Fog"],
    ["Wind", "Storm"],
    ["Canyon", "Valley"],
    ["Cave", "Tunnel"],
    ["Island", "Reef"],
    ["School", "College"],
    ["Library", "Bookstore"],
    ["Office", "Studio"],
    ["Gym", "Stadium"],
    ["Park", "Garden"],
    ["Museum", "Gallery"],
    ["Mall", "Market"],
    ["Bank", "ATM"],
    ["Hotel", "Motel"],
    ["Church", "Temple"],
    ["Castle", "Palace"],
    ["Bridge", "Tower"],
    ["Airport", "Station"],
    ["Garage", "Shed"],
    ["Kitchen", "Pantry"],
    ["Bedroom", "Attic"],
    ["Basement", "Cellar"],
    ["Balcony", "Porch"],
    ["Theater", "Cinema"],
    ["Farm", "Ranch"],
    ["Car", "Truck"],
    ["Bike", "Scooter"],
    ["Plane", "Jet"],
    ["Boat", "Ship"],
    ["Train", "Metro"],
    ["Rocket", "Shuttle"],
    ["Taxi", "Uber"],
    ["Bus", "Coach"],
    ["Passport", "Visa"],
    ["Ticket", "Token"],
    ["Anchor", "Sail"],
    ["Wheel", "Tire"],
    ["Engine", "Motor"],
    ["Shirt", "Blouse"],
    ["Pants", "Jeans"],
    ["Dress", "Skirt"],
    ["Jacket", "Coat"],
    ["Shoes", "Boots"],
    ["Socks", "Stockings"],
    ["Gloves", "Mittens"],
    ["Scarf", "Tie"],
    ["Belt", "Suspenders"],
    ["Hat", "Beanie"],
    ["Ring", "Bracelet"],
    ["Necklace", "Earring"],
    ["Glasses", "Contacts"],
    ["Suit", "Tuxedo"],
    ["Sneakers", "Sandals"],
    ["Soccer", "Rugby"],
    ["Tennis", "Badminton"],
    ["Baseball", "Cricket"],
    ["Golf", "Hockey"],
    ["Skiing", "Skating"],
    ["Boxing", "Karate"],
    ["Yoga", "Pilates"],
    ["Chess", "Checkers"],
    ["Poker", "Blackjack"],
    ["Painting", "Drawing"],
    ["Dancing", "Singing"],
    ["Fishing", "Hunting"],
    ["Running", "Cycling"],
    ["Surfing", "Sailing"],
    ["Bowling", "Darts"]
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    final random = Random();
    _undercoverIndex = random.nextInt(widget.players.length);
    
    final pair = _wordPairs[random.nextInt(_wordPairs.length)];
    if (random.nextBool()) {
      _civilianWord = pair[0];
      _undercoverWord = pair[1];
    } else {
      _civilianWord = pair[1];
      _undercoverWord = pair[0];
    }

    _gamePhase = 'reveal';
    _currentPlayerIndex = 0;
    _isWordRevealed = false;
    _selectedPlayerToEliminate = null;
  }

  void _nextPlayerOrPhase() {
    setState(() {
      _isWordRevealed = false;
      if (_currentPlayerIndex < widget.players.length - 1) {
        _currentPlayerIndex++;
      } else {
        _gamePhase = 'discuss';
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
      case 'reveal':
        return _buildRevealPhase();
      case 'discuss':
        return _buildDiscussPhase();
      case 'vote':
        return _buildVotePhase();
      case 'result':
        return _buildResultPhase();
      default:
        return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildRevealPhase() {
    String currentPlayerName = widget.players[_currentPlayerIndex];
    String currentWord = (_currentPlayerIndex == _undercoverIndex) ? _undercoverWord : _civilianWord;

    if (!_isWordRevealed) {
      return LumePrivacyScreen(
        playerName: currentPlayerName,
        playerIndex: _currentPlayerIndex,
        playerCount: widget.players.length,
        palette: null,
        onReveal: () {
          setState(() => _isWordRevealed = true);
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
              '$currentPlayerName, your role is',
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
                role: "OPERATIVE",
                description: "Your secret code word is:\n\n$currentWord",
                imageAsset: 'assets/images/games/agent.png',
                color: const Color(0xFF8B5CF6),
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
                      'Hide Word & Continue',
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

  Widget _buildDiscussPhase() {
    return Column(
      children: [
        _buildHeader("DISCUSSION", "DEBRIEFING TIME"),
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
              Icon(Icons.forum_rounded, size: 64, color: Color(0xFF8B5CF6)),
              SizedBox(height: 18),
              Text(
                "Take turns saying exactly ONE word to describe your secret code without giving it away completely.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF2F0A68), fontSize: 16, height: 1.4, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const Spacer(),
        _buildActionBtn('Ready to Vote', () => setState(() => _gamePhase = 'vote')),
      ],
    );
  }

  Widget _buildVotePhase() {
    return Column(
      children: [
        _buildHeader("WHO IS UNDERCOVER?", "DISCUSS & ACCUSE"),
        const SizedBox(height: 24),
        Expanded(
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
              String player = widget.players[index];
              bool isSelected = _selectedPlayerToEliminate == player;
              final emoji = _getEmojiForIndex(index);

              return GestureDetector(
                onTap: () => setState(() => _selectedPlayerToEliminate = player),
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
          'Eliminate Player',
          _selectedPlayerToEliminate == null ? null : () {
            setState(() => _gamePhase = 'result');
          },
        ),
      ],
    );
  }

  Widget _buildResultPhase() {
    String undercoverName = widget.players[_undercoverIndex];
    bool undercoverCaught = _selectedPlayerToEliminate == undercoverName;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          undercoverCaught ? Icons.task_alt_rounded : Icons.warning_amber_rounded, 
          size: 84, 
          color: undercoverCaught ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        ),
        const SizedBox(height: 20),
        Text(
          undercoverCaught ? "Undercover Caught!" : "Undercover Escaped!", 
          style: TextStyle(
            fontSize: 34, 
            fontWeight: FontWeight.w900, 
            color: undercoverCaught ? const Color(0xFF10B981) : const Color(0xFFEF4444),
          ), 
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
                "The Undercover was: ${undercoverName.toUpperCase()}", 
                style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const Divider(color: Color(0x33805AB8), height: 30),
              const Text("Civilians' Word:", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(
                _civilianWord, 
                style: const TextStyle(color: Color(0xFF3B82F6), fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 16),
              const Text("Undercover's Word:", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(
                _undercoverWord, 
                style: const TextStyle(color: Color(0xFFEF4444), fontSize: 24, fontWeight: FontWeight.w900),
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
