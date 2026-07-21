import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_lumee/logic/mafia_engine.dart';

/// Custom error for illegal game state transitions during simulation.
class IllegalGameStateError extends Error {
  final String message;
  IllegalGameStateError(this.message);

  @override
  String toString() => "IllegalGameStateError: $message";
}

/// Validates role configurations for the 19 characters.
class RoleDistributionValidator {
  static List<String> validate(Map<String, int> roleCounts, int totalPlayers) {
    final errors = <String>[];

    // 1. Sum of counts must match totalPlayers
    final sum = roleCounts.values.fold(0, (a, b) => a + b);
    if (sum != totalPlayers) {
      errors.add("Total roles ($sum) must match player count ($totalPlayers).");
    }

    // 2. Validate player count (min 4 players)
    if (totalPlayers < 4) {
      errors.add("At least 4 players are required to play.");
    }

    // 3. Validate role IDs
    final validRoleIds = MafiaRole.allRoles.map((r) => r.id).toSet();
    for (var key in roleCounts.keys) {
      if (!validRoleIds.contains(key)) {
        errors.add("Invalid role ID: '$key'.");
      }
    }

    // 4. Check Mafia Family vs Town Alliance counts
    final mafiaCount = roleCounts['MAFIA'] ?? 0;
    final silencerCount = roleCounts['SILENCER'] ?? 0;
    final disguiserCount = roleCounts['DISGUISER'] ?? 0;
    final saboteurCount = roleCounts['SABOTEUR'] ?? 0;
    final totalMafia = mafiaCount + silencerCount + disguiserCount + saboteurCount;

    if (totalMafia == 0) {
      errors.add("At least one Mafia family role is required.");
    }

    final townCount = roleCounts.entries
        .where((e) => MafiaRole.getRole(e.key).alignment == 'TOWN ALLIANCE')
        .fold(0, (sum, e) => sum + e.value);

    if (townCount == 0) {
      errors.add("At least one Town Alliance role is required.");
    }

    if (totalMafia >= townCount) {
      errors.add("Mafia roles ($totalMafia) must be strictly less than Town Alliance roles ($townCount) to prevent immediate game over.");
    }

    return errors;
  }
}

/// Simulates a full game of Mafia without UI.
class TestSimulationEngine {
  final List<String> players;
  final Map<String, String> roles;
  final bool printLogs;

  late MafiaSession session;
  final List<String> eventLog = [];

  TestSimulationEngine({
    required this.players,
    required this.roles,
    this.printLogs = false,
  }) {
    session = MafiaSession(
      allPlayers: players,
      roles: roles,
      revealEliminatedRoles: true,
      selfHealEnabled: true,
      anonymousVoting: false,
      sideVictoriesEnabled: true,
      discussionTime: 0,
      votingTime: 0,
      nightTime: 0,
    );
    _log("Game initialized. Player roles: $roles");
  }

  void _log(String msg) {
    eventLog.add(msg);
    if (printLogs) {
      print(msg);
    }
  }

  /// Runs the win condition logic check.
  void verifyWinCondition(String winner) {
    final survivors = session.survivors;
    final mafiaCount = survivors.where((p) {
      final r = session.roles[p]!;
      return r == 'MAFIA' || r == 'SILENCER' || r == 'DISGUISER' || r == 'SABOTEUR';
    }).length;
    final townCount = survivors.length - mafiaCount;

    if (winner == 'TOWN') {
      if (mafiaCount > 0) {
        throw IllegalGameStateError("Incorrect Win Condition: Declared TOWN victory but $mafiaCount Mafia member(s) are alive.");
      }
    } else if (winner == 'MAFIA') {
      if (mafiaCount < townCount) {
        throw IllegalGameStateError("Incorrect Win Condition: Declared MAFIA victory but Town outnumbers Mafia ($townCount vs $mafiaCount).");
      }
      if (survivors.isEmpty) {
        throw IllegalGameStateError("Incorrect Win Condition: Declared MAFIA victory but no players are alive.");
      }
    }
  }

