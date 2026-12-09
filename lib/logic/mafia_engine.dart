import 'dart:math';
import 'package:flutter/material.dart';

class MafiaRole {
  final String id;
  final String name;
  final String alignment; // "MAFIA FAMILY", "TOWN ALLIANCE", "SOLITARY", "NEUTRAL"
  final String description;
  final String summary;
  final Color accentColor;
  final String assetPath;
  final String teamName; // "MAFIA TEAM", "TOWN TEAM", "NEUTRAL TEAM"
  final Color teamColor;

  const MafiaRole({
    required this.id,
    required this.name,
    required this.alignment,
    required this.description,
    required this.summary,
    required this.accentColor,
    required this.assetPath,
    required this.teamName,
    required this.teamColor,
  });

  static const List<MafiaRole> allRoles = [
    MafiaRole(
      id: 'MAFIA',
      name: 'Mafia',
      alignment: 'MAFIA FAMILY',
      description: 'Conspire to eliminate one player each night in secrecy.',
      summary: 'Work in secrecy to destroy the town.',
      accentColor: Color(0xFFE11D48), // Crimson
      assetPath: 'assets/mafia/Mafia.png',
      teamName: 'MAFIA TEAM',
      teamColor: Color(0xFFE11D48),
    ),
    MafiaRole(
      id: 'SILENCER',
      name: 'Silencer',
      alignment: 'MAFIA FAMILY',
      description: 'Select one player at night. The silenced player cannot speak or chat during the next day discussion.',
      summary: 'Mute one player at night.',
      accentColor: Color(0xFF8B5CF6), // Deep Purple
      assetPath: 'assets/mafia/Silencer.png',
      teamName: 'MAFIA TEAM',
      teamColor: Color(0xFFE11D48),
    ),
    MafiaRole(
      id: 'DISGUISER',
      name: 'Disguiser',
      alignment: 'MAFIA FAMILY',
      description: 'Choose one Mafia member to protect from Detective scans. Usable twice per game, with a 2-night cooldown.',
      summary: 'Hide Mafia members from the Detective.',
      accentColor: Color(0xFF64748B), // Slate
      assetPath: 'assets/mafia/Disguise.png',
      teamName: 'MAFIA TEAM',
      teamColor: Color(0xFFE11D48),
    ),
    MafiaRole(
      id: 'SABOTEUR',
      name: 'Saboteur',
      alignment: 'MAFIA FAMILY',
      description: 'Jam one selected system tonight (Doctor, Detective, Mimic, Reporter, or target player). Usable twice per game, with a 3-night cooldown.',
      summary: 'Jam one selected system tonight.',
      accentColor: Color(0xFFFF7F50), // Orange
      assetPath: 'assets/mafia/Saboteur.png',
      teamName: 'MAFIA TEAM',
      teamColor: Color(0xFFE11D48),
    ),
    MafiaRole(
      id: 'DOCTOR',
      name: 'Doctor',
      alignment: 'TOWN ALLIANCE',
      description: 'Select one player each night to save from elimination. Cannot protect the same player two nights in a row.',
      summary: 'Prevent nightly killings.',
      accentColor: Color(0xFF00CED1), // Teal
      assetPath: 'assets/mafia/Doctor.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'DETECTIVE',
      name: 'Detective',
      alignment: 'TOWN ALLIANCE',
      description: 'Investigate one player each night to inspect their alignment (Suspicious vs Not Suspicious).',
      summary: 'Expose Mafia members.',
      accentColor: Color(0xFF3B82F6), // Blue
      assetPath: 'assets/mafia/Detective.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'REPORTER',
      name: 'Reporter',
      alignment: 'TOWN ALLIANCE',
      description: 'Receives one public clue each morning dynamically compiled from actual events of the previous night.',
      summary: 'Acquire helpful public role clues.',
      accentColor: Color(0xFFFFB800), // Amber
      assetPath: 'assets/mafia/Reporter.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'JUDGE',
      name: 'Judge',
      alignment: 'TOWN ALLIANCE',
      description: 'Private decision overlay appears when day voting ends. Order a revote up to 2 times per game (no consecutive days).',
      summary: 'Order a revote twice per game.',
      accentColor: Color(0xFFFF4500), // Sunset Red
      assetPath: 'assets/mafia/Judge.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'LOUDMOUTH',
      name: 'Loudmouth',
      alignment: 'TOWN ALLIANCE',
      description: 'If you are eliminated (day or night), a randomized cryptic rumor from a large database is publicly broadcast.',
      summary: 'Expose cryptic rumor on death.',
      accentColor: Color(0xFFF97316), // Dark Orange
      assetPath: 'assets/mafia/loudmouth.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'GOSSIP',
      name: 'Gossip',
      alignment: 'TOWN ALLIANCE',
      description: 'Receives one rumor each morning. Rumors are clearly labeled, but may be true or false.',
      summary: 'Receive true/false morning rumors.',
      accentColor: Color(0xFFD946EF), // Pink
      assetPath: 'assets/mafia/Gossip.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'MIMIC',
      name: 'Mimic',
      alignment: 'TOWN ALLIANCE',
      description: 'Copy a living Town player\'s ability tonight. Cooldown: 2 nights. If target has no active ability, cooldown is refunded.',
      summary: 'Copy another player\'s ability.',
      accentColor: Color(0xFF14B8A6), // Teal Light
      assetPath: 'assets/mafia/Mimic.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'VOTE_BLOCKER',
      name: 'Vote Blocker',
      alignment: 'TOWN ALLIANCE',
      description: 'Prevent one player from voting next day. Usable once every 2 nights (1-night cooldown).',
      summary: 'Block a player from voting.',
      accentColor: Color(0xFFEF4444), // Red
      assetPath: 'assets/mafia/Vote Blocker.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'TIEBREAKER',
      name: 'Tiebreaker',
      alignment: 'TOWN ALLIANCE',
      description: 'If a day vote ends in a tie, your secret targeted anchor player is eliminated instead.',
      summary: 'Resolve day vote ties.',
      accentColor: Color(0xFF84CC16), // Lime
      assetPath: 'assets/mafia/tiebreaker.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'CROWD_FAVORITE',
      name: 'Crowd Favorite',
      alignment: 'TOWN ALLIANCE',
      description: 'The first time you would be eliminated by vote, you survive and the crowd saves you.',
      summary: 'Survive first lynching.',
      accentColor: Color(0xFFFFD700), // Gold
      assetPath: 'assets/mafia/crowd favorite.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'VILLAGER',
      name: 'Villager',
      alignment: 'TOWN ALLIANCE',
      description: 'Find the Mafia and save the village using day trials.',
      summary: 'The backbone of the town.',
      accentColor: Color(0xFF94A3B8), // Light Slate
      assetPath: 'assets/mafia/Villager.png',
      teamName: 'TOWN TEAM',
      teamColor: Color(0xFF00CED1),
    ),
    MafiaRole(
      id: 'JESTER',
      name: 'Jester',
      alignment: 'SOLITARY',
      description: 'Trick the town into voting you out. If you are exiled during the day, you win a side victory.',
      summary: 'Get voted out to win.',
      accentColor: Color(0xFFEC4899), // Magenta
      assetPath: 'assets/mafia/Jester.png',
      teamName: 'NEUTRAL TEAM',
      teamColor: Color(0xFFFFB800),
    ),
    MafiaRole(
      id: 'COLLECTOR',
      name: 'Collector',
      alignment: 'SOLITARY',
      description: 'Guess one player\'s exact role each night. Correct guesses are stored. Decrypt 3 correct profiles to achieve Side Victory.',
      summary: 'Guess 3 roles to win.',
      accentColor: Color(0xFF10B981), // Emerald
      assetPath: 'assets/mafia/Collecter.png',
      teamName: 'NEUTRAL TEAM',
      teamColor: Color(0xFFFFB800),
    ),
    MafiaRole(
      id: 'PHANTOM',
      name: 'Phantom',
      alignment: 'SOLITARY',
      description: 'No ability while alive. After death, you may cast exactly 1 secret day ballot in a future day phase and leave.',
      summary: 'Cast 1 dead-vote after elimination.',
      accentColor: Color(0xFF475569), // Grey
      assetPath: 'assets/mafia/Phantom.png',
      teamName: 'NEUTRAL TEAM',
      teamColor: Color(0xFFFFB800),
    ),
    MafiaRole(
      id: 'WILD_CARD',
      name: 'Wild Card',
      alignment: 'NEUTRAL',
      description: 'Assigned one random power: Shield (2 charges), Spy (2 charges), or Scan (2 charges). Cooldown: 1 night.',
      summary: 'Assigned a random power.',
      accentColor: Color(0xFF6366F1), // Indigo
      assetPath: 'assets/mafia/WildCard.png',
      teamName: 'NEUTRAL TEAM',
      teamColor: Color(0xFFFFB800),
    ),
  ];

