import 'package:flutter/material.dart';
import '../../core/navigation.dart';
import 'dart:math';
import 'dart:async';
import '../../core/theme/lume_typography.dart';
import '../../widgets/game/lume_privacy_screen.dart';
import '../../widgets/game/lume_role_reveal_card.dart';

class InterrogationScreen extends StatefulWidget {
  final List<String> players;
  const InterrogationScreen({super.key, required this.players});

  @override
  State<InterrogationScreen> createState() => _InterrogationScreenState();
}

class _InterrogationScreenState extends State<InterrogationScreen> {
  String _gamePhase = 'setup'; 
  late String _detective;
  late String _suspect;
  String? _sidekick; 
  
  List<String> _prepQueue = [];
  int _prepIndex = 0;

  late Map<String, dynamic> _currentCase;
  List<String> _secretWords = []; 
  List<String> _civilianWords = []; 
  List<String> _allWords = []; 
  List<String> _selectedWords = []; 
  String? _guessedSuspect;
  Timer? _timer;
  int _timeLeft = 180;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  final List<Map<String, dynamic>> _caseDatabase = [
    {
      "crime": "Someone hacked the city billboards to show cat videos.",
      "category": "Digital Heist",
      "pairs": [
        ["Laptop", "Desktop"], ["Password", "Passcode"], ["Server", "Database"], 
        ["Router", "Modem"], ["Encryption", "Coding"], ["Software", "Hardware"], 
        ["Monitor", "Screen"], ["Firewall", "Antivirus"], ["Algorithm", "Script"]
      ]
    },
    {
      "crime": "A thief stole the gold trophy from the sports club.",
      "category": "Athletic Theft",
      "pairs": [
        ["Soccer", "Rugby"], ["Tennis", "Badminton"], ["Medal", "Trophy"], 
        ["Coach", "Trainer"], ["Jersey", "Uniform"], ["Stadium", "Arena"], 
        ["Sprint", "Relay"], ["Helmet", "Goggles"], ["Whistle", "Timer"]
      ]
    },
    {
      "crime": "Someone swapped all the bakery's sugar with salt.",
      "category": "Bakery Blunder",
      "pairs": [
        ["Bread", "Pastry"], ["Oven", "Stove"], ["Flour", "Dough"], 
        ["Cookie", "Brownie"], ["Cake", "Cupcake"], ["Apron", "Hat"], 
        ["Kitchen", "Pantry"], ["Butter", "Cream"], ["Whisk", "Beater"]
      ]
    },
    {
      "crime": "A rogue scientist turned the local swimming pool into green jello.",
      "category": "Lab Leak",
      "pairs": [
        ["Microscope", "Telescope"], ["Beaker", "Flask"], ["Acid", "Base"],
        ["Atom", "Molecule"], ["Formula", "Equation"], ["Liquid", "Solid"],
        ["Robot", "Android"], ["Magnet", "Battery"], ["Gravity", "Inertia"]
      ]
    },
    {
      "crime": "A bandit replaced all the bank's cash with monopoly money.",
      "category": "Financial Fraud",
      "pairs": [
        ["Wallet", "Purse"], ["Credit", "Debit"], ["Vault", "Safe"],
        ["Dollar", "Coin"], ["Stock", "Bond"], ["Check", "Receipt"],
        ["ATM", "Teller"], ["Loan", "Debt"], ["Gold", "Silver"]
      ]
    },
    {
      "crime": "Someone painted the police station bright neon pink overnight.",
      "category": "Vandalism",
      "pairs": [
        ["Brush", "Roller"], ["Canvas", "Wall"], ["Spray", "Bucket"],
        ["Stencil", "Sketch"], ["Color", "Shade"], ["Ladder", "Scaffold"],
        ["Art", "Design"], ["Artist", "Painter"], ["Gloss", "Matte"]
      ]
    },
    {
      "crime": "A mystery person released 500 penguins into the local library.",
      "category": "Animal Chaos",
      "pairs": [
        ["Book", "Novel"], ["Shelf", "Rack"], ["Page", "Chapter"],
        ["Paper", "Scroll"], ["Zookeeper", "Guard"], ["Feather", "Fur"],
        ["Ice", "Snow"], ["Library", "Archive"], ["Ink", "Pen"]
      ]
    },
    {
      "crime": "Someone stole every single 'left' shoe in the neighborhood.",
      "category": "Bizarre Burglary",
      "pairs": [
        ["Sneaker", "Boot"], ["Sock", "Sandal"], ["Heel", "Sole"],
        ["Leather", "Fabric"], ["Closet", "Shelf"], ["Lace", "Strap"],
        ["Foot", "Toe"], ["Walker", "Runner"], ["Size", "Width"]
      ]
    },
    {
      "crime": "A prankster replaced the school's bells with duck quacks.",
      "category": "Campus Chaos",
      "pairs": [
        ["Class", "Lesson"], ["Teacher", "Professor"], ["Desk", "Table"],
        ["Pencil", "Crayon"], ["Recess", "Break"], ["Locker", "Cubby"],
        ["Grade", "Score"], ["Hallway", "Stairs"], ["Homework", "Project"]
      ]
    },
    {
      "crime": "Someone towed the town's statue to the middle of a lake.",
      "category": "Heavy Lifting",
      "pairs": [
        ["Truck", "Tractor"], ["Rope", "Chain"], ["Engine", "Motor"],
        ["Boat", "Raft"], ["Anchor", "Hook"], ["Driver", "Pilot"],
        ["Steel", "Iron"], ["Bridge", "Dock"], ["Wheels", "Tires"]
      ]
    },
    {
      "crime": "A bandit stole all the remote controls from every home.",
      "category": "Home Invasion",
      "pairs": [
        ["Television", "Cinema"], ["Sofa", "Couch"], ["Channel", "Station"],
        ["Volume", "Mute"], ["Battery", "Power"], ["Antenna", "Cable"],
        ["Living Room", "Lounge"], ["Movie", "Show"], ["Speaker", "Audio"]
      ]
    },
    {
      "crime": "Someone replaced the park's grass with green carpet.",
      "category": "Landscaping Lie",
      "pairs": [
        ["Flower", "Plant"], ["Tree", "Bush"], ["Garden", "Yard"],
        ["Dirt", "Soil"], ["Water", "Hose"], ["Mower", "Shears"],
        ["Park", "Forest"], ["Leaf", "Branch"], ["Nature", "Eco"]
      ]
    },
    {
      "crime": "A thief stole all the coffee beans from the city's cafes.",
      "category": "Caffeine Caper",
      "pairs": [
        ["Espresso", "Latte"], ["Sugar", "Syrup"], ["Cup", "Mug"],
        ["Barista", "Waiter"], ["Morning", "Night"], ["Filter", "Press"],
        ["Steam", "Foam"], ["Roast", "Blend"], ["Cafe", "Bistro"]
      ]
    },
    {
      "crime": "Someone filled the local fountain with bubble bath soap.",
      "category": "Sudsy Situation",
      "pairs": [
        ["Water", "Liquid"], ["Bubble", "Foam"], ["Scent", "Smell"],
        ["Clean", "Wash"], ["Soap", "Suds"], ["Towel", "Sponge"],
        ["Bath", "Shower"], ["Sink", "Tub"], ["Drain", "Pipe"]
      ]
    },
    {
      "crime": "A tech-thief stole all the smartphones during a wedding.",
      "category": "Celebration Sabotage",
      "pairs": [
        ["Photo", "Video"], ["Ring", "Jewel"], ["Dress", "Suit"],
        ["Music", "Dance"], ["Cake", "Desert"], ["Guest", "Host"],
        ["Camera", "Lens"], ["Flash", "Light"], ["Phone", "Mobile"]
      ]
    },
    {
      "crime": "Someone rewired the traffic lights to turn purple and orange.",
      "category": "Traffic Trouble",
      "pairs": [
        ["Street", "Road"], ["Car", "Vehicle"], ["Signal", "Sign"],
        ["Speed", "Limit"], ["Brake", "Stop"], ["Tire", "Wheel"],
        ["Drive", "Ride"], ["Police", "Sheriff"], ["Lane", "Track"]
      ]
    },
    {
      "crime": "A mystery bandit stole the hands off the town square clock.",
      "category": "Time Theft",
      "pairs": [
        ["Minute", "Second"], ["Hour", "Time"], ["Watch", "Clock"],
        ["Morning", "Evening"], ["Early", "Late"], ["Alarm", "Timer"],
        ["History", "Future"], ["Gear", "Spring"], ["Wrist", "Hand"]
      ]
    },
    {
      "crime": "Someone sneaked into the cinema and swapped the movies.",
      "category": "Movie Mixup",
      "pairs": [
        ["Actor", "Star"], ["Director", "Producer"], ["Ticket", "Seat"],
        ["Popcorn", "Candy"], ["Sound", "Audio"], ["Screen", "Projector"],
        ["Action", "Drama"], ["Comedy", "Horror"], ["Script", "Plot"]
      ]
    },
    {
      "crime": "A thief stole all the umbrellas during a massive rainstorm.",
      "category": "Weather Crime",
      "pairs": [
        ["Cloud", "Fog"], ["Rain", "Drizzle"], ["Wet", "Dry"],
        ["Storm", "Wind"], ["Sky", "Air"], ["Coat", "Jacket"],
        ["Handle", "Cover"], ["Shadow", "Shade"], ["Sun", "Heat"]
      ]
    },
    {
      "crime": "Someone replaced the zoo's lions with giant stuffed toys.",
      "category": "Zoo Bamboozle",
      "pairs": [
        ["Tiger", "Leopard"], ["Cage", "Fence"], ["Safari", "Tour"],
        ["Jungle", "Forest"], ["Wild", "Tame"], ["Meat", "Food"],
        ["Roar", "Growl"], ["Tail", "Paw"], ["Animal", "Beast"]
      ]
    },
    {
      "crime": "A prankster superglued all the library books shut.",
      "category": "Literary Lockdown",
      "pairs": [
        ["Reading", "Study"], ["Page", "Leaf"], ["Cover", "Binding"],
        ["Ink", "Print"], ["Author", "Writer"], ["Story", "Tale"],
        ["Word", "Sentence"], ["Paper", "Sheet"], ["Shelf", "Stand"]
      ]
    },
    {
      "crime": "Someone stole the entire inventory of a luxury watch shop.",
      "category": "Luxury Larceny",
      "pairs": [
        ["Diamond", "Jewel"], ["Gold", "Platinum"], ["Band", "Strap"],
        ["Store", "Shop"], ["Buyer", "Seller"], ["Price", "Value"],
        ["Brand", "Label"], ["Glass", "Crystal"], ["Box", "Case"]
      ]
    },
    {
      "crime": "A high-tech bandit used a drone to steal a pizza delivery.",
      "category": "Food Flight",
      "pairs": [
        ["Cheese", "Sauce"], ["Box", "Carton"], ["Warm", "Hot"],
        ["Order", "Menu"], ["Kitchen", "Cook"], ["Chef", "Baker"],
        ["Bike", "Scooter"], ["Fly", "Hover"], ["Crust", "Dough"]
      ]
    },
    {
      "crime": "Someone painted a fake tunnel on a wall and cars crashed.",
      "category": "Illusion Injury",
      "pairs": [
        ["Road", "Highway"], ["Brick", "Stone"], ["Paint", "Dye"],
        ["Dark", "Light"], ["Safety", "Danger"], ["Drive", "Steer"],
        ["Crash", "Impact"], ["Fake", "Real"], ["View", "Vision"]
      ]
    },
    {
      "crime": "A thief stole all the strings off every guitar in the shop.",
      "category": "Musical Mayhem",
      "pairs": [
        ["Captain", "Sailor"], ["Fish", "Whale"], ["Sand", "Rock"]
      ]
    }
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
    final random = Random();
    List<String> shuffledPlayers = List.from(widget.players)..shuffle(random);
    
    _detective = shuffledPlayers[0];
    _suspect = shuffledPlayers[1];
    _sidekick = widget.players.length >= 5 ? shuffledPlayers[2] : null;
    
    _prepQueue = List.from(widget.players)..remove(_detective)..shuffle(random);
    _prepIndex = 0;

    _currentCase = _caseDatabase[random.nextInt(_caseDatabase.length)];
    List<List<String>> availablePairs = List<List<String>>.from(_currentCase['pairs'])..shuffle(random);
    List<List<String>> selectedPairs = availablePairs.sublist(0, 3);
    
    _secretWords = selectedPairs.map((p) => p[0]).toList();
    _civilianWords = selectedPairs.map((p) => p[1]).toList();
    
    List<String> decoys = availablePairs.sublist(3).expand((p) => p).toList()..shuffle(random);
    _allWords = (_secretWords + _civilianWords + decoys.sublist(0, 4))..shuffle(random);

    _gamePhase = 'setup';
    _selectedWords = [];
    _timeLeft = 180;
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_timeLeft > 0) _timeLeft--;
          else { _timer?.cancel(); _gamePhase = 'deduction_who'; }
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
      case 'setup': return _buildSetupPhase();
      case 'prep_pass': return _buildPrepPassPhase();
      case 'prep_view': return _buildPrepViewPhase();
      case 'interrogation': return _buildInterrogationPhase();
      case 'deduction_who': return _buildDeductionWhoPhase();
      case 'deduction_words': return _buildDeductionWordsPhase();
      case 'result': return _buildResultPhase();
      default: return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildSetupPhase() {
    return Column(
      children: [
        _buildHeader("CASE FILE", "OPEN INVESTIGATION"),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
          ),
          child: Column(
            children: [
              const Icon(Icons.gavel_rounded, size: 48, color: Color(0xFF8B5CF6)),
              const SizedBox(height: 16),
              Text(
                _currentCase['crime'], 
                style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 18, fontWeight: FontWeight.w900, height: 1.4), 
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0x6EEFE9FF),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x66FFFFFF), width: 2.0),
          ),
          child: Column(
            children: [
              const Text("LEAD DETECTIVE", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.0)),
              const SizedBox(height: 6),
              Text(_detective.toUpperCase(), style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 22, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        const Spacer(),
        const Text("Detective, look away!", style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w900, fontSize: 14), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        _buildActionBtn('Start Role Briefing', () => setState(() => _gamePhase = 'prep_pass')),
      ],
    );
  }

  Widget _buildPrepPassPhase() {
    String nextPlayer = _prepQueue[_prepIndex];
    return LumePrivacyScreen(
      playerName: nextPlayer,
      playerIndex: _prepIndex,
      playerCount: _prepQueue.length,
      palette: null,
      onReveal: () => setState(() => _gamePhase = 'prep_view'),
    );
  }

  Widget _buildPrepViewPhase() {
    String currentPlayer = _prepQueue[_prepIndex];
    bool isSuspect = currentPlayer == _suspect;
    bool isSidekick = currentPlayer == _sidekick;

    String roleName = isSuspect ? "SUSPECT" : (isSidekick ? "SIDEKICK" : "INNOCENT");
    String roleDescription = isSuspect 
        ? "Hide these words in your alibi:" 
        : (isSidekick ? "Include these safe words in your story.\n\nSECRET INTEL: The Suspect is $_suspect" : "Include these safe words in your story:");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          currentPlayer,
          style: const TextStyle(color: Color(0xFF76539B), fontSize: 18, fontWeight: FontWeight.w900),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Center(
          child: LumeRoleRevealCard(
            role: roleName,
            description: roleDescription,
            imageAsset: isSuspect 
                ? 'assets/images/games/mafia.png' 
                : (isSidekick ? 'assets/images/games/spy.png' : 'assets/images/games/agent.png'),
            color: isSuspect ? const Color(0xFFEF4444) : const Color(0xFF10B981),
            revealed: true,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
          children: (isSuspect ? _secretWords : _civilianWords).map((w) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0x338B5CF6), 
              borderRadius: BorderRadius.circular(12), 
              border: Border.all(color: const Color(0x668B5CF6)),
            ),
            child: Text(w, style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900)),
          )).toList(),
        ),
        const Spacer(),
        _buildActionBtn('Confirm & Pass', () {
          setState(() {
            _prepIndex++;
            if (_prepIndex < _prepQueue.length) {
              _gamePhase = 'prep_pass';
            } else {
              _gamePhase = 'interrogation';
              _startTimer();
            }
          });
        }),
      ],
    );
  }

  Widget _buildInterrogationPhase() {
    return Column(
      children: [
        _buildHeader("INTERROGATION", "QUESTION THE LINEUP"),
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
                "${_timeLeft ~/ 60}:${(_timeLeft % 60).toString().padLeft(2, '0')}", 
                style: const TextStyle(
                  fontSize: 72, 
                  fontWeight: FontWeight.w900, 
                  color: Color(0xFF2F0A68),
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
          child: Text(
            "Case: ${_currentCase['crime']}", 
            style: const TextStyle(color: Color(0xFF2F0A68), fontStyle: FontStyle.italic, fontWeight: FontWeight.w800), 
            textAlign: TextAlign.center,
          ),
        ),
        const Spacer(),
        _buildActionBtn('Make Arrest', () {
          _timer?.cancel();
          setState(() => _gamePhase = 'deduction_who');
        }),
      ],
    );
  }

  Widget _buildDeductionWhoPhase() {
    List<String> suspects = widget.players.where((p) => p != _detective).toList();
    return Column(
      children: [
        _buildHeader("DIGITAL LINEUP", "IDENTIFY THE SUSPECT"),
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
            itemCount: suspects.length,
            itemBuilder: (context, index) {
              final p = suspects[index];
              final pIndex = widget.players.indexOf(p);
              final emoji = _getEmojiForIndex(pIndex);

              return GestureDetector(
                onTap: () => setState(() {
                  _guessedSuspect = p;
                  _gamePhase = (_guessedSuspect == _suspect) ? 'deduction_words' : 'result';
                }),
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
                        p.toUpperCase(),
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

  Widget _buildDeductionWordsPhase() {
    return Column(
      children: [
        _buildHeader("NEURAL DECRYPTION", "SELECT 4 SECRET WORDS"),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: _selectedWords.length / 4, 
            backgroundColor: const Color(0x33805AB8), 
            color: const Color(0xFF8B5CF6), 
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Wrap(
              spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
              children: _allWords.map((w) {
                bool isSelected = _selectedWords.contains(w);
                return FilterChip(
                  label: Text(w), 
                  selected: isSelected, 
                  selectedColor: const Color(0xFF8B5CF6).withOpacity(0.20),
                  checkmarkColor: const Color(0xFF8B5CF6),
                  labelStyle: TextStyle(color: const Color(0xFF2F0A68), fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700),
                  onSelected: (s) => setState(() {
                    if (s && _selectedWords.length < 4) _selectedWords.add(w);
                    else if (!s) _selectedWords.remove(w);
                  }),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildActionBtn(
          "Finalize Case", 
          _selectedWords.length == 4 ? () => setState(() => _gamePhase = 'result') : null,
        ),
      ],
    );
  }

  Widget _buildResultPhase() {
    bool caught = _guessedSuspect == _suspect;
    int wordsFound = _selectedWords.where((w) => _secretWords.contains(w)).length;
    bool detectiveWin = caught && wordsFound == 3;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          detectiveWin ? Icons.verified_user_rounded : Icons.cancel_rounded,
          size: 84,
          color: detectiveWin ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        ),
        const SizedBox(height: 20),
        Text(
          detectiveWin ? "CASE CLOSED" : "CASE FAILED",
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: detectiveWin ? const Color(0xFF10B981) : const Color(0xFFEF4444),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          caught 
            ? "Suspect $_suspect apprehended." 
            : "Wrongful arrest of $_guessedSuspect.",
          style: const TextStyle(color: Color(0xFF76539B), fontSize: 15, fontWeight: FontWeight.w800),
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
              const Text("EVIDENCE REVEALED", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.5)),
              const Divider(height: 24, color: Color(0x33805AB8)),
              
              const Text("SUSPECT'S WORDS", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _secretWords.map((w) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _selectedWords.contains(w) ? const Color(0x3310B981) : const Color(0x33805AB8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _selectedWords.contains(w) ? const Color(0xFF10B981) : const Color(0x66805AB8)),
                  ),
                  child: Text(w, style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900)),
                )).toList(),
              ),
              const SizedBox(height: 20),
              const Text("CIVILIAN SAFE WORDS", style: TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _civilianWords.map((w) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0x33805AB8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0x66805AB8)),
                  ),
                  child: Text(w, style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900)),
                )).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),
        _buildActionBtn('Return to HQ', () => AppNavigation.goHome(context)),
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
