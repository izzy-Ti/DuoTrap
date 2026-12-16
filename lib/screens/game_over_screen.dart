import 'dart:async';

import 'package:flutter/material.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({
    super.key,
    required this.session,
    required this.state,
  });

  final DuoTrapSessionController session;
  final ClientGameState state;

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  Timer? _revealTimer;
  int _revealedPairsCount = 0;
  bool _showLeaderboard = false;

  @override
  void initState() {
    super.initState();
    _startRevealSequence();
  }

  @override
  void didUpdateWidget(covariant GameOverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.matchId != widget.state.matchId) {
      _revealedPairsCount = 0;
      _showLeaderboard = false;
      _startRevealSequence();
    }
  }

  void _startRevealSequence() {
    _revealTimer?.cancel();
    final totalPairs =
        widget.state.gameOverSummary?.betrayalReveals.length ?? 0;
    if (totalPairs == 0) {
      _showLeaderboard = true;
      return;
    }

    _revealTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_revealedPairsCount < totalPairs) {
          _revealedPairsCount++;
        } else {
          _showLeaderboard = true;
          timer.cancel();
        }
      });
    });
  }

  void _skipReveal() {
    _revealTimer?.cancel();
    final totalPairs =
        widget.state.gameOverSummary?.betrayalReveals.length ?? 0;
    setState(() {
      _revealedPairsCount = totalPairs;
      _showLeaderboard = true;
    });
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.state.gameOverSummary;
    if (summary == null) return const SizedBox.shrink();

    final impostersWon = summary.winnerFaction == 'IMPOSTERS';

    return Scaffold(
      appBar: AppBar(
        title: const Text('FINAL REVEAL'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Leave Room',
          onPressed: () => widget.session.leaveSession(),
        ),
        actions: [
          if (!_showLeaderboard)
            TextButton(
              onPressed: _skipReveal,
              child: const Text('Skip'),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: DuoTrapColors.amber,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Icon(
                    impostersWon
                        ? Icons.warning_amber_rounded
                        : Icons.emoji_events_rounded,
                    color: DuoTrapColors.black,
                    size: 40,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    impostersWon ? 'IMPOSTERS WIN!' : 'GOOD GUYS WIN!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: DuoTrapColors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 32,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    summary.winReason,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: DuoTrapColors.blackMuted,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DuoTrapColors.black,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: DuoTrapColors.amber, width: 2),
              ),
              child: Text(
                summary.convertedTeamHappened
                    ? 'IMPOSTERS: ${summary.originalImposterTeamName.toUpperCase()} → ${summary.finalImposterTeamName.toUpperCase()}'
                    : 'IMPOSTERS: ${summary.originalImposterTeamName.toUpperCase()}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DuoTrapColors.amber,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ),
            if (summary.betrayalReveals.isNotEmpty) ...[
              const SizedBox(height: 18),
              const Text(
                'BETRAYALS',
                style: TextStyle(
                  color: DuoTrapColors.amber,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              ...summary.betrayalReveals
                  .take(_revealedPairsCount)
                  .map(
                    (pair) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: DuoTrapColors.black,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: DuoTrapColors.amberBorder,
                          width: 1.8,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pair.teamName.toUpperCase(),
                            style: const TextStyle(
                              color: DuoTrapColors.amber,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _PairRow(
                            name: pair.playerAName,
                            choice: pair.playerAChoice,
                            before: pair.playerABefore,
                            after: pair.playerAAfter,
                          ),
                          const SizedBox(height: 4),
                          _PairRow(
                            name: pair.playerBName,
                            choice: pair.playerBChoice,
                            before: pair.playerBBefore,
                            after: pair.playerBAfter,
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
            if (_showLeaderboard) ...[
              const SizedBox(height: 18),
              const Text(
                'LEADERBOARD',
                style: TextStyle(
                  color: DuoTrapColors.amber,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              ...summary.leaderboard.map((entry) {
                final isMvp = entry.rank == 1;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isMvp ? DuoTrapColors.amber : DuoTrapColors.black,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: DuoTrapColors.amber,
                      width: isMvp ? 2.5 : 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '#${entry.rank}',
                        style: TextStyle(
                          color:
                              isMvp ? DuoTrapColors.black : DuoTrapColors.amber,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.name.toUpperCase(),
                              style: TextStyle(
                                color: isMvp
                                    ? DuoTrapColors.black
                                    : DuoTrapColors.amber,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '${entry.finalRole.displayName}${entry.title != null ? ' • ${entry.title}' : ''}',
                              style: TextStyle(
                                color: isMvp
                                    ? DuoTrapColors.blackMuted
                                    : DuoTrapColors.amberMuted,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${entry.wallet} pts',
                        style: TextStyle(
                          color:
                              isMvp ? DuoTrapColors.black : DuoTrapColors.amber,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 18),
              if (widget.session.isHostMode) ...[
                ArcadeButton(
                  key: const Key('rematch_keep_teams_button'),
                  label: 'PLAY AGAIN',
                  filled: true,
                  onPressed: () =>
                      widget.session.hostRematch(shufflePartners: false),
                ),
                const SizedBox(height: 14),
                ArcadeButton(
                  key: const Key('rematch_shuffle_button'),
                  label: 'SHUFFLE PARTNERS',
                  filled: false,
                  onPressed: () =>
                      widget.session.hostRematch(shufflePartners: true),
                ),
              ] else
                Text(
                  'WAITING FOR HOST...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: DuoTrapColors.amberMuted,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PairRow extends StatelessWidget {
  const _PairRow({
    required this.name,
    required this.choice,
    required this.before,
    required this.after,
  });

  final String name;
  final BetrayalChoice choice;
  final int before;
  final int after;

  @override
  Widget build(BuildContext context) {
    final betrayed = choice == BetrayalChoice.betray;
    return Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              color: DuoTrapColors.amber,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: betrayed ? DuoTrapColors.amber : DuoTrapColors.black,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: DuoTrapColors.amber),
          ),
          child: Text(
            choice.wireValue,
            style: TextStyle(
              color: betrayed ? DuoTrapColors.black : DuoTrapColors.amber,
              fontWeight: FontWeight.w900,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$before → $after',
          style: TextStyle(
            color: DuoTrapColors.amberMuted,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
