import 'package:flutter/material.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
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
        return 'SECRET BRIEFING';
      case GamePhase.action:
        return 'ACTION PHASE';
      case GamePhase.roundSummary:
        return 'ROUND SUMMARY';
      case GamePhase.trial:
        return 'TRIAL & VOTE';
      case GamePhase.trialResult:
        return 'VERDICT';
      case GamePhase.betrayal:
        return 'FINAL CLIMAX';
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
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TopBunkerHud(state: state, phaseLabel: _phaseLabel()),
            ),
            if (state.privateNotice != null &&
                state.privateNotice!.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.grenadinePink,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    state.privateNotice!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: DuoTrapColors.deepIndigo,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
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
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: DuoTrapColors.grenadinePink,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.local_offer_rounded,
                  color: DuoTrapColors.deepIndigo,
                ),
                SizedBox(width: 8),
                Text(
                  'SECRET DEAL OFFER',
                  style: TextStyle(
                    color: DuoTrapColors.deepIndigo,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              deal.description,
              style: const TextStyle(
                color: DuoTrapColors.deepIndigo,
                fontWeight: FontWeight.w800,
                fontSize: 17,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Both you and ${state.partner?.name ?? "your partner"} see this identical deal. Keep a straight face in the room!',
              style: TextStyle(
                color: DuoTrapColors.deepIndigo.withValues(alpha: 0.8),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: DuoTrapColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DuoTrapColors.borderStrong),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.visibility_off_outlined,
            size: 40,
            color: DuoTrapColors.grenadinePink,
          ),
          const SizedBox(height: 12),
          Text(
            'Round ${state.round} Briefing',
            style: const TextStyle(
              color: DuoTrapColors.grenadinePink,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Secret Deals are being distributed to random Good Guy teams. Watch the room closely — Action Phase starts in ${state.timer}s.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: DuoTrapColors.mutedText,
              fontWeight: FontWeight.w600,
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
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DuoTrapColors.surfaceElevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: DuoTrapColors.grenadinePink,
                width: 1.5,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.local_offer_outlined,
                  size: 18,
                  color: DuoTrapColors.grenadinePink,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    deal.description,
                    style: const TextStyle(
                      color: DuoTrapColors.grenadinePink,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DuoTrapColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DuoTrapColors.borderSubtle),
          ),
          child: Row(
            children: [
              if (state.myTeam != null) TeamEmblemChip(team: state.myTeam!),
              const Spacer(),
              Icon(
                state.partnerLocked
                    ? Icons.check_circle_rounded
                    : Icons.hourglass_bottom_rounded,
                size: 16,
                color: DuoTrapColors.grenadinePink,
              ),
              const SizedBox(width: 6),
              Text(
                state.partnerLocked
                    ? '$partnerName locked in'
                    : '$partnerName deciding...',
                style: TextStyle(
                  color: DuoTrapColors.mutedText,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Sync with $partnerName — both partners must pick the EXACT same action or earn 0 pts.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: DuoTrapColors.mutedText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        _BigChoiceCard(
          key: const Key('action_help_button'),
          title: 'HELP BUNKER',
          subtitle:
              '+${GameConstants.helpBatteryDelta * multiplier}% Bunker Battery  •  +${GameConstants.helpPointsPerPlayer * multiplier} pts each',
          icon: Icons.bolt_rounded,
          selected: choice == ActionChoice.help,
          accentFilled: false,
          onTap: () => session.submitAction(ActionChoice.help),
        ),
        const SizedBox(height: 12),
        _BigChoiceCard(
          key: const Key('action_steal_button'),
          title: 'STEAL POWER',
          subtitle:
              '${GameConstants.stealBatteryDelta * multiplier}% Bunker Battery  •  +${GameConstants.stealPointsPerPlayer * multiplier} pts each',
          icon: Icons.flash_off_rounded,
          selected: choice == ActionChoice.steal,
          accentFilled: true,
          onTap: () => session.submitAction(ActionChoice.steal),
        ),
      ],
    );
  }
}

class _BigChoiceCard extends StatelessWidget {
  const _BigChoiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.accentFilled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final bool accentFilled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? DuoTrapColors.grenadinePink
        : (accentFilled
              ? DuoTrapColors.surfaceElevated
              : DuoTrapColors.surface);
    final fg = selected
        ? DuoTrapColors.deepIndigo
        : DuoTrapColors.grenadinePink;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: DuoTrapColors.grenadinePink,
            width: selected ? 2.5 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: selected
                    ? DuoTrapColors.deepIndigo
                    : DuoTrapColors.deepIndigo.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: DuoTrapColors.borderSubtle),
              ),
              child: Icon(
                icon,
                size: 28,
                color: DuoTrapColors.grenadinePink,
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
                      color: fg,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: selected
                          ? DuoTrapColors.deepIndigo.withValues(alpha: 0.85)
                          : DuoTrapColors.mutedText,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                color: DuoTrapColors.deepIndigo,
                size: 24,
              ),
          ],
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

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DuoTrapColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DuoTrapColors.grenadinePink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Round ${result.round} Anonymous Totals',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DuoTrapColors.grenadinePink,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 16),
          _StatRow(
            label: 'Teams HELPED',
            value: '${result.helpedCount}',
          ),
          const SizedBox(height: 10),
          _StatRow(
            label: 'Teams STOLE',
            value: '${result.stoleCount}',
          ),
          const SizedBox(height: 10),
          _StatRow(
            label: 'Failed to Agree (0 pts)',
            value: '${result.failedSyncCount}',
          ),
          if (result.failedSyncCount > 0) ...[
            const SizedBox(height: 10),
            Text(
              '${result.failedSyncCount} ${result.failedSyncCount == 1 ? 'team' : 'teams'} failed to agree!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: DuoTrapColors.grenadinePink,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: result.bunkerShutDown
                  ? DuoTrapColors.grenadinePink
                  : DuoTrapColors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              result.bunkerShutDown
                  ? 'BUNKER SHUT DOWN AT 0%! IMPOSTERS WIN!'
                  : 'Battery after -${GameConstants.baselineRoundDrain}% drain & actions: ${result.previousBattery}% → ${result.newBattery}%',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: result.bunkerShutDown
                    ? DuoTrapColors.deepIndigo
                    : DuoTrapColors.grenadinePink,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: DuoTrapColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DuoTrapColors.borderSubtle),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: DuoTrapColors.grenadinePink,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: DuoTrapColors.grenadinePink,
              fontWeight: FontWeight.w900,
              fontSize: 18,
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
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DuoTrapColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DuoTrapColors.grenadinePink),
          ),
          child: Column(
            children: [
              const Text(
                'THE TRIAL & VOTE',
                style: TextStyle(
                  color: DuoTrapColors.grenadinePink,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Discuss out loud in the room, then vote secretly for the team you suspect are the Imposters. Nobody gets kicked out!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: DuoTrapColors.mutedText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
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

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => session.submitVote(team.teamId),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected
                      ? DuoTrapColors.grenadinePink
                      : DuoTrapColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: DuoTrapColors.grenadinePink,
                    width: selected ? 2.2 : 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    TeamEmblemChip(team: team),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        members,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected
                              ? DuoTrapColors.deepIndigo
                              : DuoTrapColors.mutedText,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.how_to_vote_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected
                          ? DuoTrapColors.deepIndigo
                          : DuoTrapColors.grenadinePink,
                    ),
                  ],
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

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DuoTrapColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DuoTrapColors.grenadinePink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'TRIAL VERDICT',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: DuoTrapColors.grenadinePink,
              fontWeight: FontWeight.w900,
              fontSize: 13,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            res.headline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DuoTrapColors.grenadinePink,
              fontWeight: FontWeight.w900,
              fontSize: 19,
            ),
          ),
          const SizedBox(height: 16),
          ...state.teams.map((team) {
            final count = res.voteCounts[team.teamId] ?? 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: DuoTrapColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: DuoTrapColors.borderSubtle),
              ),
              child: Row(
                children: [
                  TeamEmblemChip(team: team, compact: true),
                  const Spacer(),
                  Text(
                    '$count ${count == 1 ? 'vote' : 'votes'}',
                    style: const TextStyle(
                      color: DuoTrapColors.grenadinePink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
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
    final partnerName = state.partner?.name ?? 'your partner';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DuoTrapColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DuoTrapColors.grenadinePink, width: 1.5),
          ),
          child: Column(
            children: [
              const Text(
                'PARTNER BETRAYAL CLIMAX',
                style: TextStyle(
                  color: DuoTrapColors.grenadinePink,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Chat is locked. Choose privately — hidden even from $partnerName:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: DuoTrapColors.mutedText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '• Both LOYAL: +25 pts each\n• Betray vs Loyal: steal 50% of partner wallet\n• Both BETRAY: both lose 40% of wallets',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: DuoTrapColors.subtlePink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _BigChoiceCard(
          key: const Key('betrayal_loyal_button'),
          title: 'STAY LOYAL',
          subtitle: 'Keep 100% & earn +25 pts if $partnerName stays loyal',
          icon: Icons.handshake_outlined,
          selected: choice == BetrayalChoice.loyal,
          accentFilled: false,
          onTap: () => session.submitBetrayal(BetrayalChoice.loyal),
        ),
        const SizedBox(height: 12),
        _BigChoiceCard(
          key: const Key('betrayal_betray_button'),
          title: 'BETRAY PARTNER',
          subtitle: 'Steal 50% of $partnerName\'s wallet (lose 40% if both betray)',
          icon: Icons.gavel_rounded,
          selected: choice == BetrayalChoice.betray,
          accentFilled: true,
          onTap: () => session.submitBetrayal(BetrayalChoice.betray),
        ),
      ],
    );
  }
}
