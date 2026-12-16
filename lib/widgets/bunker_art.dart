import 'package:flutter/material.dart';

import 'package:duotrap/theme/duotrap_theme.dart';

/// Soft curved royal-blue game header inspired by modern casual social apps.
class CurvedGameHeader extends StatelessWidget {
  const CurvedGameHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 28),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _BottomWaveClipper(),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [DuoTrapColors.primary, DuoTrapColors.primaryDeep],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -32,
              top: -28,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              left: -24,
              bottom: -16,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(padding: padding, child: child),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 22)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 10,
        size.width,
        size.height - 22,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Clean elevated white card with gentle shadow and rounded corners.
class SoftGameCard extends StatelessWidget {
  const SoftGameCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = DuoTrapColors.card,
    this.borderColor,
    this.radius = 24,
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
            ? Border.all(color: borderColor!, width: 1.8)
            : null,
        boxShadow: const [
          BoxShadow(
            color: DuoTrapColors.shadow,
            blurRadius: 20,
            offset: Offset(0, 8),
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
            blurRadius: 24,
            offset: Offset(0, 10),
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

/// Friendly segmented Bunker Power bar showing live charge (`0%`–`100%`).
class BunkerReactorMeter extends StatelessWidget {
  const BunkerReactorMeter({super.key, required this.battery});

  final int battery;

  @override
  Widget build(BuildContext context) {
    final clamped = battery.clamp(0, 100);
    final litCells = (clamped / 10).ceil();
    final barColor = clamped > 40
        ? DuoTrapColors.mint
        : (clamped > 20 ? DuoTrapColors.gold : DuoTrapColors.coral);
    final softBg = clamped > 40
        ? DuoTrapColors.mintSoft
        : (clamped > 20 ? DuoTrapColors.goldSoft : DuoTrapColors.coralSoft);

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: softBg,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(Icons.bolt_rounded, color: barColor, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Row(
            children: List.generate(10, (index) {
              final lit = index < litCells && clamped > 0;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 12,
                  margin: EdgeInsets.only(right: index < 9 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: lit ? barColor : DuoTrapColors.inputFill,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$clamped%',
          style: TextStyle(
            color: clamped <= 20 ? DuoTrapColors.coral : DuoTrapColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

/// Clean friendly primary/secondary game action button.
class PlayfulButton extends StatelessWidget {
  const PlayfulButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.primary = true,
    this.accentColor,
    this.loading = false,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool primary;
  final Color? accentColor;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final fill = primary
        ? (accentColor ?? DuoTrapColors.primary)
        : DuoTrapColors.card;
    final fg = primary ? DuoTrapColors.card : DuoTrapColors.ink;

    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: primary
                  ? (accentColor ?? DuoTrapColors.primary).withValues(
                      alpha: 0.26,
                    )
                  : DuoTrapColors.shadow,
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: fill,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              constraints: const BoxConstraints(minHeight: 58),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: primary
                    ? null
                    : Border.all(color: DuoTrapColors.border, width: 1.5),
              ),
              child: loading
                  ? Center(
                      child: SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.6,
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
                          Icon(icon, color: fg, size: 22),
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
