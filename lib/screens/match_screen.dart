import 'package:flutter/material.dart';

import 'package:duotrap/l10n/app_strings.dart';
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
    required this.language,
    required this.onToggleLanguage,
  });

  final DuoTrapSessionController session;
  final ClientGameState state;
  final AppLanguage language;
  final VoidCallback onToggleLanguage;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(language);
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
          TopBunkerHud(
            state: state,
            strings: s,
            onToggleLanguage: onToggleLanguage,
          ),
          if (state.privateNotice != null && state.privateNotice!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: DuoTrapColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  s.translateNotice(state.privateNotice!),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: DuoTrapColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              child: _buildPhaseBody(s),
            ),
          ),
          if (showChatDrawer)
            PartnerChatDrawer(
              myPlayerId: state.myPlayerId,
              partnerName: partnerName,
              messages: state.partnerMessages,
              chatLocked: state.chatLocked,
              strings: s,
              onSendMessage: session.sendPartnerChat,
            ),
        ],
      ),
    );
  }

  Widget _buildPhaseBody(AppStrings s) {
    switch (state.phase) {
      case GamePhase.secretDeal:
        return _SecretDealBriefingView(state: state, strings: s);
      case GamePhase.action:
        return _ActionPhaseView(session: session, state: state, strings: s);
      case GamePhase.roundSummary:
        return _RoundSummaryView(state: state, strings: s);
      case GamePhase.trial:
        return _TrialVoteView(session: session, state: state, strings: s);
      case GamePhase.trialResult:
        return _TrialResultView(state: state, strings: s);
      case GamePhase.betrayal:
        return _BetrayalPhaseView(session: session, state: state, strings: s);
      case GamePhase.lobby:
      case GamePhase.gameOver:
        return const SizedBox.shrink();
    }
  }
}

class _SecretDealBriefingView extends StatelessWidget {
  const _SecretDealBriefingView({required this.state, required this.strings});