  static const List<RoleDependencyRule> dependencyRules = [
    RoleDependencyRule(
      roleId: 'DISGUISER',
      targetRoleName: 'Disguiser',
      requiredPrerequisites: ['DETECTIVE'],
      prerequisiteNames: 'Detective',
      description: 'Disguiser hides Mafia from Detective scans. Without a Detective, Disguiser has no purpose.',
    ),
    RoleDependencyRule(
      roleId: 'MIMIC',
      targetRoleName: 'Mimic',
      requiredPrerequisites: ['DOCTOR', 'DETECTIVE', 'REPORTER', 'VOTE_BLOCKER'],
      prerequisiteNames: 'Doctor, Detective, Reporter, or Vote Blocker',
      description: 'Mimic copies active Town night abilities. Without active Town roles, Mimic has nothing to copy.',
    ),
    RoleDependencyRule(
      roleId: 'SABOTEUR',
      targetRoleName: 'Saboteur',
      requiredPrerequisites: ['DOCTOR', 'DETECTIVE', 'MIMIC', 'REPORTER'],
      prerequisiteNames: 'Doctor, Detective, Mimic, or Reporter',
      description: 'Saboteur jams Town systems. Without targetable systems, Saboteur has nothing to jam.',
    ),
  ];

  static MafiaRole getRole(String roleId) {
    return allRoles.firstWhere((r) => r.id == roleId, orElse: () => allRoles.last);
  }

