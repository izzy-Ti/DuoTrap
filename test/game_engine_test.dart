import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:duotrap/engine/game_engine.dart';
import 'package:duotrap/models/game_models.dart';

DuoTrapEngine _createPairedEngine({int seed = 42, int teamCount = 3}) {
  final engine = DuoTrapEngine(random: Random(seed));
  for (var i = 0; i < teamCount * 2; i++) {
    expect(
      engine.joinOrReconnectPlayer(
        playerId: 'p$i',
        name: 'Player$i',
        avatar: 'fox',
        isHost: i == 0,
      ),
      isNull,
    );
  }
  for (var t = 0; t < teamCount; t++) {
    final a = 'p${t * 2}';
    final b = 'p${t * 2 + 1}';
    expect(engine.requestPair(fromPlayerId: a, targetPlayerId: b), isNull);
    expect(
      engine.respondPair(playerId: b, requesterPlayerId: a, accept: true),
      isNull,
    );
  }
  return engine;
}

void main() {
  group('Lobby & Team Pairing', () {
    test('enforces minimum 3 teams (6 players) and pairs via 2-digit code', () {
      final engine = _createPairedEngine(teamCount: 2);
      expect(engine.canStartMatch(), isNotNull);

      expect(
        engine.joinOrReconnectPlayer(
          playerId: 'p4',
          name: 'P4',
          avatar: 'owl',
          isHost: false,
        ),
        isNull,
      );
      expect(
        engine.joinOrReconnectPlayer(
          playerId: 'p5',
          name: 'P5',
          avatar: 'wolf',
          isHost: false,
        ),
        isNull,
      );

      final p5Code = engine.buildStateForPlayer('p5').myPairCode;
      expect(p5Code.length, 2);
      expect(
        engine.requestPair(fromPlayerId: 'p4', targetPairCode: p5Code),
        isNull,
      );
      expect(
        engine.respondPair(playerId: 'p5', requesterPlayerId: 'p4', accept: true),
        isNull,
      );
      expect(engine.teamIds.length, 3);
      expect(engine.canStartMatch(), isNull);
    });

    test('rejects starting if any connected player is unpaired', () {
      final engine = _createPairedEngine(teamCount: 3);
      engine.joinOrReconnectPlayer(
        playerId: 'extra',
        name: 'Solo',
        avatar: 'fox',
        isHost: false,
      );
      expect(engine.startGame(), contains('pair into Teams of 2'));
    });

    test('allows team name/style update and unpairing in lobby', () {
      final engine = _createPairedEngine(teamCount: 3);
      expect(engine.buildStateForPlayer('p0').myTeam!.name, 'Player0 & Player1');
      expect(
        engine.updateTeamIdentity(
          playerId: 'p0',
          name: 'Night Owls',
          colorId: 'coral',
          iconId: 'moon',
        ),
        isNull,
      );
      final team = engine.buildStateForPlayer('p0').myTeam!;
      expect(team.name, 'Night Owls');
      expect(team.colorId, 'coral');
      expect(team.iconId, 'moon');

      expect(engine.unpairPlayer('p0'), isNull);
      expect(engine.buildStateForPlayer('p0').myTeamId, isNull);
      expect(engine.buildStateForPlayer('p1').myTeamId, isNull);
    });
  });

  group('Action Phase, Sync Rule & Anti-Peek', () {
    test('calculates HELP, STEAL, mismatch sync, and -20% drain accurately', () {
      final engine = _createPairedEngine(teamCount: 3);
      expect(engine.startGame(), isNull);
      expect(engine.phase, GamePhase.roleReveal);
      engine.advancePhaseNow(); // roleReveal -> action
      expect(engine.phase, GamePhase.action);
      expect(engine.round, 1);
      expect(engine.battery, 100);

      // Team 0: HELP + HELP -> +15% battery, +10 pts each
      engine.submitAction(playerId: 'p0', round: 1, choice: ActionChoice.help);
      engine.submitAction(playerId: 'p1', round: 1, choice: ActionChoice.help);

      // Team 1: STEAL + STEAL -> -10% battery, +35 pts each
      engine.submitAction(playerId: 'p2', round: 1, choice: ActionChoice.steal);
      engine.submitAction(playerId: 'p3', round: 1, choice: ActionChoice.steal);

      // Team 2: HELP + STEAL mismatch -> 0% battery, 0 pts each
      engine.submitAction(playerId: 'p4', round: 1, choice: ActionChoice.help);
      engine.submitAction(playerId: 'p5', round: 1, choice: ActionChoice.steal);

      // Verify anti-peek before round resolves: p0 cannot see p1's choice,
      // only partnerLocked == true; p0 cannot see p2's chat/role.
      final p0State = engine.buildStateForPlayer('p0');
      expect(p0State.myActionChoice, ActionChoice.help);
      expect(p0State.partnerLocked, isTrue);

      final dispatch = engine.advancePhaseNow();
      expect(engine.phase, GamePhase.roundSummary);
      expect(dispatch.roundResult, isNotNull);
      expect(dispatch.roundResult!.helpedCount, 1);
      expect(dispatch.roundResult!.stoleCount, 1);
      expect(dispatch.roundResult!.failedSyncCount, 1);
      // 100 - 20 (baseline) + 15 (help) - 10 (steal) = 85
      expect(engine.battery, 85);

      expect(engine.buildStateForPlayer('p0').wallet, 10);
      expect(engine.buildStateForPlayer('p1').wallet, 10);
      expect(engine.buildStateForPlayer('p2').wallet, 35);
      expect(engine.buildStateForPlayer('p3').wallet, 35);
      expect(engine.buildStateForPlayer('p4').wallet, 0);
      expect(engine.buildStateForPlayer('p5').wallet, 0);
    });

    test('isolates partner chat strictly to teammates', () {
      final engine = _createPairedEngine(teamCount: 3);
      engine.startGame();

      final res = engine.sendPartnerChat(senderId: 'p0', text: 'Press HELP 🟢');
      expect(res.error, isNull);
      expect(res.recipients, unorderedEquals(['p0', 'p1']));
      expect(engine.buildStateForPlayer('p0').partnerMessages.length, 1);
      expect(engine.buildStateForPlayer('p1').partnerMessages.length, 1);
      expect(engine.buildStateForPlayer('p2').partnerMessages, isEmpty);
    });

    test('triggers immediate Imposter win if Bunker Battery reaches 0%', () {
      final engine = _createPairedEngine(teamCount: 3);
      engine.startGame();
      engine.advancePhaseNow(); // roleReveal -> action

      // Round 1: All 3 teams STEAL -> 100 - 20 - 30 = 50%
      for (var i = 0; i < 6; i++) {
        engine.submitAction(
          playerId: 'p$i',
          round: 1,
          choice: ActionChoice.steal,
        );
      }
      engine.advancePhaseNow(); // summary (50%)
      engine.advancePhaseNow(); // Round 2 secret deal
      engine.advancePhaseNow(); // Round 2 action

      // Round 2: All 3 teams STEAL -> 50 - 20 - 30 = 0% (or even lower with 2x deal)
      for (var i = 0; i < 6; i++) {
        engine.submitAction(
          playerId: 'p$i',
          round: 2,
          choice: ActionChoice.steal,
        );
      }
      engine.advancePhaseNow(); // summary (0%)
      expect(engine.battery, 0);
      engine.advancePhaseNow(); // immediate game over
      expect(engine.phase, GamePhase.gameOver);
      expect(engine.buildStateForPlayer('p0').gameOverSummary!.winnerFaction, 'IMPOSTERS');
    });
  });

  group('Trial, Conversion, Partner Betrayal & Rematch', () {
    test('exposing real imposters penalizes -50 pts and converts another team', () {
      final engine = _createPairedEngine(seed: 7, teamCount: 3);
      engine.startGame();
      engine.advancePhaseNow(); // roleReveal -> action

      // Identify initial imposter team so Good Guys HELP (keep battery > 0%)
      // while Imposters STEAL (+35 pts each/round -> 70 pts before Trial 2).
      final initialImposterTeamId = engine.teamIds.firstWhere((tid) {
        final pid = engine
            .buildStateForPlayer('p0')
            .teams
            .firstWhere((t) => t.teamId == tid)
            .playerIds
            .first;
        return engine.buildStateForPlayer(pid).role == PlayerRole.imposter;
      });

      for (var r = 1; r <= 2; r++) {
        if (r == 2) {
          engine.advancePhaseNow(); // secretDeal -> action
        }
        for (var i = 0; i < 6; i++) {
          final pid = 'p$i';
          final isImp =
              engine.buildStateForPlayer(pid).myTeamId == initialImposterTeamId;
          engine.submitAction(
            playerId: pid,
            round: r,
            choice: isImp ? ActionChoice.steal : ActionChoice.help,
          );
        }
        engine.advancePhaseNow(); // action -> summary
        engine.advancePhaseNow(); // summary -> next
      }

      expect(engine.phase, GamePhase.trial);

      final imposterTeamId = initialImposterTeamId;

      final imposterMembers = engine
          .buildStateForPlayer('p0')
          .teams
          .firstWhere((t) => t.teamId == imposterTeamId)
          .playerIds;
      final beforeImpWallet =
          engine.buildStateForPlayer(imposterMembers.first).wallet;
      expect(beforeImpWallet, 70);

      // All good guys vote out the imposter team
      for (var i = 0; i < 6; i++) {
        final pid = 'p$i';
        if (engine.buildStateForPlayer(pid).myTeamId != imposterTeamId) {
          engine.submitVote(playerId: pid, targetTeamId: imposterTeamId);
        }
      }
      engine.advancePhaseNow(); // trial -> trialResult

      expect(engine.phase, GamePhase.trialResult);
      final trialRes = engine.buildStateForPlayer('p0').lastTrialResult!;
      expect(trialRes.exposedTeamId, imposterTeamId);
      expect(trialRes.wasImposter, isTrue);

      // Old imposters lost 50 pts (floored at 0) and became Good Guys
      final afterImpState = engine.buildStateForPlayer(imposterMembers.first);
      expect(
        afterImpState.wallet,
        max(0, beforeImpWallet - GameConstants.caughtImposterPenalty),
      );
      expect(afterImpState.role, PlayerRole.goodGuy);

      // Exactly 1 remaining team converted into new Imposters
      var newImposterTeams = 0;
      for (final tid in engine.teamIds) {
        if (tid == imposterTeamId) continue;
        final pid = engine
            .buildStateForPlayer('p0')
            .teams
            .firstWhere((t) => t.teamId == tid)
            .playerIds
            .first;
        if (engine.buildStateForPlayer(pid).role == PlayerRole.imposter) {
          newImposterTeams++;
        }
      }
      expect(newImposterTeams, 1);

      // Continuing from Trial Result after exposing Imposter shows Role Reveal again
      engine.advancePhaseNow();
      expect(engine.phase, GamePhase.roleReveal);
      expect(engine.round, 3);
      engine.advancePhaseNow();
      expect(engine.phase, GamePhase.secretDeal);
      expect(engine.round, 3);
    });

    test('runs full 5 rounds, locks chat in Round 5, resolves Partner Betrayal, and rematches', () {
      final engine = _createPairedEngine(seed: 3, teamCount: 3);
      engine.startGame();
      expect(engine.phase, GamePhase.roleReveal);
      engine.advancePhaseNow(); // roleReveal -> action

      // Play Rounds 1..5 with HELP (plus keep battery alive)
      for (var round = 1; round <= 5; round++) {
        if (round == 2 || round == 3 || round == 4) {
          expect(engine.phase, GamePhase.secretDeal);
          engine.advancePhaseNow(); // -> action
        }
        expect(engine.phase, GamePhase.action);
        expect(engine.round, round);

        if (round == 5) {
          expect(engine.chatLocked, isTrue);
          final chatErr = engine.sendPartnerChat(
            senderId: 'p0',
            text: 'Can you hear me?',
          );
          expect(chatErr.error, isNotNull);
        } else {
          expect(engine.chatLocked, isFalse);
        }

        for (var i = 0; i < 6; i++) {
          engine.submitAction(
            playerId: 'p$i',
            round: round,
            choice: ActionChoice.help,
          );
        }
        engine.advancePhaseNow(); // -> roundSummary
        expect(engine.phase, GamePhase.roundSummary);
        engine.advancePhaseNow(); // -> next phase

        if (round == 2 || round == 3) {
          expect(engine.phase, GamePhase.trial);
          engine.advancePhaseNow(); // -> trialResult (no votes)
          expect(engine.phase, GamePhase.trialResult);
          engine.advancePhaseNow(); // -> next round secretDeal
        }
      }

      expect(engine.phase, GamePhase.betrayal);
      expect(engine.battery, greaterThan(0));

      final w0Before = engine.buildStateForPlayer('p0').wallet;
      final w1Before = engine.buildStateForPlayer('p1').wallet;
      final w2Before = engine.buildStateForPlayer('p2').wallet;
      final w3Before = engine.buildStateForPlayer('p3').wallet;
      final w4Before = engine.buildStateForPlayer('p4').wallet;
      final w5Before = engine.buildStateForPlayer('p5').wallet;

      // Team 0: Both LOYAL -> +25 each
      engine.submitBetrayal(playerId: 'p0', choice: BetrayalChoice.loyal);
      engine.submitBetrayal(playerId: 'p1', choice: BetrayalChoice.loyal);

      // Team 1: p2 BETRAY, p3 LOYAL -> p2 steals 50% of p3
      engine.submitBetrayal(playerId: 'p2', choice: BetrayalChoice.betray);
      engine.submitBetrayal(playerId: 'p3', choice: BetrayalChoice.loyal);

      // Team 2: Both BETRAY -> both lose 40%
      engine.submitBetrayal(playerId: 'p4', choice: BetrayalChoice.betray);
      engine.submitBetrayal(playerId: 'p5', choice: BetrayalChoice.betray);

      engine.advancePhaseNow();
      expect(engine.phase, GamePhase.gameOver);

      expect(engine.buildStateForPlayer('p0').wallet, w0Before + 25);
      expect(engine.buildStateForPlayer('p1').wallet, w1Before + 25);

      final stolen = (w3Before * 0.5).round();
      expect(engine.buildStateForPlayer('p2').wallet, w2Before + stolen);
      expect(engine.buildStateForPlayer('p3').wallet, w3Before - stolen);

      expect(
        engine.buildStateForPlayer('p4').wallet,
        w4Before - (w4Before * 0.4).round(),
      );
      expect(
        engine.buildStateForPlayer('p5').wallet,
        w5Before - (w5Before * 0.4).round(),
      );

      final gameOver = engine.buildStateForPlayer('p0').gameOverSummary!;
      expect(gameOver.betrayalReveals.length, 3);
      expect(gameOver.leaderboard.first.rank, 1);
      expect(gameOver.leaderboard.first.title, 'MVP');

      // Instant Rematch (keep teams)
      expect(engine.rematch(shufflePartners: false), isNull);
      expect(engine.phase, GamePhase.roleReveal);
      engine.advancePhaseNow();
      expect(engine.phase, GamePhase.action);
      expect(engine.round, 1);
      expect(engine.battery, 100);
      expect(engine.chatLocked, isFalse);
      expect(engine.buildStateForPlayer('p0').wallet, 0);

      // Play through shutdown or direct test shuffle rematch
      while (engine.phase != GamePhase.gameOver) {
        if (engine.phase == GamePhase.action) {
          for (var i = 0; i < 6; i++) {
            engine.submitAction(
              playerId: 'p$i',
              round: engine.round,
              choice: ActionChoice.steal,
            );
          }
        }
        engine.advancePhaseNow();
      }
      expect(engine.rematch(shufflePartners: true), isNull);
      expect(engine.teamIds.length, 3);
      expect(engine.phase, GamePhase.roleReveal);

      // Cancel mid-match returns all teams to lobby with reset state
      engine.cancelToLobby();
      expect(engine.phase, GamePhase.lobby);
      expect(engine.round, 0);
      expect(engine.battery, 100);
      expect(engine.teamIds.length, 3);
    });

    test('voting an innocent team deducts -30 pts and awards Imposters +40 pts', () {
      final engine = _createPairedEngine(seed: 11, teamCount: 3);
      engine.startGame();
      engine.advancePhaseNow(); // roleReveal -> action

      final imposterTeamId = engine.teamIds.firstWhere((tid) {
        final pid = engine
            .buildStateForPlayer('p0')
            .teams
            .firstWhere((t) => t.teamId == tid)
            .playerIds
            .first;
        return engine.buildStateForPlayer(pid).role == PlayerRole.imposter;
      });
      final innocentTeamId =
          engine.teamIds.firstWhere((tid) => tid != imposterTeamId);

      // Rounds 1 & 2: everyone STEAL in Round 1 (+35), HELP in Round 2 (+10)
      // so every team has >= 45 pts without shutting down the battery.
      for (var i = 0; i < 6; i++) {
        engine.submitAction(playerId: 'p$i', round: 1, choice: ActionChoice.steal);
      }
      engine.advancePhaseNow(); // summary
      final dealDispatch = engine.advancePhaseNow(); // -> round 2 secretDeal
      expect(engine.phase, GamePhase.secretDeal);
      expect(dealDispatch.secretDealsByPlayer, isNotEmpty);

      engine.advancePhaseNow(); // -> round 2 action
      for (var i = 0; i < 6; i++) {
        engine.submitAction(playerId: 'p$i', round: 2, choice: ActionChoice.help);
      }
      engine.advancePhaseNow(); // summary
      engine.advancePhaseNow(); // -> trial
      expect(engine.phase, GamePhase.trial);

      final innocentPid = engine
          .buildStateForPlayer('p0')
          .teams
          .firstWhere((t) => t.teamId == innocentTeamId)
          .playerIds
          .first;
      final imposterPid = engine
          .buildStateForPlayer('p0')
          .teams
          .firstWhere((t) => t.teamId == imposterTeamId)
          .playerIds
          .first;

      final innocentBefore = engine.buildStateForPlayer(innocentPid).wallet;
      final imposterBefore = engine.buildStateForPlayer(imposterPid).wallet;

      // Non-target players vote for the innocent team
      for (var i = 0; i < 6; i++) {
        final pid = 'p$i';
        if (engine.buildStateForPlayer(pid).myTeamId != innocentTeamId) {
          engine.submitVote(playerId: pid, targetTeamId: innocentTeamId);
        }
      }
      engine.advancePhaseNow(); // -> trialResult

      final trialRes = engine.buildStateForPlayer('p0').lastTrialResult!;
      expect(trialRes.exposedTeamId, innocentTeamId);
      expect(trialRes.wasImposter, isFalse);

      expect(
        engine.buildStateForPlayer(innocentPid).wallet,
        innocentBefore - GameConstants.votedInnocentPenalty,
      );
      // Note: if innocentTeamId had deal_02 targeting someone else, they fail;
      // Imposters always receive +40 bonus pts!
      expect(
        engine.buildStateForPlayer(imposterPid).wallet,
        imposterBefore + GameConstants.imposterEscapedTrialBonus,
      );
    });

    test('roleReveal tap counter advances only when everyone taps, and timers are disabled', () {
      final engine = _createPairedEngine(seed: 7);
      expect(engine.startGame(), isNull);
      expect(engine.phase, GamePhase.roleReveal);

      // First 5 players tap -> stays on roleReveal
      for (var i = 0; i < 5; i++) {
        expect(engine.submitSkipPhase('p$i'), isNull);
      }
      expect(engine.allPlayersVotedSkip, isFalse);
      final partial = engine.buildStateForPlayer('p0');
      expect(partial.skipVotesCount, 5);
      expect(partial.skipTotalCount, 6);
      expect(partial.mySkipVoted, isTrue);
      expect(engine.buildStateForPlayer('p5').mySkipVoted, isFalse);

      // 6th player taps -> unanimous -> advances to Round 1 Action!
      expect(engine.submitSkipPhase('p5'), isNull);
      expect(engine.allPlayersVotedSkip, isTrue);

      engine.advancePhaseNow();
      expect(engine.phase, GamePhase.action);

      // No auto-advance from tickSecond() (Host controls rounds manually)
      engine.tickSecond();
      expect(engine.phase, GamePhase.action);

      final nextPhaseState = engine.buildStateForPlayer('p0');
      expect(nextPhaseState.skipVotesCount, 0);
      expect(nextPhaseState.mySkipVoted, isFalse);
    });

    test('wiretap Spy Power unlocks on a random team in rounds 2-4 and leaks 1 real fact with anti-peek', () {
      final engine = _createPairedEngine(seed: 19, teamCount: 3);
      expect(engine.startGame(), isNull);
      engine.advancePhaseNow(); // roleReveal -> Round 1 action

      // Team 1 chats & all teams HELP in Round 1
      engine.sendPartnerChat(senderId: 'p2', text: 'Let us STEAL next round');
      for (var r = 1; r <= 4; r++) {
        if (r > 1) {
          engine.advancePhaseNow(); // secretDeal -> action
        }

        // Check if any player unlocked wiretap this round
        String? holderPid;
        for (var i = 0; i < 6; i++) {
          if (engine.buildStateForPlayer('p$i').wiretapAvailable) {
            holderPid = 'p$i';
            break;
          }
        }
        if (holderPid != null) {
          final holderTeamId = engine.buildStateForPlayer(holderPid).myTeamId!;
          final nonHolderPid = List.generate(6, (i) => 'p$i').firstWhere(
            (pid) => engine.buildStateForPlayer(pid).myTeamId != holderTeamId,
          );
          final targetTeamId = engine.buildStateForPlayer(nonHolderPid).myTeamId!;

          // Non-holder is strictly blocked & sees nothing
          expect(engine.buildStateForPlayer(nonHolderPid).wiretapAvailable, isFalse);
          expect(
            engine.useWiretap(playerId: nonHolderPid, targetTeamId: holderTeamId),
            isNotNull,
          );

          // Holder taps rival team -> succeeds 1-time only & exposes 1 real fact privately
          expect(
            engine.useWiretap(playerId: holderPid, targetTeamId: targetTeamId),
            isNull,
          );
          final afterUse = engine.buildStateForPlayer(holderPid);
          expect(afterUse.wiretapAvailable, isFalse);
          expect(afterUse.wiretapLeak, isNotNull);
          expect(afterUse.wiretapLeak!.targetTeamId, targetTeamId);
          expect(engine.buildStateForPlayer(nonHolderPid).wiretapLeak, isNull);

          // Cannot reuse once consumed
          expect(
            engine.useWiretap(playerId: holderPid, targetTeamId: targetTeamId),
            isNotNull,
          );
          return;
        }

        for (var i = 0; i < 6; i++) {
          engine.submitAction(playerId: 'p$i', round: r, choice: ActionChoice.help);
        }
        engine.advancePhaseNow(); // action -> summary
        engine.advancePhaseNow(); // summary -> trial (r2/r3) or secretDeal
        if (engine.phase == GamePhase.trial) {
          engine.advancePhaseNow(); // trialResult
          engine.advancePhaseNow(); // next round secretDeal
        }
      }
      fail('Expected Wiretap Spy Power to unlock in round 2, 3, or 4');
    });
  });
}
