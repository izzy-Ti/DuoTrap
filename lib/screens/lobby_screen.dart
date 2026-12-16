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
                'Customize Team',
                style: TextStyle(
                  color: DuoTrapColors.grenadinePink,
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
                        color: DuoTrapColors.grenadinePink,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(labelText: 'Team Name'),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Theme Shade',
                      style: TextStyle(
                        color: DuoTrapColors.mutedText,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: DuoTrapCatalog.teamStyles.map((style) {
                        final selected = style.id == colorId;
                        return GestureDetector(
                          onTap: () => setDialogState(() => colorId = style.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: style.fillColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? DuoTrapColors.grenadinePink
                                    : style.borderColor,
                                width: selected ? 2.5 : 1.2,
                              ),
                            ),
                            child: Text(
                              style.defaultName.replaceFirst('Team ', ''),
                              style: TextStyle(
                                color: style.foregroundColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Team Emblem',
                      style: TextStyle(
                        color: DuoTrapColors.mutedText,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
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
                                  ? DuoTrapColors.grenadinePink
                                  : DuoTrapColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: DuoTrapColors.grenadinePink.withValues(
                                  alpha: selected ? 1 : 0.35,
                                ),
                              ),
                            ),
                            child: Icon(
                              item.icon,
                              size: 18,
                              color: selected
                                  ? DuoTrapColors.deepIndigo
                                  : DuoTrapColors.grenadinePink,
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
                  child: const Text('Cancel'),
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
                  child: const Text('Save'),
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
        title: const Text('DuoTrap Lobby'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Leave Room',
          onPressed: () => widget.session.leaveSession(),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: DuoTrapColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: DuoTrapColors.borderStrong),
                ),
                child: Text(
                  '${state.players.length} Players',
                  style: const TextStyle(
                    color: DuoTrapColors.grenadinePink,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.session.isHostMode &&
                widget.session.hostQrPayload != null)
              _HostQrCard(session: widget.session),
            if (me != null) ...[
              const SizedBox(height: 12),
              _MyCard(
                me: me,
                myTeam: myTeam,
                onEditTeam: myTeam != null ? () => _openTeamEditor(myTeam) : null,
                onUnpair: myTeam != null ? widget.session.unpair : null,
              ),
            ],
            if (state.incomingPairRequests.isNotEmpty) ...[
              const SizedBox(height: 14),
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
                    color: DuoTrapColors.grenadinePink,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      PlayerAvatarBadge(
                        avatarId: requester.avatar,
                        inverted: false,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${requester.name} wants to be your partner!',
                          style: const TextStyle(
                            color: DuoTrapColors.deepIndigo,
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
                          foregroundColor: DuoTrapColors.deepIndigo,
                        ),
                        child: const Text('Decline'),
                      ),
                      ElevatedButton(
                        onPressed: () => widget.session.respondToPair(
                          requesterPlayerId: reqId,
                          accept: true,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DuoTrapColors.deepIndigo,
                          foregroundColor: DuoTrapColors.grenadinePink,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        child: const Text('Accept'),
                      ),
                    ],
                  ),
                );
              }),
            ],
            if (myTeam == null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: DuoTrapColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: DuoTrapColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('lobby_pair_code_field'),
                        controller: _pairCodeController,
                        keyboardType: TextInputType.number,
                        maxLength: 2,
                        style: const TextStyle(
                          color: DuoTrapColors.grenadinePink,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                        ),
                        decoration: const InputDecoration(
                          labelText: '2-Digit Pair Code',
                          hintText: '42',
                          counterText: '',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _sendPairByCode,
                      child: const Text('Pair'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  'PAIRED TEAMS (${state.teams.length}/${GameConstants.minTeamsToStart}+)',
                  style: const TextStyle(
                    color: DuoTrapColors.grenadinePink,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 0.7,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (state.teams.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: DuoTrapColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: DuoTrapColors.borderSubtle),
                ),
                child: Text(
                  'No Teams of 2 locked yet. Tap a player below or enter their 2-digit code.',
                  style: TextStyle(color: DuoTrapColors.mutedText),
                ),
              )
            else
              ...state.teams.map((team) {
                final members = team.playerIds
                    .map(
                      (pid) => state.players.firstWhere(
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
                      ),
                    )
                    .toList();
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: team.teamId == state.myTeamId
                          ? DuoTrapColors.grenadinePink
                          : DuoTrapColors.borderSubtle,
                      width: team.teamId == state.myTeamId ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TeamEmblemChip(team: team),
                      const SizedBox(height: 10),
                      Row(
                        children: members
                            .map(
                              (member) => Expanded(
                                child: Row(
                                  children: [
                                    PlayerAvatarBadge(
                                      avatarId: member.avatar,
                                      size: 32,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        member.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: DuoTrapColors.grenadinePink,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 14),
            Text(
              'UNPAIRED PLAYERS (${unpairedPlayers.length})',
              style: const TextStyle(
                color: DuoTrapColors.grenadinePink,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: unpairedPlayers.map((player) {
                final isMe = player.playerId == state.myPlayerId;
                final sent = state.outgoingPairRequests.contains(
                  player.playerId,
                );
                final canTap = !isMe && myTeam == null && !sent;
                return GestureDetector(
                  onTap: canTap
                      ? () => widget.session.requestPairById(player.playerId)
                      : null,
                  child: Container(
                    width: 162,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: DuoTrapColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: sent
                            ? DuoTrapColors.grenadinePink
                            : DuoTrapColors.borderSubtle,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            PlayerAvatarBadge(
                              avatarId: player.avatar,
                              size: 36,
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: DuoTrapColors.deepIndigo,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: DuoTrapColors.borderSubtle,
                                ),
                              ),
                              child: Text(
                                '#${player.pairCode}',
                                style: const TextStyle(
                                  color: DuoTrapColors.grenadinePink,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isMe ? '${player.name} (You)' : player.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: DuoTrapColors.grenadinePink,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isMe
                              ? 'Share code #${player.pairCode}'
                              : (sent
                                    ? 'Request sent...'
                                    : (myTeam == null
                                          ? 'Tap to pair'
                                          : 'Waiting for partner')),
                          style: TextStyle(
                            color: DuoTrapColors.mutedText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            if (widget.session.isHostMode)
              Column(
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
                    child: const Text('Start Game'),
                  ),
                  if (!canStart) ...[
                    const SizedBox(height: 8),
                    Text(
                      state.teams.length < GameConstants.minTeamsToStart
                          ? 'Need at least ${GameConstants.minTeamsToStart} paired teams (${GameConstants.minTeamsToStart * 2} players) to start.'
                          : 'Waiting for all unpaired players to form a Team of 2.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: DuoTrapColors.mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              )
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: DuoTrapColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: DuoTrapColors.borderSubtle),
                ),
                child: Text(
                  'Waiting for the Host to start the match...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: DuoTrapColors.mutedText,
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

class _HostQrCard extends StatelessWidget {
  const _HostQrCard({required this.session});

  final DuoTrapSessionController session;

  @override
  Widget build(BuildContext context) {
    final qrData = session.hostQrPayload ?? '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DuoTrapColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DuoTrapColors.grenadinePink, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: DuoTrapColors.grenadinePink,
              borderRadius: BorderRadius.circular(14),
            ),
            child: QrImageView(
              data: qrData,
              size: 112,
              backgroundColor: DuoTrapColors.grenadinePink,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: DuoTrapColors.deepIndigo,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: DuoTrapColors.deepIndigo,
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
                    color: DuoTrapColors.grenadinePink,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                    letterSpacing: 1.0,
                  ),
                ),
                Text(
                  session.roomPin ?? '----',
                  style: const TextStyle(
                    color: DuoTrapColors.grenadinePink,
                    fontWeight: FontWeight.w900,
                    fontSize: 32,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Hotspot IP: ${session.selectedHostIp ?? "detecting..."}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: DuoTrapColors.mutedText,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.refresh_rounded,
                        size: 16,
                        color: DuoTrapColors.grenadinePink,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Refresh Hotspot IP',
                      onPressed: session.refreshHostIps,
                    ),
                  ],
                ),
                if (session.ipCandidates.length > 1) ...[
                  const SizedBox(height: 6),
                  DropdownButton<String>(
                    value: session.selectedHostIp,
                    isExpanded: true,
                    isDense: true,
                    dropdownColor: DuoTrapColors.surfaceElevated,
                    style: const TextStyle(
                      color: DuoTrapColors.grenadinePink,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MyCard extends StatelessWidget {
  const _MyCard({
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DuoTrapColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DuoTrapColors.borderStrong),
      ),
      child: Row(
        children: [
          PlayerAvatarBadge(avatarId: me.avatar, size: 44, inverted: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${me.name}  •  Code #${me.pairCode}',
                  style: const TextStyle(
                    color: DuoTrapColors.grenadinePink,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                if (myTeam != null)
                  TeamEmblemChip(team: myTeam!, compact: true)
                else
                  Text(
                    'Not paired yet',
                    style: TextStyle(
                      color: DuoTrapColors.mutedText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          if (onEditTeam != null)
            IconButton(
              icon: const Icon(
                Icons.edit_outlined,
                color: DuoTrapColors.grenadinePink,
              ),
              tooltip: 'Customize Team',
              onPressed: onEditTeam,
            ),
          if (onUnpair != null)
            IconButton(
              icon: const Icon(
                Icons.link_off_rounded,
                color: DuoTrapColors.grenadinePink,
              ),
              tooltip: 'Unpair',
              onPressed: onUnpair,
            ),
        ],
      ),
    );
  }
}