  /// Checks if any role in the deck has unmet dependencies.
  static List<String> checkMissingDependencies(Map<String, int> roleCounts) {
    final warnings = <String>[];
    for (var rule in dependencyRules) {
      final count = roleCounts[rule.roleId] ?? 0;
      if (count > 0) {
        final hasPrereq = rule.requiredPrerequisites.any((prereq) => (roleCounts[prereq] ?? 0) > 0);
        if (!hasPrereq) {
          warnings.add("${rule.targetRoleName} needs ${rule.prerequisiteNames}. ${rule.description}");
        }
      }
    }
    return warnings;
  }

  /// Auto-resolves dependencies by adding missing prerequisite roles and balancing villagers.
  static Map<String, int> autoFixDependencies(Map<String, int> currentCounts, int totalPlayers) {
    final updated = Map<String, int>.from(currentCounts);
    for (var rule in dependencyRules) {
      final count = updated[rule.roleId] ?? 0;
      if (count > 0) {
        final hasPrereq = rule.requiredPrerequisites.any((prereq) => (updated[prereq] ?? 0) > 0);
        if (!hasPrereq) {
          final primary = rule.requiredPrerequisites.first;
          updated[primary] = (updated[primary] ?? 0) + 1;
        }
      }
    }
    final nonVillagers = updated.entries.where((e) => e.key != 'VILLAGER').fold(0, (s, e) => s + e.value);
    if (nonVillagers <= totalPlayers) {
      updated['VILLAGER'] = totalPlayers - nonVillagers;
    } else {
      updated['VILLAGER'] = 0;
    }
    return updated;
  }
}

