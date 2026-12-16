import 'package:flutter/material.dart';

import 'package:duotrap/theme/duotrap_theme.dart';

/// Bold, clean figurative Bunker Vault illustration for the Home screen.
/// Drawn strictly in Obsidian Black (`#0A0A0E`) and Electric Amber (`#FF9F1C`).
class BunkerHeroGraphic extends StatelessWidget {
  const BunkerHeroGraphic({super.key, this.height = 156});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _BunkerHeroPainter()),
    );
  }
}

class _BunkerHeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final amberFill = Paint()..color = DuoTrapColors.amber;
    final amberSoftFill = Paint()..color = DuoTrapColors.amberSoft;
    final blackFill = Paint()..color = DuoTrapColors.black;
    final amberStroke = Paint()
      ..color = DuoTrapColors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeJoin = StrokeJoin.round;

    // Ground horizon line.
    final groundY = h * 0.86;
    canvas.drawLine(
      Offset(w * 0.06, groundY),
      Offset(w * 0.94, groundY),
      amberStroke,
    );

    // Armored trapezoidal bunker shell.
    final shellPath = Path()
      ..moveTo(cx - 110, groundY)
      ..lineTo(cx - 86, h * 0.28)
      ..lineTo(cx - 46, h * 0.16)
      ..lineTo(cx + 46, h * 0.16)
      ..lineTo(cx + 86, h * 0.28)
      ..lineTo(cx + 110, groundY)
      ..close();
    canvas.drawPath(shellPath, amberSoftFill);
    canvas.drawPath(shellPath, amberStroke);

    // Top blast roof ridge & radio mast.
    canvas.drawLine(
      Offset(cx, h * 0.16),
      Offset(cx, h * 0.03),
      amberStroke,
    );
    canvas.drawCircle(Offset(cx, h * 0.03), 5, amberFill);

    // Central circular blast vault door.
    final doorCenter = Offset(cx, groundY - 46);
    canvas.drawCircle(doorCenter, 36, blackFill);
    canvas.drawCircle(doorCenter, 36, amberStroke);
    canvas.drawCircle(doorCenter, 22, amberFill);

    // Two player silhouettes framed inside the vault core (DuoTrap!).
    final headR = 5.5;
    canvas.drawCircle(doorCenter + const Offset(-8, -5), headR, blackFill);
    canvas.drawCircle(doorCenter + const Offset(8, -5), headR, blackFill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: doorCenter + const Offset(-8, 7),
          width: 11,
          height: 11,
        ),
        const Radius.circular(4),
      ),
      blackFill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: doorCenter + const Offset(8, 7),
          width: 11,
          height: 11,
        ),
        const Radius.circular(4),
      ),
      blackFill,
    );

    // Side power vents (3 bars each side).
    for (var i = 0; i < 3; i++) {
      final dy = h * 0.38 + i * 15;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 84, dy, 22, 6),
          const Radius.circular(3),
        ),
        amberFill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx + 62, dy, 22, 6),
          const Radius.circular(3),
        ),
        amberFill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Figurative Bunker Silhouette + 10 Segmented Reactor Cells representing
/// live Bunker Battery (`0%`–`100%`).
class BunkerReactorMeter extends StatelessWidget {
  const BunkerReactorMeter({super.key, required this.battery});

  final int battery;

  @override
  Widget build(BuildContext context) {
    final clamped = battery.clamp(0, 100);
    final litCells = (clamped / 10).ceil();

    return Row(
      children: [
        SizedBox(
          width: 44,
          height: 30,
          child: CustomPaint(
            painter: _MiniBunkerPainter(powered: clamped > 0),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Row(
            children: List.generate(10, (index) {
              final lit = index < litCells && clamped > 0;
              return Expanded(
                child: Container(
                  height: 20,
                  margin: EdgeInsets.only(right: index < 9 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: lit ? DuoTrapColors.amber : DuoTrapColors.black,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: DuoTrapColors.amber,
                      width: 1.6,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$clamped%',
          style: const TextStyle(
            color: DuoTrapColors.amber,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

class _MiniBunkerPainter extends CustomPainter {
  const _MiniBunkerPainter({required this.powered});

  final bool powered;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = DuoTrapColors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = powered ? DuoTrapColors.amber : DuoTrapColors.black;

    final path = Path()
      ..moveTo(2, h - 2)
      ..lineTo(8, 8)
      ..lineTo(w * 0.34, 4)
      ..lineTo(w * 0.66, 4)
      ..lineTo(w - 8, 8)
      ..lineTo(w - 2, h - 2)
      ..close();
    canvas.drawPath(path, Paint()..color = DuoTrapColors.amberSoft);
    canvas.drawPath(path, stroke);

    // Core hatch circle.
    final center = Offset(w * 0.5, h * 0.60);
    canvas.drawCircle(center, 6.5, fill);
    if (!powered) {
      canvas.drawCircle(center, 6.5, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniBunkerPainter oldDelegate) =>
      oldDelegate.powered != powered;
}

/// Tactile arcade console button with solid 3D bottom lip.
class ArcadeButton extends StatelessWidget {
  const ArcadeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.filled = true,
    this.minHeight = 62,
    this.loading = false,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool filled;
  final double minHeight;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final bg = filled ? DuoTrapColors.amber : DuoTrapColors.black;
    final fg = filled ? DuoTrapColors.black : DuoTrapColors.amber;

    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DuoTrapColors.amber, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: DuoTrapColors.amber,
                offset: Offset(0, 5),
                blurRadius: 0,
              ),
            ],
          ),
          child: loading
              ? Center(
                  child: SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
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
                      Icon(icon, color: fg, size: 28),
                      const SizedBox(width: 14),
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
                              fontWeight: FontWeight.w900,
                              fontSize: subtitle != null ? 20 : 18,
                              letterSpacing: 0.8,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              subtitle!,
                              style: TextStyle(
                                color: filled
                                    ? DuoTrapColors.blackMuted
                                    : DuoTrapColors.amberMuted,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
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
    );
  }
}
