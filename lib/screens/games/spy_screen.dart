import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/lume_typography.dart';
import '../../widgets/game/lume_privacy_screen.dart';
import '../../widgets/game/lume_role_reveal_card.dart';
import '../../core/navigation.dart';

class SpyScreen extends StatefulWidget {
  final List<String> players;
  const SpyScreen({super.key, required this.players});

  @override
  State<SpyScreen> createState() => _SpyScreenState();
}

class _SpyScreenState extends State<SpyScreen> {
  String _gamePhase = 'reveal'; 
  int _currentPlayerIndex = 0;
  bool _isRoleRevealed = false;
  
  late String _spy;
  late String _location;
  String? _votedPlayer;
  
  Timer? _timer;
  int _timeLeft = 480;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  final List<String> _locations = [
    "Restaurant", "Hospital", "Space Station", "School", "Beach", "Airplane", 
    "Submarine", "Movie Studio", "Police Station", "Cruise Ship", "Museum", "Zoo",
    "Military Base", "Library", "Bank Vault", "Casino", "Embassy", "Subway Station",
    "Amusement Park", "Hotel Lobby", "Airport Hangar", "Skyscraper Roof", "Underground Lab",
    "Ski Resort", "Train Station", "Opera House", "Art Gallery", "Fire Station",
    "Construction Site", "Shopping Mall", "Harbor", "Desert Oasis", "Rainforest",
    "Volcano Observatory", "Nuclear Power Plant", "Football Stadium", "Concert Hall",
    "Recording Studio", "Data Center", "Prison", "Courthouse", "Farm", "Vineyard",
    "Lighthouse", "Aquarium", "Ice Rink", "Nightclub", "Bowling Alley", "Hardware Store",
    "Flower Shop", "Bakery", "Gym", "Gas Station", "Post Office", "Cemetery",
    "Castle", "Temple", "Monastery", "Treehouse", "Penthouse", "Basement",
    "Attic", "Garage", "Workshop", "Secret Tunnel", "Sewer", "Junkyard",
    "Car Wash", "Dentist Office", "Pharmacy", "Cyber Cafe", "Bowling Alley",
    "Tattoo Parlor", "Bus Depot", "Ferry Terminal", "Clock Tower", "Windmill",
    "Oil Rig", "Safari Park", "National Park", "Golf Course", "Tennis Court",
    "University", "Observatory", "Weather Station", "Satellite Dish", "Dockyard",
    "Cargo Ship", "Private Jet", "Blimp", "Cable Car", "Farris Wheel",
    "Bazaar", "Fish Market", "Textile Factory", "Steel Mill", "Coal Mine",
    "Diamond Mine", "Gold Mine", "Hidden Temple", "Ancient Ruins", "Pyramid",
    "Sphinx", "Stonehenge", "Colosseum", "Eiffel Tower", "Big Ben",
    "Statue of Liberty", "Great Wall", "Taj Mahal", "Cathedral", "Mosque",
    "Synagogue", "Capitol Building", "City Hall", "Embassy", "Consulate",
    "Safe House", "Hideout", "Bunker", "War Room", "Control Room",
    "Launch Pad", "Space Shuttle", "Mars Colony", "Moon Base", "International Space Station",
    "Submarine Base", "Aircraft Carrier", "Destroyer", "Frigate", "Patrol Boat",
    "Lifeboat", "Raft", "Canoe", "Kayak", "Houseboat",
    "Camper Van", "Motorhome", "Trailer Park", "Campsite", "Boy Scout Camp",
    "Summer Camp", "Water Park", "Theme Park", "Circus Tent", "Carnival",
    "Puppet Theater", "Drive-in Cinema", "Newsroom", "Radio Station", "TV Studio",
    "Printing Press", "Library of Congress", "National Archives", "High School", "Elementary School",
    "Kindergarten", "University Campus", "Dormitory", "Cafeteria", "Lecture Hall",
    "Science Lab", "Chemistry Lab", "Physics Lab", "Biology Lab", "Computer Lab",
    "Operating Room", "Emergency Room", "Waiting Room", "Doctor's Office", "Physical Therapy",
    "X-ray Room", "Pharmacy", "Blood Bank", "Morgue", "Funeral Home",
    "Jewelry Store", "Toy Store", "Candy Shop", "Ice Cream Parlor", "Coffee Shop",
    "Juice Bar", "Steakhouse", "Pizzeria", "Sushi Bar", "Diner",
    "Food Court", "Market Stall", "Grocery Store", "Supermarket", "Warehouse",
    "Storage Unit", "Shipping Container", "Customs Office", "Passport Control", "Border Crossing",
    "Checkpoint", "Guard Post", "Watchtower", "Brig", "Armory"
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
    List<String> shuffledList = List.from(widget.players)..shuffle(random);
    _spy = shuffledList.first; 
    _location = _locations[random.nextInt(_locations.length)];
    _gamePhase = 'reveal';
    _timeLeft = 480;
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_timeLeft > 0) _timeLeft--;
          else _timer?.cancel();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_gamePhase == 'reveal') {
      return _buildRevealPhase();
    }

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
      case 'gameplay': return _buildGameplayPhase();
      case 'vote': return _buildVotePhase();
      case 'result': return _buildResultPhase();
      default: return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildRevealPhase() {
    String currentPlayer = widget.players[_currentPlayerIndex];
    bool isSpy = currentPlayer == _spy;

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
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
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
                            role: isSpy ? "SPY" : "AGENT",
                            description: isSpy
                                ? "Find out the location without getting caught. Blend in. Be clever."
                                : "You are in the location: $_location. Protect the location. Spot the spy.",
                            imageAsset: isSpy ? 'assets/images/games/spy.png' : 'assets/images/games/agent.png',
                            color: isSpy ? const Color(0xFFEF4444) : const Color(0xFF3B82F6),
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
                          onTap: () {
                            setState(() {
                              _isRoleRevealed = false;
                              if (_currentPlayerIndex < widget.players.length - 1) {
                                _currentPlayerIndex++;
                              } else {
                                _gamePhase = 'gameplay';
                                _startTimer();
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
                                  "I'm ready",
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameplayPhase() {
    return Column(
      children: [
        _buildHeader("INTERROGATION", "QUESTION & DISCUSS"),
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
                style: TextStyle(
                  fontSize: 72, 
                  fontWeight: FontWeight.w900, 
                  color: _timeLeft < 60 ? const Color(0xFFEF4444) : const Color(0xFF2F0A68),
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
        const Spacer(),
        _buildActionBtn("EXPOSE THE SPY", () => setState(() => _gamePhase = 'vote')),
      ],
    );
  }

  Widget _buildVotePhase() {
    return Column(
      children: [
        _buildHeader("WHO IS THE SPY?", "CAST YOUR NOMINATION"),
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
              final emoji = _getEmojiForIndex(index);
              return GestureDetector(
                onTap: () => setState(() { _votedPlayer = widget.players[index]; _gamePhase = 'result'; }),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0x66FFFFFF),
                    borderRadius: BorderRadius.circular(22), 
                    border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F2F0C7A),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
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
                        widget.players[index].toUpperCase(), 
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
    bool win = _votedPlayer == _spy;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          win ? Icons.verified_user_rounded : Icons.cancel_rounded, 
          size: 84, 
          color: win ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        ),
        const SizedBox(height: 20),
        Text(
          win ? "SPY EXPOSED" : "MISSION FAILED", 
          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)), 
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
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
            children: [
              const Text("IDENTITY REVEAL", style: TextStyle(color: Color(0xFF76539B), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              Text(
                "SPY WAS: $_spy", 
                style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w900, fontSize: 20),
              ),
              const Divider(height: 28, color: Color(0x33805AB8)),
              Text(
                "LOCATION: $_location", 
                style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.w900, fontSize: 20),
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
