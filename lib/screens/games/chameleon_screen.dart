import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';
import '../../widgets/game/lume_privacy_screen.dart';

class ChameleonScreen extends StatefulWidget {
  final List<String> players;
  const ChameleonScreen({super.key, required this.players});

  @override
  State<ChameleonScreen> createState() => _ChameleonScreenState();
}

class _ChameleonScreenState extends State<ChameleonScreen> {
  String _gamePhase = 'setup';
  int _currentPlayerIndex = 0;
  bool _isRoleRevealed = false;

  String? _selectedCategory;
  late String _chameleonPlayer;
  late int _diceA;
  late int _diceB;
  late int _targetRow;
  late int _targetCol;
  late String _secretWord;
  String? _votedPlayer;
  String? _chameleonGuessWord;
  bool _chameleonGuessedRight = false;
  bool _isChameleonCaught = false;

  Timer? _timer;
  int _timeLeft = 120;

  late FixedExtentScrollController _pickerController;
  double _currentScrollValue = 0.0;
  int _pickerSelectedIndex = 0;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  final Map<String, List<String>> _categories = const {
    'Animals': [
      'Dog', 'Cat', 'Lion', 'Tiger',
      'Elephant', 'Monkey', 'Rabbit', 'Bear',
      'Dolphin', 'Shark', 'Frog', 'Duck',
      'Bird', 'Horse', 'Cow', 'Sheep',
    ],
    'Food': [
      'Pizza', 'Burger', 'Pasta', 'Cake',
      'Ice Cream', 'Cookie', 'Apple', 'Banana',
      'Strawberry', 'Fries', 'Taco', 'Bread',
      'Cheese', 'Egg', 'Candy', 'Donut',
    ],
    'School': [
      'Pen', 'Pencil', 'Book', 'Ruler',
      'Eraser', 'Desk', 'Chair', 'Paper',
      'Bag', 'Board', 'Clock', 'Computer',
      'Teacher', 'Student', 'School', 'Glue',
    ],
    'Colors & Shapes': [
      'Red', 'Blue', 'Green', 'Yellow',
      'Orange', 'Purple', 'Pink', 'Brown',
      'Circle', 'Square', 'Triangle', 'Star',
      'Heart', 'Rectangle', 'Diamond', 'Oval',
    ],
    'Outer Space': [
      'Sun', 'Moon', 'Earth', 'Mars',
      'Star', 'Rocket', 'Alien', 'Spaceship',
      'Planet', 'Orbit', 'Comet', 'Galaxy',
      'Astronaut', 'Jupiter', 'Saturn', 'Telescope',
    ],
    'Under the Sea': [
      'Fish', 'Crab', 'Octopus', 'Starfish',
      'Whale', 'Shark', 'Seahorse', 'Turtle',
      'Coral', 'Shell', 'Submarine', 'Seaweed',
      'Jellyfish', 'Lobster', 'Diver', 'Sand',
    ],
  };

  late List<List<String>> _decoderMatrix;

