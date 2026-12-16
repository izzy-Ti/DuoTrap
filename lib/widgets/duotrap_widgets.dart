import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import '../theme/duotrap_theme.dart';
import 'bunker_art.dart';

/// Minimal geometric player badge using monochrome ink or single vermilion accent.
class PlayerAvatarBadge extends StatelessWidget {
  const PlayerAvatarBadge({
    super.key,
    required this.avatarId,
    this.size = 38,
    this.inverted = false,
  });

  final String avatarId;
  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final option = DuoTrapCatalog.avatarFor(avatarId);
    final bg = inverted ? option.color : DuoTrapColors.inputFill;
    final fg = inverted ? Colors.white : option.color;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: inverted ? option.color : DuoTrapColors.border,
          width: 1.25,
        ),
      ),
      child: Icon(option.icon, color: fg, size: size * 0.5),
    );
  }
}

/// Editorial square-cut team marker in monochrome Ink / Stone or Vermilion.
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
    final displayName = strings.teamPresetName(team.colorId, team.name);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: style.tint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: style.color.withValues(alpha: 0.35), width: 1.25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon.icon, color: style.color, size: compact ? 13 : 15),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: DuoTrapColors.ink,
                fontSize: compact ? 12 : 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showHowToPlayDialog(BuildContext context, AppStrings strings) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: DuoTrapColors.card,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    strings.howToPlayTitle,
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded, color: DuoTrapColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 12),
              ...List.generate(strings.howToPlayBullets.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          '0${i + 1}',
                          style: const TextStyle(
                            color: DuoTrapColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          strings.howToPlayBullets[i],
                          style: const TextStyle(
                            color: DuoTrapColors.ink,
                            fontSize: 14,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 6),
              PlayfulButton(
                label: strings.close,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Clean bottom sheet for Host setup (name + mark).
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

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 16, 22, 22 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: DuoTrapColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.title,
            style: const TextStyle(
              color: DuoTrapColors.ink,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              widget.subtitle!,
              style: const TextStyle(color: DuoTrapColors.muted, fontSize: 13),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            s.nickname.toUpperCase(),
            style: const TextStyle(
              color: DuoTrapColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            maxLength: 16,
            style: const TextStyle(
              color: DuoTrapColors.ink,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: s.nicknameHint,
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          Text(
            s.pickAvatar.toUpperCase(),
            style: const TextStyle(
              color: DuoTrapColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(DuoTrapCatalog.avatars.length, (index) {
              final item = DuoTrapCatalog.avatars[index];
              final selected = item.id == _avatar;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _avatar = item.id);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? DuoTrapColors.ink : DuoTrapColors.inputFill,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: selected ? DuoTrapColors.ink : DuoTrapColors.border,
                      width: 1.25,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        size: 16,
                        color: selected ? Colors.white : DuoTrapColors.ink,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        s.avatarLabel(item.id),
                        style: TextStyle(
                          color: selected ? Colors.white : DuoTrapColors.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 22),
          PlayfulButton(
            label: widget.confirmLabel,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// Sleek flat header bar with round, tabular countdown, HP meter, role & wallet strip.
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
    final m = seconds ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isImposter = state.role == PlayerRole.imposter;
    final urgent = state.timer <= 10;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: DuoTrapColors.card,
        border: Border(
          bottom: BorderSide(color: DuoTrapColors.border, width: 1.25),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Round label & phase tag
              Text(
                strings.roundHeader(state.round, GameConstants.totalRounds),
                style: const TextStyle(
                  color: DuoTrapColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '·  ${strings.phaseLabel(state.phase)}',
                style: const TextStyle(
                  color: DuoTrapColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              // Countdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: urgent ? DuoTrapColors.primarySoft : DuoTrapColors.inputFill,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: urgent ? DuoTrapColors.primary : DuoTrapColors.border,
                    width: 1,
                  ),
                ),
                child: Text(
                  _formatTimer(state.timer),
                  style: TextStyle(
                    color: urgent ? DuoTrapColors.primary : DuoTrapColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              LanguageTogglePill(
                language: strings.lang,
                onToggle: onToggleLanguage,
              ),
              const SizedBox(width: 4),
              IconButton(
                key: const Key('match_cancel_button'),
                tooltip: strings.leaveGame,
                visualDensity: VisualDensity.compact,
                onPressed: onCancelOrLeave,
                icon: const Icon(
                  Icons.close_rounded,
                  color: DuoTrapColors.ink,
                  size: 21,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          BunkerReactorMeter(
            battery: state.battery,
            label: strings.hpLabel,
            compact: true,
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              // Role indicator (no bubbly pills)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isImposter ? DuoTrapColors.primary : DuoTrapColors.ink,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                strings.roleName(state.role),
                style: TextStyle(
                  color: isImposter ? DuoTrapColors.primary : DuoTrapColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                strings.pointsLabel(state.wallet),
                style: const TextStyle(
                  color: DuoTrapColors.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
