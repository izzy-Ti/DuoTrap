import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import '../network/duotrap_client.dart';
import '../theme/duotrap_theme.dart';
import '../widgets/bunker_art.dart';
import '../widgets/duotrap_widgets.dart';
import '../widgets/partner_chat_drawer.dart';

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

  Future<void> _confirmCancelOrLeave(BuildContext context, AppStrings s) async {
    final hostIsBot = state.players.any(
      (p) => p.isHost && p.playerId.startsWith('bot_'),
    );
    final canCancelForAll = session.isHostMode || hostIsBot;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: DuoTrapColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: DuoTrapColors.ink, width: 1.5),
        ),
        title: Text(
          canCancelForAll ? s.cancelGame : s.leaveGame,
          style: const TextStyle(
            color: DuoTrapColors.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          canCancelForAll ? s.cancelMatchConfirm : s.leaveMatchConfirm,
          style: const TextStyle(color: DuoTrapColors.muted, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              s.no,
              style: const TextStyle(
                color: DuoTrapColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              s.yes,
              style: const TextStyle(
                color: DuoTrapColors.primary,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (canCancelForAll) {
      session.hostCancelMatch();
    } else {
      await session.leaveSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(language);
    final hostIsBot = state.players.any(
      (p) => p.isHost && p.playerId.startsWith('bot_'),
    );
    final isHostController = session.isHostMode || hostIsBot;

    // Blank screen displaying Imposter / Survivor graphic until players tap to proceed
    if (state.phase == GamePhase.roleReveal) {
      final isImposter = state.role == PlayerRole.imposter;
      return Scaffold(
        backgroundColor: DuoTrapColors.canvas,
        body: GestureDetector(
          key: const Key('role_reveal_tap_area'),
          behavior: HitTestBehavior.opaque,
          onTap: state.mySkipVoted
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  session.voteSkipPhase();
                },
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),
                  Center(
                    child: RoleRevealGraphic(
                      isImposter: isImposter,
                      size: 176,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    s.roleName(state.role),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isImposter
                          ? DuoTrapColors.primary
                          : DuoTrapColors.ink,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isImposter ? s.roleImposterDesc : s.roleSurvivorDesc,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: DuoTrapColors.muted,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(flex: 3),
                  Text(
                    state.mySkipVoted
                        ? s.roleRevealWaiting(
                            state.skipVotesCount, state.skipTotalCount)
                        : s.roleRevealTap,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: state.mySkipVoted
                          ? DuoTrapColors.muted
                          : DuoTrapColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (isHostController && state.mySkipVoted) ...[
                    const SizedBox(height: 14),
                    TextButton(
                      key: const Key('host_continue_button'),
                      onPressed: session.hostContinuePhase,
                      child: Text(
                        s.hostContinue,
                        style: const TextStyle(
                          color: DuoTrapColors.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    final partnerName = state.partner?.name ?? 'Partner';

    return Scaffold(
      backgroundColor: DuoTrapColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            TopBunkerHud(
              state: state,
              strings: s,
              onToggleLanguage: onToggleLanguage,
              onCancelOrLeave: () => _confirmCancelOrLeave(context, s),
            ),

            if (state.privateNotice != null)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: state.privateNotice!.contains('EXPOSED') ||
                          state.privateNotice!.contains('WRONGFULLY')
                      ? DuoTrapColors.primarySoft
                      : DuoTrapColors.inputFill,
                  border: Border(
                    bottom: BorderSide(
                      color: state.privateNotice!.contains('EXPOSED') ||
                              state.privateNotice!.contains('WRONGFULLY')
                          ? DuoTrapColors.primary
                          : DuoTrapColors.border,
                      width: 1,
                    ),
                  ),
                ),
                child: Text(
                  s.translateNotice(state.privateNotice!),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: state.privateNotice!.contains('EXPOSED') ||
                            state.privateNotice!.contains('WRONGFULLY')
                        ? DuoTrapColors.primary
                        : DuoTrapColors.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

            if (state.phase != GamePhase.betrayal &&
                (state.wiretapAvailable || state.wiretapLeak != null))
              _WiretapBanner(
                session: session,
                state: state,
                strings: s,
              ),

            Expanded(
              child: switch (state.phase) {
                GamePhase.secretDeal =>
                  _SecretDealBriefingView(state: state, strings: s),
                GamePhase.action => _ActionPhaseView(
                    session: session,
                    state: state,
                    strings: s,
                  ),
                GamePhase.roundSummary =>
                  _RoundSummaryView(state: state, strings: s),
                GamePhase.trial => _TrialVoteView(
                    session: session,
                    state: state,
                    strings: s,
                  ),
                GamePhase.trialResult =>
                  _TrialResultView(state: state, strings: s),
                GamePhase.betrayal => _BetrayalPhaseView(
                    session: session,
                    state: state,
                    strings: s,
                  ),
                _ => const SizedBox.shrink(),
              },
            ),

            // Host-only manual continue control (no countdown timers anywhere)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: const BoxDecoration(
                color: DuoTrapColors.canvas,
                border: Border(
                  top: BorderSide(color: DuoTrapColors.border, width: 1),
                ),
              ),
              child: isHostController
                  ? PlayfulButton(
                      key: const Key('host_continue_button'),
                      label: s.hostContinue,
                      height: 46,
                      onPressed: session.hostContinuePhase,
                    )
                  : Text(
                      s.waitingHostContinue,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),

            PartnerChatDrawer(
              myPlayerId: state.myPlayerId,
              partnerName: partnerName,
              messages: state.partnerMessages,
              chatLocked:
                  state.chatLocked || state.phase == GamePhase.betrayal,
              strings: s,
              onSendMessage: session.sendPartnerChat,
            ),
          ],
        ),
      ),
    );
  }
}

class _SecretDealBriefingView extends StatelessWidget {
  const _SecretDealBriefingView({required this.state, required this.strings});

  final ClientGameState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final deal = state.secretDeal;
    final partnerName = state.partner?.name ?? 'Partner';
    final hasDeal = deal != null && deal.roundIssued == state.round;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      children: [
        BunkerReactorMeter(
          battery: state.battery,
          label: s.hpLabel,
          compact: true,
        ),
        const SizedBox(height: 16),
        if (hasDeal) ...[
          SoftGameCard(
            color: DuoTrapColors.primarySoft,
            borderColor: DuoTrapColors.primary,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.secretDealTitle.toUpperCase(),
                  style: const TextStyle(
                    color: DuoTrapColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  s.secretDealText(deal),
                  style: const TextStyle(
                    color: DuoTrapColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 10),
                Text(
                  s.secretDealSharedNote(partnerName),
                  style: const TextStyle(
                    color: DuoTrapColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 36),
          Text(
            s.roundBriefingTitle(state.round),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DuoTrapColors.ink,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            s.waitingHostContinue,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DuoTrapColors.muted,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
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
    final choice = state.myActionChoice;
    final partnerName = state.partner?.name ?? 'Partner';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
      children: [
        BunkerReactorMeter(
          battery: state.battery,
          label: s.hpLabel,
          compact: true,
        ),
        const SizedBox(height: 14),
        if (hasActiveDeal) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DuoTrapColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: DuoTrapColors.primary, width: 1.25),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.secretDealTitle.toUpperCase(),
                  style: const TextStyle(
                    color: DuoTrapColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.secretDealText(deal),
                  style: const TextStyle(
                    color: DuoTrapColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: state.partnerLocked
                    ? DuoTrapColors.ink
                    : DuoTrapColors.border,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              state.partnerLocked
                  ? s.partnerReady(partnerName)
                  : s.partnerPicking(partnerName),
              style: TextStyle(
                color: state.partnerLocked
                    ? DuoTrapColors.ink
                    : DuoTrapColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          s.actionInstruction(partnerName),
          style: const TextStyle(
            color: DuoTrapColors.muted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),

        _ActionChoiceCard(
          key: const Key('action_help_button'),
          title: s.helpTitle,
          rewardText: s.helpReward(
              GameConstants.helpBatteryDelta, GameConstants.helpPointsPerPlayer),
          icon: Icons.favorite_border_rounded,
          accent: DuoTrapColors.ink,
          softAccent: DuoTrapColors.inputFill,
          selected: choice == ActionChoice.help,
          onTap: () {
            HapticFeedback.selectionClick();
            session.submitAction(ActionChoice.help);
          },
        ),
        const SizedBox(height: 12),
        _ActionChoiceCard(
          key: const Key('action_steal_button'),
          title: s.stealTitle,
          rewardText: s.stealReward(GameConstants.stealBatteryDelta,
              GameConstants.stealPointsPerPlayer),
          icon: Icons.bolt_rounded,
          accent: DuoTrapColors.primary,
          softAccent: DuoTrapColors.primarySoft,
          selected: choice == ActionChoice.steal,
          onTap: () {
            HapticFeedback.selectionClick();
            session.submitAction(ActionChoice.steal);
          },
        ),

        if (choice != null) ...[
          const SizedBox(height: 14),
          Text(
            s.lockedConfirmation(
              choice == ActionChoice.help ? s.helpTitle : s.stealTitle,
              partnerName,
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DuoTrapColors.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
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
    required this.icon,
    required this.accent,
    required this.softAccent,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String rewardText;
  final IconData icon;
  final Color accent;
  final Color softAccent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: selected ? softAccent : DuoTrapColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : DuoTrapColors.border,
            width: selected ? 2.2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: selected ? accent : DuoTrapColors.border,
              offset: Offset(0, selected ? 2 : 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: accent, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    rewardText,
                    style: TextStyle(
                      color: accent == DuoTrapColors.primary
                          ? DuoTrapColors.primary
                          : DuoTrapColors.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? accent : Colors.transparent,
                border: Border.all(
                  color: selected ? accent : DuoTrapColors.border,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded,
                      size: 14, color: Colors.white)
                  : null,
            ),
          ],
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        BunkerReactorMeter(
          battery: state.battery,
          label: s.hpLabel,
          compact: true,
        ),
        const SizedBox(height: 16),
        Text(
          s.roundResultsTitle(result.round),
          style: const TextStyle(
            color: DuoTrapColors.ink,
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 18),
        const Divider(),
        Row(
          children: [
            _SummaryStatCell(
              label: s.helpedLabel,
              value: '${result.helpedCount}',
              accent: DuoTrapColors.ink,
            ),
            Container(width: 1, height: 42, color: DuoTrapColors.border),
            _SummaryStatCell(
              label: s.stoleLabel,
              value: '${result.stoleCount}',
              accent: DuoTrapColors.primary,
            ),
            Container(width: 1, height: 42, color: DuoTrapColors.border),
            _SummaryStatCell(
              label: s.missedLabel,
              value: '${result.failedSyncCount}',
              accent: DuoTrapColors.muted,
            ),
          ],
        ),
        const Divider(),
        const SizedBox(height: 18),
        if (result.failedSyncCount > 0) ...[
          Text(
            s.failedSyncBanner(result.failedSyncCount),
            style: const TextStyle(
              color: DuoTrapColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (result.bunkerShutDown) ...[
          Text(
            s.hpZeroAlert,
            style: const TextStyle(
              color: DuoTrapColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          s.hpUpdateLine(
            GameConstants.baselineRoundDrain,
            result.previousBattery,
            result.newBattery,
          ),
          style: const TextStyle(
            color: DuoTrapColors.ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _SummaryStatCell extends StatelessWidget {
  const _SummaryStatCell({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: accent,
                fontSize: 34,
                fontWeight: FontWeight.w900,
                height: 1.0,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: DuoTrapColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        BunkerReactorMeter(
          battery: state.battery,
          label: s.hpLabel,
          compact: true,
        ),
        const SizedBox(height: 14),
        Text(
          s.trialTitle,
          style: const TextStyle(
            color: DuoTrapColors.ink,
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          s.trialSub,
          style: const TextStyle(
            color: DuoTrapColors.muted,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        const Divider(),
        ...List.generate(state.teams.length, (i) {
          final team = state.teams[i];
          final selected = state.myVoteTeamId == team.teamId;
          final members = team.playerIds
              .map((pid) => state.players
                  .firstWhere(
                    (p) => p.playerId == pid,
                    orElse: () => PlayerInfo(
                      playerId: pid,
                      name: pid,
                      avatar: 'initial',
                      pairCode: '--',
                      teamId: null,
                      connected: true,
                      isHost: false,
                      hasSubmitted: false,
                    ),
                  )
                  .name)
              .join(' & ');

          return Column(
            children: [
              InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  session.submitVote(team.teamId);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                  color: selected
                      ? DuoTrapColors.primarySoft
                      : Colors.transparent,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          members,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: DuoTrapColors.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected
                              ? DuoTrapColors.primary
                              : Colors.transparent,
                          border: Border.all(
                            color: selected
                                ? DuoTrapColors.primary
                                : DuoTrapColors.border,
                            width: 1.5,
                          ),
                        ),
                        child: selected
                            ? const Icon(Icons.check_rounded,
                                size: 14, color: Colors.white)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
            ],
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

    final isImposterCaught = res.wasImposter == true;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        BunkerReactorMeter(
          battery: state.battery,
          label: s.hpLabel,
          compact: true,
        ),
        const SizedBox(height: 14),
        SoftGameCard(
          color: isImposterCaught
              ? DuoTrapColors.inputFill
              : DuoTrapColors.primarySoft,
          borderColor:
              isImposterCaught ? DuoTrapColors.ink : DuoTrapColors.primary,
          padding: const EdgeInsets.all(18),
          child: Text(
            s.trialHeadline(res),
            style: const TextStyle(
              color: DuoTrapColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Divider(),
        ...state.teams.map((team) {
          final count = res.voteCounts[team.teamId] ?? 0;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    TeamEmblemChip(team: team, strings: s, compact: true),
                    const Spacer(),
                    Text(
                      s.votesCount(count),
                      style: const TextStyle(
                        color: DuoTrapColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
            ],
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        BunkerReactorMeter(
          battery: state.battery,
          label: s.hpLabel,
          compact: true,
        ),
        const SizedBox(height: 14),
        Text(
          s.finalChoiceTitle,
          style: const TextStyle(
            color: DuoTrapColors.ink,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          s.finalChoiceSub(partnerName),
          style: const TextStyle(
            color: DuoTrapColors.muted,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 22),

        _ActionChoiceCard(
          key: const Key('betrayal_loyal_button'),
          title: s.stayLoyalTitle,
          rewardText: s.stayLoyalReward,
          icon: Icons.handshake_outlined,
          accent: DuoTrapColors.ink,
          softAccent: DuoTrapColors.inputFill,
          selected: choice == BetrayalChoice.loyal,
          onTap: () {
            HapticFeedback.selectionClick();
            session.submitBetrayal(BetrayalChoice.loyal);
          },
        ),
        const SizedBox(height: 12),
        _ActionChoiceCard(
          key: const Key('betrayal_betray_button'),
          title: s.betrayTitle,
          rewardText: s.betrayReward(partnerName),
          icon: Icons.cut_rounded,
          accent: DuoTrapColors.primary,
          softAccent: DuoTrapColors.primarySoft,
          selected: choice == BetrayalChoice.betray,
          onTap: () {
            HapticFeedback.selectionClick();
            session.submitBetrayal(BetrayalChoice.betray);
          },
        ),
      ],
    );
  }
}

class _WiretapBanner extends StatefulWidget {
  const _WiretapBanner({
    required this.session,
    required this.state,
    required this.strings,
  });

  final DuoTrapSessionController session;
  final ClientGameState state;
  final AppStrings strings;

  @override
  State<_WiretapBanner> createState() => _WiretapBannerState();
}

class _WiretapBannerState extends State<_WiretapBanner> {
  bool _hidden = false;

  Future<void> _openTargetPicker() async {
    final s = widget.strings;
    final state = widget.state;
    final rivals =
        state.teams.where((t) => t.teamId != state.myTeamId).toList();
    if (rivals.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: DuoTrapColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.wiretapSheetTitle,
                  style: const TextStyle(
                    color: DuoTrapColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.wiretapSheetSub,
                  style: const TextStyle(
                    color: DuoTrapColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(),
                ...List.generate(rivals.length, (i) {
                  final team = rivals[i];
                  return Column(
                    children: [
                      InkWell(
                        key: Key('wiretap_target_${team.teamId}'),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          widget.session.useWiretap(team.teamId);
                          Navigator.of(ctx).pop();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  s.teamPresetName(team.colorId, team.name),
                                  style: const TextStyle(
                                    color: DuoTrapColors.ink,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: DuoTrapColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i < rivals.length - 1) const Divider(),
                    ],
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final leak = widget.state.wiretapLeak;

    if (leak == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: const BoxDecoration(
          color: DuoTrapColors.primarySoft,
          border: Border(
            bottom: BorderSide(color: DuoTrapColors.primary, width: 1.25),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.hearing_rounded,
              size: 18,
              color: DuoTrapColors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                s.wiretapBadge,
                style: const TextStyle(
                  color: DuoTrapColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            GestureDetector(
              key: const Key('wiretap_open_button'),
              onTap: () {
                HapticFeedback.selectionClick();
                _openTargetPicker();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: DuoTrapColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  s.wiretapButton,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      key: const Key('wiretap_leak_card'),
      onTap: () => setState(() => _hidden = !_hidden),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
        decoration: const BoxDecoration(
          color: DuoTrapColors.card,
          border: Border(
            bottom: BorderSide(color: DuoTrapColors.ink, width: 1.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  s.wiretapLeakTitle.toUpperCase(),
                  style: const TextStyle(
                    color: DuoTrapColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 16,
                  color: DuoTrapColors.muted,
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (_hidden)
              Text(
                s.wiretapHiddenLabel,
                style: const TextStyle(
                  color: DuoTrapColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              )
            else if (leak.factType == 'CHAT' && leak.chatText != null) ...[
              Text(
                s.wiretapChatCaption(leak.targetTeamName),
                style: const TextStyle(
                  color: DuoTrapColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: DuoTrapColors.ink,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${leak.chatSender ?? "Partner"}: ${leak.chatText}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ] else
              Text(
                s.wiretapMovedText(leak.targetTeamName, leak.leakedMove),
                style: const TextStyle(
                  color: DuoTrapColors.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