  @override
  void initState() {
    super.initState();
    _initializeDecoderMatrix();
    _pickerController = FixedExtentScrollController(initialItem: 0);
    _pickerController.addListener(() {
      if (mounted) {
        setState(() {
          if (_pickerController.hasClients) {
            _currentScrollValue = _pickerController.offset / 70.0;
            _pickerSelectedIndex = _pickerController.selectedItem;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pickerController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getCategoryTheme(String category) {
    switch (category) {
      case 'Animals':
        return {
          'accent': const Color(0xFF10B981),
          'icon': Icons.pets_rounded,
          'label': 'Wild Fauna',
        };
      case 'Food':
        return {
          'accent': const Color(0xFFF59E0B),
          'icon': Icons.fastfood_rounded,
          'label': 'Gourmet Feast',
        };
      case 'School':
        return {
          'accent': const Color(0xFF00CED1),
          'icon': Icons.school_rounded,
          'label': 'Academy & Tools',
        };
      case 'Colors & Shapes':
        return {
          'accent': const Color(0xFFEC4899),
          'icon': Icons.category_rounded,
          'label': 'Visual Elements',
        };
      case 'Outer Space':
        return {
          'accent': const Color(0xFF6366F1),
          'icon': Icons.rocket_launch_rounded,
          'label': 'Cosmic Frontiers',
        };
      case 'Under the Sea':
        return {
          'accent': const Color(0xFF3B82F6),
          'icon': Icons.water_rounded,
          'label': 'Abyssal Depths',
        };
      default:
        return {
          'accent': const Color(0xFF8B5CF6),
          'icon': Icons.style_rounded,
          'label': 'Frosted Pack',
        };
    }
  }

  void _initializeDecoderMatrix() {
    final coords = <String>[];
    for (int row = 1; row <= 4; row++) {
      for (final col in ['A', 'B', 'C', 'D']) {
        coords.add('$col$row');
      }
    }
    coords.shuffle();
    _decoderMatrix = List.generate(
      4,
      (row) => List.generate(4, (col) => coords[row * 4 + col]),
    );
  }

  void _setupGame(String categoryName) {
    if (widget.players.length < 3) return;

    final random = Random();
    _initializeDecoderMatrix();
    _selectedCategory = categoryName;
    _chameleonPlayer = widget.players[random.nextInt(widget.players.length)];
    _diceA = random.nextInt(6) + 1;
    _diceB = random.nextInt(6) + 1;
    _targetRow = (_diceA - 1) % 4;
    _targetCol = (_diceB - 1) % 4;

    final coord = _decoderMatrix[_targetRow][_targetCol];
    final colIndex = ['A', 'B', 'C', 'D'].indexOf(coord[0]);
    final rowIndex = int.parse(coord[1]) - 1;
    _secretWord = _categories[categoryName]![rowIndex * 4 + colIndex];

    setState(() {
      _gamePhase = 'reveal';
      _currentPlayerIndex = 0;
      _isRoleRevealed = false;
      _votedPlayer = null;
      _chameleonGuessWord = null;
      _chameleonGuessedRight = false;
      _isChameleonCaught = false;
      _timeLeft = 120;
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = 120;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_timeLeft > 0) {
            _timeLeft--;
          } else {
            timer.cancel();
            HapticFeedback.vibrate();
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
    if (widget.players.length < 3) {
      return _buildTooFewPlayers();
    }

    switch (_gamePhase) {
      case 'setup':
        return _buildSetupPhase();
      case 'reveal':
        return _buildRevealPhase();
      case 'discuss':
        return _buildDiscussPhase();
      case 'vote':
        return _buildVotePhase();
      case 'guess':
        return _buildGuessPhase();
      case 'result':
        return _buildResultPhase();
      default:
        return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildTooFewPlayers() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.group_off_rounded, color: Color(0xFFEF4444), size: 64),
              SizedBox(height: 18),
              Text(
                'Need at least 3 players',
                style: TextStyle(color: Color(0xFF2F0A68), fontSize: 22, fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                'The Chameleon works best when one player can hide inside a group.',
                style: TextStyle(color: Color(0xFF76539B), height: 1.4, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        _paperButton('Return Home', () => AppNavigation.goHome(context)),
      ],
    );
  }

  Widget _buildSetupPhase() {
    final categoriesList = _categories.keys.toList();
    return Column(
      children: [
        _buildHeader("CHAMELEON", "CHOOSE A TOPIC CARD"),
        const SizedBox(height: 24),
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Center highlight band
              Center(
                child: Container(
                  height: 70,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.24),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.40), width: 1.5),
                  ),
                ),
              ),
              // Vertical list wheel scroll view
              ListWheelScrollView.useDelegate(
                controller: _pickerController,
                itemExtent: 70,
                perspective: 0.003,
                diameterRatio: 1.2,
                physics: const FixedExtentScrollPhysics(),
                onSelectedItemChanged: (index) {
                  setState(() {
                    _pickerSelectedIndex = index;
                  });
                  HapticFeedback.selectionClick();
                },
                childDelegate: ListWheelChildBuilderDelegate(
                  builder: (context, index) {
                    if (index < 0 || index >= categoriesList.length) return null;
                    return _buildPickerItem(index, categoriesList[index]);
                  },
                  childCount: categoriesList.length,
                ),
              ),
              // Fade masks at top and bottom
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 50,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFF1E3FF).withOpacity(0.9),
                          const Color(0xFFF1E3FF).withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 50,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          const Color(0xFF9B63E8).withOpacity(0.9),
                          const Color(0xFF9B63E8).withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _paperButton(
          'Select Topic',
          () {
            final cat = categoriesList[_pickerSelectedIndex];
            _setupGame(cat);
          },
        ),
      ],
    );
  }

  Widget _buildPickerItem(int index, String categoryName) {
    double diff = (index - _currentScrollValue).abs();
    
    double scale = 1.0;
    double opacity = 1.0;
    
    if (diff <= 1.0) {
      scale = 1.0 - diff * 0.14; // 1.0 -> 0.86
      opacity = 1.0 - diff * 0.45; // 1.0 -> 0.55
    } else if (diff <= 2.0) {
      double t = diff - 1.0;
      scale = 0.86 - t * 0.14; // 0.86 -> 0.72
      opacity = 0.55 - t * 0.30; // 0.55 -> 0.25
    } else {
      double t = (diff - 2.0).clamp(0.0, 1.0);
      scale = 0.72;
      opacity = 0.25 - t * 0.25; // 0.25 -> 0.00
    }
    
    final theme = _getCategoryTheme(categoryName);
    final isSelected = index == _pickerSelectedIndex;
    
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Transform.scale(
        scale: scale.clamp(0.0, 1.0),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                theme['icon'] as IconData,
                color: isSelected ? const Color(0xFF2F0A68) : const Color(0xFF76539B),
                size: isSelected ? 30 : 22,
              ),
              const SizedBox(width: 12),
              Text(
                categoryName.toUpperCase(),
                style: TextStyle(
                  fontSize: isSelected ? 26 : 18,
                  fontWeight: FontWeight.w900,
                  color: isSelected ? const Color(0xFF2F0A68) : const Color(0xFF76539B),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRevealPhase() {
    String currentPlayer = widget.players[_currentPlayerIndex];
    bool isChameleon = currentPlayer == _chameleonPlayer;

    if (!_isRoleRevealed) {
      return LumePrivacyScreen(
        playerName: currentPlayer,
        playerIndex: _currentPlayerIndex,
        playerCount: widget.players.length,
        palette: null,
        onReveal: () {
          HapticFeedback.mediumImpact();
          setState(() => _isRoleRevealed = true);
        },
      );
    }

    final theme = _getCategoryTheme(_selectedCategory!);
    final accentColor = theme['accent'] as Color;
    final cardIcon = theme['icon'] as IconData;
    final categoryLabel = theme['label'] as String;

    final coord = _decoderMatrix[_targetRow][_targetCol];
    final colLabel = coord[0];
    final rowLabel = coord[1];

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$currentPlayer, your identity',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: LumeTypography.bodyFamily,
                    color: Color(0xFF76539B),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                
                // Custom Chameleon Reveal Card
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: const Color(0xEEF7EEFF),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: accentColor.withOpacity(0.5), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Category Tag
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(cardIcon, color: accentColor, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            "${_selectedCategory!.toUpperCase()} · $categoryLabel",
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 32, color: Color(0x22805AB8)),
                      
                      if (isChameleon) ...[
                        const Icon(Icons.psychology_rounded, size: 64, color: Color(0xFFEF4444)),
                        const SizedBox(height: 16),
                        const Text(
                          "YOU ARE THE CHAMELEON",
                          style: TextStyle(
                            color: Color(0xFFEF4444),
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          "You do not know the secret word. Blend in and guess the secret word.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF76539B),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "Position: Unknown",
                          style: TextStyle(
                            color: Color(0xFF76539B),
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ] else ...[
                        const Icon(Icons.fingerprint_rounded, size: 64, color: Color(0xFF10B981)),
                        const SizedBox(height: 16),
                        const Text(
                          "YOUR SECRET WORD",
                          style: TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _secretWord,
                          style: const TextStyle(
                            color: Color(0xFF2F0A68),
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0x1F805AB8)),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "Position: $coord",
                                style: const TextStyle(
                                  color: Color(0xFF2F0A68),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Row: $rowLabel, Column: $colLabel",
                                style: const TextStyle(
                                  color: Color(0xFF76539B),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Give a clue without being too obvious to the Chameleon.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF76539B),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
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
                const SizedBox(height: 24),
                
                // Done button
                _paperButton(
                  "I'm ready",
                  () {
                    setState(() {
                      _isRoleRevealed = false;
                      if (_currentPlayerIndex < widget.players.length - 1) {
                        _currentPlayerIndex++;
                      } else {
                        _gamePhase = 'discuss';
                        _startTimer();
                      }
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDiscussPhase() {
    return Column(
      children: [
        _buildHeader("ONE-WORD CLUES", "DISCUSS TOPIC"),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _diceTray()),
            const SizedBox(width: 12),
            _timerBadge(),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: _topicCard(interactive: false),
          ),
        ),
        const SizedBox(height: 16),
        _paperButton('Accuse The Chameleon', () {
          _timer?.cancel();
          HapticFeedback.mediumImpact();
          setState(() => _gamePhase = 'vote');
        }),
        const SizedBox(height: 10),
        _outlineButton('I Am The Chameleon - Reveal & Guess', () {
          _timer?.cancel();
          HapticFeedback.heavyImpact();
          setState(() {
            _isChameleonCaught = true;
            _gamePhase = 'guess';
          });
        }),
      ],
    );
  }

  Widget _buildVotePhase() {
    return Column(
      children: [
        _buildHeader("VOTE TOKEN", "CHOOSE ACCUSED PLAYER"),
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
              final player = widget.players[index];
              final selected = _votedPlayer == player;
              final emoji = _getEmojiForIndex(index);

              return GestureDetector(
                onTap: () => setState(() => _votedPlayer = player),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected ? const Color(0x338B5CF6) : const Color(0x66FFFFFF),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: selected ? const Color(0xFF8B5CF6) : const Color(0x66FFFFFF),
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
        _paperButton(
          'Lock Accusation',
          _votedPlayer == null
              ? null
              : () {
                  HapticFeedback.heavyImpact();
                  _isChameleonCaught = _votedPlayer == _chameleonPlayer;
                  setState(() {
                    if (_isChameleonCaught) {
                      _gamePhase = 'guess';
                    } else {
                      _chameleonGuessedRight = false;
                      _gamePhase = 'result';
                    }
                  });
                },
        ),
      ],
    );
  }

  Widget _buildGuessPhase() {
    return Column(
      children: [
        _buildHeader("FINAL GUESS", "CHAMELEON ESCAPE TRIAL"),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: _topicCard(
              interactive: true,
              onTap: (word) => setState(() => _chameleonGuessWord = word),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _paperButton(
          'Submit Final Guess',
          _chameleonGuessWord == null
              ? null
              : () {
                  HapticFeedback.heavyImpact();
                  _chameleonGuessedRight = _chameleonGuessWord == _secretWord;
                  setState(() => _gamePhase = 'result');
                },
        ),
      ],
    );
  }

  Widget _buildResultPhase() {
    final chameleonWins = !_isChameleonCaught || _chameleonGuessedRight;

    return Column(
      children: [
        _buildHeader("MISSION OVER", "SESSION RESULTS"),
        const SizedBox(height: 24),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
                ),
                child: Column(
                  children: [
                    Icon(
                      chameleonWins ? Icons.visibility_off_rounded : Icons.task_alt_rounded,
                      color: chameleonWins ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      chameleonWins ? 'Chameleon Wins' : 'Players Win',
                      style: TextStyle(
                        color: chameleonWins ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    _resultLine('Chameleon', _chameleonPlayer),
                    _resultLine('Secret Word', _secretWord),
                    if (_chameleonGuessWord != null)
                      _resultLine('Final Guess', _chameleonGuessWord!),
                    const SizedBox(height: 16),
                    Text(
                      chameleonWins
                          ? (_isChameleonCaught
                              ? 'They were caught, but guessed the word correctly.'
                              : 'The group accused the wrong player.')
                          : 'The group found the Chameleon and protected the secret word.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF76539B), fontSize: 13, height: 1.4, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _paperButton('Play Again', () {
          HapticFeedback.mediumImpact();
          setState(() {
            _gamePhase = 'setup';
            _selectedCategory = null;
          });
        }),
        const SizedBox(height: 10),
        _outlineButton('Return Home', () => AppNavigation.goHome(context)),
      ],
    );
  }

  Widget _topicCard({required bool interactive, ValueChanged<String>? onTap}) {
    final words = _categories[_selectedCategory!]!;
    final theme = _getCategoryTheme(_selectedCategory!);
    final accentColor = theme['accent'] as Color;
    final cardIcon = theme['icon'] as IconData;
    final categoryLabel = theme['label'] as String;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xEEF7EEFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accentColor.withOpacity(0.5), width: 2),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accentColor, accentColor.withOpacity(0.75)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(cardIcon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  "${_selectedCategory!.toUpperCase()} · $categoryLabel",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1.15,
            ),
            itemCount: 16,
            itemBuilder: (context, index) {
              final row = index ~/ 4;
              final col = index % 4;
              final coord = '${['A', 'B', 'C', 'D'][col]}${row + 1}';
              final word = words[index];
              final selected = _chameleonGuessWord == word;

              return InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: interactive ? () => onTap?.call(word) : null,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: selected ? accentColor.withOpacity(0.20) : const Color(0xFFFFFFFF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: selected ? accentColor : const Color(0x33805AB8), width: 1.0),
                  ),
                  child: Stack(
                    children: [
                      Text(
                        coord,
                        style: TextStyle(
                          color: const Color(0xFF76539B).withOpacity(0.50),
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Center(
                        child: Text(
                          word,
                          style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 11),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _diceTray() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _die(_diceA, const Color(0xFF8B5CF6)),
          const SizedBox(width: 12),
          _die(_diceB, const Color(0xFF6D28D9)),
          const SizedBox(width: 16),
          InkWell(
            onTap: _showDiceHelpDialog,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.5),
                border: Border.all(color: const Color(0x33805AB8)),
              ),
              child: const Icon(
                Icons.help_outline_rounded,
                color: Color(0xFF2F0A68),
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _die(int value, Color color) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.85), color],
        ),
        shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(12)),
        shadows: const [BoxShadow(color: Color(0x0F2F0C7A), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Text(
        '$value',
        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
      ),
    );
  }

  void _showDiceHelpDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final coord = _decoderMatrix[_targetRow][_targetCol];
        final colLabel = coord[0];
        final rowLabel = coord[1];
        
        return AlertDialog(
          backgroundColor: const Color(0xEEF7EEFF),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: const [
              Icon(Icons.casino_rounded, color: Color(0xFF8B5CF6)),
              SizedBox(width: 10),
              Text(
                "Dice Coordinate System",
                style: TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "In Chameleon, the dice determine which grid cell contains the secret word.",
                style: TextStyle(color: Color(0xFF76539B), fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 16),
              Text(
                "• Die 1 rolled: $_diceA\n• Die 2 rolled: $_diceB",
                style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const SizedBox(height: 12),
              const Text(
                "These rolls point to a cell in the 4x4 coordinate decoder table:",
                style: TextStyle(color: Color(0xFF76539B), fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                "• Coordinate: $coord (Row $rowLabel, Column $colLabel)",
                style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900, fontSize: 15),
              ),
              const SizedBox(height: 12),
              Text(
                "• Secret Word: $_secretWord",
                style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w900, fontSize: 15),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Got it",
                style: TextStyle(color: Color(0xFF6D28D9), fontWeight: FontWeight.w900),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _timerBadge() {
    final text = _timeLeft == 0
        ? 'TIME'
        : '${_timeLeft ~/ 60}:${(_timeLeft % 60).toString().padLeft(2, '0')}';
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: _timeLeft == 0 ? const Color(0xFFEF4444).withOpacity(0.12) : const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _timeLeft == 0 ? const Color(0xFFEF4444) : const Color(0x66FFFFFF), width: 1.2),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: _timeLeft == 0 ? const Color(0xFFEF4444) : const Color(0xFF2F0A68),
          fontWeight: FontWeight.w900,
          fontSize: 16,
        ),
        textAlign: TextAlign.center,
      ),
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

  static Widget _paperButton(String label, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 56,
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
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            color: onTap == null ? const Color(0xFF76539B) : const Color(0xFF2B0759), 
            fontWeight: FontWeight.w900, 
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _outlineButton(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 54,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: Colors.white.withOpacity(0.40),
          border: Border.all(color: Colors.white.withOpacity(0.50)),
        ),
        alignment: Alignment.center,
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 14),
        ),
      ),
    );
  }

  Widget _resultLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 18, fontWeight: FontWeight.w900),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
