import 'package:flutter/material.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';
import 'package:duotrap/widgets/duotrap_widgets.dart';
import 'package:duotrap/widgets/partner_chat_drawer.dart';

class MatchScreen extends StatelessWidget {
  const MatchScreen({
    super.key,
    required this.session,
    required this.state,
  });

  final DuoTrapSessionController session;
  final ClientGameState state;

  String _phaseLabel() {
    switch (state.phase) {
      case GamePhase.secretDeal:
        return 'Briefing';
      case GamePhase.action:
        return 'Action Phase';
      case GamePhase.roundSummary:
        return 'Round Summary';
      case GamePhase.trial:
        return 'Trial & Vote';
      case GamePhase.trialResult:
        return 'Verdict';
      case GamePhase.betrayal:
        return 'Partner Betrayal';
      case GamePhase.lobby:
      case GamePhase.gameOver:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final partnerName = state.partner?.name ?? 'Partner';
    final showChatDrawer =
        state.phase == GamePhase.action ||
        state.phase == GamePhase.secretDeal ||
        state.phase == GamePhase.roundSummary ||
        state.phase == GamePhase.trial ||
        state.phase == GamePhase.trialResult ||
        state.phase == GamePhase.betrayal;

    return Scaffold(
      backgroundColor: DuoTrapColors.canvas,
      body: Column(
        children: [
          TopBunkerHud(state: state, phaseLabel: _phaseLabel()),
          if (state.privateNotice != null && state.privateNotice!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: DuoTrapColors.violetSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  state.privateNotice!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: DuoTrapColors.violet,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
              child: _buildPhaseBody(),
            ),
          ),
          if (showChatDrawer)
            PartnerChatDrawer(
              myPlayerId: state.myPlayerId,
              partnerName: partnerName,
              messages: state.partnerMessages,
              chatLocked: state.chatLocked,
              onSendMessage: session.sendPartnerChat,
            ),
        ],
      ),
    );
  }

  Widget _buildPhaseBody() {
    switch (state.phase) {
      case GamePhase.secretDeal:
        return _SecretDealBriefingView(state: state);
      case GamePhase.action:
        return _ActionPhaseView(session: session, state: state);
      case GamePhase.roundSummary:
        return _RoundSummaryView(state: state);
      case GamePhase.trial:
        return _TrialVoteView(session: session, state: state);
      case GamePhase.trialResult:
        return _TrialResultView(state: state);
      case GamePhase.betrayal:
        return _BetrayalPhaseView(session: session, state: state);
      case GamePhase.lobby:
      case GamePhase.gameOver:
        return const SizedBox.shrink();
    }
  }
}

class _SecretDealBriefingView extends StatelessWidget {
  const _SecretDealBriefingView({required this.state});

  final ClientGameState state;

