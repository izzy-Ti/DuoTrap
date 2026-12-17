import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import '../theme/duotrap_theme.dart';
import 'bunker_art.dart';

/// Minimal initial-letter avatar generated from the player's name (no avatar picker).
class PlayerAvatarBadge extends StatelessWidget {
  const PlayerAvatarBadge({
    super.key,
    required this.name,
    this.size = 38,
    this.inverted = false,
  });

  final String name;
  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';
    final bg = inverted ? DuoTrapColors.ink : DuoTrapColors.inputFill;
    final fg = inverted ? Colors.white : DuoTrapColors.ink;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: inverted ? DuoTrapColors.ink : DuoTrapColors.border,
          width: 1.25,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: fg,
          fontSize: size * 0.44,
          fontWeight: FontWeight.w900,
          height: 1.0,
        ),
      ),
    );
  }
}

/// Editorial square-cut duo chip displaying Player1 & Player2 directly.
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
    final displayName = strings.teamPresetName(team.colorId, team.name);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: DuoTrapColors.inputFill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DuoTrapColors.border, width: 1.25),
      ),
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

/// Clean bottom sheet for Host setup (name only — initial badge auto-generated).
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
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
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
    Navigator.of(context).pop((name: name, avatar: widget.initialAvatar));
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

/// Sleek timer-free header bar showing Round, Phase, Role & Personal Score.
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

  @override
  Widget build(BuildContext context) {
    final isImposter = state.role == PlayerRole.imposter;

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
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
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
