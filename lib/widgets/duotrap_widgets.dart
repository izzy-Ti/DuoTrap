import 'package:flutter/material.dart';

import 'package:duotrap/l10n/app_strings.dart';
import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';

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
    final bg = inverted ? option.tint : option.softTint;
    final fg = inverted ? DuoTrapColors.card : option.tint;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      child: Icon(option.icon, color: fg, size: size * 0.52),
    );
  }
}

class TeamEmblemChip extends StatelessWidget {
  const TeamEmblemChip({
    super.key,
    required this.team,
    required this.strings,
    this.compact = false,
  });

  final TeamInfo team;
  final AppStrings strings;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = DuoTrapCatalog.styleFor(team.colorId);
    final icon = DuoTrapCatalog.teamIconFor(team.iconId);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: style.fillColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 14 : 16, color: style.foregroundColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              strings.teamPresetName(team.colorId, team.name),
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

Future<void> showHowToPlayDialog(BuildContext context, AppStrings strings) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        strings.howToPlayTitle,
        style: const TextStyle(
          color: DuoTrapColors.ink,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: strings.howToPlayBullets
            .map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  line,
                  style: const TextStyle(
                    color: DuoTrapColors.ink,
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
            .toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(strings.close),
        ),
      ],
    ),
  );
}

class ProfileEditorSheet extends StatefulWidget {
  const ProfileEditorSheet({
    super.key,
    required this.initialName,
    required this.initialAvatar,
    required this.confirmLabel,
    required this.title,
    required this.strings,
    this.subtitle,
  });

  final String initialName;
  final String initialAvatar;
  final String confirmLabel;
  final String title;
  final AppStrings strings;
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
      setState(() => _error = widget.strings.enterNicknameError);
      return;
    }
    Navigator.of(context).pop((name: name, avatar: _avatar));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final s = widget.strings;

    return Container(
      decoration: const BoxDecoration(
        color: DuoTrapColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(22, 14, 22, 22 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: DuoTrapColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.title,
              style: const TextStyle(
                color: DuoTrapColors.ink,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (widget.subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                widget.subtitle!,
                style: const TextStyle(
                  color: DuoTrapColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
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
                color: DuoTrapColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                labelText: s.nickname,
                hintText: s.nicknameHint,
                counterText: '',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              s.pickAvatar,
              style: const TextStyle(
                color: DuoTrapColors.muted,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 74,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: DuoTrapCatalog.avatars.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = DuoTrapCatalog.avatars[index];
                  final selected = item.id == _avatar;
                  return GestureDetector(
                    onTap: () => setState(() => _avatar = item.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 66,
                      decoration: BoxDecoration(
                        color: selected ? item.tint : item.softTint,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item.icon,
                            size: 22,
                            color: selected ? DuoTrapColors.card : item.tint,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.avatarLabel(item.id),
                            style: TextStyle(
                              color: selected ? DuoTrapColors.card : item.tint,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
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
            PlayfulButton(
              label: widget.confirmLabel,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact, clean white top HUD with HP bar, role badge, timer, language
/// toggle, and cancel/leave control.
class TopBunkerHud extends StatelessWidget {
  const TopBunkerHud({
    super.key,
    required this.state,
    required this.strings,
    required this.onToggleLanguage,
    required this.onCancelOrLeave,
  });

  final ClientGameState state;
  final AppStrings strings;
  final VoidCallback onToggleLanguage;
  final VoidCallback onCancelOrLeave;

  String _formatTimer(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final m = seconds ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isImposter = state.role == PlayerRole.imposter;
    final urgent = state.timer <= 5;

    return Container(
      decoration: const BoxDecoration(
        color: DuoTrapColors.card,
        boxShadow: [
          BoxShadow(
            color: DuoTrapColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('match_cancel_button'),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: DuoTrapColors.muted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    tooltip: strings.cancelGame,
                    onPressed: onCancelOrLeave,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    strings.roundHeader(
                      state.round,
                      GameConstants.totalRounds,
                    ),
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      strings.phaseLabel(state.phase),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  LanguageTogglePill(
                    language: strings.lang,
                    onToggle: onToggleLanguage,
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(
                      Icons.help_outline_rounded,
                      size: 20,
                      color: DuoTrapColors.muted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 30,
                    ),
                    onPressed: () => showHowToPlayDialog(context, strings),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: urgent
                          ? DuoTrapColors.coral
                          : DuoTrapColors.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _formatTimer(state.timer),
                      style: TextStyle(
                        color: urgent
                            ? DuoTrapColors.card
                            : DuoTrapColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              BunkerReactorMeter(
                battery: state.battery,
                label: strings.hpLabel,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: DuoTrapColors.inputFill,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.stars_rounded,
                          size: 15,
                          color: DuoTrapColors.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          strings.pointsLabel(state.wallet),
                          style: const TextStyle(
                            color: DuoTrapColors.ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isImposter
                          ? DuoTrapColors.coralSoft
                          : DuoTrapColors.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isImposter
                              ? Icons.local_fire_department_rounded
                              : Icons.verified_user_rounded,
                          size: 14,
                          color: isImposter
                              ? DuoTrapColors.coral
                              : DuoTrapColors.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          strings.roleName(state.role),
                          style: TextStyle(
                            color: isImposter
                                ? DuoTrapColors.coral
                                : DuoTrapColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
