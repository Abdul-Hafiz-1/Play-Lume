import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:ui';

import '../../core/theme/lume_typography.dart';
import '../../models/game_model.dart';
import '../../services/firebase_service.dart' hide snackbarKey;
import '../../main.dart';

class GameSelectionLobbyScreen extends StatefulWidget {
  final Game game;
  const GameSelectionLobbyScreen({super.key, required this.game});

  @override
  State<GameSelectionLobbyScreen> createState() => _GameSelectionLobbyScreenState();
}

class _GameSelectionLobbyScreenState extends State<GameSelectionLobbyScreen> {
  bool _isProcessing = false;
  bool _isHostDashboard = false;
  String? _activeRoomCode;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  void _handleHostRoom() async {
    setState(() => _isProcessing = true);
    HapticFeedback.heavyImpact();

    try {
      final String? roomCode = await firebaseService.createRoom(widget.game.id);
      if (mounted && roomCode != null) {
        setState(() {
          _activeRoomCode = roomCode;
          _isHostDashboard = true;
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isProcessing = false);
      snackbarKey.currentState?.showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _openQRScanner() {
    Navigator.pop(context); // Close the bottom sheet first
    showDialog(
      context: context,
      builder: (context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text("Scan Host QR"),
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: MobileScanner(
          onDetect: (capture) {
            final List<Barcode> barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              final String? code = barcodes.first.rawValue;
              if (code != null) {
                Navigator.pop(context); // Close scanner
                _joinRoomWithCode(code);
              }
            }
          },
        ),
      ),
    );
  }

  void _joinRoomWithCode(String code) async {
    setState(() => _isProcessing = true);
    bool success = await firebaseService.joinGameRoom(code, firebaseService.nickname ?? "Player");

    if (success && mounted) {
      Navigator.pushNamed(context, '/waiting_lobby', arguments: {
        'roomCode': code,
        'gameId': widget.game.id,
        'isHost': false,
      });
    } else {
      if (mounted) setState(() => _isProcessing = false);
      snackbarKey.currentState?.showSnackBar(const SnackBar(content: Text("Invalid Room Code")));
    }
  }

  void _kickPlayer(String playerUserId) async {
    // await firebaseService.kickPlayer(_activeRoomCode!, playerUserId);
    HapticFeedback.vibrate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: _isHostDashboard ? _buildHostDashboard() : _buildInitialSelection(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialSelection() {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 600;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 40.0 : 24.0,
        vertical: isDesktop ? 36.0 : 24.0,
      ),
      children: [
        _buildBackButton(
          onTap: () => Navigator.pop(context),
        ),

        const Text(
          "Remote Play",
          style: TextStyle(
            fontFamily: LumeTypography.headingFamily,
            color: Color(0xFF2F0C7A),
            fontSize: 34,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Play ${widget.game.name} together from everyone’s phone.',
          style: const TextStyle(
            fontFamily: LumeTypography.bodyFamily,
            color: Color(0xFF6F3F96),
            fontSize: 15,
            height: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 24),

        // Main game context card
        _heroLockup(),

        const SizedBox(height: 24),

        // Create room card
        _buildLobbyActionCard(
          eyebrow: "Host",
          title: "Create a room",
          subtitle: "Create a private code and let everyone join from their phone.",
          icon: Icons.hub_rounded,
          color: const Color(0xFFFFB800), // warm gold/yellow
          onTap: _isProcessing ? () {} : _handleHostRoom,
          showLoading: _isProcessing,
        ),

        const SizedBox(height: 14),

        // Enter code card
        _buildLobbyActionCard(
          eyebrow: "Join",
          title: "Enter a code",
          subtitle: "Type the invite code or scan the host QR.",
          icon: Icons.qr_code_scanner_rounded,
          color: const Color(0xFFC084FC), // pink / violet
          onTap: _showJoinOptions,
        ),
      ],
    );
  }

  Widget _buildHostDashboard() {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 600;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 40.0 : 24.0,
        vertical: isDesktop ? 36.0 : 24.0,
      ),
      children: [
        _buildBackButton(
          icon: Icons.close_rounded,
          onTap: () => setState(() => _isHostDashboard = false),
        ),

        const Text(
          "Room Active",
          style: TextStyle(
            fontFamily: LumeTypography.headingFamily,
            color: Color(0xFF2F0C7A),
            fontSize: 34,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Share the code or QR with your friends.",
          style: TextStyle(
            fontFamily: LumeTypography.bodyFamily,
            color: Color(0xFF6F3F96),
            fontSize: 15,
            height: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 24),

        // Invite Panel Card (Frosted lavender card)
        Container(
          padding: EdgeInsets.all(isDesktop ? 32 : 24),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: const Color(0x66FFFFFF),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0x0F2F0C7A),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildQRCodeContainer(size: 220),
                    const SizedBox(width: 32),
                    Expanded(child: _buildInviteCodeInfoColumn()),
                  ],
                )
              : Column(
                  children: [
                    _buildQRCodeContainer(size: 200),
                    const SizedBox(height: 24),
                    _buildInviteCodeInfoColumn(),
                  ],
                ),
        ),

        const SizedBox(height: 24),

        // Players Joining Section
        _buildPlayersJoiningSection(),

        const SizedBox(height: 24),

        // Start/Open Waiting Room Button
        _buildOpenWaitingRoomButton(),
      ],
    );
  }

  Widget _buildQRCodeContainer({required double size}) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x0F2F0C7A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: QrImageView(
        data: _activeRoomCode!,
        version: QrVersions.auto,
        size: size - 32,
        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF2F0A68)),
        dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Color(0xFF2F0A68)),
      ),
    );
  }

  Widget _buildInviteCodeInfoColumn() {
    final codeString = _activeRoomCode ?? '';
    final codeDigits = codeString.split('');

    return Column(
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
        const SizedBox(height: 10),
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
                Clipboard.setData(ClipboardData(text: codeString));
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
        const SizedBox(height: 16),
        const Text(
          "Friends can scan the QR code or enter this invite code to join your room.",
          style: TextStyle(
            color: Color(0xFF76539B),
            fontSize: 12.5,
            height: 1.45,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildPlayersJoiningSection() {
    return Container(
      constraints: const BoxConstraints(minHeight: 140),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0x66FFFFFF),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x0F2F0C7A),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Players joining",
            style: TextStyle(
              color: Color(0xFF2F0A68),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          StreamBuilder(
            stream: firebaseService.getRoomStream(_activeRoomCode!),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: CircularProgressIndicator(color: Color(0xFF2F0A68)),
                  ),
                );
              }

              var roomData = snapshot.data!.data() as Map<String, dynamic>?;
              if (roomData == null) {
                return _buildEmptyPlayersJoining();
              }
              var players = roomData['players'] as List<dynamic>? ?? [];
              if (players.isEmpty) {
                return _buildEmptyPlayersJoining();
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: players.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  var player = players[index] as Map<String, dynamic>;
                  bool isPlayerHost = player['userId'] == firebaseService.userId;
                  final nickname = (player['nickname'] ?? 'Player').toString();
                  final emoji = _getEmojiForIndex(index);

                  return Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.40),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.50),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Squircle avatar
                        SizedBox(
                          width: 38,
                          height: 38,
                          child: Container(
                            alignment: Alignment.center,
                            decoration: ShapeDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: ContinuousRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            nickname,
                            style: const TextStyle(
                              color: Color(0xFF2F0A68),
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                        if (isPlayerHost)
                          _smallPill("Host", const Color(0xFF8B5CF6))
                        else
                          IconButton(
                            tooltip: 'Remove player',
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.person_remove_alt_1_rounded, color: Colors.redAccent, size: 20),
                            onPressed: () => _kickPlayer(player['userId']),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPlayersJoining() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 12),
        const Icon(
          Icons.people_outline_rounded,
          color: Color(0xFF6F3F96),
          size: 32,
        ),
        const SizedBox(height: 10),
        const Text(
          'Waiting for players...',
          style: TextStyle(
            color: Color(0xFF2F0A68),
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Joined players will appear here.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF6F3F96),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildOpenWaitingRoomButton() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/waiting_lobby', arguments: {
            'roomCode': _activeRoomCode,
            'gameId': widget.game.id,
            'isHost': true
          }),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFDE5A), Color(0xFFFFB800)],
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.play_arrow_rounded,
                  color: Color(0xFF2B0759),
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Open waiting room',
                  style: TextStyle(
                    color: Color(0xFF2B0759),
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

  void _showJoinOptions() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildJoinOptionsSheet(),
    );
  }

  Widget _buildJoinOptionsSheet() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF1E3FF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0x33805AB8),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            "Join a room",
            style: TextStyle(
              color: Color(0xFF2F0A68),
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Use the fastest option available at the table.",
            style: TextStyle(
              color: Color(0xFF76539B),
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          _joinOptionTile(Icons.qr_code_2_rounded, "Scan QR code", "Point camera at host's device", _openQRScanner),
          const SizedBox(height: 10),
          _joinOptionTile(Icons.keyboard_rounded, "Manual entry", "Enter 6-digit room code", _showManualInputDialog),
        ],
      ),
    );
  }

  void _showManualInputDialog() {
    Navigator.pop(context); // Close sheet
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: AlertDialog(
          backgroundColor: const Color(0xFFF1E3FF),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            "Enter Room Code",
            style: TextStyle(
              color: Color(0xFF2F0A68),
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.text,
            style: const TextStyle(
              color: Color(0xFF2F0A68),
              fontSize: 24,
              letterSpacing: 4,
              fontWeight: FontWeight.w900,
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: "XXXXXX",
              hintStyle: const TextStyle(color: Color(0x33805AB8)),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0x33805AB8)),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF8B5CF6), width: 2),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "CANCEL",
                style: TextStyle(
                  color: Color(0xFF76539B),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _joinRoomWithCode(controller.text.toUpperCase());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B5CF6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text(
                "JOIN",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _joinOptionTile(IconData icon, String title, String sub, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.40),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.50)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: ShapeDecoration(
                color: const Color(0xFF8B5CF6).withOpacity(0.12),
                shape: ContinuousRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Icon(icon, color: const Color(0xFF2F0A68)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF2F0A68),
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    sub,
                    style: const TextStyle(
                      color: Color(0xFF76539B),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF76539B),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackButton({required VoidCallback onTap, IconData icon = Icons.arrow_back_ios_new_rounded}) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: InkWell(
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
              boxShadow: [
                BoxShadow(
                  color: const Color(0x0F2F0C7A),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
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
        ),
      ),
    );
  }

  Widget _heroLockup() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0x66FFFFFF),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x0F2F0C7A),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withOpacity(0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.35)),
            ),
            child: const Text(
              'Online Play',
              style: TextStyle(
                color: Color(0xFF2F0A68),
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.game.name,
            style: const TextStyle(
              color: Color(0xFF2F0A68),
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Gather everyone into one shared room before the game starts.',
            style: TextStyle(
              color: Color(0xFF76539B),
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.people_outline_rounded, size: 14, color: Color(0xFF76539B)),
              const SizedBox(width: 4),
              Text(
                '${widget.game.minPlayers}–${widget.game.maxPlayers} players',
                style: const TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 14),
              const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF76539B)),
              const SizedBox(width: 4),
              Text(
                '${widget.game.duration} min',
                style: const TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 14),
              const Icon(Icons.bar_chart_rounded, size: 14, color: Color(0xFF76539B)),
              const SizedBox(width: 4),
              Text(
                widget.game.difficulty,
                style: const TextStyle(color: Color(0xFF76539B), fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _smallPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.42)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.2),
      ),
    );
  }

  Widget _buildLobbyActionCard({
    required String eyebrow,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool showLoading = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 106,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0x66FFFFFF),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: const Color(0x66FFFFFF),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0F2F0C7A),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: ShapeDecoration(
                color: color.withOpacity(0.14),
                shape: ContinuousRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: color.withOpacity(0.38)),
                ),
              ),
              child: showLoading
                  ? const Padding(
                      padding: EdgeInsets.all(17),
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF2F0A68)),
                    )
                  : Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF2F0A68),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF76539B),
                      fontSize: 12,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF76539B),
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
