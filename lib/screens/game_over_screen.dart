import 'dart:async';

import 'package:flutter/material.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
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
      appBar: AppBar(
        title: const Text('Final Reveal'),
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
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: impostersWon
                    ? DuoTrapColors.grenadinePink
                    : DuoTrapColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: DuoTrapColors.grenadinePink,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    impostersWon ? 'IMPOSTERS WIN!' : 'GOOD GUYS WIN!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: impostersWon
                          ? DuoTrapColors.deepIndigo
                          : DuoTrapColors.grenadinePink,
                      fontWeight: FontWeight.w900,
                      fontSize: 28,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    summary.winReason,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: impostersWon
                          ? DuoTrapColors.deepIndigo.withValues(alpha: 0.85)
                          : DuoTrapColors.mutedText,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DuoTrapColors.surfaceElevated,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: DuoTrapColors.borderStrong),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1. THE IMPOSTERS WERE...',
                    style: TextStyle(
                      color: DuoTrapColors.grenadinePink,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    summary.convertedTeamHappened
                        ? 'Started as ${summary.originalImposterTeamName} → Converted to ${summary.finalImposterTeamName}'
                        : summary.originalImposterTeamName,
                    style: const TextStyle(
                      color: DuoTrapColors.grenadinePink,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            if (summary.betrayalReveals.isNotEmpty) ...[
              const SizedBox(height: 18),
              const Text(
                '2. PARTNER BETRAYAL REVEAL',
                style: TextStyle(
                  color: DuoTrapColors.grenadinePink,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 0.8,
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
                        color: DuoTrapColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: DuoTrapColors.borderStrong),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pair.teamName,
                            style: const TextStyle(
                              color: DuoTrapColors.grenadinePink,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _PairChoiceRow(
                            name: pair.playerAName,
                            choice: pair.playerAChoice,
                            before: pair.playerABefore,
                            after: pair.playerAAfter,
                          ),
                          const SizedBox(height: 4),
                          _PairChoiceRow(
                            name: pair.playerBName,
                            choice: pair.playerBChoice,
                            before: pair.playerBBefore,
                            after: pair.playerBAfter,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            pair.outcomeLabel,
                            style: TextStyle(
                              color: DuoTrapColors.mutedText,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
            if (_showLeaderboard) ...[
              const SizedBox(height: 18),
              const Text(
                '3. FINAL LEADERBOARD',
                style: TextStyle(
                  color: DuoTrapColors.grenadinePink,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              ...summary.leaderboard.map((entry) {
                final isMvp = entry.rank == 1;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isMvp
                        ? DuoTrapColors.grenadinePink
                        : DuoTrapColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: DuoTrapColors.grenadinePink,
                      width: isMvp ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '#${entry.rank}',
                        style: TextStyle(
                          color: isMvp
                              ? DuoTrapColors.deepIndigo
                              : DuoTrapColors.grenadinePink,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      PlayerAvatarBadge(
                        avatarId: entry.avatar,
                        size: 38,
                        inverted: !isMvp,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.name,
                              style: TextStyle(
                                color: isMvp
                                    ? DuoTrapColors.deepIndigo
                                    : DuoTrapColors.grenadinePink,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${entry.teamName} • ${entry.finalRole.displayName}${entry.title != null ? ' • ${entry.title}' : ''}',
                              style: TextStyle(
                                color: isMvp
                                    ? DuoTrapColors.deepIndigo.withValues(
                                        alpha: 0.85,
                                      )
                                    : DuoTrapColors.mutedText,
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
                          color: isMvp
                              ? DuoTrapColors.deepIndigo
                              : DuoTrapColors.grenadinePink,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 18),
              if (widget.session.isHostMode) ...[
                ElevatedButton(
                  key: const Key('rematch_keep_teams_button'),
                  onPressed: () =>
                      widget.session.hostRematch(shufflePartners: false),
                  child: const Text('Play Again (Keep Teams)'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  key: const Key('rematch_shuffle_button'),
                  onPressed: () =>
                      widget.session.hostRematch(shufflePartners: true),
                  child: const Text('Play Again (Shuffle Partners)'),
                ),
              ] else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: DuoTrapColors.borderSubtle),
                  ),
                  child: Text(
                    'Waiting for the Host to tap Play Again...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: DuoTrapColors.mutedText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PairChoiceRow extends StatelessWidget {
  const _PairChoiceRow({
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
              color: DuoTrapColors.grenadinePink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: betrayed
                ? DuoTrapColors.grenadinePink
                : DuoTrapColors.surfaceElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: DuoTrapColors.grenadinePink),
          ),
          child: Text(
            choice.wireValue,
            style: TextStyle(
              color: betrayed
                  ? DuoTrapColors.deepIndigo
                  : DuoTrapColors.grenadinePink,
              fontWeight: FontWeight.w900,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$before → $after',
          style: TextStyle(
            color: DuoTrapColors.mutedText,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