class RoleDependencyRule {
  final String roleId;
  final String targetRoleName;
  final List<String> requiredPrerequisites;
  final String prerequisiteNames;
  final String description;

  const RoleDependencyRule({
    required this.roleId,
    required this.targetRoleName,
    required this.requiredPrerequisites,
    required this.prerequisiteNames,
    required this.description,
  });
}

class MafiaSession {
  final List<String> allPlayers;
  final Map<String, String> roles;
  Set<String> deceased = {};

  // Host configuration settings
  final bool revealEliminatedRoles;
  final bool selfHealEnabled;
  final bool anonymousVoting;
  final bool sideVictoriesEnabled;
  final int discussionTime;
  final int votingTime;
  final int nightTime;

  int currentRound = 1;

  // Active state trackers for cooldowns / charges
  Map<String, int> disguiserCharges = {}; // "Player -> charges remaining" (max 2)
  Map<String, int> disguiserLastUsed = {}; // "Player -> round number"
  
  Map<String, int> saboteurCharges = {}; // "Player -> charges remaining" (max 2)
  Map<String, int> saboteurLastUsed = {}; // "Player -> round number"
  Map<String, String> saboteurTargetSystem = {}; // "Player -> System" (Doctor, Detective, Mimic, Reporter, Player)
  Map<String, String> saboteurTargetPlayer = {}; // "Player -> target player"

  Map<String, int> mimicLastUsed = {}; // "Player -> round number"
  Map<String, String> mimicCopiedAbility = {}; // "Mimic -> Copied Role ID"

  Map<String, int> voteBlockerLastUsed = {}; // "Player -> round number"

  // Collector Dossier
  Map<String, Set<String>> collectorDecrypted = {}; // "Collector -> Set<TargetName>"
  Map<String, List<String>> collectorHypothesesLog = {}; // "Collector -> List<Hypothesis>"

  // Phantom State
  Set<String> phantomVoteUsed = {}; // "Phantom -> used"

  // Wild Card Power Properties
  Map<String, String> wildcardPowers = {}; // "Player -> Power" (Shield, Spy, Scan)
  Map<String, int> wildcardCharges = {}; // "Player -> charges remaining" (max 2)
  Map<String, int> wildcardLastUsed = {}; // "Player -> round number"

  // Persisted state indicators for day phase
  String? silencedPlayer;
  String? previousSilencedPlayer;
  Map<String, String> previousDoctorTargets = {};
  String? blockedVotePlayer;
  String? lastDayTiebreakerTarget;
  bool saboteurActiveLastNight = false;
  List<String> lastKilledPlayers = [];
  bool lastDoctorSavedTarget = false;
  String? loudmouthClue;
  List<String> morningClues = [];
  List<String> morningRumors = [];

  // Detective Logs
  Map<String, bool> detectiveIntel = {}; // "Target -> Suspicious"

  // Day Phase once-per-game usage
  int judgeChargesRemaining = 2;
  int judgeLastUsedRound = 0;
  Set<String> crowdFavoriteSaved = {};
  Set<String> jesterWinners = {};
  Set<String> collectorWinners = {};
  Map<String, String> phantomVotes = {}; // "Phantom -> Target" (adds 1 hidden vote today)

  Set<String> oncePerGameUsed = {};

  bool get judgeUsedThisGame => judgeChargesRemaining <= 0;
  set judgeUsedThisGame(bool val) {
    if (val) judgeChargesRemaining = 0;
  }

