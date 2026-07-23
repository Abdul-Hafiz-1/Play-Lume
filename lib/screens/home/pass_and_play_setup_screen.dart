import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/lume_typography.dart';
import '../../core/recently_played_service.dart';
import '../../models/game_model.dart';

class PassAndPlaySetupScreen extends StatefulWidget {
  final Game game;

  const PassAndPlaySetupScreen({super.key, required this.game});

  @override
  State<PassAndPlaySetupScreen> createState() => _PassAndPlaySetupScreenState();
}

class _PassAndPlaySetupScreenState extends State<PassAndPlaySetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final List<String> _players = [];
  final Map<String, String> _playerEmojis = {};
  String? _helperText;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  void _addPlayer() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _helperText = 'Enter a player name.');
      return;
    }
    if (_players.any((player) => player.toLowerCase() == name.toLowerCase())) {
      setState(() => _helperText = 'This player is already added.');
      return;
    }
    if (_players.length >= widget.game.maxPlayers) {
      setState(
        () => _helperText = 'This game supports up to ${widget.game.maxPlayers} players.',
      );
      return;
    }

    HapticFeedback.selectionClick();
    setState(() {
      final emoji = _getEmojiForIndex(_players.length);
      _playerEmojis[name] = emoji;
      _players.add(name);
      _helperText = null;
    });
    _nameController.clear();
    _focusNode.requestFocus(); // Auto focus back to input
  }

  void _removePlayer(int index) {
    HapticFeedback.selectionClick();
    final name = _players[index];
    setState(() {
      _players.removeAt(index);
      _playerEmojis.remove(name);
      _helperText = null;
    });
  }

  void _addSuggestedPlayer(String name) {
    if (_players.any((player) => player.toLowerCase() == name.toLowerCase())) {
      setState(() => _helperText = 'This player is already added.');
      return;
    }
    if (_players.length >= widget.game.maxPlayers) {
      setState(
        () => _helperText = 'This game supports up to ${widget.game.maxPlayers} players.',
      );
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      final emoji = _getEmojiForIndex(_players.length);
      _playerEmojis[name] = emoji;
      _players.add(name);
      _helperText = null;
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 800;

    final canStart = _players.length >= widget.game.minPlayers;
    final progress = (_players.length / widget.game.minPlayers).clamp(0.0, 1.0).toDouble();
    final progressText = _players.isEmpty
        ? 'Add ${widget.game.minPlayers} players to start.'
        : canStart
            ? 'Ready to start!'
            : '${_players.length} / ${widget.game.minPlayers} players added';

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF1E3FF),
              Color(0xFFD7B8FF),
              Color(0xFF9B63E8),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Glowing background blobs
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

            // Scrollable Content
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40.0 : 24.0,
                      vertical: isDesktop ? 36.0 : 24.0,
                    ),
                    children: [
                      // Circular frosted glass Back button
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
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
                              child: const Center(
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Color(0xFF2F0C7A),
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Game Context Strip
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.35),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0x33805AB8),
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.sports_esports_rounded,
                                color: Color(0xFF2F0A68),
                                size: 12,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${widget.game.name}  ·  ${widget.game.minPlayers}–${widget.game.maxPlayers} players  ·  Pass & Play',
                                style: const TextStyle(
                                  color: Color(0xFF2F0A68),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Header Row
                      const Text(
                        "Who's playing?",
                        style: TextStyle(
                          fontFamily: LumeTypography.headingFamily,
                          color: Color(0xFF2F0C7A),
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add at least ${widget.game.minPlayers} players to get the party started.',
                        style: const TextStyle(
                          fontFamily: LumeTypography.bodyFamily,
                          color: Color(0xFF6F3F96),
                          fontSize: 15,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Add Player Frosted Setup Card (66% opacity white card)
                      Container(
                        padding: const EdgeInsets.all(24),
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
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 58,
                                    child: TextField(
                                      controller: _nameController,
                                      focusNode: _focusNode,
                                      textCapitalization: TextCapitalization.words,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _addPlayer(),
                                      style: const TextStyle(
                                        fontFamily: LumeTypography.bodyFamily,
                                        color: Color(0xFF2F0A68),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: const Color(0xEEF7EEFF),
                                        hintText: 'Player name',
                                        hintStyle: const TextStyle(color: Color(0x99805AB8)),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(22),
                                          borderSide: const BorderSide(color: Color(0x33805AB8), width: 1.0),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(22),
                                          borderSide: const BorderSide(color: Color(0x33805AB8), width: 1.0),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(22),
                                          borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                InkWell(
                                  onTap: _addPlayer,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFFFFDE5A), Color(0xFFFFB800)],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0x33FFB800),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.add_rounded, color: Color(0xFF2B0759), size: 24),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Custom progress bar
                            Container(
                              height: 6,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.24),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: progress,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2F0A68),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Progress helper text
                            Text(
                              _helperText ?? progressText,
                              style: const TextStyle(
                                fontFamily: LumeTypography.bodyFamily,
                                color: Color(0xFF6F3F96),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 18),
                            // Quick Add row
                            const Text(
                              'Quick add',
                              style: TextStyle(
                                color: Color(0xFF2F0A68),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _buildQuickChip('You'),
                                _buildQuickChip('Friend 1'),
                                _buildQuickChip('Friend 2'),
                                _buildQuickChip('Guest'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Player List Card
                      Container(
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
                        child: _players.isEmpty
                            ? Column(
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
                                    'No players yet',
                                    style: TextStyle(
                                      color: Color(0xFF2F0A68),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Add names above to build your table.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF6F3F96),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Each player gets their own emoji avatar.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xFF6F3F96).withOpacity(0.80),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: List.generate(_players.length, (index) {
                                  final name = _players[index];
                                  final emoji = _playerEmojis[name] ?? '🙂';
                                  final isFirst = index == 0;

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Container(
                                      height: 64,
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.40),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.50),
                                          width: 1.0,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0x052F0C7A),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          // Squircle avatar badge
                                          SizedBox(
                                            width: 48,
                                            height: 48,
                                            child: Container(
                                              alignment: Alignment.center,
                                              decoration: ShapeDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                ),
                                                shape: ContinuousRectangleBorder(
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                              ),
                                              child: Text(
                                                emoji,
                                                style: const TextStyle(
                                                  fontSize: 22,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  name,
                                                  style: const TextStyle(
                                                    color: Color(0xFF2F0A68),
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                if (isFirst) ...[
                                                  const SizedBox(height: 2),
                                                  const Text(
                                                    'Starts first',
                                                    style: TextStyle(
                                                      color: Color(0xFF8B5CF6),
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w800,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            constraints: const BoxConstraints(),
                                            padding: EdgeInsets.zero,
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              color: Color(0xFF6F3F96),
                                              size: 20,
                                            ),
                                            onPressed: () => _removePlayer(index),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                      ),
                      const SizedBox(height: 24),

                      // Start Game Action
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 540),
                          child: InkWell(
                            onTap: canStart
                                ? () async {
                                    HapticFeedback.mediumImpact();
                                    await RecentlyPlayedService().addRecentlyPlayed(widget.game.id);
                                    if (context.mounted) {
                                      Navigator.pushNamed(
                                        context,
                                        widget.game.actualGameRouteName,
                                        arguments: {'players': _players},
                                      );
                                    }
                                  }
                                : null,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: canStart
                                    ? const LinearGradient(
                                        colors: [Color(0xFFFFDE5A), Color(0xFFFFB800)],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      )
                                    : null,
                                color: canStart ? null : Colors.white.withOpacity(0.24),
                                border: canStart
                                    ? null
                                    : Border.all(
                                        color: Colors.white.withOpacity(0.40),
                                        width: 1.0,
                                      ),
                                boxShadow: canStart
                                    ? [
                                        BoxShadow(
                                          color: const Color(0x33FFB800),
                                          blurRadius: 14,
                                          offset: const Offset(0, 6),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    canStart ? Icons.play_arrow_rounded : Icons.people_outline_rounded,
                                    color: canStart ? const Color(0xFF2B0759) : const Color(0xFF6F3F96),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    canStart
                                        ? 'Start Game'
                                        : 'Need ${widget.game.minPlayers - _players.length} more',
                                    style: TextStyle(
                                      color: canStart ? const Color(0xFF2B0759) : const Color(0xFF6F3F96),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickChip(String name) {
    return InkWell(
      onTap: () => _addSuggestedPlayer(name),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.35),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: const Color(0x33805AB8),
            width: 1.0,
          ),
        ),
        child: Text(
          name,
          style: const TextStyle(
            color: Color(0xFF2F0A68),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
