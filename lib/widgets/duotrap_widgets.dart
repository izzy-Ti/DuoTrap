import 'package:flutter/material.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/theme/duotrap_theme.dart';

class PlayerAvatarBadge extends StatelessWidget {
  const PlayerAvatarBadge({
    super.key,
    required this.avatarId,
    this.size = 42,
    this.inverted = false,
  });

  final String avatarId;
  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final option = DuoTrapCatalog.avatarFor(avatarId);
    final bg = inverted
        ? DuoTrapColors.grenadinePink
        : DuoTrapColors.surfaceElevated;
    final fg = inverted
        ? DuoTrapColors.deepIndigo
        : DuoTrapColors.grenadinePink;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(
          color: DuoTrapColors.grenadinePink.withValues(alpha: 0.75),
          width: 1.5,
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
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: style.fillColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.borderColor, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 14 : 16, color: style.foregroundColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              team.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: style.foregroundColor,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 12 : 13,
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
      setState(() => _error = 'Enter your player nickname to continue.');
      return;
    }
    Navigator.of(context).pop((name: name, avatar: _avatar));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                color: DuoTrapColors.grenadinePink,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (widget.subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                widget.subtitle!,
                style: TextStyle(color: DuoTrapColors.mutedText, fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              maxLength: 18,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: const TextStyle(
                color: DuoTrapColors.grenadinePink,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                labelText: 'Nickname',
                hintText: 'e.g. Alex',
                counterStyle: TextStyle(color: DuoTrapColors.mutedText),
                errorText: _error,
                errorStyle: const TextStyle(
                  color: DuoTrapColors.grenadinePink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose Avatar',
              style: TextStyle(
                color: DuoTrapColors.mutedText,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: DuoTrapCatalog.avatars.map((item) {
                final selected = item.id == _avatar;
                return GestureDetector(
                  onTap: () => setState(() => _avatar = item.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 68,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? DuoTrapColors.grenadinePink
                          : DuoTrapColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? DuoTrapColors.grenadinePink
                            : DuoTrapColors.borderSubtle,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          color: selected
                              ? DuoTrapColors.deepIndigo
                              : DuoTrapColors.grenadinePink,
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: selected
                                ? DuoTrapColors.deepIndigo
                                : DuoTrapColors.grenadinePink,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: Text(widget.confirmLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Top HUD displayed during active rounds: Round (`1/5`), Bunker Battery bar,
/// Personal Wallet (`pts`), Secret Role badge, and Countdown Timer.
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

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DuoTrapColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DuoTrapColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: DuoTrapColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: DuoTrapColors.borderSubtle),
                ),
                child: Text(
                  'ROUND ${state.round}/${GameConstants.totalRounds}',
                  style: const TextStyle(
                    color: DuoTrapColors.grenadinePink,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  phaseLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: DuoTrapColors.mutedText,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: state.timer <= 5
                      ? DuoTrapColors.grenadinePink
                      : DuoTrapColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: DuoTrapColors.grenadinePink),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 14,
                      color: state.timer <= 5
                          ? DuoTrapColors.deepIndigo
                          : DuoTrapColors.grenadinePink,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${state.timer}s',
                      style: TextStyle(
                        color: state.timer <= 5
                            ? DuoTrapColors.deepIndigo
                            : DuoTrapColors.grenadinePink,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.battery_charging_full_rounded,
                size: 18,
                color: DuoTrapColors.grenadinePink,
              ),
              const SizedBox(width: 6),
              const Text(
                'Bunker Battery',
                style: TextStyle(
                  color: DuoTrapColors.grenadinePink,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                '${state.battery}%',
                style: const TextStyle(
                  color: DuoTrapColors.grenadinePink,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: batteryFraction,
              minHeight: 10,
              backgroundColor: DuoTrapColors.deepIndigo,
              valueColor: const AlwaysStoppedAnimation<Color>(
                DuoTrapColors.grenadinePink,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: DuoTrapColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: DuoTrapColors.borderSubtle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 15,
                      color: DuoTrapColors.grenadinePink,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${state.wallet} pts',
                      style: const TextStyle(
                        color: DuoTrapColors.grenadinePink,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isImposter
                      ? DuoTrapColors.grenadinePink
                      : DuoTrapColors.deepIndigo,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: DuoTrapColors.grenadinePink,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isImposter
                          ? Icons.warning_amber_rounded
                          : Icons.verified_user_outlined,
                      size: 15,
                      color: isImposter
                          ? DuoTrapColors.deepIndigo
                          : DuoTrapColors.grenadinePink,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      state.role.displayName.toUpperCase(),
                      style: TextStyle(
                        color: isImposter
                            ? DuoTrapColors.deepIndigo
                            : DuoTrapColors.grenadinePink,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
