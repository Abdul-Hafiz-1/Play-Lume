import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/navigation.dart';
import '../../core/theme/lume_typography.dart';
import '../../main.dart';
import '../../models/game_model.dart';
import '../../services/firebase_service.dart' hide snackbarKey;

class WaitingLobbyScreen extends StatefulWidget {
  final String roomCode;
  final String gameId;
  final bool isHost;

  const WaitingLobbyScreen({
    super.key,
    required this.roomCode,
    required this.gameId,
    required this.isHost,
  });

  @override
  State<WaitingLobbyScreen> createState() => _WaitingLobbyScreenState();
}

class _WaitingLobbyScreenState extends State<WaitingLobbyScreen> {
  bool _hasExited = false;
  bool _isStarting = false;
  static int _selectedRounds = 5;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  void _handleNavigation(Map<String, dynamic> data) {
    if (_hasExited || !mounted) return;

    final status = data['status'] ?? 'waiting';
    final gamePhase = data['gamePhase'] ?? '';
    final players = data['players'] as List<dynamic>? ?? [];
    final iAmStillInRoom = players.any((p) => p['userId'] == firebaseService.userId);

    if (!iAmStillInRoom) {
      _hasExited = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppNavigation.goHome(context);
        snackbarKey.currentState?.showSnackBar(
          const SnackBar(content: Text('You were removed from the room.')),
        );
      });
      return;
    }

    if (status == 'playing' && gamePhase.isNotEmpty) {
      _hasExited = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/play/${widget.gameId}',
          (route) => route.settings.name == '/home',
          arguments: {'roomCode': widget.roomCode, 'gameId': widget.gameId},
        );
      });
    }
  }

  void _showKickConfirmation(String targetUserId, String nickname) {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: AlertDialog(
          backgroundColor: const Color(0xFFF1E3FF),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            'Remove $nickname?',
            style: const TextStyle(
              color: Color(0xFF2F0A68),
              fontWeight: FontWeight.w900,
            ),
          ),
          content: const Text(
            'They will leave this waiting room and return home.',
            style: TextStyle(
              color: Color(0xFF76539B),
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: Color(0xFF76539B),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                firebaseService.kickPlayer(widget.roomCode, targetUserId);
                HapticFeedback.vibrate();
              },
              child: const Text(
                'REMOVE',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = _currentGame;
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
            // Glowing backdrop blobs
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
            Positioned(
              bottom: -100,
              right: -100,
              child: Container(
                width: 500,
                height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF6F32E2).withOpacity(0.25),
                      const Color(0xFF6F32E2).withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: StreamBuilder<DocumentSnapshot>(
                stream: firebaseService.getRoomStream(widget.roomCode.trim()),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.bold),
                      ),
                    );
                  }

                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
                  }

                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  _handleNavigation(data);

                  final players = data['players'] as List<dynamic>? ?? [];

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          isDesktop ? 40.0 : 24.0,
                          isDesktop ? 36.0 : 24.0,
                          isDesktop ? 40.0 : 24.0,
                          120.0,
                        ),
                        children: [
                          _buildHeader(game),
                          const SizedBox(height: 24),
                          _buildRoomCodeDisplay(),
                          const SizedBox(height: 20),
                          _buildRoundPicker(),
                          const SizedBox(height: 24),
                          _buildPlayersJoinedCard(players),
                          const SizedBox(height: 24),
                          _buildActionArea(players.length),
                        ],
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

  Game? get _currentGame {
    if (!games.any((g) => g.id == widget.gameId)) return null;
    return games.firstWhere((g) => g.id == widget.gameId);
  }

  Widget _buildHeader(Game? game) {
    return Row(
      children: [
        _buildBackButton(
          onTap: () => Navigator.pop(context),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                game?.name ?? widget.gameId.replaceAll('_', ' '),
                style: const TextStyle(
                  color: Color(0xFF2F0A68),
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  fontFamily: LumeTypography.headingFamily,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.isHost ? 'Host waiting room' : 'Player waiting room',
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
        _buildInfoButton(game),
      ],
    );
  }

  Widget _buildInfoButton(Game? game) {
    return InkWell(
      onTap: () {
        if (game != null) _showInfoBottomSheet(context, game);
      },
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.45),
          border: Border.all(
            color: Colors.white.withOpacity(0.50),
            width: 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F2F0C7A),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.info_outline_rounded,
            color: Color(0xFF2F0C7A),
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton({required VoidCallback onTap, IconData icon = Icons.arrow_back_ios_new_rounded}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.45),
          border: Border.all(
            color: Colors.white.withOpacity(0.50),
            width: 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F2F0C7A),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            icon,
            color: const Color(0xFF2F0C7A),
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildRoomCodeDisplay() {
    final codeDigits = widget.roomCode.split('');

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0x66FFFFFF),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2F0C7A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Invite code",
            style: TextStyle(
              color: Color(0xFF76539B),
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Wrap(
                spacing: 6,
                children: codeDigits.map((digit) {
                  return Container(
                    width: 38,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xEEF7EEFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x33805AB8), width: 1.0),
                    ),
                    child: Text(
                      digit,
                      style: const TextStyle(
                        color: Color(0xFF2F0A68),
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: widget.roomCode));
                  HapticFeedback.lightImpact();
                  snackbarKey.currentState?.showSnackBar(
                    const SnackBar(
                      content: Text("Invite code copied to clipboard!"),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.40),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.50)),
                  ),
                  child: const Icon(
                    Icons.copy_all_rounded,
                    color: Color(0xFF2F0A68),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "Share this code with friends to join.",
            style: TextStyle(
              color: Color(0xFF76539B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundPicker() {
    if (!widget.isHost) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0x66FFFFFF),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2F0C7A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total rounds',
                style: TextStyle(
                  color: Color(0xFF2F0A68),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '$_selectedRounds rounds',
                style: const TextStyle(
                  color: Color(0xFF76539B),
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFFFFB800),
              inactiveTrackColor: const Color(0x33805AB8),
              trackHeight: 6,
              thumbColor: const Color(0xFFFFB800),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayColor: const Color(0xFFFFB800).withOpacity(0.20),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              valueIndicatorColor: const Color(0xFF2F0A68),
              valueIndicatorTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            child: Slider(
              value: _selectedRounds.toDouble(),
              min: 3,
              max: 15,
              divisions: 12,
              onChanged: (value) {
                setState(() => _selectedRounds = value.toInt());
                HapticFeedback.selectionClick();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersJoinedCard(List<dynamic> players) {
    final game = _currentGame;
    final minPlayers = game?.minPlayers ?? 3;
    final maxPlayers = game?.maxPlayers ?? 8;
    final playerCount = players.length;

    final needed = minPlayers - playerCount;
    final hasEnough = playerCount >= minPlayers;

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 600;
    final crossAxisCount = isDesktop ? 4 : 2;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0x66FFFFFF),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2F0C7A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Players joined",
                style: TextStyle(
                  color: Color(0xFF2F0A68),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.35)),
                ),
                child: Text(
                  '$playerCount / $maxPlayers joined',
                  style: const TextStyle(
                    color: Color(0xFF2F0A68),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hasEnough
                ? "Ready to start!"
                : "Need $needed more player${needed == 1 ? '' : 's'} to start.",
            style: TextStyle(
              color: hasEnough ? const Color(0xFF10B981) : const Color(0xFF76539B),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: isDesktop ? 1.2 : 1.3,
            ),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final player = players[index] as Map<String, dynamic>;
              return _buildPlayerCard(player, index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerCard(Map<String, dynamic> player, int index) {
    final isPlayerHost = player['isHost'] ?? false;
    final nickname = (player['nickname'] ?? 'Player').toString();
    final emoji = _getEmojiForIndex(index);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onLongPress: () {
        if (widget.isHost && !isPlayerHost) {
          HapticFeedback.heavyImpact();
          _showKickConfirmation(player['userId'], nickname);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isPlayerHost ? const Color(0x338B5CF6) : Colors.white.withOpacity(0.40),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isPlayerHost ? const Color(0xFF8B5CF6).withOpacity(0.50) : Colors.white.withOpacity(0.50),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            // Squircle Avatar
            SizedBox(
              width: 44,
              height: 44,
              child: Container(
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: ContinuousRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Name and Role
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nickname,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF2F0A68),
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isPlayerHost ? 'Host' : 'Player',
                    style: TextStyle(
                      color: isPlayerHost ? const Color(0xFF8B5CF6) : const Color(0xFF76539B),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionArea(int playerCount) {
    final game = _currentGame;
    final minP = game?.minPlayers ?? 3;
    final maxP = game?.maxPlayers ?? 8;
    final canStart = playerCount >= minP && playerCount <= maxP;
    final needed = minP - playerCount;

    if (!widget.isHost) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF2F0A68)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Waiting for the host to start ($playerCount connected)',
                    style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 13, fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: InkWell(
          onTap: (_isStarting || !canStart)
              ? null
              : () async {
                  setState(() => _isStarting = true);
                  HapticFeedback.mediumImpact();

                  try {
                    await firebaseService.startGame(
                      widget.roomCode,
                      widget.gameId,
                      hostChosenRounds: _selectedRounds,
                    );
                  } catch (e) {
                    if (mounted) setState(() => _isStarting = false);
                    snackbarKey.currentState?.showSnackBar(
                      SnackBar(content: Text('Could not start game: $e')),
                    );
                  }
                },
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: canStart ? null : const Color(0x33805AB8),
              gradient: canStart
                  ? const LinearGradient(
                      colors: [Color(0xFFFFDE5A), Color(0xFFFFB800)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    )
                  : null,
              border: canStart
                  ? null
                  : Border.all(color: const Color(0x33805AB8), width: 1.2),
              boxShadow: canStart
                  ? const [
                      BoxShadow(
                        color: Color(0x33FFB800),
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: _isStarting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF2B0759)),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (canStart) ...[
                        const Icon(
                          Icons.play_arrow_rounded,
                          color: Color(0xFF2B0759),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        canStart
                            ? 'Start Game'
                            : 'Need $needed more player${needed == 1 ? '' : 's'}',
                        style: TextStyle(
                          color: canStart ? const Color(0xFF2B0759) : const Color(0x992B0759),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  void _showInfoBottomSheet(BuildContext context, Game game) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
            decoration: const BoxDecoration(
              color: Color(0xFFF1E3FF),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 16),
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0x33805AB8),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0x1F8B5CF6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.info_outline_rounded, color: Color(0xFF2F0A68), size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Game briefing',
                              style: TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              game.name,
                              style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 22, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF76539B)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0x1F805AB8), height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Objective',
                          style: TextStyle(color: Color(0xFF2F0A68), fontSize: 13, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          game.description,
                          style: const TextStyle(color: Color(0xFF76539B), fontSize: 15, height: 1.5, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Rules',
                          style: TextStyle(color: Color(0xFF2F0A68), fontSize: 13, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.40),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withOpacity(0.50)),
                          ),
                          child: Text(
                            game.instructions,
                            style: const TextStyle(color: Color(0xFF76539B), fontSize: 14, height: 1.6, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            const Icon(Icons.people_outline_rounded, color: Color(0xFF2F0A68), size: 18),
                            const SizedBox(width: 8),
                            Text(
                              '${game.minPlayers}-${game.maxPlayers} players',
                              style: const TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
