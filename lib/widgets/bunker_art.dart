import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../theme/duotrap_theme.dart';

/// Flat tabletop surface card with crisp structural borders and zero blur-shadow soup.
class SoftGameCard extends StatelessWidget {
  const SoftGameCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = DuoTrapColors.card,
    this.borderColor,
    this.radius = 12,
    this.highlighted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;
  final double radius;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ??
              (highlighted ? DuoTrapColors.ink : DuoTrapColors.border),
          width: highlighted ? 2 : 1.25,
        ),
      ),
      child: child,
    );
  }
}

/// Custom blank-page Role Reveal vector graphic:
/// Expressive hooded stealth Imposter vs innocent shielded Survivor.
class RoleRevealGraphic extends StatelessWidget {
  const RoleRevealGraphic({
    super.key,
    required this.isImposter,
    this.size = 168,
  });

  final bool isImposter;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: isImposter ? _ImposterArtPainter() : _SurvivorArtPainter(),
      ),
    );
  }
}

class _ImposterArtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle vermilion threat halo circle
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.45,
      Paint()..color = DuoTrapColors.primarySoft,
    );

    // Sharp hooded cape & shoulders
    final cloak = Path()
      ..moveTo(w * 0.16, h * 0.88)
      ..quadraticBezierTo(w * 0.22, h * 0.60, w * 0.34, h * 0.52)
      ..lineTo(w * 0.30, h * 0.24)
      ..lineTo(w * 0.50, h * 0.10)
      ..lineTo(w * 0.70, h * 0.24)
      ..lineTo(w * 0.66, h * 0.52)
      ..quadraticBezierTo(w * 0.78, h * 0.60, w * 0.84, h * 0.88)
      ..close();
    canvas.drawPath(cloak, Paint()..color = DuoTrapColors.ink);

    // Dark face void under hood
    final face = Path()
      ..moveTo(w * 0.35, h * 0.30)
      ..lineTo(w * 0.50, h * 0.22)
      ..lineTo(w * 0.65, h * 0.30)
      ..lineTo(w * 0.61, h * 0.52)
      ..quadraticBezierTo(w * 0.50, h * 0.58, w * 0.39, h * 0.52)
      ..close();
    canvas.drawPath(face, Paint()..color = const Color(0xFF242429));

    // Narrowed glowing vermilion stealth visor eyes
    final eyePaint = Paint()..color = DuoTrapColors.primary;
    final leftEye = Path()
      ..moveTo(w * 0.38, h * 0.35)
      ..lineTo(w * 0.47, h * 0.39)
      ..lineTo(w * 0.40, h * 0.42)
      ..close();
    final rightEye = Path()
      ..moveTo(w * 0.62, h * 0.35)
      ..lineTo(w * 0.53, h * 0.39)
      ..lineTo(w * 0.60, h * 0.42)
      ..close();
    canvas.drawPath(leftEye, eyePaint);
    canvas.drawPath(rightEye, eyePaint);

    // Small hidden dagger badge on chest collar
    final blade = Path()
      ..moveTo(w * 0.50, h * 0.62)
      ..lineTo(w * 0.54, h * 0.76)
      ..lineTo(w * 0.50, h * 0.80)
      ..lineTo(w * 0.46, h * 0.76)
      ..close();
    canvas.drawPath(blade, Paint()..color = DuoTrapColors.primary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SurvivorArtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Warm protective halo circle
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.45,
      Paint()..color = DuoTrapColors.inputFill,
    );

    // Clean shoulders / cozy hoodie bust
    final torso = Path()
      ..moveTo(w * 0.20, h * 0.86)
      ..quadraticBezierTo(w * 0.26, h * 0.60, w * 0.50, h * 0.60)
      ..quadraticBezierTo(w * 0.74, h * 0.60, w * 0.80, h * 0.86)
      ..close();
    canvas.drawPath(torso, Paint()..color = DuoTrapColors.ink);

    // Open friendly rounded head
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.38),
      w * 0.19,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.38),
      w * 0.19,
      Paint()
        ..color = DuoTrapColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );

    // Calm open dot eyes & gentle smile
    final ink = Paint()..color = DuoTrapColors.ink;
    canvas.drawCircle(Offset(w * 0.43, h * 0.37), w * 0.025, ink);
    canvas.drawCircle(Offset(w * 0.57, h * 0.37), w * 0.025, ink);

    final smile = Path()
      ..moveTo(w * 0.44, h * 0.44)
      ..quadraticBezierTo(w * 0.50, h * 0.49, w * 0.56, h * 0.44);
    canvas.drawPath(
      smile,
      Paint()
        ..color = DuoTrapColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // Small lantern / shield emblem cleanly on chest
    final shield = Path()
      ..moveTo(w * 0.44, h * 0.69)
      ..lineTo(w * 0.56, h * 0.69)
      ..lineTo(w * 0.55, h * 0.77)
      ..quadraticBezierTo(w * 0.50, h * 0.82, w * 0.45, h * 0.77)
      ..close();
    canvas.drawPath(shield, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom vector DuoTrap split-trap emblem matching the app launcher icon.
class BunkerHeroGraphic extends StatelessWidget {
  const BunkerHeroGraphic({super.key, this.size = 112});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DuoTrapEmblemPainter(),
      ),
    );
  }
}