  MafiaSession({
    required this.allPlayers,
    required this.roles,
    required this.revealEliminatedRoles,
    required this.selfHealEnabled,
    required this.anonymousVoting,
    required this.sideVictoriesEnabled,
    required this.discussionTime,
    required this.votingTime,
    required this.nightTime,
  }) {
    // Distribute Wildcard mini-powers using unbiased Random
    final rand = Random.secure();
    final powers = ['Shield', 'Spy', 'Investigate'];
    for (var p in allPlayers) {
      if (roles[p] == 'WILD_CARD') {
        wildcardPowers[p] = powers[rand.nextInt(powers.length)];
        wildcardCharges[p] = 2;
      }
      if (roles[p] == 'DISGUISER') {
        disguiserCharges[p] = 2;
      }
      if (roles[p] == 'SABOTEUR') {
        saboteurCharges[p] = 2;
      }
      if (roles[p] == 'COLLECTOR') {
        collectorDecrypted[p] = {};
        collectorHypothesesLog[p] = [];
      }
    }
  }

  List<String> get survivors => allPlayers.where((p) => !deceased.contains(p)).toList();

  // Active night action inputs (cleared every night)
  Map<String, String> nightTargets = {}; // "Actor -> Target"
  Map<String, String> mimicActionTargets = {}; // "Mimic -> Action Target"
  Map<String, String> collectorGuesses = {}; // "Collector -> RoleGuess"