  @override
  Widget build(BuildContext context) {
    final deal = state.secretDeal;
    if (deal != null) {
      return SoftGameCard(
        color: DuoTrapColors.violetSoft,
        borderColor: DuoTrapColors.violet.withValues(alpha: 0.28),
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.violet,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: DuoTrapColors.card,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Secret Deal!',
                  style: TextStyle(
                    color: DuoTrapColors.violet,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              deal.description,
              style: const TextStyle(
                color: DuoTrapColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Only you and ${state.partner?.name ?? "your partner"} see this card.',
              style: const TextStyle(
                color: DuoTrapColors.muted,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return SoftGameCard(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: DuoTrapColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_top_rounded,
              size: 32,
              color: DuoTrapColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Round ${state.round} Briefing',
            style: const TextStyle(
              color: DuoTrapColors.ink,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Secret Deals are being sent out to lucky teams. Action starts in ${state.timer}s!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DuoTrapColors.muted,
              fontWeight: FontWeight.w500,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPhaseView extends StatelessWidget {
  const _ActionPhaseView({required this.session, required this.state});

  final DuoTrapSessionController session;
  final ClientGameState state;

  @override
  Widget build(BuildContext context) {
    final deal = state.secretDeal;
    final hasActiveDeal = deal != null && deal.roundIssued == state.round;
    final multiplier =
        hasActiveDeal && deal.type == SecretDealType.doubleStakes ? 2 : 1;
    final choice = state.myActionChoice;
    final partnerName = state.partner?.name ?? 'Partner';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasActiveDeal) ...[
          SoftGameCard(
            color: DuoTrapColors.violetSoft,
            padding: const EdgeInsets.all(14),
            radius: 18,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: DuoTrapColors.violet,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    deal.description,
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            if (state.myTeam != null)
              TeamEmblemChip(team: state.myTeam!, compact: true),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: state.partnerLocked
                    ? DuoTrapColors.mintSoft
                    : DuoTrapColors.card,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    state.partnerLocked
                        ? Icons.check_circle_rounded
                        : Icons.schedule_rounded,
                    size: 14,
                    color: state.partnerLocked
                        ? DuoTrapColors.mint
                        : DuoTrapColors.muted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    state.partnerLocked
                        ? '$partnerName ready'
                        : '$partnerName picking...',
                    style: TextStyle(
                      color: state.partnerLocked
                          ? DuoTrapColors.mint
                          : DuoTrapColors.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ActionChoiceCard(
          key: const Key('action_help_button'),
          title: 'Help Bunker',
          rewardText:
              '+${GameConstants.helpBatteryDelta * multiplier}% Power  •  +${GameConstants.helpPointsPerPlayer * multiplier} pts',
          description: 'Team up with $partnerName to recharge the pod.',
          icon: Icons.bolt_rounded,
          accent: DuoTrapColors.mint,
          softAccent: DuoTrapColors.mintSoft,
          selected: choice == ActionChoice.help,
          onTap: () => session.submitAction(ActionChoice.help),
        ),
        const SizedBox(height: 14),
        _ActionChoiceCard(
          key: const Key('action_steal_button'),
          title: 'Steal Power',
          rewardText:
              '${GameConstants.stealBatteryDelta * multiplier}% Power  •  +${GameConstants.stealPointsPerPlayer * multiplier} pts',
          description: 'Drain the bunker for a big personal coin payout.',
          icon: Icons.flash_off_rounded,
          accent: DuoTrapColors.coral,
          softAccent: DuoTrapColors.coralSoft,
          selected: choice == ActionChoice.steal,
          onTap: () => session.submitAction(ActionChoice.steal),
        ),
        const SizedBox(height: 12),
        Text(
          'Both partners must pick the exact same move or earn 0 pts.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: DuoTrapColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ActionChoiceCard extends StatelessWidget {
  const _ActionChoiceCard({
    super.key,
    required this.title,
    required this.rewardText,
    required this.description,
    required this.icon,
    required this.accent,
    required this.softAccent,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String rewardText;
  final String description;
  final IconData icon;
  final Color accent;
  final Color softAccent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: selected ? accent : DuoTrapColors.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: selected
                ? accent.withValues(alpha: 0.30)
                : DuoTrapColors.shadow,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : softAccent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    icon,
                    size: 30,
                    color: selected ? DuoTrapColors.card : accent,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: selected
                              ? DuoTrapColors.card
                              : DuoTrapColors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 19,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        rewardText,
                        style: TextStyle(
                          color: selected
                              ? DuoTrapColors.card.withValues(alpha: 0.92)
                              : accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        description,
                        style: TextStyle(
                          color: selected
                              ? DuoTrapColors.card.withValues(alpha: 0.85)
                              : DuoTrapColors.muted,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: DuoTrapColors.card,
                    size: 26,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundSummaryView extends StatelessWidget {
  const _RoundSummaryView({required this.state});

  final ClientGameState state;

  @override
  Widget build(BuildContext context) {
    final result = state.lastRoundResult;
    if (result == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Round ${result.round} Results',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: DuoTrapColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _SummaryStatCard(
                icon: Icons.bolt_rounded,
                label: 'Helped',
                value: '${result.helpedCount}',
                accent: DuoTrapColors.mint,
                softBg: DuoTrapColors.mintSoft,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryStatCard(
                icon: Icons.flash_off_rounded,
                label: 'Stole',
                value: '${result.stoleCount}',
                accent: DuoTrapColors.coral,
                softBg: DuoTrapColors.coralSoft,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryStatCard(
                icon: Icons.sync_problem_rounded,
                label: 'Missed',
                value: '${result.failedSyncCount}',
                accent: DuoTrapColors.muted,
                softBg: DuoTrapColors.inputFill,
              ),
            ),
          ],
        ),
        if (result.failedSyncCount > 0) ...[
          const SizedBox(height: 12),
          Text(
            '${result.failedSyncCount} ${result.failedSyncCount == 1 ? 'team' : 'teams'} failed to agree!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DuoTrapColors.coral,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
        const SizedBox(height: 16),
        SoftGameCard(
          color: result.bunkerShutDown
              ? DuoTrapColors.coralSoft
              : DuoTrapColors.primarySoft,
          child: Text(
            result.bunkerShutDown
                ? 'Bunker Power hit 0% — Imposters win!'
                : 'Battery after -${GameConstants.baselineRoundDrain}% drain: ${result.previousBattery}% → ${result.newBattery}%',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: result.bunkerShutDown
                  ? DuoTrapColors.coral
                  : DuoTrapColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.softBg,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final Color softBg;

  @override
  Widget build(BuildContext context) {
    return SoftGameCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: softBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: DuoTrapColors.ink,
              fontWeight: FontWeight.w900,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: DuoTrapColors.muted,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrialVoteView extends StatelessWidget {
  const _TrialVoteView({required this.session, required this.state});

  final DuoTrapSessionController session;
  final ClientGameState state;

  @override
  Widget build(BuildContext context) {
    final otherTeams =
        state.teams.where((t) => t.teamId != state.myTeamId).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Who Are the Imposters?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: DuoTrapColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Discuss out loud in the room, then vote secretly below.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: DuoTrapColors.muted,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),
        ...otherTeams.map((team) {
          final selected = state.myVoteTeamId == team.teamId;
          final members = team.playerIds
              .map(
                (pid) => state.players
                    .firstWhere(
                      (p) => p.playerId == pid,
                      orElse: () => PlayerInfo(
                        playerId: pid,
                        name: 'Player',
                        avatar: 'fox',
                        pairCode: '--',
                        teamId: team.teamId,
                        connected: true,
                        isHost: false,
                        hasSubmitted: false,
                      ),
                    )
                    .name,
              )
              .join(' & ');

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SoftGameCard(
              padding: EdgeInsets.zero,
              color: selected ? DuoTrapColors.primary : DuoTrapColors.card,
              child: InkWell(
                onTap: () => session.submitVote(team.teamId),
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      if (!selected) TeamEmblemChip(team: team, compact: true),
                      if (selected)
                        Text(
                          team.name,
                          style: const TextStyle(
                            color: DuoTrapColors.card,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          members,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: selected
                                ? DuoTrapColors.card.withValues(alpha: 0.85)
                                : DuoTrapColors.muted,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: selected
                            ? DuoTrapColors.card
                            : DuoTrapColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _TrialResultView extends StatelessWidget {
  const _TrialResultView({required this.state});

  final ClientGameState state;

  @override
  Widget build(BuildContext context) {
    final res = state.lastTrialResult;
    if (res == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SoftGameCard(
          color: res.wasImposter == true
              ? DuoTrapColors.mintSoft
              : DuoTrapColors.coralSoft,
          child: Text(
            res.headline,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: res.wasImposter == true
                  ? DuoTrapColors.mint
                  : DuoTrapColors.coral,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...state.teams.map((team) {
          final count = res.voteCounts[team.teamId] ?? 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SoftGameCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              radius: 18,
              child: Row(
                children: [
                  TeamEmblemChip(team: team, compact: true),
                  const Spacer(),
                  Text(
                    '$count ${count == 1 ? 'vote' : 'votes'}',
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _BetrayalPhaseView extends StatelessWidget {
  const _BetrayalPhaseView({required this.session, required this.state});

  final DuoTrapSessionController session;
  final ClientGameState state;

  @override
  Widget build(BuildContext context) {
    final choice = state.myBetrayalChoice;
    final partnerName = state.partner?.name ?? 'Partner';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Final Choice',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: DuoTrapColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Hidden even from $partnerName. Trust or betray?',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: DuoTrapColors.muted,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),
        _ActionChoiceCard(
          key: const Key('betrayal_loyal_button'),
          title: 'Stay Loyal',
          rewardText: '+25 pts each if both stay loyal',
          description: 'Keep 100% of your wallet and share the loyalty bonus.',
          icon: Icons.handshake_rounded,
          accent: DuoTrapColors.mint,
          softAccent: DuoTrapColors.mintSoft,
          selected: choice == BetrayalChoice.loyal,
          onTap: () => session.submitBetrayal(BetrayalChoice.loyal),
        ),
        const SizedBox(height: 14),
        _ActionChoiceCard(
          key: const Key('betrayal_betray_button'),
          title: 'Betray Partner',
          rewardText: 'Steal 50% of $partnerName\'s wallet',
          description: 'If you both betray, you each lose 40%.',
          icon: Icons.gavel_rounded,
          accent: DuoTrapColors.coral,
          softAccent: DuoTrapColors.coralSoft,
          selected: choice == BetrayalChoice.betray,
          onTap: () => session.submitBetrayal(BetrayalChoice.betray),
        ),
      ],
    );
  }
}