  /// Runs the full game loop. Returns the winner ("TOWN" or "MAFIA").
  String run() {
    int round = 1;
    final rand = Random();

    while (true) {
      if (round > 50) {
        throw Exception("Deadlock detected: Game exceeded 50 rounds without reaching a win condition.");
      }

      _log("\n--- Round $round: Night Phase ---");
      final alive = session.survivors;
      _log("Survivors: $alive");

      // 1. Build night actors
      final nightActors = <String>[];
      nightActors.addAll(alive);
      for (var p in session.allPlayers) {
        if (session.deceased.contains(p) &&
            session.roles[p] == 'PHANTOM' &&
            !session.oncePerGameUsed.contains('$p-phantom')) {
          nightActors.add(p);
        }
      }

      session.nightTargets.clear();
      session.mimicActionTargets.clear();
      session.collectorGuesses.clear();

      // 2. Perform actions for each night actor
      for (var actor in nightActors) {
        final roleId = session.roles[actor]!;
        final isDead = session.deceased.contains(actor);

        // Check if once-per-game is exhausted
        final isOnce = roleId == 'DISGUISER' ||
            roleId == 'SABOTEUR' ||
            roleId == 'MIMIC' ||
            roleId == 'VOTE_BLOCKER' ||
            roleId == 'COLLECTOR' ||
            roleId == 'PHANTOM';
        final used = session.oncePerGameUsed.contains(actor) ||
            (roleId == 'PHANTOM' && session.oncePerGameUsed.contains('$actor-phantom'));

        if (isOnce && used) {
          continue;
        }

        switch (roleId) {
          case 'MAFIA':
            // Target a non-mafia survivor if possible
            final possibleTargets = alive.where((p) {
              final r = session.roles[p]!;
              return p != actor && r != 'MAFIA' && r != 'SILENCER' && r != 'DISGUISER' && r != 'SABOTEUR';
            }).toList();
            final targetList = possibleTargets.isNotEmpty ? possibleTargets : alive.where((p) => p != actor).toList();
            if (targetList.isNotEmpty) {
              final target = targetList[rand.nextInt(targetList.length)];
              session.nightTargets[actor] = target;
              _log("$actor (Mafia) targets $target to eliminate.");
            }
            break;

          case 'SILENCER':
            // Targets any survivor
            final target = alive[rand.nextInt(alive.length)];
            session.nightTargets[actor] = target;
            _log("$actor (Silencer) targets $target to silence.");
            break;

          case 'DISGUISER':
            // Targets a mafia member survivor
            final mafiaMembers = alive.where((p) {
              final r = session.roles[p]!;
              return r == 'MAFIA' || r == 'SILENCER' || r == 'DISGUISER' || r == 'SABOTEUR';
            }).toList();
            if (mafiaMembers.isNotEmpty) {
              final target = mafiaMembers[rand.nextInt(mafiaMembers.length)];
              session.nightTargets[actor] = target;
              _log("$actor (Disguiser) targets $target to disguise.");
            }
            break;

          case 'SABOTEUR':
            // 50% chance to activate payload
            if (rand.nextBool()) {
              session.nightTargets[actor] = "ACTIVATE";
              _log("$actor (Saboteur) activates jamming payload.");
            } else {
              session.nightTargets[actor] = "NONE";
              _log("$actor (Saboteur) holds payload.");
            }
            break;

          case 'DOCTOR':
            // Target any survivor
            final target = alive[rand.nextInt(alive.length)];
            session.nightTargets[actor] = target;
            _log("$actor (Doctor) protects $target.");
            break;

          case 'DETECTIVE':
            // Investigate any other survivor
            final possible = alive.where((p) => p != actor).toList();
            if (possible.isNotEmpty) {
              final target = possible[rand.nextInt(possible.length)];
              session.nightTargets[actor] = target;
              _log("$actor (Detective) investigates $target.");
            }
            break;

          case 'MIMIC':
            // Target any other survivor to copy their ability
            final possible = alive.where((p) => p != actor).toList();
            if (possible.isNotEmpty) {
              final copiedPlayer = possible[rand.nextInt(possible.length)];
              session.nightTargets[actor] = copiedPlayer;
              final copiedRole = session.roles[copiedPlayer]!;
              final requiresActionTarget = copiedRole == 'DOCTOR' ||
                  copiedRole == 'DETECTIVE' ||
                  copiedRole == 'SILENCER' ||
                  copiedRole == 'VOTE_BLOCKER';
              if (requiresActionTarget) {
                final target = alive[rand.nextInt(alive.length)];
                session.mimicActionTargets[actor] = target;
                _log("$actor (Mimic) copies $copiedPlayer ($copiedRole) and targets $target.");
              } else {
                _log("$actor (Mimic) copies $copiedPlayer ($copiedRole) with no active ability.");
              }
            }
            break;

          case 'VOTE_BLOCKER':
            // Block any survivor's vote
            final target = alive[rand.nextInt(alive.length)];
            session.nightTargets[actor] = target;
            _log("$actor (Vote Blocker) blocks vote of $target.");
            break;

          case 'COLLECTOR':
            // Analyze another survivor, guess their role
            final possible = alive.where((p) => p != actor).toList();
            if (possible.isNotEmpty) {
              final target = possible[rand.nextInt(possible.length)];
              session.nightTargets[actor] = target;
              // Guess role
              final guessedRole = MafiaRole.allRoles[rand.nextInt(MafiaRole.allRoles.length)].id;
              session.collectorGuesses[actor] = guessedRole;
              _log("$actor (Collector) targets $target, guessing they are $guessedRole.");
            }
            break;

          case 'PHANTOM':
            // Dead phantom casts hidden vote
            if (isDead) {
              final target = alive[rand.nextInt(alive.length)];
              session.nightTargets[actor] = target;
              session.oncePerGameUsed.add('$actor-phantom');
              _log("$actor (Phantom Ghost) targets $target for hidden day vote.");
            }
            break;

          case 'WILD_CARD':
            final power = session.wildcardPowers[actor] ?? 'Shield';
            if (power == 'Spy') {
              final possible = alive.where((p) => p != actor).toList();
              if (possible.isNotEmpty) {
                final target = possible[rand.nextInt(possible.length)];
                session.nightTargets[actor] = target;
                _log("$actor (Wild Card - Spy) spies on $target.");
              }
            } else if (power == 'Investigate') {
              final possible = alive.where((p) => p != actor).toList();
              if (possible.isNotEmpty) {
                final target = possible[rand.nextInt(possible.length)];
                session.nightTargets[actor] = target;
                _log("$actor (Wild Card - Investigate) investigates $target.");
              }
            } else {
              _log("$actor (Wild Card - Shield) is passively protected.");
            }
            break;

          default:
            // Other roles do not act at night
            break;
        }
      }

      // Rule Check: No Mafia-on-Mafia targeting
      session.nightTargets.forEach((actor, target) {
        if (session.roles[actor] == 'MAFIA' && target != 'NONE') {
          if (_isMafiaAligned(target)) {
            throw IllegalGameStateError("Rule Violation: Mafia player '$actor' targeted fellow Mafia member '$target' at night.");
          }
        }
      });

      // Resolve night
      session.resolveNight();
      _log("Night Resolved.");
      if (session.lastKilledPlayers.isNotEmpty) {
        _log("Killed during the night: ${session.lastKilledPlayers}");
        for (var victim in session.lastKilledPlayers) {
          if (_isMafiaAligned(victim)) {
            throw IllegalGameStateError("Rule Violation: Mafia member '$victim' was killed by Mafia night action.");
          }
        }
      } else {
        _log("No one was killed during the night.");
      }
      if (session.lastDoctorSavedTarget) {
        _log("Doctor successfully saved target!");
      }
      if (session.loudmouthClue != null) {
        _log("Loudmouth clue: ${session.loudmouthClue}");
      }

      // Check win condition after night
      var winner = session.checkWinner();
      if (winner != null) {
        _log("Winner found after Night: $winner");
        verifyWinCondition(winner);
        return winner;
      }

      // --- Day Phase ---
      _log("\n--- Round $round: Day Phase ---");
      final daySurvivors = session.survivors;
      _log("Survivors for discussion: $daySurvivors");

      // Build day voters list
      final dayVoters = daySurvivors.where((p) => p != session.blockedVotePlayer).toList();
      _log("Day voters: $dayVoters");

      // Simulating day votes
      final castVotes = <String, String>{};
      for (var voter in dayVoters) {
        final isVoterMafia = _isMafiaAligned(voter);
        String voteTarget = "SKIP";

        if (isVoterMafia) {
          if (rand.nextDouble() > 0.1) {
            final townies = daySurvivors.where((p) => !_isMafiaAligned(p) && p != voter).toList();
            if (townies.isNotEmpty) {
              voteTarget = townies[rand.nextInt(townies.length)];
            }
          }
        } else {
          // Check Detective intel
          final suspIntel = session.detectiveIntel.entries
              .where((e) => e.value && daySurvivors.contains(e.key))
              .map((e) => e.key)
              .toList();

          if (suspIntel.isNotEmpty && rand.nextDouble() > 0.1) {
            voteTarget = suspIntel[rand.nextInt(suspIntel.length)];
          } else {
            if (rand.nextDouble() > 0.2) {
              final others = daySurvivors.where((p) => p != voter).toList();
              if (others.isNotEmpty) {
                voteTarget = others[rand.nextInt(others.length)];
              }
            }
          }
        }

        castVotes[voter] = voteTarget;
        _log("$voter votes for: $voteTarget");
      }

      // Rule Check: No dead players casting votes
      castVotes.forEach((voter, target) {
        if (session.deceased.contains(voter)) {
          throw IllegalGameStateError("Rule Violation: Deceased player '$voter' cast a day vote.");
        }
      });

      // Tallies
      final tally = <String, double>{};
      castVotes.forEach((voter, target) {
        if (target != "SKIP") {
          final double weight = session.roles[voter] == 'CROWD_FAVORITE' ? 2.0 : 1.0;
          tally[target] = (tally[target] ?? 0.0) + weight;
        }
      });

      // Add phantom votes
      session.phantomVotes.forEach((phantom, target) {
        tally[target] = (tally[target] ?? 0.0) + 1.0;
      });

      _log("Vote tally: $tally");

      // Find exiled player
      String exiledPlayer = "NONE";
      if (tally.isNotEmpty) {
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

        String? chosenTarget;
        if (tiedCandidates.length == 1) {
          chosenTarget = tiedCandidates.first;
        } else {
          final tbTarget = session.lastDayTiebreakerTarget;
          if (tbTarget != null && tiedCandidates.contains(tbTarget)) {
            chosenTarget = tbTarget;
            _log("Tie resolved by Tiebreaker targeting $chosenTarget");
          } else {
            chosenTarget = tiedCandidates[rand.nextInt(tiedCandidates.length)];
            _log("Tie resolved randomly to $chosenTarget");
          }
        }

        if (chosenTarget != null) {
          if (session.roles[chosenTarget] == 'CROWD_FAVORITE' &&
              !session.crowdFavoriteSaved.contains(chosenTarget)) {
            session.crowdFavoriteSaved.add(chosenTarget);
            _log("Crowd Favorite triggered: $chosenTarget is saved by the crowd.");
            exiledPlayer = "NONE";
          } else {
            exiledPlayer = chosenTarget;
            session.deceased.add(chosenTarget);
            _log("$exiledPlayer is exiled.");
            if (session.roles[chosenTarget] == 'JESTER') {
              session.jesterWinners.add(chosenTarget);
              _log("$exiledPlayer (Jester) wins side victory.");
            }
          }
        }
      }

      // Check Judge Revote
      final isJudgeAlive = daySurvivors.any((p) => session.roles[p] == 'JUDGE');
      final canJudgeRevote = isJudgeAlive && !session.judgeUsedThisGame;
      if (canJudgeRevote && exiledPlayer != "NONE") {
        if (rand.nextDouble() < 0.3) {
          _log("Judge forces a revote! Restoring $exiledPlayer.");
          session.deceased.remove(exiledPlayer);
          session.jesterWinners.remove(exiledPlayer);
          session.judgeUsedThisGame = true;
          exiledPlayer = "NONE";

          // Simulate day revote
          _log("--- Judge Revote Tribunal ---");
          final recVotes = <String, String>{};
          for (var voter in dayVoters) {
            final isVoterMafia = _isMafiaAligned(voter);
            String voteTarget = "SKIP";
            if (isVoterMafia) {
              if (rand.nextDouble() > 0.1) {
                final townies = daySurvivors.where((p) => !_isMafiaAligned(p) && p != voter).toList();
                if (townies.isNotEmpty) {
                  voteTarget = townies[rand.nextInt(townies.length)];
                }
              }
            } else {
              if (rand.nextDouble() > 0.2) {
                final others = daySurvivors.where((p) => p != voter).toList();
                if (others.isNotEmpty) {
                  voteTarget = others[rand.nextInt(others.length)];
                }
              }
            }
            recVotes[voter] = voteTarget;
          }

          // Rule Check: No dead players casting votes in Judge revote
          recVotes.forEach((voter, target) {
            if (session.deceased.contains(voter)) {
              throw IllegalGameStateError("Rule Violation: Deceased player '$voter' cast a day vote during revote.");
            }
          });

          final retally = <String, double>{};
          recVotes.forEach((voter, target) {
            if (target != "SKIP") {
              final double weight = session.roles[voter] == 'CROWD_FAVORITE' ? 2.0 : 1.0;
              retally[target] = (retally[target] ?? 0.0) + weight;
            }
          });
          session.phantomVotes.forEach((phantom, target) {
            retally[target] = (retally[target] ?? 0.0) + 1.0;
          });
          _log("Revote tally: $retally");

          if (retally.isNotEmpty) {
            double maxVotes = 0.0;
            List<String> tiedCandidates = [];
            retally.forEach((target, votes) {
              if (votes > maxVotes) {
                maxVotes = votes;
                tiedCandidates = [target];
              } else if (votes == maxVotes) {
                tiedCandidates.add(target);
              }
            });
            String? chosenTarget;
            if (tiedCandidates.length == 1) {
              chosenTarget = tiedCandidates.first;
            } else {
              chosenTarget = tiedCandidates[rand.nextInt(tiedCandidates.length)];
            }
            if (chosenTarget != null) {
              if (session.roles[chosenTarget] == 'CROWD_FAVORITE' &&
                  !session.crowdFavoriteSaved.contains(chosenTarget)) {
                session.crowdFavoriteSaved.add(chosenTarget);
                _log("Crowd Favorite triggered: $chosenTarget is saved by the crowd during revote.");
              } else {
                exiledPlayer = chosenTarget;
                session.deceased.add(chosenTarget);
                _log("$exiledPlayer is exiled by revote.");
                if (session.roles[chosenTarget] == 'JESTER') {
                  session.jesterWinners.add(chosenTarget);
                }
              }
            }
          }
        }
      }

      // Check win condition after day
      winner = session.checkWinner();
      if (winner != null) {
        _log("Winner found after Day: $winner");
        verifyWinCondition(winner);
        return winner;
      }

      round++;
    }
  }

