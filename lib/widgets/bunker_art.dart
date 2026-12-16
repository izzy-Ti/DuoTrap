import 'package:flutter/material.dart';

import 'package:duotrap/l10n/app_strings.dart';
import 'package:duotrap/theme/duotrap_theme.dart';

/// Clean elevated white card with subtle soft shadow.
class SoftGameCard extends StatelessWidget {
  const SoftGameCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = DuoTrapColors.card,
    this.borderColor,
    this.radius = 22,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1.6)
            : null,
        boxShadow: const [
          BoxShadow(
            color: DuoTrapColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Bundled playful 3D DuoTrap hero illustration (`assets/images/hero_duo.jpg`).
class BunkerHeroGraphic extends StatelessWidget {
  const BunkerHeroGraphic({super.key, this.height = 220});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: DuoTrapColors.card,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: DuoTrapColors.shadow,
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/hero_duo.jpg',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(
            Icons.shield_moon_rounded,
            size: 72,
            color: DuoTrapColors.primary,
          ),
        ),
      ),
    );
  }
}

/// Clean Bunker Power progress bar (`0%`–`100%`) using solely Royal Blue
/// (healthy) and Coral Red (critical `<= 25%`).
class BunkerReactorMeter extends StatelessWidget {
  const BunkerReactorMeter({
    super.key,
    required this.battery,
    this.label,
  });

  final int battery;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final clamped = battery.clamp(0, 100);
    final fraction = clamped / 100.0;
    final barColor =
        clamped <= 25 ? DuoTrapColors.coral : DuoTrapColors.primary;

    return Row(
      children: [
        Icon(Icons.bolt_rounded, color: barColor, size: 20),
        const SizedBox(width: 6),
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              color: DuoTrapColors.muted,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 10,
              backgroundColor: DuoTrapColors.inputFill,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$clamped%',
          style: TextStyle(
            color: clamped <= 25 ? DuoTrapColors.coral : DuoTrapColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

/// Clean primary/secondary game button.
class PlayfulButton extends StatelessWidget {
  const PlayfulButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.primary = true,
    this.loading = false,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool primary;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final fill = primary ? DuoTrapColors.primary : DuoTrapColors.card;
    final fg = primary ? DuoTrapColors.card : DuoTrapColors.ink;

    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: primary
                  ? DuoTrapColors.primary.withValues(alpha: 0.24)
                  : DuoTrapColors.shadow,
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: fill,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: primary
                    ? null
                    : Border.all(color: DuoTrapColors.border, width: 1.4),
              ),
              child: loading
                  ? Center(
                      child: SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: fg,
                        ),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: subtitle != null
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: fg, size: 20),
                          const SizedBox(width: 10),
                        ],
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: subtitle != null
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.center,
                            children: [
                              Text(
                                label,
                                style: TextStyle(
                                  color: fg,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  subtitle!,
                                  style: TextStyle(
                                    color: primary
                                        ? DuoTrapColors.card.withValues(
                                            alpha: 0.85,
                                          )
                                        : DuoTrapColors.muted,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact pill toggle switching between English (`EN`) and Romanized Amharic (`AM`).
class LanguageTogglePill extends StatelessWidget {
  const LanguageTogglePill({
    super.key,
    required this.language,
    required this.onToggle,
  });

  final AppLanguage language;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('language_toggle_pill'),
      onTap: onToggle,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: DuoTrapColors.primarySoft,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.translate_rounded,
              size: 14,
              color: DuoTrapColors.primary,
            ),
            const SizedBox(width: 5),
            Text(
              language.shortCode,
              style: const TextStyle(
                color: DuoTrapColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