  final ClientGameState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final deal = state.secretDeal;
    if (deal != null) {
      return SoftGameCard(
        color: DuoTrapColors.primarySoft,
        borderColor: DuoTrapColors.primary.withValues(alpha: 0.25),
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: DuoTrapColors.card,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  strings.secretDealTitle,
                  style: const TextStyle(
                    color: DuoTrapColors.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 21,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              strings.secretDealText(deal),
              style: const TextStyle(
                color: DuoTrapColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              strings.secretDealSharedNote(state.partner?.name ?? 'partner'),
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
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: DuoTrapColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_top_rounded,
              size: 30,
              color: DuoTrapColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            strings.roundBriefingTitle(state.round),
            style: const TextStyle(
              color: DuoTrapColors.ink,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.roundBriefingBody(state.timer),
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
  const _ActionPhaseView({
    required this.session,
    required this.state,
    required this.strings,
  });

  final DuoTrapSessionController session;
  final ClientGameState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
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
            color: DuoTrapColors.primarySoft,
            padding: const EdgeInsets.all(14),
            radius: 18,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: DuoTrapColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.secretDealText(deal),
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
              TeamEmblemChip(team: state.myTeam!, strings: s, compact: true),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: state.partnerLocked
                    ? DuoTrapColors.primarySoft
                    : DuoTrapColors.card,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                state.partnerLocked
                    ? s.partnerReady(partnerName)
                    : s.partnerPicking(partnerName),
                style: TextStyle(
                  color: state.partnerLocked
                      ? DuoTrapColors.primary
                      : DuoTrapColors.muted,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          s.actionInstruction(partnerName),
          style: const TextStyle(
            color: DuoTrapColors.ink,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        _ActionChoiceCard(
          key: const Key('action_help_button'),
          title: s.helpTitle,
          rewardText: s.helpReward(
            GameConstants.helpBatteryDelta * multiplier,
            GameConstants.helpPointsPerPlayer * multiplier,
          ),
          description: s.helpDesc,
          icon: Icons.bolt_rounded,
          accent: DuoTrapColors.primary,
          softAccent: DuoTrapColors.primarySoft,
          selected: choice == ActionChoice.help,
          onTap: () => session.submitAction(ActionChoice.help),
        ),
        const SizedBox(height: 12),
        _ActionChoiceCard(
          key: const Key('action_steal_button'),
          title: s.stealTitle,
          rewardText: s.stealReward(
            GameConstants.stealBatteryDelta * multiplier,
            GameConstants.stealPointsPerPlayer * multiplier,
          ),
          description: s.stealDesc,
          icon: Icons.flash_off_rounded,
          accent: DuoTrapColors.coral,
          softAccent: DuoTrapColors.coralSoft,
          selected: choice == ActionChoice.steal,
          onTap: () => session.submitAction(ActionChoice.steal),
        ),
        if (choice != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: DuoTrapColors.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              s.lockedConfirmation(
                choice == ActionChoice.help ? s.helpTitle : s.stealTitle,
                partnerName,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: DuoTrapColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ],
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
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: selected
                ? accent.withValues(alpha: 0.28)
                : DuoTrapColors.shadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : softAccent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    size: 28,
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
                          fontSize: 18,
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
                    size: 24,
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
  const _RoundSummaryView({required this.state, required this.strings});

  final ClientGameState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final result = state.lastRoundResult;
    if (result == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.roundResultsTitle(result.round),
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
                label: s.helpedLabel,
                value: '${result.helpedCount}',
                accent: DuoTrapColors.primary,
                softBg: DuoTrapColors.primarySoft,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryStatCard(
                icon: Icons.flash_off_rounded,
                label: s.stoleLabel,
                value: '${result.stoleCount}',
                accent: DuoTrapColors.coral,
                softBg: DuoTrapColors.coralSoft,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryStatCard(
                icon: Icons.sync_problem_rounded,
                label: s.missedLabel,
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
            s.failedSyncBanner(result.failedSyncCount),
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
                ? s.bunkerShutdownAlert
                : s.batteryUpdateLine(
                    GameConstants.baselineRoundDrain,
                    result.previousBattery,
                    result.newBattery,
                  ),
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
            width: 36,
            height: 36,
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
  const _TrialVoteView({
    required this.session,
    required this.state,
    required this.strings,
  });

  final DuoTrapSessionController session;
  final ClientGameState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final otherTeams =
        state.teams.where((t) => t.teamId != state.myTeamId).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.trialTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: DuoTrapColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          s.trialSub,
          textAlign: TextAlign.center,
          style: const TextStyle(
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
                borderRadius: BorderRadius.circular(22),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      if (!selected)
                        TeamEmblemChip(
                          team: team,
                          strings: s,
                          compact: true,
                        ),
                      if (selected)
                        Text(
                          s.teamPresetName(team.colorId, team.name),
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
  const _TrialResultView({required this.state, required this.strings});

  final ClientGameState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final res = state.lastTrialResult;
    if (res == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SoftGameCard(
          color: res.wasImposter == true
              ? DuoTrapColors.primarySoft
              : DuoTrapColors.coralSoft,
          child: Text(
            s.trialHeadline(res),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: res.wasImposter == true
                  ? DuoTrapColors.primary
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
                  TeamEmblemChip(team: team, strings: s, compact: true),
                  const Spacer(),
                  Text(
                    s.votesCount(count),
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
  const _BetrayalPhaseView({
    required this.session,
    required this.state,
    required this.strings,
  });

  final DuoTrapSessionController session;
  final ClientGameState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final choice = state.myBetrayalChoice;
    final partnerName = state.partner?.name ?? 'Partner';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.finalChoiceTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: DuoTrapColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          s.finalChoiceSub(partnerName),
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
          title: s.stayLoyalTitle,
          rewardText: s.stayLoyalReward,
          description: s.stayLoyalDesc,
          icon: Icons.handshake_rounded,
          accent: DuoTrapColors.primary,
          softAccent: DuoTrapColors.primarySoft,
          selected: choice == BetrayalChoice.loyal,
          onTap: () => session.submitBetrayal(BetrayalChoice.loyal),
        ),
        const SizedBox(height: 12),
        _ActionChoiceCard(
          key: const Key('betrayal_betray_button'),
          title: s.betrayTitle,
          rewardText: s.betrayReward(partnerName),
          description: s.betrayDesc,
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