  void resolveNight() {
    lastKilledPlayers.clear();
    lastDoctorSavedTarget = false;
    silencedPlayer = null;
    blockedVotePlayer = null;
    saboteurActiveLastNight = false;
    morningClues.clear();
    morningRumors.clear();
    phantomVotes.clear();

    final alive = survivors;

    // 1. Resolve Saboteur Jams
    Set<String> jammedTownSystems = {};
    String? jammedIndividualPlayer;

    for (var p in alive) {
      if (roles[p] == 'SABOTEUR' && nightTargets[p] != null && nightTargets[p] != 'NONE') {
        final sys = saboteurTargetSystem[p] ?? (nightTargets[p] == 'ACTIVATE' ? 'Doctor' : nightTargets[p]);
        if (sys != null) {
          saboteurCharges[p] = (saboteurCharges[p] ?? 2) - 1;
          saboteurLastUsed[p] = currentRound;
          saboteurActiveLastNight = true;

          if (sys == 'Player') {
            jammedIndividualPlayer = saboteurTargetPlayer[p];
          } else {
            jammedTownSystems.add(sys);
          }
        }
      }
    }

    // 2. Resolve Disguiser
    String? disguisedMafia;
    for (var p in alive) {
      if (roles[p] == 'DISGUISER' && nightTargets[p] != null && nightTargets[p] != 'NONE') {
        disguisedMafia = nightTargets[p];
        disguiserCharges[p] = (disguiserCharges[p] ?? 2) - 1;
        disguiserLastUsed[p] = currentRound;
      }
    }

    // 3. Resolve Mimic copies & actions
    Map<String, String> activeMimicActions = {};
    for (var p in alive) {
      if (roles[p] == 'MIMIC' && nightTargets[p] != null && nightTargets[p] != 'NONE') {
        mimicLastUsed[p] = currentRound;
        if (!jammedTownSystems.contains('Mimic') && jammedIndividualPlayer != p) {
          final copiedPlayer = nightTargets[p]!;
          final copiedRole = roles[copiedPlayer]!;
          final actionTarget = mimicActionTargets[p];
          if (actionTarget != null) {
            activeMimicActions[copiedRole] = actionTarget;
          }
        }
      }
    }

    // 4. Resolve Doctor Save Targets
    Set<String> savedPlayers = {};
    bool isDocJammed = jammedTownSystems.contains('Doctor');
    for (var p in alive) {
      if (roles[p] == 'DOCTOR' && nightTargets[p] != null) {
        if (!isDocJammed && jammedIndividualPlayer != p) {
          savedPlayers.add(nightTargets[p]!);
        }
      }
    }
    // Apply Mimic Doctor
    if (!isDocJammed && activeMimicActions.containsKey('DOCTOR')) {
      savedPlayers.add(activeMimicActions['DOCTOR']!);
    }

    // 5. Resolve Silencer Target
    for (var p in alive) {
      if (roles[p] == 'SILENCER' && nightTargets[p] != null) {
        if (jammedIndividualPlayer != p) {
          silencedPlayer = nightTargets[p];
        }
      }
    }
    if (activeMimicActions.containsKey('SILENCER')) {
      silencedPlayer = activeMimicActions['SILENCER'];
    }

    // 6. Resolve Vote Blocker Target
    for (var p in alive) {
      if (roles[p] == 'VOTE_BLOCKER' && nightTargets[p] != null) {
        if (jammedIndividualPlayer != p) {
          blockedVotePlayer = nightTargets[p];
          voteBlockerLastUsed[p] = currentRound;
        }
      }
    }
    if (activeMimicActions.containsKey('VOTE_BLOCKER')) {
      blockedVotePlayer = activeMimicActions['VOTE_BLOCKER'];
    }

    // 7. Resolve Collector Guesses
    bool isCollectorJammed = jammedIndividualPlayer != null && roles[jammedIndividualPlayer] == 'COLLECTOR';
    if (!isCollectorJammed && sideVictoriesEnabled) {
      for (var p in alive) {
        if (roles[p] == 'COLLECTOR' && nightTargets[p] != null && collectorGuesses.containsKey(p)) {
          final target = nightTargets[p]!;
          final guess = collectorGuesses[p]!;
          
          final success = roles[target] == guess;
          collectorHypothesesLog[p] ??= [];
          collectorHypothesesLog[p]!.add("$target: $guess - ${success ? 'Success' : 'Failed'}");
          
          if (success) {
            collectorDecrypted[p] ??= {};
            collectorDecrypted[p]!.add(target);
            if (collectorDecrypted[p]!.length >= (allPlayers.length <= 4 ? 1 : 3)) {
              collectorWinners.add(p);
            }
          }
        }
      }
    }

    // 8. Resolve Phantom Hidden Day-Votes
    for (var p in deceased) {
      if (roles[p] == 'PHANTOM' && nightTargets[p] != null && nightTargets[p] != 'NONE') {
        phantomVotes[p] = nightTargets[p]!;
        phantomVoteUsed.add(p);
      }
    }

    // 9. Resolve Detective Investigations
    bool isDetJammed = jammedTownSystems.contains('Detective');
    for (var p in alive) {
      if (roles[p] == 'DETECTIVE' && nightTargets[p] != null) {
        if (!isDetJammed && jammedIndividualPlayer != p) {
          final target = nightTargets[p]!;
          bool suspicious = roles[target] == 'MAFIA' || roles[target] == 'SILENCER' || roles[target] == 'DISGUISER' || roles[target] == 'SABOTEUR';
          if (target == disguisedMafia) suspicious = false;
          detectiveIntel[target] = suspicious;
        }
      }
    }
    if (!isDetJammed && activeMimicActions.containsKey('DETECTIVE')) {
      final target = activeMimicActions['DETECTIVE']!;
      bool suspicious = roles[target] == 'MAFIA' || roles[target] == 'SILENCER' || roles[target] == 'DISGUISER' || roles[target] == 'SABOTEUR';
      if (target == disguisedMafia) suspicious = false;
      detectiveIntel[target] = suspicious;
    }

    // 10. Wildcard Actions
    for (var p in alive) {
      if (roles[p] == 'WILD_CARD' && wildcardPowers[p] == 'Investigate' && nightTargets[p] != null) {
        if (jammedIndividualPlayer != p) {
          final target = nightTargets[p]!;
          detectiveIntel[target] = roles[target] == 'MAFIA' || roles[target] == 'SILENCER' || roles[target] == 'DISGUISER' || roles[target] == 'SABOTEUR';
          wildcardCharges[p] = (wildcardCharges[p] ?? 2) - 1;
          wildcardLastUsed[p] = currentRound;
        }
      }
      if (roles[p] == 'WILD_CARD' && wildcardPowers[p] == 'Spy' && nightTargets[p] != null) {
        if (jammedIndividualPlayer != p) {
          wildcardCharges[p] = (wildcardCharges[p] ?? 2) - 1;
          wildcardLastUsed[p] = currentRound;
        }
      }
    }

    // 11. Resolve Tiebreaker Target
    for (var p in alive) {
      if (roles[p] == 'TIEBREAKER' && nightTargets[p] != null) {
        lastDayTiebreakerTarget = nightTargets[p];
      }
    }

    // 12. Resolve Mafia Kills (Tally of secret ballots)
    Map<String, int> mafiaVotes = {};
    for (var p in alive) {
      final role = roles[p];
      if (role == 'MAFIA' && nightTargets[p] != null && nightTargets[p] != 'NONE') {
        final target = nightTargets[p]!;
        mafiaVotes[target] = (mafiaVotes[target] ?? 0) + 1;
      }
    }

    String? mafiaTarget;
    if (mafiaVotes.isNotEmpty) {
      int maxVotes = 0;
      List<String> candidates = [];
      mafiaVotes.forEach((target, count) {
        if (count > maxVotes) {
          maxVotes = count;
          candidates = [target];
        } else if (count == maxVotes) {
          candidates.add(target);
        }
      });
      final rand = Random.secure();
      mafiaTarget = candidates[rand.nextInt(candidates.length)];
    }

    bool isWildcardProtected = false;
    if (mafiaTarget != null) {
      // Check Doctor protection
      if (savedPlayers.contains(mafiaTarget)) {
        lastDoctorSavedTarget = true;
      } else {
        // Check Wildcard Shield
        if (wildcardPowers[mafiaTarget] == 'Shield' && (wildcardCharges[mafiaTarget] ?? 0) > 0) {
          wildcardCharges[mafiaTarget] = wildcardCharges[mafiaTarget]! - 1;
          wildcardLastUsed[mafiaTarget] = currentRound;
          isWildcardProtected = true;
        } else {
          deceased.add(mafiaTarget);
          lastKilledPlayers.add(mafiaTarget);
          
          // Loudmouth Clue
          if (roles[mafiaTarget] == 'LOUDMOUTH') {
            _triggerLoudmouthClue(mafiaTarget);
          }
        }
      }
    }

    // 13. Dynamic Reporter Clue Generator
    bool isReporterJammed = jammedTownSystems.contains('Reporter');
    if (!isReporterJammed) {
      final rand = Random.secure();
      final townies = alive.where((p) => roles[p] != 'MAFIA' && roles[p] != 'SILENCER' && roles[p] != 'DISGUISER' && roles[p] != 'SABOTEUR').toList();
      final evils = alive.where((p) => roles[p] == 'MAFIA' || roles[p] == 'SILENCER' || roles[p] == 'DISGUISER' || roles[p] == 'SABOTEUR').toList();

      for (var p in alive) {
        if (roles[p] == 'REPORTER') {
          // Dynamic Clue Assembly based on night events
          if (saboteurActiveLastNight) {
            morningClues.add("Reporter Clue: Volatile static registered. A jamming frequency interfered with Town communications.");
          } else if (lastDoctorSavedTarget) {
            morningClues.add("Reporter Clue: Active medical shields intercepted a threat in the shadows tonight.");
          } else if (isWildcardProtected) {
            morningClues.add("Reporter Clue: A defensive wild card shield was activated and repelled an attack.");
          } else if (mafiaVotes.keys.length > 1) {
            morningClues.add("Reporter Clue: Division detected: the threats did not target the same sector tonight.");
          } else if (detectiveIntel.isNotEmpty && activeMimicActions.containsKey('DETECTIVE')) {
            morningClues.add("Reporter Clue: Multiple scanners were active, searching for alignment signatures.");
          } else if (evils.isNotEmpty) {
            final targetEvil = evils[rand.nextInt(evils.length)];
            final targetRole = MafiaRole.getRole(roles[targetEvil]!).name;
            morningClues.add("Reporter Clue: Dynamic analysis suggests one of the living is a $targetRole.");
          } else {
            morningClues.add("Reporter Clue: Environmental scans show no active threats present.");
          }
        }

        if (roles[p] == 'GOSSIP') {
          final isTrue = rand.nextBool();
          if (isTrue && evils.isNotEmpty && townies.isNotEmpty) {
            final targetEvil = evils[rand.nextInt(evils.length)];
            morningRumors.add("Gossip Rumor: ${targetEvil.toUpperCase()} is whispering with the Mafia.");
          } else if (townies.length >= 2) {
            final t1 = townies[rand.nextInt(townies.length)];
            var t2 = townies[rand.nextInt(townies.length)];
            while (t1 == t2) {
              t2 = townies[rand.nextInt(townies.length)];
            }
            morningRumors.add("Gossip Rumor: ${t1.toUpperCase()} was seen trading notes with ${t2.toUpperCase()}.");
          } else {
            morningRumors.add("Gossip Rumor: The night wind brings no whispers.");
          }
        }
      }
    } else {
      morningClues.add("Reporter Clue: Signal jammed. Interference blocked telemetry scans.");
    }

    // Store previous Doctor targets for next round comparison
    previousDoctorTargets.clear();
    for (var p in alive) {
      if (roles[p] == 'DOCTOR' && nightTargets[p] != null) {
        previousDoctorTargets[p] = nightTargets[p]!;
      }
    }
    previousSilencedPlayer = silencedPlayer;

    // Clear night inputs
    nightTargets.clear();
    mimicActionTargets.clear();
    collectorGuesses.clear();
    saboteurTargetSystem.clear();
    saboteurTargetPlayer.clear();
    
    currentRound++;
  }

