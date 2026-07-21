import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:play_lumee/screens/games/mafia_result_screen.dart';
import '../../logic/mafia_engine.dart';
import '../../core/theme/lume_typography.dart';
import 'mafia_noir_widgets.dart';
import 'mafia_night_screen.dart';
import '../../services/voice_service.dart';

enum DayStage { discussion, voting, judgeHandoff, judgeDecision, tribunalReview, execution }

class MafiaDayScreen extends StatefulWidget {
  final MafiaSession session;
  const MafiaDayScreen({super.key, required this.session});

  @override
  State<MafiaDayScreen> createState() => _MafiaDayScreenState();
}

class _MafiaDayScreenState extends State<MafiaDayScreen> with TickerProviderStateMixin {
  DayStage _currentStage = DayStage.discussion;
  int _secondsRemaining = 180;
  Timer? _timer;

  // Voters list & cast votes
  final List<String> _votersList = [];
  int _voterIndex = 0;
  bool _voterUnlocked = false;
  final Map<String, String> _castVotes = {}; // "Voter -> Target" ("SKIP" for skip)

  // Selected card for inline expansion voting
  String? _expandedTargetName;

  // Vote turn timer
  Timer? _voteTurnTimer;
  int _voteSecondsRemaining = 60;

  // Tally & Outcome
  String? _exiledPlayer;
  bool _crowdFavoriteTriggered = false;
  String? _crowdSavedPlayerName;
  Map<String, double> _finalTally = {};

  // Judge parameters
  String? _judgePlayerName;
  bool _judgeUnlocked = false;

  late AnimationController _pulseController;

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    
    _secondsRemaining = widget.session.discussionTime;
    _startTimer();
    _buildVotersList();
    _findJudge();

    // Voice triggers for discussion start
    voiceService.handleGameStateChange('MAFIA', 'discussion');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _voteTurnTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _buildVotersList() {
    _votersList.clear();
    for (var p in widget.session.survivors) {
      if (p != widget.session.blockedVotePlayer) {
        _votersList.add(p);
      }
    }
  }

