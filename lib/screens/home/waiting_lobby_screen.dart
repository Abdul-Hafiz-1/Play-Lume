import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/lume_avatars.dart';
import '../../core/navigation.dart';
import '../../core/theme/lume_colors.dart';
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
          backgroundColor: LumeColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: LumeColors.borderAccent, width: 1.2),
          ),
          title: Text(
            'Remove $nickname?',
            style: TextStyle(
              color: LumeColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontFamily: LumeTypography.headingFamily,
            ),
          ),
          content: Text(
            'They will leave this waiting room and return home.',
            style: TextStyle(
              color: LumeColors.textSecondary,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: LumeColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LumeColors.danger,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                firebaseService.kickPlayer(widget.roomCode, targetUserId);
              },
              child: const Text('Remove', style: TextStyle(fontWeight: FontWeight.bold)),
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
    final isDesktop = width >= 800;

    return Scaffold(
      backgroundColor: LumeColors.background,
      body: Container(
        decoration: const BoxDecoration(
          color: LumeColors.background,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF161022),
              Color(0xFF100D18),
              Color(0xFF0C0A13),
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Soft ambient glow
            Positioned(
              top: -120,
              right: -80,
              child: IgnorePointer(
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        LumeColors.primaryViolet.withOpacity(0.09),
                        Colors.transparent,
                      ],
                    ),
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
                        style: TextStyle(color: LumeColors.danger, fontWeight: FontWeight.bold),
                      ),
                    );
                  }

                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return Center(child: CircularProgressIndicator(color: LumeColors.primaryViolet));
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
                          isDesktop ? 40.0 : 22.0,
                          isDesktop ? 32.0 : 20.0,
                          isDesktop ? 40.0 : 22.0,
                          120.0,
                        ),
                        children: [
                          _buildHeader(game),
                          const SizedBox(height: 24),
                          _buildRoomCodeDisplay(),
                          const SizedBox(height: 18),
                          _buildRoundPicker(),
                          const SizedBox(height: 22),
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
                style: TextStyle(
                  color: LumeColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  fontFamily: LumeTypography.headingFamily,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.isHost ? 'Host Waiting Room' : 'Player Waiting Room',
                style: TextStyle(
                  color: LumeColors.softLavender,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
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
          color: LumeColors.surfaceElevated,
          border: Border.all(
            color: LumeColors.borderSubtle,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.30),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            Icons.info_outline_rounded,
            color: LumeColors.textPrimary,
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
          color: LumeColors.surfaceElevated,
          border: Border.all(
            color: LumeColors.borderSubtle,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.30),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            icon,
            color: LumeColors.textPrimary,
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildRoomCodeDisplay() {
    final codeDigits = widget.roomCode.split('');

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: LumeColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: LumeColors.borderSubtle,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Invite Code",
                style: TextStyle(
                  color: LumeColors.softLavender,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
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
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: LumeColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: LumeColors.borderSubtle),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.copy_all_rounded,
                        color: LumeColors.primaryViolet,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Copy',
                        style: TextStyle(
                          color: LumeColors.primaryViolet,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: codeDigits.map((digit) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Container(
                    width: 38,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: LumeColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: LumeColors.borderAccent, width: 1.0),
                    ),
                    child: Text(
                      digit,
                      style: TextStyle(
                        color: LumeColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        fontFamily: LumeTypography.monoFamily,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Share this 8-digit code with friends to join this table.",
            style: TextStyle(
              color: LumeColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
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
        color: LumeColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: LumeColors.borderSubtle,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Rounds',
                style: TextStyle(
                  color: LumeColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '$_selectedRounds rounds',
                style: TextStyle(
                  color: LumeColors.primaryViolet,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: LumeColors.primaryViolet,
              inactiveTrackColor: LumeColors.surfaceElevated,
              trackHeight: 6,
              thumbColor: LumeColors.primaryViolet,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayColor: LumeColors.primaryViolet.withOpacity(0.20),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              valueIndicatorColor: LumeColors.surfaceElevated,
              valueIndicatorTextStyle: TextStyle(color: LumeColors.textPrimary, fontWeight: FontWeight.bold),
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
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: LumeColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: LumeColors.borderSubtle,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Players Joined",
                style: TextStyle(
                  color: LumeColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: LumeTypography.headingFamily,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: LumeColors.primaryViolet.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: LumeColors.primaryViolet.withOpacity(0.40)),
                ),
                child: Text(
                  '$playerCount / $maxPlayers joined',
                  style: TextStyle(
                    color: LumeColors.primaryViolet,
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
              color: hasEnough ? LumeColors.success : LumeColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: isDesktop ? 1.4 : 1.35,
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
    final emoji = LumeAvatars.emojiForIndex(index);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onLongPress: () {
        if (widget.isHost && !isPlayerHost) {
          HapticFeedback.heavyImpact();
          _showKickConfirmation(player['userId'], nickname);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isPlayerHost
              ? LumeColors.primaryViolet.withOpacity(0.15)
              : LumeColors.surfaceElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isPlayerHost
                ? LumeColors.primaryViolet.withOpacity(0.50)
                : LumeColors.borderSubtle,
            width: 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: LumeColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LumeColors.borderSubtle),
              ),
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nickname,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LumeColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isPlayerHost ? 'Host' : 'Player',
                    style: TextStyle(
                      color: isPlayerHost ? LumeColors.primaryViolet : LumeColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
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
              color: LumeColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: LumeColors.borderSubtle, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: LumeColors.primaryViolet),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Waiting for the host to start ($playerCount connected)',
                    style: TextStyle(color: LumeColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w800),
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
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: canStart ? null : LumeColors.surfaceElevated.withOpacity(0.50),
              gradient: canStart
                  ? const LinearGradient(
                      colors: [LumeColors.primaryViolet, LumeColors.deepViolet],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    )
                  : null,
              border: canStart ? null : Border.all(color: LumeColors.borderSubtle, width: 1.2),
              boxShadow: canStart
                  ? [
                      BoxShadow(
                        color: LumeColors.primaryViolet.withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: _isStarting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (canStart) ...[
                        const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        canStart
                            ? 'Start Game'
                            : 'Need $needed more player${needed == 1 ? '' : 's'}',
                        style: TextStyle(
                          color: canStart ? Colors.white : LumeColors.textMuted,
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
            decoration: BoxDecoration(
              color: LumeColors.surfaceElevated,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: LumeColors.borderAccent, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 16),
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LumeColors.textMuted.withOpacity(0.5),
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
                        decoration: BoxDecoration(
                          color: LumeColors.primaryViolet.withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.info_outline_rounded, color: LumeColors.primaryViolet, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Game Briefing',
                              style: TextStyle(color: LumeColors.softLavender, fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              game.name,
                              style: TextStyle(
                                color: LumeColors.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                fontFamily: LumeTypography.headingFamily,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: LumeColors.textSecondary),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Divider(color: LumeColors.borderSubtle, height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Objective',
                          style: TextStyle(color: LumeColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          game.description,
                          style: TextStyle(color: LumeColors.textSecondary, fontSize: 14, height: 1.5, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Rules',
                          style: TextStyle(color: LumeColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: LumeColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: LumeColors.borderSubtle),
                          ),
                          child: Text(
                            game.instructions,
                            style: TextStyle(color: LumeColors.textSecondary, fontSize: 14, height: 1.6, fontWeight: FontWeight.w500),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Icon(Icons.people_outline_rounded, color: LumeColors.primaryViolet, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              '${game.minPlayers}-${game.maxPlayers} players',
                              style: TextStyle(color: LumeColors.softLavender, fontSize: 12, fontWeight: FontWeight.w800),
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
