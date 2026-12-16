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
        return 'BRIEFING';
      case GamePhase.action:
        return 'CHOOSE MOVE';
      case GamePhase.roundSummary:
        return 'ROUND RESULT';
      case GamePhase.trial:
        return 'TRIAL VOTE';
      case GamePhase.trialResult:
        return 'VERDICT';
      case GamePhase.betrayal:
        return 'FINAL TRAP';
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
            TopBunkerHud(state: state, phaseLabel: _phaseLabel()),
            if (state.privateNotice != null && state.privateNotice!.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: DuoTrapColors.volt,
                child: Text(
                  state.privateNotice!.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: DuoTrapColors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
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
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: DuoTrapColors.volt,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SECRET DEAL',
              style: TextStyle(
                color: DuoTrapColors.black,
                fontWeight: FontWeight.w900,
                fontSize: 28,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              deal.description,
              style: const TextStyle(
                color: DuoTrapColors.black,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Shared with ${state.partner?.name ?? "partner"}. Keep quiet.',
              style: TextStyle(
                color: DuoTrapColors.blackMuted,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Text(
            'ROUND ${state.round}',
            style: const TextStyle(
              color: DuoTrapColors.volt,
              fontWeight: FontWeight.w900,
              fontSize: 40,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Secret Deals going out...\nStarting in ${state.timer}s',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: DuoTrapColors.voltMuted,
              fontWeight: FontWeight.w700,
              fontSize: 16,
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
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DuoTrapColors.voltSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: DuoTrapColors.volt, width: 2),
            ),
            child: Text(
              'DEAL: ${deal.description}',
              style: const TextStyle(
                color: DuoTrapColors.volt,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ],
        Row(
          children: [
            if (state.myTeam != null) TeamEmblemChip(team: state.myTeam!, compact: true),
            const Spacer(),
            Text(
              state.partnerLocked
                  ? '${partnerName.toUpperCase()} LOCKED'
                  : '${partnerName.toUpperCase()} PICKING...',
              style: TextStyle(
                color: state.partnerLocked
                    ? DuoTrapColors.volt
                    : DuoTrapColors.voltMuted,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _BoldActionButton(
          key: const Key('action_help_button'),
          title: 'HELP BUNKER',
          statLine:
              '+${GameConstants.helpBatteryDelta * multiplier}% BATTERY   •   +${GameConstants.helpPointsPerPlayer * multiplier} PTS',
          icon: Icons.bolt_rounded,
          selected: choice == ActionChoice.help,
          onTap: () => session.submitAction(ActionChoice.help),
        ),
        const SizedBox(height: 14),
        _BoldActionButton(
          key: const Key('action_steal_button'),
          title: 'STEAL POWER',
          statLine:
              '${GameConstants.stealBatteryDelta * multiplier}% BATTERY   •   +${GameConstants.stealPointsPerPlayer * multiplier} PTS',
          icon: Icons.flash_off_rounded,
          selected: choice == ActionChoice.steal,
          onTap: () => session.submitAction(ActionChoice.steal),
        ),
        const SizedBox(height: 14),
        Text(
          'Both partners must match or earn 0 pts.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: DuoTrapColors.voltMuted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _BoldActionButton extends StatelessWidget {
  const _BoldActionButton({
    super.key,
    required this.title,
    required this.statLine,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String statLine;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? DuoTrapColors.volt : DuoTrapColors.black;
    final fg = selected ? DuoTrapColors.black : DuoTrapColors.volt;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: DuoTrapColors.volt, width: selected ? 3 : 2),
        ),
        child: Row(
          children: [
            Icon(icon, size: 34, color: fg),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statLine,
                    style: TextStyle(
                      color: selected
                          ? DuoTrapColors.blackMuted
                          : DuoTrapColors.voltMuted,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                color: DuoTrapColors.black,
                size: 28,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'ROUND ${result.round} RESULTS',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: DuoTrapColors.volt,
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _BigStatTile(
                label: 'HELPED',
                value: '${result.helpedCount}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BigStatTile(
                label: 'STOLE',
                value: '${result.stoleCount}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BigStatTile(
                label: 'MISSED',
                value: '${result.failedSyncCount}',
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
              color: DuoTrapColors.volt,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ],
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: result.bunkerShutDown
                ? DuoTrapColors.volt
                : DuoTrapColors.black,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DuoTrapColors.volt, width: 2),
          ),
          child: Text(
            result.bunkerShutDown
                ? 'BUNKER AT 0% — IMPOSTERS WIN!'
                : 'BATTERY: ${result.previousBattery}% → ${result.newBattery}%',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: result.bunkerShutDown
                  ? DuoTrapColors.black
                  : DuoTrapColors.volt,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ),
      ],
    );
  }
}

class _BigStatTile extends StatelessWidget {
  const _BigStatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: DuoTrapColors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DuoTrapColors.volt, width: 2),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: DuoTrapColors.volt,
              fontWeight: FontWeight.w900,
              fontSize: 36,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: DuoTrapColors.voltMuted,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 0.8,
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
          'WHO ARE THE IMPOSTERS?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: DuoTrapColors.volt,
            fontWeight: FontWeight.w900,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Debate out loud, then vote secretly.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: DuoTrapColors.voltMuted,
            fontWeight: FontWeight.w700,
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
              .join(' + ');

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => session.submitVote(team.teamId),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selected ? DuoTrapColors.volt : DuoTrapColors.black,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: DuoTrapColors.volt,
                    width: selected ? 3 : 2,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            team.name.toUpperCase(),
                            style: TextStyle(
                              color: selected
                                  ? DuoTrapColors.black
                                  : DuoTrapColors.volt,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            members,
                            style: TextStyle(
                              color: selected
                                  ? DuoTrapColors.blackMuted
                                  : DuoTrapColors.voltMuted,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected
                          ? DuoTrapColors.black
                          : DuoTrapColors.volt,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: DuoTrapColors.volt,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            res.headline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DuoTrapColors.black,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...state.teams.map((team) {
          final count = res.voteCounts[team.teamId] ?? 0;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: DuoTrapColors.black,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DuoTrapColors.voltBorder, width: 1.5),
            ),
            child: Row(
              children: [
                Text(
                  team.name.toUpperCase(),
                  style: const TextStyle(
                    color: DuoTrapColors.volt,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                Text(
                  '$count ${count == 1 ? 'VOTE' : 'VOTES'}',
                  style: const TextStyle(
                    color: DuoTrapColors.volt,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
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
          'PARTNER BETRAYAL',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: DuoTrapColors.volt,
            fontWeight: FontWeight.w900,
            fontSize: 26,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Hidden from $partnerName. Pick your final move.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: DuoTrapColors.voltMuted,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 18),
        _BoldActionButton(
          key: const Key('betrayal_loyal_button'),
          title: 'STAY LOYAL',
          statLine: 'Both loyal = +25 PTS each',
          icon: Icons.handshake_rounded,
          selected: choice == BetrayalChoice.loyal,
          onTap: () => session.submitBetrayal(BetrayalChoice.loyal),
        ),
        const SizedBox(height: 14),
        _BoldActionButton(
          key: const Key('betrayal_betray_button'),
          title: 'BETRAY PARTNER',
          statLine: 'Steal 50% wallet (both betray = -40%)',
          icon: Icons.gavel_rounded,
          selected: choice == BetrayalChoice.betray,
          onTap: () => session.submitBetrayal(BetrayalChoice.betray),
        ),
      ],
    );
  }
}