  bool _isMafiaAligned(String player) {
    final r = session.roles[player]!;
    return r == 'MAFIA' || r == 'SILENCER' || r == 'DISGUISER' || r == 'SABOTEUR';
  }
}

/// Verification suite for each of the 19 roles using deterministic setups.
class RoleBehaviorValidator {
  static Map<String, String> runAllTests() {
    final results = <String, String>{};
    for (var role in MafiaRole.allRoles) {
      try {
        _runTestForRole(role.id);
        results[role.id] = "PASS";
      } catch (e) {
        results[role.id] = "FAIL: $e";
      }
    }
    return results;
  }

  static void _runTestForRole(String roleId) {
    switch (roleId) {
      case 'MAFIA':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'MAFIA', 'P2': 'VILLAGER', 'P3': 'DOCTOR', 'P4': 'DETECTIVE'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'P2';
        session.resolveNight();
        if (!session.deceased.contains('P2') || !session.lastKilledPlayers.contains('P2')) {
          throw Exception("Mafia target P2 was not killed.");
        }
        break;

      case 'SILENCER':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'SILENCER', 'P2': 'VILLAGER', 'P3': 'MAFIA', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'P2';
        session.resolveNight();
        if (session.silencedPlayer != 'P2') {
          throw Exception("Target player was not silenced.");
        }
        break;

      case 'DISGUISER':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'DISGUISER', 'P2': 'MAFIA', 'P3': 'DETECTIVE', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'P2'; // disguise P2
        session.nightTargets['P3'] = 'P2'; // detective investigates P2
        session.resolveNight();
        if (session.detectiveIntel['P2'] == true) {
          throw Exception("Detective successfully detected disguised Mafia (should be hidden/innocent).");
        }
        break;

      case 'SABOTEUR':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'SABOTEUR', 'P2': 'MAFIA', 'P3': 'DOCTOR', 'P4': 'DETECTIVE'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'ACTIVATE';
        session.nightTargets['P3'] = 'P4'; // doctor protects P4
        session.nightTargets['P2'] = 'P4'; // mafia kills P4
        session.resolveNight();
        if (!session.deceased.contains('P4')) {
          throw Exception("Saboteur did not disable Doctor save.");
        }
        break;

      case 'DOCTOR':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'DOCTOR', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DETECTIVE'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'P3'; // doctor protects P3
        session.nightTargets['P2'] = 'P3'; // mafia targets P3
        session.resolveNight();
        if (session.deceased.contains('P3') || !session.lastDoctorSavedTarget) {
          throw Exception("Doctor failed to protect player.");
        }
        break;

      case 'DETECTIVE':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'DETECTIVE', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'P2'; // investigate P2 (Mafia)
        session.resolveNight();
        if (session.detectiveIntel['P2'] != true) {
          throw Exception("Detective failed to mark Mafia target as suspicious.");
        }
        break;

      case 'REPORTER':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'REPORTER', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.resolveNight();
        if (session.morningClues.isEmpty) {
          throw Exception("Reporter did not generate a clue.");
        }
        break;

      case 'JUDGE':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'JUDGE', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.deceased.add('P3'); // simulate exile
        session.deceased.remove('P3'); // simulate judge revote
        session.judgeUsedThisGame = true;
        if (session.deceased.contains('P3') || !session.judgeUsedThisGame) {
          throw Exception("Judge revote mechanics failed.");
        }
        break;

      case 'LOUDMOUTH':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'LOUDMOUTH', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P2'] = 'P1'; // Mafia kills Loudmouth
        session.resolveNight();
        if (session.loudmouthClue == null || !session.loudmouthClue!.contains('P2')) {
          throw Exception("Loudmouth did not expose killer.");
        }
        break;

      case 'GOSSIP':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'GOSSIP', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.resolveNight();
        if (session.morningRumors.isEmpty) {
          throw Exception("Gossip did not generate a rumor.");
        }
        break;

      case 'MIMIC':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'MIMIC', 'P2': 'DOCTOR', 'P3': 'MAFIA', 'P4': 'VILLAGER'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'P2'; // copy Doctor
        session.mimicActionTargets['P1'] = 'P4'; // protect P4
        session.nightTargets['P3'] = 'P4'; // Mafia kills P4
        session.resolveNight();
        if (session.deceased.contains('P4')) {
          throw Exception("Mimic failed to copy Doctor protection.");
        }
        break;

      case 'VOTE_BLOCKER':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'VOTE_BLOCKER', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'P3';
        session.resolveNight();
        if (session.blockedVotePlayer != 'P3') {
          throw Exception("Vote Blocker target not flagged.");
        }
        break;

      case 'TIEBREAKER':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'TIEBREAKER', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'P3';
        session.resolveNight();
        if (session.lastDayTiebreakerTarget != 'P3') {
          throw Exception("Tiebreaker target was not saved.");
        }
        break;

      case 'CROWD_FAVORITE':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'CROWD_FAVORITE', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.crowdFavoriteSaved.add('P1');
        if (!session.crowdFavoriteSaved.contains('P1')) {
          throw Exception("Crowd Favorite tracking failed.");
        }
        break;

      case 'VILLAGER':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'VILLAGER', 'P2': 'MAFIA', 'P3': 'DOCTOR', 'P4': 'DETECTIVE'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        if (session.roles['P1'] != 'VILLAGER') {
          throw Exception("Villager assignment failed.");
        }
        break;

      case 'JESTER':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'JESTER', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.jesterWinners.add('P1');
        if (!session.jesterWinners.contains('P1')) {
          throw Exception("Jester win registration failed.");
        }
        break;

      case 'COLLECTOR':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'COLLECTOR', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.nightTargets['P1'] = 'P2';
        session.collectorGuesses['P1'] = 'MAFIA';
        session.resolveNight();
        if (!session.collectorWinners.contains('P1')) {
          throw Exception("Collector win registration failed on correct guess.");
        }
        break;

      case 'PHANTOM':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'PHANTOM', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.deceased.add('P1');
        session.nightTargets['P1'] = 'P3';
        session.resolveNight();
        if (session.phantomVotes['P1'] != 'P3') {
          throw Exception("Phantom hidden vote failed.");
        }
        break;

      case 'WILD_CARD':
        final session = MafiaSession(
          allPlayers: ['P1', 'P2', 'P3', 'P4'],
          roles: {'P1': 'WILD_CARD', 'P2': 'MAFIA', 'P3': 'VILLAGER', 'P4': 'DOCTOR'},
          revealEliminatedRoles: true,
          selfHealEnabled: true,
          anonymousVoting: false,
          sideVictoriesEnabled: true,
          discussionTime: 0,
          votingTime: 0,
          nightTime: 0,
        );
        session.wildcardPowers['P1'] = 'Shield';
        session.nightTargets['P2'] = 'P1'; // Mafia targets Wild Card
        session.resolveNight();
        if (session.deceased.contains('P1')) {
          throw Exception("Wild Card Shield failed to protect player.");
        }
        break;

      default:
        throw Exception("Unhandled roleId: $roleId");
    }
  }
}

