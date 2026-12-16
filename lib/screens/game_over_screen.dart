import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import '../network/duotrap_client.dart';
import '../theme/duotrap_theme.dart';
import '../widgets/bunker_art.dart';
import '../widgets/duotrap_widgets.dart';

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
  int _revealStep = 0;

  @override
  void initState() {
    super.initState();
    _startRevealSequence();
  }

  @override
  void didUpdateWidget(covariant GameOverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.matchId != widget.state.matchId) {
      _revealStep = 0;
      _startRevealSequence();
    }
  }

  void _startRevealSequence() {
    _revealTimer?.cancel();
    final totalPairs =
        widget.state.gameOverSummary?.betrayalReveals.length ?? 0;
    final maxSteps = 1 + totalPairs;
    _revealTimer = Timer.periodic(const Duration(seconds: 2), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_revealStep >= maxSteps) {
        t.cancel();
        return;
      }
      setState(() => _revealStep++);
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
    final totalPairs = summary.betrayalReveals.length;
    final showLeaderboard = _revealStep >= 1 + totalPairs;

    return Scaffold(
      backgroundColor: DuoTrapColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // Clean flat top bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: DuoTrapColors.card,
                border: Border(
                  bottom: BorderSide(color: DuoTrapColors.border, width: 1.25),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    s.finalRevealTitle,
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const Spacer(),
                  if (!showLeaderboard)
                    TextButton(
                      onPressed: () {
                        _revealTimer?.cancel();
                        setState(() => _revealStep = 1 + totalPairs);
                      },
                      child: Text(
                        s.skip,
                        style: const TextStyle(
                          color: DuoTrapColors.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  LanguageTogglePill(
                    language: widget.language,
                    onToggle: widget.onToggleLanguage,
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                children: [
                  // Outcome headline (no floating shadow cards)
                  Text(
                    impostersWon ? s.impostersWin : s.goodGuysWin,
                    style: TextStyle(
                      color: impostersWon
                          ? DuoTrapColors.primary
                          : DuoTrapColors.ink,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.9,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.translateWinReason(summary),
                    style: const TextStyle(
                      color: DuoTrapColors.muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Imposter dossier banner
                  SoftGameCard(
                    color: DuoTrapColors.primarySoft,
                    borderColor: DuoTrapColors.primary,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.impostersWere.toUpperCase(),
                          style: const TextStyle(
                            color: DuoTrapColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          summary.convertedTeamHappened
                              ? '${summary.originalImposterTeamName} → ${summary.finalImposterTeamName}'
                              : summary.originalImposterTeamName,
                          style: const TextStyle(
                            color: DuoTrapColors.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (summary.betrayalReveals.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    const Divider(),
                    const SizedBox(height: 14),
                    Text(
                      s.betrayalRevealTitle,
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(
                      _revealStep.clamp(0, totalPairs),
                      (index) {
                        final reveal = summary.betrayalReveals[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SoftGameCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  reveal.teamName,
                                  style: const TextStyle(
                                    color: DuoTrapColors.muted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _PairRow(
                                  name: reveal.playerAName,
                                  choice: reveal.playerAChoice,
                                  before: reveal.playerABefore,
                                  after: reveal.playerAAfter,
                                  strings: s,
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: Divider(),
                                ),
                                _PairRow(
                                  name: reveal.playerBName,
                                  choice: reveal.playerBChoice,
                                  before: reveal.playerBBefore,
                                  after: reveal.playerBAfter,
                                  strings: s,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  if (showLeaderboard) ...[
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 14),
                    Text(
                      s.leaderboardTitle,
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(summary.leaderboard.length, (i) {
                      final entry = summary.leaderboard[i];
                      final isMvp = entry.rank == 1;
                      final translatedTitle =
                          s.translatePlayerTitle(entry.title);

                      return Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 12),
                            decoration: BoxDecoration(
                              color: isMvp
                                  ? DuoTrapColors.inputFill
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 26,
                                  child: Text(
                                    '#${entry.rank}',
                                    style: TextStyle(
                                      color: isMvp
                                          ? DuoTrapColors.primary
                                          : DuoTrapColors.muted,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                ),
                                PlayerAvatarBadge(
                                  avatarId: entry.avatar,
                                  size: 36,
                                  inverted: isMvp,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.name,
                                        style: const TextStyle(
                                          color: DuoTrapColors.ink,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        translatedTitle != null
                                            ? '${entry.teamName} · $translatedTitle'
                                            : entry.teamName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: DuoTrapColors.muted,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  s.pointsLabel(entry.wallet),
                                  style: TextStyle(
                                    color: isMvp
                                        ? DuoTrapColors.primary
                                        : DuoTrapColors.ink,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i < summary.leaderboard.length - 1)
                            const Divider(),
                        ],
                      );
                    }),
                  ],
                ],
              ),
            ),

            // Manual rematch / leave footer (never auto-restarts)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: DuoTrapColors.card,
                border: Border(
                  top: BorderSide(color: DuoTrapColors.border, width: 1.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (canRestart) ...[
                    Row(
                      children: [
                        Expanded(
                          child: PlayfulButton(
                            key: const Key('rematch_keep_teams_button'),
                            label: s.playAgainKeep,
                            color: DuoTrapColors.primary,
                            onPressed: () {
                              widget.session
                                  .hostRematch(shufflePartners: false);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PlayfulButton(
                            key: const Key('rematch_shuffle_button'),
                            label: s.shufflePartners,
                            outlined: true,
                            onPressed: () {
                              widget.session
                                  .hostRematch(shufflePartners: true);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  PlayfulButton(
                    key: const Key('gameover_leave_button'),
                    label: s.leaveGame,
                    outlined: true,
                    color: DuoTrapColors.muted,
                    height: 44,
                    onPressed: () => widget.session.leaveSession(),
                  ),
                ],
              ),
            ),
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
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color:
                betrayed ? DuoTrapColors.primarySoft : DuoTrapColors.inputFill,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: betrayed ? DuoTrapColors.primary : DuoTrapColors.border,
            ),
          ),
          child: Text(
            betrayed ? strings.betrayBadge : strings.loyalBadge,
            style: TextStyle(
              color: betrayed ? DuoTrapColors.primary : DuoTrapColors.ink,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$before → $after',
          style: const TextStyle(
            color: DuoTrapColors.muted,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