class _DuoTrapEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double s = math.min(size.width, size.height);
    final double ox = (size.width - s) / 2;
    final double oy = (size.height - s) / 2;

    canvas.save();
    canvas.translate(ox, oy);

    // Clip to a clean rounded square tile matching the launcher emblem proportions
    final RRect outerClip = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, s, s),
      Radius.circular(s * 0.22),
    );
    canvas.clipRRect(outerClip);

    // Warm dark charcoal seam background so the trap jaws cut cleanly into paper
    canvas.drawRect(
      Rect.fromLTWH(0, 0, s, s),
      Paint()..color = DuoTrapColors.canvas,
    );

    final double invS2 = 1.0 / math.sqrt2;
    Offset uv(double u, double v) {
      final double x = 500 + (u - v) * invS2;
      final double y = 500 + (-u - v) * invS2;
      return Offset(x * s / 1000.0, y * s / 1000.0);
    }

    const List<Offset> centerline = [
      Offset(-600, 0),
      Offset(-255, 0),
      Offset(-170, 72),
      Offset(-68, -96),
      Offset(68, 96),
      Offset(170, -72),
      Offset(255, 0),
      Offset(600, 0),
    ];

    List<Offset> offsetPoly(double offset) {
      final out = <Offset>[];
      for (int i = 0; i < centerline.length; i++) {
        final cur = centerline[i];
        if (i == 0) {
          final next = centerline[1];
          final d = (next - cur);
          final len = d.distance;
          final nx = -d.dy / len;
          final ny = d.dx / len;
          out.add(uv(cur.dx + nx * offset, cur.dy + ny * offset));
        } else if (i == centerline.length - 1) {
          final prev = centerline[i - 1];
          final d = (cur - prev);
          final len = d.distance;
          final nx = -d.dy / len;
          final ny = d.dx / len;
          out.add(uv(cur.dx + nx * offset, cur.dy + ny * offset));
        } else {
          final d1 = centerline[i] - centerline[i - 1];
          final d2 = centerline[i + 1] - centerline[i];
          final l1 = d1.distance;
          final l2 = d2.distance;
          final n1x = -d1.dy / l1;
          final n1y = d1.dx / l1;
          final n2x = -d2.dy / l2;
          final n2y = d2.dx / l2;
          final bx = n1x + n2x;
          final by = n1y + n2y;
          final bl = math.sqrt(bx * bx + by * by);
          if (bl < 1e-6) {
            out.add(uv(cur.dx + n1x * offset, cur.dy + n1y * offset));
          } else {
            final ux = bx / bl;
            final uy = by / bl;
            final dot = math.max(0.35, ux * n1x + uy * n1y);
            final scale = offset / dot;
            out.add(uv(cur.dx + ux * scale, cur.dy + uy * scale));
          }
        }
      }
      return out;
    }

    const double halfGap = 32.0;

    final topHalf = Path()..addPolygon([...offsetPoly(halfGap), uv(620, 680), uv(-620, 680)], true);
    final bottomHalf = Path()..addPolygon([...offsetPoly(-halfGap), uv(620, -680), uv(-620, -680)], true);

    canvas.drawPath(topHalf, Paint()..color = DuoTrapColors.ink);
    canvas.drawPath(bottomHalf, Paint()..color = DuoTrapColors.primary);

    // Corner carved game pips
    final double pr = 64 * s / 1000.0;
    final pipPaint = Paint()..color = DuoTrapColors.canvas;
    canvas.drawCircle(Offset(250 * s / 1000.0, 250 * s / 1000.0), pr, pipPaint);
    canvas.drawCircle(Offset(750 * s / 1000.0, 750 * s / 1000.0), pr, pipPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Central figurative Money Bag meter showing exact proportional shared Money level.
class BunkerReactorMeter extends StatelessWidget {
  const BunkerReactorMeter({
    super.key,
    required this.battery,
    required this.label,
    this.compact = false,
  });

  final int battery;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final int clamped = battery.clamp(0, 100);
    final bool isDanger = clamped <= 30;
    final Color fillColor = isDanger ? DuoTrapColors.primary : DuoTrapColors.ink;
    final double bagHeight = compact ? 74 : 96;
    final double bagWidth = compact ? 64 : 84;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: clamped / 100.0),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, level, _) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: compact ? 12 : 16,
          ),
          decoration: BoxDecoration(
            color: DuoTrapColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDanger ? DuoTrapColors.primary : DuoTrapColors.border,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: bagWidth,
                height: bagHeight,
                child: CustomPaint(
                  painter: _MoneyBagPainter(
                    level: level.clamp(0.0, 1.0),
                    fillColor: fillColor,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$clamped%',
                      style: TextStyle(
                        color: fillColor,
                        fontWeight: FontWeight.w900,
                        fontSize: compact ? 30 : 36,
                        height: 1.05,
                        letterSpacing: -1.0,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 136,
                      child: Row(
                        children: List.generate(10, (index) {
                          final bool filled = index < (clamped / 10).ceil();
                          return Expanded(
                            child: Container(
                              height: 6,
                              margin: EdgeInsets.only(right: index == 9 ? 0 : 3),
                              decoration: BoxDecoration(
                                color: filled ? fillColor : DuoTrapColors.border,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MoneyBagPainter extends CustomPainter {
  const _MoneyBagPainter({
    required this.level,
    required this.fillColor,
  });

  final double level;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Tied top ruffle + cinched neck + round sack silhouette
    final bagPath = Path()
      ..moveTo(w * 0.34, h * 0.08)
      ..lineTo(w * 0.44, h * 0.14)
      ..lineTo(w * 0.50, h * 0.06)
      ..lineTo(w * 0.56, h * 0.14)
      ..lineTo(w * 0.66, h * 0.08)
      ..lineTo(w * 0.60, h * 0.25)
      ..cubicTo(
        w * 0.88,
        h * 0.38,
        w * 0.94,
        h * 0.72,
        w * 0.82,
        h * 0.88,
      )
      ..quadraticBezierTo(w * 0.50, h * 0.98, w * 0.18, h * 0.88)
      ..cubicTo(
        w * 0.06,
        h * 0.72,
        w * 0.12,
        h * 0.38,
        w * 0.40,
        h * 0.25,
      )
      ..close();

    // Soft interior stone background inside bag
    canvas.drawPath(
      bagPath,
      Paint()..color = DuoTrapColors.inputFill,
    );

    // Clipped fill rising proportionally from sack bottom (0.95) up to neck (0.28)
    canvas.save();
    canvas.clipPath(bagPath);
    final bottomY = h * 0.96;
    final topFillLimit = h * 0.27;
    final waterTopY = bottomY - (bottomY - topFillLimit) * level;
    if (level > 0.005) {
      canvas.drawRect(
        Rect.fromLTRB(0, waterTopY, w, h),
        Paint()..color = fillColor,
      );
    }
    canvas.restore();

    // Clean outline around bag
    canvas.drawPath(
      bagPath,
      Paint()
        ..color = DuoTrapColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round,
    );

    // Cinched tie cord across neck
    canvas.drawLine(
      Offset(w * 0.36, h * 0.255),
      Offset(w * 0.64, h * 0.255),
      Paint()
        ..color = DuoTrapColors.ink
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // Crisp currency emblem '$' centered on sack belly (auto-contrasts fill!)
    final bool darkBgBehindMark = waterTopY < h * 0.62;
    final tp = TextPainter(
      text: TextSpan(
        text: '\$',
        style: TextStyle(
          color: darkBgBehindMark ? Colors.white : DuoTrapColors.ink,
          fontSize: h * 0.30,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset((w - tp.width) / 2, h * 0.61 - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _MoneyBagPainter oldDelegate) {
    return oldDelegate.level != level || oldDelegate.fillColor != fillColor;
  }
}

/// Tactile physical-keycap button with 0-blur hard lip and crisp press bounce.
class PlayfulButton extends StatefulWidget {
  const PlayfulButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = DuoTrapColors.ink,
    this.textColor = Colors.white,
    this.outlined = false,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final bool outlined;
  final double height;

  @override
  State<PlayfulButton> createState() => _PlayfulButtonState();
}

class _PlayfulButtonState extends State<PlayfulButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool disabled = widget.onPressed == null;
    final Color bg = widget.outlined
        ? DuoTrapColors.card
        : (disabled ? DuoTrapColors.inputFill : widget.color);
    final Color fg = disabled
        ? DuoTrapColors.muted
        : (widget.outlined ? widget.color : widget.textColor);
    final Color lipColor = disabled
        ? DuoTrapColors.border
        : (widget.outlined
            ? widget.color
            : (widget.color == DuoTrapColors.primary
                ? DuoTrapColors.primaryDeep
                : const Color(0xFF000000)));

    final double lipDepth = (_pressed && !disabled) ? 0.0 : 3.0;

    return GestureDetector(
      onTapDown: disabled
          ? null
          : (_) {
              setState(() => _pressed = true);
              HapticFeedback.selectionClick();
            },
      onTapUp: disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            },
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        height: widget.height,
        transform: Matrix4.translationValues(0, (_pressed && !disabled) ? 2.5 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: disabled
                ? DuoTrapColors.border
                : (widget.outlined ? widget.color : lipColor),
            width: 1.5,
          ),
          boxShadow: disabled
              ? null
              : [
                  BoxShadow(
                    color: lipColor,
                    offset: Offset(0, lipDepth),
                    blurRadius: 0,
                  ),
                ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: fg, size: 19),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stark, compact paper-and-ink language toggle (EN / አማ).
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
    return GestureDetector(
      key: const Key('language_toggle_pill'),
      onTap: () {
        HapticFeedback.selectionClick();
        onToggle();
      },
      child: Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: DuoTrapColors.inputFill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: DuoTrapColors.border, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LangCell(label: 'EN', active: language == AppLanguage.en),
            _LangCell(label: 'አማ', active: language == AppLanguage.am),
          ],
        ),
      ),
    );
  }
}

class _LangCell extends StatelessWidget {
  const _LangCell({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: active ? DuoTrapColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : DuoTrapColors.muted,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