  void _findJudge() {
    _judgePlayerName = null;
    for (var p in widget.session.survivors) {
      if (widget.session.roles[p] == 'JUDGE') {
        _judgePlayerName = p;
        break;
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
        if (_secondsRemaining <= 10) HapticFeedback.vibrate();
      } else {
        _timer?.cancel();
        _goToVotingPhase();
      }
    });
  }

  void _goToVotingPhase() {
    _timer?.cancel();
    setState(() {
      _currentStage = DayStage.voting;
      _voterIndex = 0;
      _voterUnlocked = false;
      _expandedTargetName = null;
      _castVotes.clear();
    });

    // Mute all players for voting secrecy
    voiceService.handleGameStateChange('MAFIA', 'voting');
  }

  void _startVoteTurnTimer() {
    _voteTurnTimer?.cancel();
    _voteSecondsRemaining = widget.session.votingTime;
    _voteTurnTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_voteSecondsRemaining > 0) {
        setState(() {
          _voteSecondsRemaining--;
        });
        if (_voteSecondsRemaining <= 5) HapticFeedback.vibrate();
      } else {
        _voteTurnTimer?.cancel();
        _registerVote("SKIP");
      }
    });
  }

  void _registerVote(String target) {
    _voteTurnTimer?.cancel();
    final voter = _votersList[_voterIndex];
    _castVotes[voter] = target;

    setState(() {
      _expandedTargetName = null;
      if (_voterIndex < _votersList.length - 1) {
        _voterIndex++;
        _voterUnlocked = false;
      } else {
        _calculateTribunalTally();
      }
    });
    HapticFeedback.lightImpact();
  }

  void _calculateTribunalTally() {
    final tally = <String, double>{};
    _castVotes.forEach((voter, target) {
      if (target != "SKIP") {
        final double weight = widget.session.roles[voter] == 'CROWD_FAVORITE' ? 2.0 : 1.0;
        tally[target] = (tally[target] ?? 0.0) + weight;
      }
    });

    widget.session.phantomVotes.forEach((phantom, target) {
      tally[target] = (tally[target] ?? 0.0) + 1.0;
    });

    _finalTally = tally;

    if (tally.isEmpty) {
      _exiledPlayer = "NONE";
    } else {
      double maxVotes = 0.0;
      List<String> tiedCandidates = [];
      tally.forEach((target, votes) {
        if (votes > maxVotes) {
          maxVotes = votes;
          tiedCandidates = [target];
        } else if (votes == maxVotes) {
          tiedCandidates.add(target);
        }
      });

      if (tiedCandidates.length == 1) {
        _exiledPlayer = tiedCandidates.first;
      } else {
        final tbTarget = widget.session.lastDayTiebreakerTarget;
        if (tbTarget != null && tiedCandidates.contains(tbTarget)) {
          _exiledPlayer = tbTarget;
        } else {
          final rand = Random.secure();
          _exiledPlayer = tiedCandidates[rand.nextInt(tiedCandidates.length)];
        }
      }
    }

    final hasJudge = _judgePlayerName != null;
    final charges = widget.session.judgeChargesRemaining;
    final lastUsed = widget.session.judgeLastUsedRound;
    final current = widget.session.currentRound;

    final isJudgeRecharged = lastUsed == 0 || (current - lastUsed) >= 2;

    if (hasJudge && charges > 0 && isJudgeRecharged && _exiledPlayer != "NONE" && _exiledPlayer != null) {
      setState(() {
        _currentStage = DayStage.judgeHandoff;
        _judgeUnlocked = false;
      });
    } else {
      _applyTribunalExile();
    }
  }

  void _applyTribunalExile() {
    _crowdFavoriteTriggered = false;
    _crowdSavedPlayerName = null;

    if (_exiledPlayer != null && _exiledPlayer != "NONE") {
      final target = _exiledPlayer!;
      if (widget.session.roles[target] == 'CROWD_FAVORITE' &&
          !widget.session.crowdFavoriteSaved.contains(target)) {
        widget.session.crowdFavoriteSaved.add(target);
        _crowdFavoriteTriggered = true;
        _crowdSavedPlayerName = target;
        _exiledPlayer = "NONE";
      } else {
        widget.session.deceased.add(target);
        if (widget.session.roles[target] == 'JESTER') {
          widget.session.jesterWinners.add(target);
        }
        if (widget.session.roles[target] == 'LOUDMOUTH') {
          widget.session.triggerLoudmouthExileClue(target);
        }
      }
    }

    setState(() {
      _currentStage = DayStage.tribunalReview;
    });
  }

  void _triggerJudgeRevote() {
    widget.session.judgeChargesRemaining--;
    widget.session.judgeLastUsedRound = widget.session.currentRound;

    setState(() {
      _currentStage = DayStage.voting;
      _voterIndex = 0;
      _voterUnlocked = false;
      _expandedTargetName = null;
      _castVotes.clear();
      _exiledPlayer = null;
      _crowdFavoriteTriggered = false;
      _crowdSavedPlayerName = null;
    });
    HapticFeedback.heavyImpact();
  }

  void _confirmExileAndProceed() {
    final winner = widget.session.checkWinner();
    if (winner != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MafiaResultScreen(winner: winner, session: widget.session),
        ),
      );
    } else {
      // Transition back to night phase mutes
      voiceService.handleGameStateChange('MAFIA', 'night');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MafiaNightScreen(session: widget.session)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0214),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildStageBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  if (_currentStage != DayStage.discussion)
                    MafiaHeader(
                      title: _getHeaderTitle(),
                      subtitle: _getHeaderSubtitle(),
                      isNight: false,
                    ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _buildStageContent(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageBackground() {
    if (_currentStage == DayStage.discussion) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/town_hall.jpg', fit: BoxFit.cover),
          Container(color: Colors.black.withOpacity(0.75)),
        ],
      );
    }
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B0830), Color(0xFF0C0214)],
        ),
      ),
    );
  }

  String _getHeaderTitle() {
    switch (_currentStage) {
      case DayStage.voting:
        return "THE TRIBUNAL";
      case DayStage.judgeHandoff:
      case DayStage.judgeDecision:
        return "JUDGE INTERVENTION";
      case DayStage.tribunalReview:
        return "TRIBUNAL VERDICT";
      case DayStage.execution:
      default:
        return "EXILE VERDICT";
    }
  }

  String _getHeaderSubtitle() {
    switch (_currentStage) {
      case DayStage.voting:
        return "CAST SECRET TRIBUNAL BALLOTS";
      case DayStage.judgeHandoff:
      case DayStage.judgeDecision:
        return "PRIVATE COURTROOM DECISION";
      case DayStage.tribunalReview:
        return "TRIBUNAL RESULTS SUMMARY";
      default:
        return "VERDICT EXPLAINED";
    }
  }

  Widget _buildStageContent() {
    switch (_currentStage) {
      case DayStage.discussion:
        return _buildDiscussionUI();
      case DayStage.voting:
        return _buildVotingFlow();
      case DayStage.judgeHandoff:
        return _buildJudgeHandoffScreen();
      case DayStage.judgeDecision:
        return _buildJudgeDecisionUI();
      case DayStage.tribunalReview:
        return _buildTribunalReviewUI();
      case DayStage.execution:
        return _buildExecutionUI();
    }
  }

  Widget _buildDiscussionUI() {
    final silenced = widget.session.silencedPlayer;

    // Clutter-free UI: Phone stays out of the way. Discussion happens outside phone.
    return Column(
      key: const ValueKey("discussion"),
      children: [
        if (silenced != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.20)),
            ),
            child: Row(
              children: [
                const Icon(Icons.volume_off_rounded, color: Color(0xFF8B5CF6), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "SILENCED: ${silenced.toUpperCase()} cannot speak today!",
                    style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        const Spacer(),
        _buildNeonTimer(),
        const Spacer(),

        // Living Players Row at the bottom
        const Text(
          "LIVING OPERATIVES",
          style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: widget.session.survivors.map((p) {
              final pIndex = widget.session.allPlayers.indexOf(p);
              final emoji = _getEmojiForIndex(pIndex);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF210C35),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF10B981), width: 1.5),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 14)),
              );
            }).toList(),
          ),
        ),
        const Spacer(),

        MafiaPrimaryButton(
          label: "PROCEED TO TRIBUNAL",
          onPressed: _goToVotingPhase,
        ),
      ],
    );
  }

  Widget _buildNeonTimer() {
    Color timerColor = _secondsRemaining < 30 ? const Color(0xFFE11D48) : const Color(0xFFFFB800);

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF210C35).withOpacity(0.80),
            border: Border.all(color: const Color(0x33E11D48), width: 1.5),
          ),
        ),
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return SizedBox(
              width: 140,
              height: 140,
              child: CustomPaint(
                painter: ChronoPainter(
                  progress: _secondsRemaining / widget.session.discussionTime,
                  color: timerColor,
                  pulse: _pulseController.value,
                ),
              ),
            );
          },
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "DISCUSSION",
              style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 2),
            Text(
              "${(_secondsRemaining ~/ 60)}:${(_secondsRemaining % 60).toString().padLeft(2, '0')}",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: const Color(0xFFF8EAFF),
                fontFamily: LumeTypography.headingFamily,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVotingFlow() {
    if (_votersList.isEmpty) {
      return const Center(child: Text("No one is eligible to vote today."));
    }

    final voter = _votersList[_voterIndex];

    if (!_voterUnlocked) {
      return _buildVoterHandoverScreen(voter, _voterIndex, _votersList.length);
    }

    return _buildVoterBallotScreen(voter);
  }

  Widget _buildVoterHandoverScreen(String voterName, int index, int total) {
    return Column(
      key: ValueKey("handover-$voterName"),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.how_to_vote_rounded, color: Color(0xFFFFB800), size: 56),
        const SizedBox(height: 16),
        const Text(
          "PASS DEVICE TO VOTER",
          style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        const SizedBox(height: 6),
        Text(
          voterName.toUpperCase(),
          style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        const Text(
          "Cast your secret ballot. Secrecy is vital to Town survival.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 18),
        Text(
          "Voter ${index + 1} of $total",
          style: const TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 24),
        MafiaPrimaryButton(
          label: "OPEN BALLOT BOX",
          onPressed: () {
            setState(() {
              _voterUnlocked = true;
            });
            _startVoteTurnTimer();
          },
        ),
      ],
    );
  }

  Widget _buildVoterBallotScreen(String voterName) {
    final targets = widget.session.survivors.where((p) => p != voterName).toList();
    final isDoubleVoter = widget.session.roles[voterName] == 'CROWD_FAVORITE';

    return Column(
      key: ValueKey("ballot-$voterName"),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isDoubleVoter ? "YOUR VOTE COUNTS AS DOUBLE!" : "SELECT SUSPECT PORTRAIT CARD",
              style: TextStyle(
                color: isDoubleVoter ? const Color(0xFFFFD700) : const Color(0xFFC9A8D9),
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              "${_voteSecondsRemaining}s",
              style: TextStyle(
                color: _voteSecondsRemaining <= 5 ? const Color(0xFFE11D48) : const Color(0xFFFFB800),
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Inline Card Expansion Layout (No Modals)
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.15,
            ),
            itemCount: targets.length + 1,
            itemBuilder: (context, index) {
              if (index == targets.length) {
                return _buildInlineVoteCard("SKIP BALLOT", isSkip: true);
              }
              return _buildInlineVoteCard(targets[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInlineVoteCard(String name, {bool isSkip = false}) {
    final isExpanded = _expandedTargetName == name;
    final pIndex = isSkip ? 99 : widget.session.allPlayers.indexOf(name);
    final emoji = isSkip ? '🤷' : _getEmojiForIndex(pIndex);

    return InkWell(
      onTap: () {
        setState(() {
          _expandedTargetName = isExpanded ? null : name;
        });
        HapticFeedback.lightImpact();
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isExpanded ? const Color(0xFF31154D) : const Color(0xFF210C35).withOpacity(0.85),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isExpanded ? const Color(0xFFFFB800) : const Color(0x33C9A8D9),
            width: isExpanded ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isExpanded) ...[
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]),
                  shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 12)),
              ),
              const SizedBox(height: 6),
              Text(
                name.toUpperCase(),
                style: const TextStyle(color: Color(0xFFF8EAFF), fontWeight: FontWeight.w900, fontSize: 11),
              ),
            ] else ...[
              Text(
                isSkip ? "SKIP?" : "VOTE FOR ${name.toUpperCase()}?",
                style: const TextStyle(color: Color(0xFFF8EAFF), fontWeight: FontWeight.w900, fontSize: 10),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 30,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB800),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () {
                    _registerVote(isSkip ? "SKIP" : name);
                  },
                  child: const Text("CONFIRM", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildJudgeHandoffScreen() {
    return Column(
      key: const ValueKey("judge-handoff"),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MafiaNoirCard(
          isNight: false,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.gavel_rounded, color: Color(0xFFFF4500), size: 56),
              const SizedBox(height: 16),
              const Text(
                "PASS DEVICE TO THE JUDGE",
                style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5),
              ),
              const SizedBox(height: 12),
              const Text(
                "Your private court intervention screen is ready. Tap target to unlock.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 24),
              MafiaPrimaryButton(
                label: "ACCESS PRIVATE CHAMBERS",
                onPressed: () {
                  setState(() {
                    _currentStage = DayStage.judgeDecision;
                  });
                  HapticFeedback.mediumImpact();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildJudgeDecisionUI() {
    final target = _exiledPlayer!;
    final charges = widget.session.judgeChargesRemaining;

    return Column(
      key: const ValueKey("judge-decision"),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MafiaNoirCard(
          isNight: false,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.gavel_rounded, color: Color(0xFFFF4500), size: 56),
              const SizedBox(height: 16),
              const Text(
                "JUDICIAL INTERVENTION",
                style: TextStyle(color: Color(0xFFFF4500), fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 12),
              Text(
                "TRIBUNAL EXILE VERDICT: ${target.toUpperCase()}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                "Do you wish to trigger a revote? You have $charges charges remaining. If exercised, today's verdict is dismissed and the town will cast fresh ballots.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFC9A8D9), fontSize: 13, height: 1.45),
              ),
              const SizedBox(height: 24),
              MafiaDangerButton(
                label: "DISMISS & ORDER REVOTE ($charges Left)",
                onPressed: _triggerJudgeRevote,
              ),
              const SizedBox(height: 10),
              MafiaPrimaryButton(
                label: "LET VERDICT STAND",
                onPressed: () {
                  _applyTribunalExile();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTribunalReviewUI() {
    final showTally = !widget.session.anonymousVoting;

    return Column(
      key: const ValueKey("review"),
      children: [
        Expanded(
          child: MafiaNoirCard(
            isNight: false,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "BALLOT TALLY SUMMARY",
                  style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: showTally
                      ? ListView(
                          physics: const BouncingScrollPhysics(),
                          children: _finalTally.entries.map((e) {
                            final name = e.key;
                            final count = e.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(name.toUpperCase(), style: const TextStyle(color: Color(0xFFF8EAFF), fontWeight: FontWeight.w800)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: const Color(0xFF1B082B), borderRadius: BorderRadius.circular(8)),
                                    child: Text(
                                      "${count.toStringAsFixed(1)} Vote${count == 1.0 ? '' : 's'}",
                                      style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.w900, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        )
                      : const Center(
                          child: Text(
                            "Anonymous voting is active.\nBallot details are hidden.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 13, height: 1.4),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        MafiaPrimaryButton(
          label: "CONFIRM VERDICT",
          onPressed: () {
            setState(() {
              _currentStage = DayStage.execution;
            });
          },
        ),
      ],
    );
  }

  Widget _buildExecutionUI() {
    final tragedy = _exiledPlayer != null && _exiledPlayer != "NONE";

    return Column(
      key: const ValueKey("execution"),
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: MafiaNoirCard(
              isNight: false,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                    child: Image.asset(
                      'assets/town_hall.jpg',
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        if (_crowdFavoriteTriggered) ...[
                          const Icon(Icons.people_alt_rounded, color: Color(0xFFFFD700), size: 48),
                          const SizedBox(height: 12),
                          const Text(
                            "THE CROWD SURGES!",
                            style: TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.w900, letterSpacing: 1.5),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "${_crowdSavedPlayerName!.toUpperCase()} survived because they are the Crowd Favorite!",
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                        ] else if (tragedy) ...[
                          Text(
                            "${_exiledPlayer!.toUpperCase()} WAS EXILED",
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFFF8EAFF)),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "THEY WERE THE ${widget.session.roles[_exiledPlayer!]!.toUpperCase()}",
                            style: TextStyle(
                              color: widget.session.roles[_exiledPlayer!] == 'MAFIA' ||
                                      widget.session.roles[_exiledPlayer!] == 'SILENCER' ||
                                      widget.session.roles[_exiledPlayer!] == 'DISGUISER' ||
                                      widget.session.roles[_exiledPlayer!] == 'SABOTEUR'
                                  ? const Color(0xFFE11D48)
                                  : const Color(0xFF10B981),
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ] else ...[
                          const Text(
                            "NO ONE WAS EXILED TODAY",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFFF8EAFF)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        MafiaPrimaryButton(
          label: "CONTINUE PHASE",
          onPressed: _confirmExileAndProceed,
        ),
      ],
    );
  }
}

class ChronoPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double pulse;

  ChronoPainter({
    required this.progress,
    required this.color,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;

    final paintBackground = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;

    final paintProgress = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = color.withOpacity(0.15 * pulse)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12.0 + (6.0 * pulse)
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

    canvas.drawCircle(center, radius, paintBackground);
    
    final double angle = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      angle,
      false,
      glowPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      angle,
      false,
      paintProgress,
    );
  }

  @override
  bool shouldRepaint(covariant ChronoPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color || oldDelegate.pulse != pulse;
  }
}