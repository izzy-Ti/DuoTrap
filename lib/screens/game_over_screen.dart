import 'dart:async';

import 'package:flutter/material.dart';

import 'package:duotrap/l10n/app_strings.dart';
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
    required this.language,
    required this.onToggleLanguage,
  });

  final DuoTrapSessionController session;
  final ClientGameState state;
  final AppLanguage language;
  final VoidCallback onToggleLanguage;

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
    final s = AppStrings(widget.language);
    final summary = widget.state.gameOverSummary;
    if (summary == null) return const SizedBox.shrink();

    final impostersWon = summary.winnerFaction == 'IMPOSTERS';
    final hostIsBot = widget.state.players.any(
      (p) => p.isHost && p.playerId.startsWith('bot_'),
    );
    final canRestart = widget.session.isHostMode || hostIsBot;

    return Scaffold(
      backgroundColor: DuoTrapColors.canvas,
      appBar: AppBar(
        title: Text(s.finalRevealTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => widget.session.leaveSession(),
        ),
        actions: [
          LanguageTogglePill(
            language: widget.language,
            onToggle: widget.onToggleLanguage,
          ),
          if (!_showLeaderboard)
            TextButton(
              onPressed: _skipReveal,
              child: Text(s.skip),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              children: [
            SoftGameCard(
              color: impostersWon
                  ? DuoTrapColors.coralSoft
                  : DuoTrapColors.primarySoft,
              child: Column(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: impostersWon
                          ? DuoTrapColors.coral
                          : DuoTrapColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      impostersWon
                          ? Icons.local_fire_department_rounded
                          : Icons.emoji_events_rounded,
                      color: DuoTrapColors.card,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    impostersWon ? s.impostersWin : s.goodGuysWin,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: impostersWon
                          ? DuoTrapColors.coral
                          : DuoTrapColors.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.translateWinReason(summary),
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
                  Text(
                    s.impostersWere,
                    style: const TextStyle(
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
              Text(
                s.betrayalRevealTitle,
                style: const TextStyle(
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
                              strings: s,
                            ),
                            const SizedBox(height: 4),
                            _PairRow(
                              name: pair.playerBName,
                              choice: pair.playerBChoice,
                              before: pair.playerBBefore,
                              after: pair.playerBAfter,
                              strings: s,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
            if (_showLeaderboard) ...[
              const SizedBox(height: 16),
              Text(
                s.leaderboardTitle,
                style: const TextStyle(
                  color: DuoTrapColors.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              ...summary.leaderboard.map((entry) {
                final isMvp = entry.rank == 1;
                final translatedTitle = s.translatePlayerTitle(entry.title);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SoftGameCard(
                    color: isMvp
                        ? DuoTrapColors.primarySoft
                        : DuoTrapColors.card,
                    borderColor: isMvp ? DuoTrapColors.primary : null,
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
                                ? DuoTrapColors.primary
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
                                '${s.roleName(entry.finalRole)}${translatedTitle != null ? ' • $translatedTitle' : ''}',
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
                          s.pointsLabel(entry.wallet),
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
            ],
          ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            decoration: const BoxDecoration(
              color: DuoTrapColors.card,
              boxShadow: [
                BoxShadow(
                  color: DuoTrapColors.shadow,
                  blurRadius: 16,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (canRestart) ...[
                    Row(
                      children: [
                        Expanded(
                          child: PlayfulButton(
                            key: const Key('gameover_leave_button'),
                            label: s.leaveGame,
                            primary: false,
                            onPressed: () => widget.session.leaveSession(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PlayfulButton(
                            key: const Key('rematch_keep_teams_button'),
                            label: s.playAgainKeep,
                            primary: true,
                            onPressed: () => widget.session.hostRematch(
                              shufflePartners: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      key: const Key('rematch_shuffle_button'),
                      onPressed: () =>
                          widget.session.hostRematch(shufflePartners: true),
                      child: Text(s.shufflePartners),
                    ),
                  ] else
                    PlayfulButton(
                      key: const Key('gameover_leave_button'),
                      label: s.leaveGame,
                      primary: false,
                      onPressed: () => widget.session.leaveSession(),
                    ),
                ],
              ),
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
    required this.strings,
  });

  final String name;
  final BetrayalChoice choice;
  final int before;
  final int after;
  final AppStrings strings;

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
            color: betrayed
                ? DuoTrapColors.coralSoft
                : DuoTrapColors.primarySoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            betrayed ? strings.betrayBadge : strings.loyalBadge,
            style: TextStyle(
              color: betrayed ? DuoTrapColors.coral : DuoTrapColors.primary,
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
