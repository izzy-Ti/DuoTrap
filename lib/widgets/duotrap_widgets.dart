import 'package:flutter/material.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/theme/duotrap_theme.dart';

class PlayerAvatarBadge extends StatelessWidget {
  const PlayerAvatarBadge({
    super.key,
    required this.avatarId,
    this.size = 40,
    this.inverted = false,
  });

  final String avatarId;
  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final option = DuoTrapCatalog.avatarFor(avatarId);
    final bg = inverted ? DuoTrapColors.volt : DuoTrapColors.black;
    final fg = inverted ? DuoTrapColors.black : DuoTrapColors.volt;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: inverted ? DuoTrapColors.black : DuoTrapColors.volt,
          width: 2,
        ),
      ),
      child: Icon(option.icon, color: fg, size: size * 0.54),
    );
  }
}

class TeamEmblemChip extends StatelessWidget {
  const TeamEmblemChip({
    super.key,
    required this.team,
    this.compact = false,
  });

  final TeamInfo team;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = DuoTrapCatalog.styleFor(team.colorId);
    final icon = DuoTrapCatalog.teamIconFor(team.iconId);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: style.fillColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: style.borderColor, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 15 : 17, color: style.foregroundColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              team.name.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: style.foregroundColor,
                fontWeight: FontWeight.w900,
                fontSize: compact ? 11 : 13,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileEditorSheet extends StatefulWidget {
  const ProfileEditorSheet({
    super.key,
    required this.initialName,
    required this.initialAvatar,
    required this.confirmLabel,
    required this.title,
    this.subtitle,
  });

  final String initialName;
  final String initialAvatar;
  final String confirmLabel;
  final String title;
  final String? subtitle;

  @override
  State<ProfileEditorSheet> createState() => _ProfileEditorSheetState();
}

class _ProfileEditorSheetState extends State<ProfileEditorSheet> {
  late final TextEditingController _nameController;
  late String _avatar;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _avatar = widget.initialAvatar;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a nickname.');
      return;
    }
    Navigator.of(context).pop((name: name, avatar: _avatar));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: DuoTrapColors.black,
        border: Border(top: BorderSide(color: DuoTrapColors.volt, width: 2.5)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title.toUpperCase(),
              style: const TextStyle(
                color: DuoTrapColors.volt,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
            if (widget.subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                widget.subtitle!,
                style: TextStyle(
                  color: DuoTrapColors.voltMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              maxLength: 18,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: const TextStyle(
                color: DuoTrapColors.volt,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
              decoration: InputDecoration(
                labelText: 'NICKNAME',
                hintText: 'Alex',
                counterText: '',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 54,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: DuoTrapCatalog.avatars.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final item = DuoTrapCatalog.avatars[index];
                  final selected = item.id == _avatar;
                  return InkWell(
                    onTap: () => setState(() => _avatar = item.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: selected
                            ? DuoTrapColors.volt
                            : DuoTrapColors.black,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: DuoTrapColors.volt, width: 2),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            item.icon,
                            size: 20,
                            color: selected
                                ? DuoTrapColors.black
                                : DuoTrapColors.volt,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.label.toUpperCase(),
                            style: TextStyle(
                              color: selected
                                  ? DuoTrapColors.black
                                  : DuoTrapColors.volt,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: Text(widget.confirmLabel.toUpperCase()),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bold, flat top HUD: Round, Timer, Bunker Battery bar, Wallet, and Role.
class TopBunkerHud extends StatelessWidget {
  const TopBunkerHud({
    super.key,
    required this.state,
    required this.phaseLabel,
  });

  final ClientGameState state;
  final String phaseLabel;

  @override
  Widget build(BuildContext context) {
    final isImposter = state.role == PlayerRole.imposter;
    final batteryFraction = (state.battery / GameConstants.maxBattery).clamp(
      0.0,
      1.0,
    );
    final urgent = state.timer <= 5;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: DuoTrapColors.black,
        border: Border(
          bottom: BorderSide(color: DuoTrapColors.volt, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'R${state.round}/${GameConstants.totalRounds}',
                style: const TextStyle(
                  color: DuoTrapColors.volt,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  phaseLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: DuoTrapColors.voltMuted,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: urgent ? DuoTrapColors.volt : DuoTrapColors.black,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: DuoTrapColors.volt, width: 2),
                ),
                child: Text(
                  '${state.timer}s',
                  style: TextStyle(
                    color: urgent ? DuoTrapColors.black : DuoTrapColors.volt,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'BATTERY',
                style: TextStyle(
                  color: DuoTrapColors.volt,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: DuoTrapColors.volt, width: 1.5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: batteryFraction,
                      backgroundColor: DuoTrapColors.black,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        DuoTrapColors.volt,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${state.battery}%',
                style: const TextStyle(
                  color: DuoTrapColors.volt,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${state.wallet} PTS',
                style: const TextStyle(
                  color: DuoTrapColors.volt,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isImposter ? DuoTrapColors.volt : DuoTrapColors.black,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: DuoTrapColors.volt, width: 2),
                ),
                child: Text(
                  state.role.displayName.toUpperCase(),
                  style: TextStyle(
                    color:
                        isImposter ? DuoTrapColors.black : DuoTrapColors.volt,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
