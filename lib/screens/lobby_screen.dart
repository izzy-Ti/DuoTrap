import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import '../network/duotrap_client.dart';
import '../theme/duotrap_theme.dart';
import '../widgets/bunker_art.dart';
import '../widgets/duotrap_widgets.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({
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
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final TextEditingController _pairCodeController = TextEditingController();

  @override
  void dispose() {
    _pairCodeController.dispose();
    super.dispose();
  }

  void _pairByCode() {
    final code = _pairCodeController.text.trim();
    if (code.length < 2) return;
    HapticFeedback.selectionClick();
    widget.session.requestPairByCode(code);
    _pairCodeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.language);
    final state = widget.state;
    final me = state.me;
    final myTeam = state.myTeam;
    final unpairedPlayers =
        state.players.where((p) => p.teamId == null).toList();
    final canStart = widget.session.isHostMode &&
        state.teams.length >= GameConstants.minTeamsToStart;

    return Scaffold(
      backgroundColor: DuoTrapColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              decoration: const BoxDecoration(
                color: DuoTrapColors.card,
                border: Border(
                  bottom: BorderSide(color: DuoTrapColors.border, width: 1.25),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    s.lobbyTitle,
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: DuoTrapColors.inputFill,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      s.playersCount(state.players.length),
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const Spacer(),
                  LanguageTogglePill(
                    language: widget.language,
                    onToggle: widget.onToggleLanguage,
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: s.leaveGame,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => widget.session.leaveSession(),
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 20,
                      color: DuoTrapColors.ink,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                children: [
                  if (widget.session.isHostMode) ...[
                    _HostQrCard(session: widget.session, strings: s),
                    const SizedBox(height: 16),
                  ],

                  if (state.incomingPairRequests.isNotEmpty) ...[
                    ...state.incomingPairRequests.map((requesterId) {
                      final requester = state.players.firstWhere(
                        (p) => p.playerId == requesterId,
                        orElse: () => PlayerInfo(
                          playerId: requesterId,
                          name: 'Player',
                          avatar: 'initial',
                          pairCode: '--',
                          teamId: null,
                          connected: true,
                          isHost: false,
                          hasSubmitted: false,
                        ),
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SoftGameCard(
                          color: DuoTrapColors.primarySoft,
                          borderColor: DuoTrapColors.primary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              PlayerAvatarBadge(name: requester.name),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  s.teamInvite(requester.name),
                                  style: const TextStyle(
                                    color: DuoTrapColors.ink,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => widget.session.respondToPair(
                                  requesterPlayerId: requesterId,
                                  accept: false,
                                ),
                                child: Text(
                                  s.cancel,
                                  style: const TextStyle(
                                      color: DuoTrapColors.muted),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => widget.session.respondToPair(
                                  requesterPlayerId: requesterId,
                                  accept: true,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: DuoTrapColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    s.accept,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],

                  if (me != null)
                    _MyProfileCard(
                      me: me,
                      myTeam: myTeam,
                      strings: s,
                      onUnpair: myTeam == null
                          ? null
                          : () => widget.session.unpair(),
                    ),

                  if (myTeam == null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('lobby_pair_code_field'),
                            controller: _pairCodeController,
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            style: const TextStyle(
                              color: DuoTrapColors.ink,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              letterSpacing: 4,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: s.pairCodeHintLabel,
                              isDense: true,
                            ),
                            onSubmitted: (_) => _pairByCode(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        PlayfulButton(
                          label: s.pairButton,
                          height: 46,
                          onPressed: _pairByCode,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.lobbyStepUnpaired,
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 14),

                  Text(
                    s.pairedTeamsTitle(
                        state.teams.length, GameConstants.minTeamsToStart),
                    style: const TextStyle(
                      color: DuoTrapColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (state.teams.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        s.noTeamsYet,
                        style: const TextStyle(
                          color: DuoTrapColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    )
                  else
                    ...List.generate(state.teams.length, (i) {
                      final team = state.teams[i];
                      final isMyTeam = team.teamId == state.myTeamId;
                      final names = team.playerIds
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
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isMyTeam
                                        ? DuoTrapColors.ink
                                        : DuoTrapColors.inputFill,
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: TextStyle(
                                      color: isMyTeam
                                          ? Colors.white
                                          : DuoTrapColors.ink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    names,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: DuoTrapColors.ink,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (isMyTeam)
                                  Text(
                                    s.youTag.toUpperCase(),
                                    style: const TextStyle(
                                      color: DuoTrapColors.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (i < state.teams.length - 1) const Divider(),
                        ],
                      );
                    }),

                  if (unpairedPlayers.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 14),
                    Text(
                      s.unpairedTitle(unpairedPlayers.length),
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(unpairedPlayers.length, (i) {
                      final player = unpairedPlayers[i];
                      final isMe = player.playerId == state.myPlayerId;
                      final sent = state.outgoingPairRequests
                          .contains(player.playerId);
                      final canTap = !isMe && myTeam == null && !sent;

                      return Column(
                        children: [
                          InkWell(
                            onTap: canTap
                                ? () {
                                    HapticFeedback.selectionClick();
                                    widget.session
                                        .requestPairById(player.playerId);
                                  }
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              child: Row(
                                children: [
                                  PlayerAvatarBadge(
                                    name: player.name,
                                    size: 36,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      player.name,
                                      style: const TextStyle(
                                        color: DuoTrapColors.ink,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (isMe)
                                    Text(
                                      s.youTag,
                                      style: const TextStyle(
                                        color: DuoTrapColors.muted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    )
                                  else if (sent)
                                    Text(
                                      s.invitedTag,
                                      style: const TextStyle(
                                        color: DuoTrapColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    )
                                  else if (myTeam == null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: DuoTrapColors.inputFill,
                                        borderRadius: BorderRadius.circular(7),
                                        border: Border.all(
                                            color: DuoTrapColors.border),
                                      ),
                                      child: Text(
                                        s.pairWithCode(player.pairCode),
                                        style: const TextStyle(
                                          color: DuoTrapColors.ink,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: [
                                            FontFeature.tabularFigures()
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (i < unpairedPlayers.length - 1) const Divider(),
                        ],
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
                border: Border(
                  top: BorderSide(color: DuoTrapColors.border, width: 1.25),
                ),
              ),
              child: widget.session.isHostMode
                  ? PlayfulButton(
                      key: const Key('lobby_start_game_button'),
                      label: canStart
                          ? s.startGame
                          : s.needMoreTeams(state.teams.length,
                              GameConstants.minTeamsToStart),
                      color: DuoTrapColors.primary,
                      onPressed: canStart
                          ? () {
                              final err = widget.session.hostStartMatch();
                              if (err != null && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err)),
                                );
                              }
                            }
                          : null,
                    )
                  : Text(
                      myTeam == null
                          ? s.lobbyStepUnpaired
                          : s.waitingHostStart,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Large, high-contrast QR ticket designed for reliable scanning on low-res phone cameras.
class _HostQrCard extends StatelessWidget {
  const _HostQrCard({required this.session, required this.strings});

  final DuoTrapSessionController session;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final qrData = session.hostQrPayload ?? '';
    final pin = session.roomPin ?? '----';
    final selectedIp = session.selectedHostIp;
    final candidates = session.ipCandidates;

    return SoftGameCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DuoTrapColors.ink, width: 1.5),
            ),
            child: QrImageView(
              data: qrData,
              version: QrVersions.auto,
              errorCorrectionLevel: QrErrorCorrectLevel.L,
              size: 220,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: Colors.black,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${strings.roomPin}: ',
                style: const TextStyle(
                  color: DuoTrapColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                pin,
                style: const TextStyle(
                  color: DuoTrapColors.primary,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                selectedIp ?? strings.detectingIp,
                style: const TextStyle(
                  color: DuoTrapColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (candidates.length > 1) ...[
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 4,
              children: candidates.map((c) {
                final active = c.address == selectedIp;
                return GestureDetector(
                  onTap: () => session.selectHostIp(c.address),
                  child: Text(
                    c.address,
                    style: TextStyle(
                      color:
                          active ? DuoTrapColors.primary : DuoTrapColors.muted,
                      fontSize: 11,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      decoration: active
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _MyProfileCard extends StatelessWidget {
  const _MyProfileCard({
    required this.me,
    required this.myTeam,
    required this.strings,
    required this.onUnpair,
  });

  final PlayerInfo me;
  final TeamInfo? myTeam;
  final AppStrings strings;
  final VoidCallback? onUnpair;

  @override
  Widget build(BuildContext context) {
    return SoftGameCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          PlayerAvatarBadge(name: me.name, size: 40, inverted: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  me.name,
                  style: const TextStyle(
                    color: DuoTrapColors.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  strings.codeTag(me.pairCode),
                  style: const TextStyle(
                    color: DuoTrapColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          if (myTeam != null) ...[
            TeamEmblemChip(
              team: myTeam!,
              strings: strings,
              compact: true,
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: strings.cancel,
              visualDensity: VisualDensity.compact,
              onPressed: onUnpair,
              icon: const Icon(
                Icons.link_off_rounded,
                size: 18,
                color: DuoTrapColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