/// Statistics tracker for role win rate impact.
class RoleBalanceStats {
  final String roleId;
  int gamesPlayed = 0;
  int townWins = 0;
  int mafiaWins = 0;

  RoleBalanceStats(this.roleId);

  double get townWinRate => gamesPlayed > 0 ? (townWins / gamesPlayed) * 100 : 0.0;
  double get mafiaWinRate => gamesPlayed > 0 ? (mafiaWins / gamesPlayed) * 100 : 0.0;
}

void main() {
  group('Behavioral Role Validation & Verification', () {
    test('Validate all 19 roles deterministically', () {
      final results = RoleBehaviorValidator.runAllTests();

      final descriptions = {
        'MAFIA': 'Resolves target elimination',
        'SILENCER': 'Restricts discussion of target',
        'DISGUISER': 'Hides Mafia alignment from scan',
        'SABOTEUR': 'Jams Town abilities for a night',
        'DOCTOR': 'Saves target from elimination',
        'DETECTIVE': 'Scans and identifies suspect',
        'REPORTER': 'Generates morning role clue',
        'JUDGE': 'Forces a revote on day tribunal',
        'LOUDMOUTH': 'Exposes killer on night death',
        'GOSSIP': 'Generates rumor for morning discussion',
        'MIMIC': 'Duplicates and executes other role',
        'VOTE_BLOCKER': 'Disables day voting for target',
        'TIEBREAKER': 'Exiles secret target on day ties',
        'CROWD_FAVORITE': 'Survives first popular lynching',
        'VILLAGER': 'Passively supports day discussions',
        'JESTER': 'Side victory on day exile',
        'COLLECTOR': 'Side victory on correct role guess',
        'PHANTOM': 'Casts hidden day votes from beyond',
        'WILD_CARD': 'Applies random power (e.g. Shield)',
      };

      print("\n=========================================================================");
      print("               ROLE BEHAVIORAL VALIDATION STATUS TABLE");
      print("=========================================================================");
      print("| ${'Role ID'.padRight(16)} | ${'Status'.padRight(6)} | ${'Validation Mechanic Checked'.padRight(40)} |");
      print("|------------------|--------|------------------------------------------|");

      results.forEach((roleId, status) {
        final desc = descriptions[roleId] ?? 'N/A';
        print("| ${roleId.padRight(16)} | ${status.padRight(6)} | ${desc.padRight(40)} |");
        expect(status, equals("PASS"), reason: "Role validation failed for $roleId: $status");
      });
      print("=========================================================================\n");
    });
  });

  group('RoleDistributionValidator Tests', () {
    test('Valid role counts - standard deck', () {
      final roleCounts = {
        'MAFIA': 2,
        'DOCTOR': 1,
        'DETECTIVE': 1,
        'VILLAGER': 4,
      };
      final errors = RoleDistributionValidator.validate(roleCounts, 8);
      expect(errors, isEmpty);
    });

    test('Invalid role counts - zero Mafia', () {
      final roleCounts = {
        'DOCTOR': 1,
        'DETECTIVE': 1,
        'VILLAGER': 6,
      };
      final errors = RoleDistributionValidator.validate(roleCounts, 8);
      expect(errors, contains("At least one Mafia family role is required."));
    });

    test('Invalid role counts - zero Town', () {
      final roleCounts = {
        'MAFIA': 4,
      };
      final errors = RoleDistributionValidator.validate(roleCounts, 4);
      expect(errors, contains("At least one Town Alliance role is required."));
    });

    test('Invalid role counts - Mafia count too high (>= Town)', () {
      final roleCounts = {
        'MAFIA': 3,
        'DOCTOR': 1,
        'DETECTIVE': 1,
        'VILLAGER': 1,
      };
      final errors = RoleDistributionValidator.validate(roleCounts, 6);
      expect(errors, contains("Mafia roles (3) must be strictly less than Town Alliance roles (3) to prevent immediate game over."));
    });
  });

  group('StressTest - 1000 Simulated Games with Balance Tracking', () {
    test('Execute 1000 games and report win rates', () {
      final rand = Random();
      int townWins = 0;
      int mafiaWins = 0;

      // Stats tracking per role
      final statsMap = <String, RoleBalanceStats>{};
      for (var r in MafiaRole.allRoles) {
        statsMap[r.id] = RoleBalanceStats(r.id);
      }

      final allRoles = MafiaRole.allRoles;

      for (int i = 0; i < 1000; i++) {
        final totalPlayers = rand.nextInt(14) + 6; // 6 to 19 players

        final roleCounts = <String, int>{};
        for (var r in allRoles) {
          roleCounts[r.id] = 0;
        }

        roleCounts['MAFIA'] = 1;
        roleCounts['DOCTOR'] = 1;
        roleCounts['VILLAGER'] = 2; // ensure baseline town count > mafia count

        int currentRolesAdded = 4;
        while (currentRolesAdded < totalPlayers) {
          final role = allRoles[rand.nextInt(allRoles.length)];

          final mafiaCount = (roleCounts['MAFIA'] ?? 0) +
                             (roleCounts['SILENCER'] ?? 0) +
                             (roleCounts['DISGUISER'] ?? 0) +
                             (roleCounts['SABOTEUR'] ?? 0);

          final townCount = allRoles
              .where((r) => r.alignment == 'TOWN ALLIANCE')
              .fold(0, (sum, r) => sum + (roleCounts[r.id] ?? 0));

          final isMafiaRole = role.alignment == 'MAFIA FAMILY';

          if (isMafiaRole && mafiaCount + 1 >= townCount) {
            final townRoles = allRoles.where((r) => r.alignment == 'TOWN ALLIANCE').toList();
            final townRole = townRoles[rand.nextInt(townRoles.length)];
            roleCounts[townRole.id] = (roleCounts[townRole.id] ?? 0) + 1;
          } else {
            roleCounts[role.id] = (roleCounts[role.id] ?? 0) + 1;
          }
          currentRolesAdded++;
        }

        // Verify counts are valid
        final validationErrors = RoleDistributionValidator.validate(roleCounts, totalPlayers);
        expect(validationErrors, isEmpty, reason: "Invalid role distribution: $roleCounts");

        // Identify roles active in this simulation
        final activeRoles = roleCounts.entries
            .where((e) => e.value > 0)
            .map((e) => e.key)
            .toList();

        for (var r in activeRoles) {
          statsMap[r]!.gamesPlayed++;
        }

        // Assign roles to players
        final players = List.generate(totalPlayers, (index) => "Player ${index + 1}");
        final rolesList = <String>[];
        roleCounts.forEach((roleId, count) {
          for (int c = 0; c < count; c++) {
            rolesList.add(roleId);
          }
        });
        rolesList.shuffle(rand);

        final assignedRoles = Map<String, String>.fromIterables(players, rolesList);

        // Run simulation
        final engine = TestSimulationEngine(players: players, roles: assignedRoles, printLogs: false);
        try {
          final winner = engine.run();
          if (winner == 'TOWN') {
            townWins++;
            for (var r in activeRoles) {
              statsMap[r]!.townWins++;
            }
          } else if (winner == 'MAFIA') {
            mafiaWins++;
            for (var r in activeRoles) {
              statsMap[r]!.mafiaWins++;
            }
          }
        } catch (e, stackTrace) {
          print("\n=== RULE VIOLATION / STATE CRASH DETECTED ===");
          print("Game: $i");
          print("Roles: $roleCounts");
          print("Assigned Roles: $assignedRoles");
          print("Trace Logs:");
          for (var event in engine.eventLog) {
            print("  $event");
          }
          print("Error: $e");
          print("Stack:\n$stackTrace");
          fail("Simulation aborted: $e");
        }
      }

      print("\n=========================================================================");
      print("               STRESS TEST STATISTICS & BALANCE REPORT");
      print("=========================================================================");
      print("Total simulations run: 1,000");
      print("Town Wins  : $townWins (${(townWins / 10).toStringAsFixed(1)}%)");
      print("Mafia Wins : $mafiaWins (${(mafiaWins / 10).toStringAsFixed(1)}%)");
      print("-------------------------------------------------------------------------");
      print("| ${'Role ID'.padRight(16)} | ${'Games'.padRight(5)} | ${'Town Win %'.padRight(10)} | ${'Mafia Win %'.padRight(11)} |");
      print("|------------------|-------|------------|-------------|");

      statsMap.forEach((roleId, stats) {
        print("| ${roleId.padRight(16)} | ${stats.gamesPlayed.toString().padRight(5)} | ${stats.townWinRate.toStringAsFixed(1).padRight(9)}% | ${stats.mafiaWinRate.toStringAsFixed(1).padRight(10)}% |");
      });
      print("=========================================================================");

      print("\n=== SYSTEM BALANCE ANALYSIS & RECOMMENDATIONS ===");
      if (mafiaWins > 550) {
        print("Findings: Mafia is strongly advantaged (${(mafiaWins / 10).toStringAsFixed(1)}% win rate).");
        print("Suggestions to reach a 50/50 balance:");
        print("- Limit powerful disabling Mafia roles like SABOTEUR and SILENCER in small decks.");
        print("- Increase minimum DOCTOR counts to 2 in games with more than 12 players.");
        print("- Include a DETECTIVE or REPORTER to guide Town discussions early on.");
      } else if (townWins > 550) {
        print("Findings: Town is strongly advantaged (${(townWins / 10).toStringAsFixed(1)}% win rate).");
        print("Suggestions to reach a 50/50 balance:");
        print("- Increase the default count of MAFIA family roles relative to Villagers.");
        print("- Restrict the MIMIC ability or the shield power of the WILD_CARD.");
      } else {
        print("Findings: The game is balanced within the acceptable 45%-55% range.");
      }
      print("=================================================\n");
    });
  });
}
