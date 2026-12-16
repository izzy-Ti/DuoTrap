import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/duotrap_widgets.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({
    super.key,
    required this.session,
    required this.state,
  });

  final DuoTrapSessionController session;
  final ClientGameState state;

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

  void _sendPairByCode() {
    final code = _pairCodeController.text.trim();
    if (code.length < 2) return;
    widget.session.requestPairByCode(code);
    _pairCodeController.clear();
  }

  Future<void> _openTeamEditor(TeamInfo team) async {
    final nameController = TextEditingController(text: team.name);
    var colorId = team.colorId;
    var iconId = team.iconId;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'TEAM SETUP',
                style: TextStyle(
                  color: DuoTrapColors.volt,
                  fontWeight: FontWeight.w900,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      maxLength: 24,
                      style: const TextStyle(
                        color: DuoTrapColors.volt,
                        fontWeight: FontWeight.w900,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'TEAM NAME',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: DuoTrapCatalog.teamStyles.map((style) {
                        final selected = style.id == colorId;
                        return GestureDetector(
                          onTap: () => setDialogState(() => colorId = style.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: style.fillColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? DuoTrapColors.volt
                                    : style.borderColor,
                                width: selected ? 3 : 1.5,
                              ),
                            ),
                            child: Text(
                              style.defaultName
                                  .replaceFirst('Team ', '')
                                  .toUpperCase(),
                              style: TextStyle(
                                color: style.foregroundColor,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: DuoTrapCatalog.teamIcons.map((item) {
                        final selected = item.id == iconId;
                        return GestureDetector(
                          onTap: () => setDialogState(() => iconId = item.id),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? DuoTrapColors.volt
                                  : DuoTrapColors.black,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: DuoTrapColors.volt,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              item.icon,
                              size: 20,
                              color: selected
                                  ? DuoTrapColors.black
                                  : DuoTrapColors.volt,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('CANCEL'),
                ),
                ElevatedButton(
                  onPressed: () {
                    widget.session.updateTeamIdentity(
                      name: nameController.text,
                      colorId: colorId,
                      iconId: iconId,
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 44),
                  ),
                  child: const Text('SAVE'),
                ),
              ],
            );
          },
        );
      },
    );
    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final me = state.me;
    final myTeam = state.myTeam;
    final unpairedPlayers =
        state.players.where((p) => p.teamId == null).toList();
    final canStart =
        state.teams.length >= GameConstants.minTeamsToStart &&
        unpairedPlayers.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text('LOBBY (${state.players.length})'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Leave Room',
          onPressed: () => widget.session.leaveSession(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  if (widget.session.isHostMode &&
                      widget.session.hostQrPayload != null)
                    _HostQrBanner(session: widget.session),
                  if (me != null) ...[
                    const SizedBox(height: 12),
                    _MyStrip(
                      me: me,
                      myTeam: myTeam,
                      onEditTeam:
                          myTeam != null ? () => _openTeamEditor(myTeam) : null,
                      onUnpair: myTeam != null ? widget.session.unpair : null,
                    ),
                  ],
                  if (state.incomingPairRequests.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ...state.incomingPairRequests.map((reqId) {
                      final requester = state.players.firstWhere(
                        (p) => p.playerId == reqId,
                        orElse: () => PlayerInfo(
                          playerId: reqId,
                          name: 'Player',
                          avatar: 'fox',
                          pairCode: '--',
                          teamId: null,
                          connected: true,
                          isHost: false,
                          hasSubmitted: false,
                        ),
                      );
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: DuoTrapColors.volt,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${requester.name.toUpperCase()} INVITED YOU',
                                style: const TextStyle(
                                  color: DuoTrapColors.black,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => widget.session.respondToPair(
                                requesterPlayerId: reqId,
                                accept: false,
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: DuoTrapColors.black,
                              ),
                              child: const Text('NO'),
                            ),
                            ElevatedButton(
                              onPressed: () => widget.session.respondToPair(
                                requesterPlayerId: reqId,
                                accept: true,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: DuoTrapColors.black,
                                foregroundColor: DuoTrapColors.volt,
                                minimumSize: const Size(76, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text('YES'),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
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
                              color: DuoTrapColors.volt,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                              fontSize: 18,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'ENTER 2-DIGIT CODE',
                              hintText: '42',
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: _sendPairByCode,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(92, 56),
                          ),
                          child: const Text('PAIR'),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    'PAIRED TEAMS (${state.teams.length}/${GameConstants.minTeamsToStart}+)',
                    style: const TextStyle(
                      color: DuoTrapColors.volt,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (state.teams.isEmpty)
                    Text(
                      'No pairs locked yet.',
                      style: TextStyle(
                        color: DuoTrapColors.voltMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else
                    ...state.teams.map((team) {
                      final isMyTeam = team.teamId == state.myTeamId;
                      final names = team.playerIds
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
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isMyTeam
                              ? DuoTrapColors.voltSoft
                              : DuoTrapColors.black,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: DuoTrapColors.volt,
                            width: isMyTeam ? 2.5 : 1.4,
                          ),
                        ),
                        child: Row(
                          children: [
                            TeamEmblemChip(team: team, compact: true),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                names,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: DuoTrapColors.volt,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  if (unpairedPlayers.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      'UNPAIRED (${unpairedPlayers.length})',
                      style: const TextStyle(
                        color: DuoTrapColors.volt,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...unpairedPlayers.map((player) {
                      final isMe = player.playerId == state.myPlayerId;
                      final sent = state.outgoingPairRequests.contains(
                        player.playerId,
                      );
                      final canTap = !isMe && myTeam == null && !sent;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: canTap
                              ? () => widget.session.requestPairById(
                                  player.playerId,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: DuoTrapColors.black,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: sent
                                    ? DuoTrapColors.volt
                                    : DuoTrapColors.voltBorder,
                                width: 1.8,
                              ),
                            ),
                            child: Row(
                              children: [
                                PlayerAvatarBadge(
                                  avatarId: player.avatar,
                                  size: 36,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    isMe
                                        ? '${player.name} (YOU)'
                                        : player.name,
                                    style: const TextStyle(
                                      color: DuoTrapColors.volt,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Text(
                                  isMe
                                      ? '#${player.pairCode}'
                                      : (sent
                                            ? 'SENT'
                                            : (myTeam == null
                                                  ? 'TAP • #${player.pairCode}'
                                                  : '#${player.pairCode}')),
                                  style: TextStyle(
                                    color: canTap
                                        ? DuoTrapColors.volt
                                        : DuoTrapColors.voltMuted,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: DuoTrapColors.black,
                border: Border(
                  top: BorderSide(color: DuoTrapColors.volt, width: 2),
                ),
              ),
              child: widget.session.isHostMode
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton(
                          key: const Key('lobby_start_game_button'),
                          onPressed: canStart
                              ? () {
                                  final err = widget.session.hostStartMatch();
                                  if (err != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(err)),
                                    );
                                  }
                                }
                              : null,
                          child: Text(
                            canStart
                                ? 'START GAME'
                                : 'NEED ${GameConstants.minTeamsToStart}+ TEAMS (${state.teams.length}/${GameConstants.minTeamsToStart})',
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'WAITING FOR HOST TO START...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: DuoTrapColors.volt,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HostQrBanner extends StatelessWidget {
  const _HostQrBanner({required this.session});

  final DuoTrapSessionController session;

  @override
  Widget build(BuildContext context) {
    final qrData = session.hostQrPayload ?? '';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DuoTrapColors.volt,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: DuoTrapColors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: QrImageView(
              data: qrData,
              size: 100,
              backgroundColor: DuoTrapColors.black,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: DuoTrapColors.volt,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: DuoTrapColors.volt,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ROOM PIN',
                  style: TextStyle(
                    color: DuoTrapColors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1.0,
                  ),
                ),
                Text(
                  session.roomPin ?? '----',
                  style: const TextStyle(
                    color: DuoTrapColors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 34,
                    height: 1.05,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        session.selectedHostIp ?? 'Detecting IP...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DuoTrapColors.black,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: DuoTrapColors.black,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: session.refreshHostIps,
                    ),
                  ],
                ),
                if (session.ipCandidates.length > 1)
                  DropdownButton<String>(
                    value: session.selectedHostIp,
                    isExpanded: true,
                    isDense: true,
                    dropdownColor: DuoTrapColors.volt,
                    iconEnabledColor: DuoTrapColors.black,
                    underline: const SizedBox.shrink(),
                    style: const TextStyle(
                      color: DuoTrapColors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                    items: session.ipCandidates
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.address,
                            child: Text(
                              '${c.address} (${c.interfaceName})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) session.selectHostIp(val);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MyStrip extends StatelessWidget {
  const _MyStrip({
    required this.me,
    required this.myTeam,
    this.onEditTeam,
    this.onUnpair,
  });

  final PlayerInfo me;
  final TeamInfo? myTeam;
  final VoidCallback? onEditTeam;
  final VoidCallback? onUnpair;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: DuoTrapColors.black,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DuoTrapColors.volt, width: 2),
      ),
      child: Row(
        children: [
          PlayerAvatarBadge(avatarId: me.avatar, size: 38, inverted: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${me.name.toUpperCase()}  •  #${me.pairCode}',
                  style: const TextStyle(
                    color: DuoTrapColors.volt,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                if (myTeam != null) ...[
                  const SizedBox(height: 4),
                  TeamEmblemChip(team: myTeam!, compact: true),
                ],
              ],
            ),
          ),
          if (onEditTeam != null)
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: DuoTrapColors.volt),
              onPressed: onEditTeam,
            ),
          if (onUnpair != null)
            IconButton(
              icon: const Icon(
                Icons.link_off_rounded,
                color: DuoTrapColors.volt,
              ),
              onPressed: onUnpair,
            ),
        ],
      ),
    );
  }
}