  void _triggerLoudmouthClue(String victim) {
    final rand = Random.secure();
    final alive = survivors;
    final mafiaMembers = alive.where((p) {
      final r = roles[p]!;
      return r == 'MAFIA' || r == 'SILENCER' || r == 'DISGUISER' || r == 'SABOTEUR';
    }).toList();

    String suspectName = mafiaMembers.isNotEmpty ? mafiaMembers[rand.nextInt(mafiaMembers.length)] : "Unknown";

    final List<String> database = [
      "I saw the shadow of $suspectName near my door tonight.",
      "My dying breath points to $suspectName as the killer.",
      "The player sitting adjacent to $suspectName seems innocent.",
      "A quiet citizen is being framed; do not trust $suspectName.",
      "Do not trust the one who defended $suspectName in discussions.",
      "The innocent are being framed by $suspectName's silver tongue.",
      "I saw $suspectName slipping away into the shadows.",
      "Listen to me town: $suspectName was near the scene tonight.",
    ];

    // Select dynamic template
    loudmouthClue = "Loudmouth Clue: ${database[rand.nextInt(database.length)]}";
  }

  void triggerLoudmouthExileClue(String exiled) {
    _triggerLoudmouthClue(exiled);
  }

  String? checkWinner() {
    int mafiaCount = survivors.where((p) {
      final r = roles[p]!;
      return r == 'MAFIA' || r == 'SILENCER' || r == 'DISGUISER' || r == 'SABOTEUR';
    }).length;
    
    int townCount = survivors.length - mafiaCount;

    if (mafiaCount >= townCount && (townCount > 0 || mafiaCount > 0)) return "MAFIA"; 
    if (mafiaCount == 0) return "TOWN";

    return null;
  }
}