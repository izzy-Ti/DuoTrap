import 'dart:async';

import 'package:flutter/material.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';
import 'package:duotrap/widgets/duotrap_widgets.dart';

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
      backgroundColor: DuoTrapColors.canvas,
      body: Column(
        children: [
          CurvedGameHeader(
            padding: const EdgeInsets.fromLTRB(12, 8, 14, 28),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: DuoTrapColors.card,
                  ),
                  tooltip: 'Leave Room',
                  onPressed: () => widget.session.leaveSession(),
                ),
                const Expanded(
                  child: Text(
                    'Final Reveal',
                    style: TextStyle(
                      color: DuoTrapColors.card,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ),
                if (!_showLeaderboard)
                  TextButton(
                    onPressed: _skipReveal,
                    style: TextButton.styleFrom(
                      foregroundColor: DuoTrapColors.card,
                    ),
                    child: const Text('Skip'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              children: [
                SoftGameCard(
                  color: impostersWon
                      ? DuoTrapColors.coralSoft
                      : DuoTrapColors.mintSoft,
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: impostersWon
                              ? DuoTrapColors.coral
                              : DuoTrapColors.mint,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          impostersWon
                              ? Icons.local_fire_department_rounded
                              : Icons.emoji_events_rounded,
                          color: DuoTrapColors.card,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        impostersWon ? 'Imposters Win!' : 'Good Guys Win!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: impostersWon
                              ? DuoTrapColors.coral
                              : DuoTrapColors.mint,
                          fontWeight: FontWeight.w900,
                          fontSize: 28,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        summary.winReason,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: DuoTrapColors.ink,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SoftGameCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      const Text(
                        'The Imposters Were',
                        style: TextStyle(
                          color: DuoTrapColors.muted,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        summary.convertedTeamHappened
                            ? '${summary.originalImposterTeamName} → ${summary.finalImposterTeamName}'
                            : summary.originalImposterTeamName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: DuoTrapColors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
                if (summary.betrayalReveals.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Partner Betrayal Reveal',
                    style: TextStyle(
                      color: DuoTrapColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...summary.betrayalReveals
                      .take(_revealedPairsCount)
                      .map(
                        (pair) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SoftGameCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pair.teamName,
                                  style: const TextStyle(
                                    color: DuoTrapColors.primary,
                                    fontWeight: FontWeight.w800,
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
                      ),
                ],
                if (_showLeaderboard) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Leaderboard',
                    style: TextStyle(
                      color: DuoTrapColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...summary.leaderboard.map((entry) {
                    final isMvp = entry.rank == 1;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SoftGameCard(
                        color: isMvp
                            ? DuoTrapColors.goldSoft
                            : DuoTrapColors.card,
                        borderColor: isMvp ? DuoTrapColors.gold : null,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Text(
                              '#${entry.rank}',
                              style: TextStyle(
                                color: isMvp
                                    ? DuoTrapColors.gold
                                    : DuoTrapColors.muted,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            PlayerAvatarBadge(
                              avatarId: entry.avatar,
                              size: 38,
                              inverted: isMvp,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.name,
                                    style: const TextStyle(
                                      color: DuoTrapColors.ink,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    '${entry.finalRole.displayName}${entry.title != null ? ' • ${entry.title}' : ''}',
                                    style: const TextStyle(
                                      color: DuoTrapColors.muted,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${entry.wallet} pts',
                              style: const TextStyle(
                                color: DuoTrapColors.ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  if (widget.session.isHostMode) ...[
                    PlayfulButton(
                      key: const Key('rematch_keep_teams_button'),
                      label: 'Play Again (Keep Teams)',
                      primary: true,
                      onPressed: () =>
                          widget.session.hostRematch(shufflePartners: false),
                    ),
                    const SizedBox(height: 10),
                    PlayfulButton(
                      key: const Key('rematch_shuffle_button'),
                      label: 'Shuffle Partners',
                      primary: false,
                      onPressed: () =>
                          widget.session.hostRematch(shufflePartners: true),
                    ),
                  ] else
                    const Text(
                      'Waiting for Host to start the next match...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: DuoTrapColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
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
              color: DuoTrapColors.ink,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: betrayed ? DuoTrapColors.coralSoft : DuoTrapColors.mintSoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            betrayed ? 'Betray' : 'Loyal',
            style: TextStyle(
              color: betrayed ? DuoTrapColors.coral : DuoTrapColors.mint,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$before → $after',
          style: const TextStyle(
            color: DuoTrapColors.muted,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
