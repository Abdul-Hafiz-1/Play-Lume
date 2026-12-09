import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/lume_avatars.dart';
import '../../core/recently_played_service.dart';
import '../../core/theme/lume_colors.dart';
import '../../core/theme/lume_typography.dart';
import '../../models/game_model.dart';
import '../../widgets/animations/lume_bouncy.dart';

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

  @override
  void dispose() {
    _nameController.dispose();
    _focusNode.dispose();
    super.dispose();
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
      final emoji = LumeAvatars.emojiForIndex(_players.length);
      _playerEmojis[name] = emoji;
      _players.add(name);
      _helperText = null;
    });
    _nameController.clear();
    _focusNode.requestFocus();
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
      final emoji = LumeAvatars.emojiForIndex(_players.length);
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final canStart = _players.length >= widget.game.minPlayers;
    final progress = (_players.length / widget.game.minPlayers).clamp(0.0, 1.0).toDouble();
    final progressText = _players.isEmpty
        ? 'Add ${widget.game.minPlayers} players to start.'
        : canStart
            ? 'Ready to start!'
            : '${_players.length} / ${widget.game.minPlayers} players added';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF130524) : const Color(0xFFFFF0F7),
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? LumeColors.darkBackgroundGradient()
              : LumeColors.playfulBackgroundGradient(),
        ),
        child: Stack(
          children: [
            // Ambient soft glow in top corner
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

            // Scrollable Content
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40.0 : 22.0,
                      vertical: isDesktop ? 32.0 : 20.0,
                    ),
                    children: [
                      // Back button
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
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
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: LumeColors.textPrimary,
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
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: LumeColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: LumeColors.borderSubtle,
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sports_esports_rounded,
                                color: LumeColors.primaryViolet,
                                size: 14,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${widget.game.name} · ${widget.game.minPlayers}–${widget.game.maxPlayers} players · Pass & Play',
                                style: TextStyle(
                                  color: LumeColors.softLavender,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Header
                      Text(
                        "Who's playing?",
                        style: TextStyle(
                          fontFamily: LumeTypography.headingFamily,
                          color: LumeColors.textPrimary,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add at least ${widget.game.minPlayers} players to get the table ready.',
                        style: TextStyle(
                          fontFamily: LumeTypography.bodyFamily,
                          color: LumeColors.textSecondary,
                          fontSize: 15,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Add Player Card
                      Container(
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
                              blurRadius: 20,
                              offset: const Offset(0, 8),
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
                                    height: 56,
                                    child: TextField(
                                      controller: _nameController,
                                      focusNode: _focusNode,
                                      textCapitalization: TextCapitalization.words,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _addPlayer(),
                                      style: TextStyle(
                                        fontFamily: LumeTypography.bodyFamily,
                                        color: LumeColors.textPrimary,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: LumeColors.surfaceElevated,
                                        hintText: 'Player name',
                                        hintStyle: TextStyle(color: LumeColors.textMuted),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(20),
                                          borderSide: BorderSide(color: LumeColors.borderSubtle, width: 1.0),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(20),
                                          borderSide: BorderSide(color: LumeColors.borderSubtle, width: 1.0),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(20),
                                          borderSide: BorderSide(color: LumeColors.primaryViolet, width: 1.5),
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
                                        colors: [LumeColors.primaryViolet, LumeColors.deepViolet],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: LumeColors.primaryViolet.withOpacity(0.35),
                                          blurRadius: 14,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.add_rounded, color: Colors.white, size: 26),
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
                                color: LumeColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: progress,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: canStart ? LumeColors.success : LumeColors.primaryViolet,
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
                              style: TextStyle(
                                fontFamily: LumeTypography.bodyFamily,
                                color: canStart ? LumeColors.success : LumeColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 18),
                            // Quick Add row
                            Text(
                              'Quick add',
                              style: TextStyle(
                                color: LumeColors.softLavender,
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
                          color: LumeColors.surface,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: LumeColors.borderSubtle,
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.30),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: _players.isEmpty
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 16),
                                  Icon(
                                    Icons.people_outline_rounded,
                                    color: LumeColors.textMuted,
                                    size: 36,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'No players yet',
                                    style: TextStyle(
                                      color: LumeColors.textPrimary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Add names above to build your table.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: LumeColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Each player receives an emoji avatar and secret card.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: LumeColors.textMuted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              )
                            : Column(
                                children: List.generate(_players.length, (index) {
                                  final name = _players[index];
                                  final emoji = _playerEmojis[name] ?? LumeAvatars.emojiForIndex(index);
                                  final isFirst = index == 0;

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Container(
                                      height: 64,
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      decoration: BoxDecoration(
                                        color: LumeColors.surfaceElevated,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: LumeColors.borderSubtle,
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: LumeColors.primaryViolet.withOpacity(0.18),
                                              borderRadius: BorderRadius.circular(14),
                                              border: Border.all(
                                                color: LumeColors.primaryViolet.withOpacity(0.40),
                                                width: 1.0,
                                              ),
                                            ),
                                            child: Text(
                                              emoji,
                                              style: const TextStyle(fontSize: 22),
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
                                                  style: TextStyle(
                                                    color: LumeColors.textPrimary,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                if (isFirst) ...[
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    'Starts first',
                                                    style: TextStyle(
                                                      color: LumeColors.primaryViolet,
                                                      fontSize: 11,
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
                                            icon: Icon(
                                              Icons.close_rounded,
                                              color: LumeColors.textMuted,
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
                          child: LumeBouncy(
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
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: canStart
                                    ? const LinearGradient(
                                        colors: [Color(0xFFFFF35A), Color(0xFFFFD21F)],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      )
                                    : null,
                                color: canStart ? null : (isDark ? Colors.white12 : Colors.black12),
                                border: canStart
                                    ? null
                                    : Border.all(
                                        color: isDark ? Colors.white12 : Colors.black12,
                                        width: 1.0,
                                      ),
                                boxShadow: canStart
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFFFFD21F).withOpacity(0.35),
                                          blurRadius: 18,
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
                                    color: canStart ? const Color(0xFF240A42) : (isDark ? Colors.white38 : Colors.black38),
                                    size: 22,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    canStart
                                        ? 'Start Game'
                                        : 'Need ${widget.game.minPlayers - _players.length} more',
                                    style: TextStyle(
                                      color: canStart ? const Color(0xFF240A42) : (isDark ? Colors.white38 : Colors.black38),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: LumeColors.surfaceElevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: LumeColors.borderSubtle,
            width: 1.0,
          ),
        ),
        child: Text(
          name,
          style: TextStyle(
            color: LumeColors.softLavender,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
