import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';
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
                'Customize Your Team',
                style: TextStyle(
                  color: DuoTrapColors.ink,
                  fontWeight: FontWeight.w800,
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
                        color: DuoTrapColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Team Name',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Team Color',
                      style: TextStyle(
                        color: DuoTrapColors.muted,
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
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: style.fillColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? style.borderColor
                                    : Colors.transparent,
                                width: 2,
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
                    const Text(
                      'Emblem',
                      style: TextStyle(
                        color: DuoTrapColors.muted,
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
                                  ? DuoTrapColors.primary
                                  : DuoTrapColors.inputFill,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              item.icon,
                              size: 18,
                              color: selected
                                  ? DuoTrapColors.card
                                  : DuoTrapColors.ink,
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
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 44),
                  ),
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
      backgroundColor: DuoTrapColors.canvas,
      body: Column(
        children: [
          CurvedGameHeader(
            padding: const EdgeInsets.fromLTRB(14, 8, 16, 28),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: DuoTrapColors.card),
                  tooltip: 'Leave Room',
                  onPressed: () => widget.session.leaveSession(),
                ),
                const Expanded(
                  child: Text(
                    'Game Lobby',
                    style: TextStyle(
                      color: DuoTrapColors.card,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${state.players.length} Players',
                    style: const TextStyle(
                      color: DuoTrapColors.card,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              children: [
                if (widget.session.isHostMode &&
                    widget.session.hostQrPayload != null)
                  _HostQrCard(session: widget.session),
                if (me != null) ...[
                  const SizedBox(height: 12),
                  _MyProfileCard(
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
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SoftGameCard(
                        color: DuoTrapColors.primarySoft,
                        borderColor: DuoTrapColors.primary.withValues(alpha: 0.3),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            PlayerAvatarBadge(avatarId: requester.avatar),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${requester.name} invited you to team up!',
                                style: const TextStyle(
                                  color: DuoTrapColors.ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => widget.session.respondToPair(
                                requesterPlayerId: reqId,
                                accept: false,
                              ),
                              child: const Text('No'),
                            ),
                            ElevatedButton(
                              onPressed: () => widget.session.respondToPair(
                                requesterPlayerId: reqId,
                                accept: true,
                              ),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(74, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text('Accept'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
                if (myTeam == null) ...[
                  const SizedBox(height: 12),
                  SoftGameCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('lobby_pair_code_field'),
                            controller: _pairCodeController,
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            style: const TextStyle(
                              color: DuoTrapColors.ink,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 4,
                              fontSize: 17,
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
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(86, 54),
                          ),
                          child: const Text('Pair'),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  'Paired Teams (${state.teams.length}/${GameConstants.minTeamsToStart}+)',
                  style: const TextStyle(
                    color: DuoTrapColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                if (state.teams.isEmpty)
                  const SoftGameCard(
                    child: Text(
                      'No teams locked yet — tap a player below or enter their 2-digit pair code.',
                      style: TextStyle(
                        color: DuoTrapColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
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
                        .join(' & ');
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SoftGameCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        borderColor: isMyTeam ? DuoTrapColors.primary : null,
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
                                  color: DuoTrapColors.ink,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                if (unpairedPlayers.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Looking for a Partner (${unpairedPlayers.length})',
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...unpairedPlayers.map((player) {
                    final isMe = player.playerId == state.myPlayerId;
                    final sent = state.outgoingPairRequests.contains(
                      player.playerId,
                    );
                    final canTap = !isMe && myTeam == null && !sent;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SoftGameCard(
                        padding: EdgeInsets.zero,
                        child: InkWell(
                          onTap: canTap
                              ? () => widget.session.requestPairById(
                                  player.playerId,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(24),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                PlayerAvatarBadge(
                                  avatarId: player.avatar,
                                  size: 40,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    isMe
                                        ? '${player.name} (You)'
                                        : player.name,
                                    style: const TextStyle(
                                      color: DuoTrapColors.ink,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: canTap
                                        ? DuoTrapColors.primarySoft
                                        : DuoTrapColors.inputFill,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    isMe
                                        ? '#${player.pairCode}'
                                        : (sent
                                              ? 'Invited'
                                              : (myTeam == null
                                                    ? 'Pair #${player.pairCode}'
                                                    : '#${player.pairCode}')),
                                    style: TextStyle(
                                      color: canTap
                                          ? DuoTrapColors.primary
                                          : DuoTrapColors.muted,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
              color: DuoTrapColors.card,
              boxShadow: [
                BoxShadow(
                  color: DuoTrapColors.shadow,
                  blurRadius: 18,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: widget.session.isHostMode
                  ? PlayfulButton(
                      key: const Key('lobby_start_game_button'),
                      label: canStart
                          ? 'Start Game'
                          : 'Need ${GameConstants.minTeamsToStart}+ Teams (${state.teams.length}/${GameConstants.minTeamsToStart})',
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
                    )
                  : const Text(
                      'Waiting for the Host to start the match...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: DuoTrapColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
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
    return SoftGameCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: DuoTrapColors.inputFill,
              borderRadius: BorderRadius.circular(16),
            ),
            child: QrImageView(
              data: qrData,
              size: 98,
              backgroundColor: DuoTrapColors.inputFill,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: DuoTrapColors.ink,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: DuoTrapColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Room PIN',
                  style: TextStyle(
                    color: DuoTrapColors.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                Text(
                  session.roomPin ?? '----',
                  style: const TextStyle(
                    color: DuoTrapColors.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 32,
                    height: 1.1,
                    letterSpacing: 3,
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
                          color: DuoTrapColors.muted,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: DuoTrapColors.primary,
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
                    dropdownColor: DuoTrapColors.card,
                    underline: const SizedBox.shrink(),
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontSize: 12,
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
            ),
          ),
        ],
      ),
    );
  }
}

class _MyProfileCard extends StatelessWidget {
  const _MyProfileCard({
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
    return SoftGameCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          PlayerAvatarBadge(avatarId: me.avatar, size: 42, inverted: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${me.name}  •  Code #${me.pairCode}',
                  style: const TextStyle(
                    color: DuoTrapColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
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
              icon: const Icon(
                Icons.edit_rounded,
                color: DuoTrapColors.primary,
              ),
              onPressed: onEditTeam,
            ),
          if (onUnpair != null)
            IconButton(
              icon: const Icon(
                Icons.link_off_rounded,
                color: DuoTrapColors.muted,
              ),
              onPressed: onUnpair,
            ),
        ],
      ),
    );
  }
}
