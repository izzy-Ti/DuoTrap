import 'package:flutter/material.dart';

/// Strict two-color palette sourced directly from `theme.jpg`:
/// - Grenadine Pink: `#F48067`
/// - Deep Indigo: `#051230`
///
/// Every surface, border, badge, and text shade in the app is derived solely
/// from these two colors via alpha opacity or linear interpolation between
/// [deepIndigo] and [grenadinePink]. No other colors are used.
class DuoTrapColors {
  DuoTrapColors._();

  static const Color deepIndigo = Color(0xFF051230);
  static const Color grenadinePink = Color(0xFFF48067);

  static final Color surface = Color.lerp(deepIndigo, grenadinePink, 0.08)!;
  static final Color surfaceElevated =
      Color.lerp(deepIndigo, grenadinePink, 0.15)!;
  static final Color surfaceStrong =
      Color.lerp(deepIndigo, grenadinePink, 0.24)!;
  static final Color mutedText = Color.lerp(deepIndigo, grenadinePink, 0.68)!;
  static final Color subtlePink = Color.lerp(deepIndigo, grenadinePink, 0.84)!;
  static final Color borderSubtle = grenadinePink.withValues(alpha: 0.26);
  static final Color borderStrong = grenadinePink.withValues(alpha: 0.70);
  static final Color overlayScrim = deepIndigo.withValues(alpha: 0.88);
}

class TeamStylePreset {
  const TeamStylePreset({
    required this.id,
    required this.defaultName,
    required this.fillColor,
    required this.borderColor,
    required this.foregroundColor,
  });

  final String id;
  final String defaultName;
  final Color fillColor;
  final Color borderColor;
  final Color foregroundColor;
}

class TeamIconOption {
  const TeamIconOption({required this.id, required this.label, required this.icon});

  final String id;
  final String label;
  final IconData icon;
}

class AvatarOption {
  const AvatarOption({required this.id, required this.label, required this.icon});

  final String id;
  final String label;
  final IconData icon;
}

class DuoTrapCatalog {
  DuoTrapCatalog._();

  static final List<TeamStylePreset> teamStyles = [
    TeamStylePreset(
      id: 'grenadine',
      defaultName: 'Team Grenadine',
      fillColor: DuoTrapColors.grenadinePink,
      borderColor: DuoTrapColors.grenadinePink,
      foregroundColor: DuoTrapColors.deepIndigo,
    ),
    TeamStylePreset(
      id: 'deep_indigo',
      defaultName: 'Team Indigo',
      fillColor: DuoTrapColors.deepIndigo,
      borderColor: DuoTrapColors.grenadinePink,
      foregroundColor: DuoTrapColors.grenadinePink,
    ),
    TeamStylePreset(
      id: 'dusk_coral',
      defaultName: 'Team Dusk',
      fillColor: Color.lerp(
        DuoTrapColors.deepIndigo,
        DuoTrapColors.grenadinePink,
        0.72,
      )!,
      borderColor: DuoTrapColors.grenadinePink,
      foregroundColor: DuoTrapColors.deepIndigo,
    ),
    TeamStylePreset(
      id: 'twilight',
      defaultName: 'Team Twilight',
      fillColor: Color.lerp(
        DuoTrapColors.deepIndigo,
        DuoTrapColors.grenadinePink,
        0.38,
      )!,
      borderColor: DuoTrapColors.grenadinePink,
      foregroundColor: DuoTrapColors.grenadinePink,
    ),
    TeamStylePreset(
      id: 'midnight',
      defaultName: 'Team Midnight',
      fillColor: Color.lerp(
        DuoTrapColors.deepIndigo,
        DuoTrapColors.grenadinePink,
        0.18,
      )!,
      borderColor: DuoTrapColors.borderStrong,
      foregroundColor: DuoTrapColors.grenadinePink,
    ),
    TeamStylePreset(
      id: 'flare',
      defaultName: 'Team Flare',
      fillColor: DuoTrapColors.subtlePink,
      borderColor: DuoTrapColors.deepIndigo,
      foregroundColor: DuoTrapColors.deepIndigo,
    ),
  ];

  static const List<TeamIconOption> teamIcons = [
    TeamIconOption(id: 'shield', label: 'Shield', icon: Icons.shield_outlined),
    TeamIconOption(id: 'bolt', label: 'Bolt', icon: Icons.bolt_rounded),
    TeamIconOption(id: 'moon', label: 'Moon', icon: Icons.nightlight_round),
    TeamIconOption(id: 'hexagon', label: 'Hex', icon: Icons.hexagon_outlined),
    TeamIconOption(id: 'star', label: 'Star', icon: Icons.auto_awesome),
    TeamIconOption(id: 'flame', label: 'Flare', icon: Icons.local_fire_department),
    TeamIconOption(id: 'diamond', label: 'Prism', icon: Icons.diamond_outlined),
    TeamIconOption(id: 'compass', label: 'Radar', icon: Icons.radar_rounded),
  ];

  static const List<AvatarOption> avatars = [
    AvatarOption(id: 'fox', label: 'Fox', icon: Icons.pets_rounded),
    AvatarOption(id: 'owl', label: 'Owl', icon: Icons.visibility_rounded),
    AvatarOption(id: 'wolf', label: 'Wolf', icon: Icons.shield_moon_rounded),
    AvatarOption(id: 'cat', label: 'Lynx', icon: Icons.bolt_rounded),
    AvatarOption(id: 'raven', label: 'Raven', icon: Icons.flight_takeoff_rounded),
    AvatarOption(id: 'bear', label: 'Bear', icon: Icons.security_rounded),
    AvatarOption(id: 'viper', label: 'Viper', icon: Icons.track_changes_rounded),
    AvatarOption(id: 'hawk', label: 'Hawk', icon: Icons.explore_rounded),
  ];

  static TeamStylePreset styleFor(String id) {
    for (final preset in teamStyles) {
      if (preset.id == id) return preset;
    }
    return teamStyles.first;
  }

  static IconData teamIconFor(String id) {
    for (final item in teamIcons) {
      if (item.id == id) return item.icon;
    }
    return teamIcons.first.icon;
  }

  static AvatarOption avatarFor(String id) {
    for (final item in avatars) {
      if (item.id == id) return item;
    }
    return avatars.first;
  }
}

ThemeData buildDuoTrapTheme() {
  const colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: DuoTrapColors.grenadinePink,
    onPrimary: DuoTrapColors.deepIndigo,
    secondary: DuoTrapColors.grenadinePink,
    onSecondary: DuoTrapColors.deepIndigo,
    error: DuoTrapColors.grenadinePink,
    onError: DuoTrapColors.deepIndigo,
    surface: DuoTrapColors.deepIndigo,
    onSurface: DuoTrapColors.grenadinePink,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DuoTrapColors.deepIndigo,
    canvasColor: DuoTrapColors.deepIndigo,
    appBarTheme: const AppBarTheme(
      backgroundColor: DuoTrapColors.deepIndigo,
      foregroundColor: DuoTrapColors.grenadinePink,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: DuoTrapColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: DuoTrapColors.borderSubtle),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: DuoTrapColors.borderSubtle,
      thickness: 1,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: DuoTrapColors.grenadinePink,
        foregroundColor: DuoTrapColors.deepIndigo,
        disabledBackgroundColor: DuoTrapColors.surfaceElevated,
        disabledForegroundColor: DuoTrapColors.mutedText,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 16,
          letterSpacing: 0.4,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DuoTrapColors.grenadinePink,
        side: const BorderSide(color: DuoTrapColors.grenadinePink, width: 1.5),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 16,
          letterSpacing: 0.4,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DuoTrapColors.grenadinePink,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DuoTrapColors.surfaceElevated,
      hintStyle: TextStyle(color: DuoTrapColors.mutedText),
      labelStyle: const TextStyle(color: DuoTrapColors.grenadinePink),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: DuoTrapColors.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: DuoTrapColors.grenadinePink,
          width: 1.6,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: DuoTrapColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: DuoTrapColors.borderStrong),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DuoTrapColors.grenadinePink,
      contentTextStyle: const TextStyle(
        color: DuoTrapColors.deepIndigo,
        fontWeight: FontWeight.w700,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Atmospheric moonlit skyline backdrop inspired by `theme.jpg`, drawn strictly
/// using `#051230` (Deep Indigo) and `#F48067` (Grenadine Pink).
class NightSkylineBackdrop extends StatelessWidget {
  const NightSkylineBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _SkylinePainter()),
        ),
        child,
      ],
    );
  }
}

class _SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = DuoTrapColors.deepIndigo;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(
            DuoTrapColors.deepIndigo,
            DuoTrapColors.grenadinePink,
            0.26,
          )!,
          DuoTrapColors.deepIndigo,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.52));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.52),
      skyPaint,
    );

    // Moon matching the theme artwork.
    final moonCenter = Offset(size.width * 0.72, size.height * 0.16);
    final moonRadius = (size.width * 0.16).clamp(44.0, 88.0);
    canvas.drawCircle(
      moonCenter,
      moonRadius,
      Paint()..color = DuoTrapColors.grenadinePink.withValues(alpha: 0.90),
    );
    canvas.drawCircle(
      moonCenter + Offset(-moonRadius * 0.22, -moonRadius * 0.14),
      moonRadius * 0.18,
      Paint()..color = DuoTrapColors.deepIndigo.withValues(alpha: 0.08),
    );
    canvas.drawCircle(
      moonCenter + Offset(moonRadius * 0.18, moonRadius * 0.24),
      moonRadius * 0.12,
      Paint()..color = DuoTrapColors.deepIndigo.withValues(alpha: 0.08),
    );

    // Scattered stars.
    final starPaint = Paint()
      ..color = DuoTrapColors.grenadinePink.withValues(alpha: 0.55);
    const stars = [
      Offset(0.12, 0.08),
      Offset(0.24, 0.14),
      Offset(0.37, 0.06),
      Offset(0.49, 0.19),
      Offset(0.18, 0.23),
      Offset(0.88, 0.09),
      Offset(0.92, 0.25),
      Offset(0.08, 0.30),
    ];
    for (final s in stars) {
      canvas.drawCircle(
        Offset(size.width * s.dx, size.height * s.dy),
        1.8,
        starPaint,
      );
    }

    // Distant silhouette skyline.
    final backBuildingPaint = Paint()
      ..color = Color.lerp(
        DuoTrapColors.deepIndigo,
        DuoTrapColors.grenadinePink,
        0.16,
      )!;
    final skylineBottom = size.height * 0.48;
    const backRects = [
      [0.00, 0.14, 0.18],
      [0.16, 0.20, 0.24],
      [0.34, 0.15, 0.16],
      [0.48, 0.18, 0.22],
      [0.64, 0.16, 0.19],
      [0.78, 0.22, 0.25],
    ];
    for (final b in backRects) {
      final left = size.width * b[0];
      final width = size.width * b[1];
      final height = size.height * b[2];
      canvas.drawRect(
        Rect.fromLTWH(left, skylineBottom - height, width, height + 60),
        backBuildingPaint,
      );
    }

    // Foreground Deep Indigo skyline + Grenadine window lights.
    final frontPaint = Paint()..color = DuoTrapColors.deepIndigo;
    final windowPaint = Paint()
      ..color = DuoTrapColors.grenadinePink.withValues(alpha: 0.45);
    const frontRects = [
      [0.03, 0.16, 0.17],
      [0.21, 0.18, 0.14],
      [0.41, 0.15, 0.12],
      [0.58, 0.17, 0.19],
      [0.77, 0.20, 0.15],
    ];
    for (var i = 0; i < frontRects.length; i++) {
      final b = frontRects[i];
      final left = size.width * b[0];
      final width = size.width * b[1];
      final height = size.height * b[2];
      final top = skylineBottom - height + 24;
      canvas.drawRect(
        Rect.fromLTWH(left, top, width, height + size.height * 0.6),
        frontPaint,
      );
      for (var row = 0; row < 3; row++) {
        for (var col = 0; col < 2; col++) {
          if ((row + col + i).isEven) {
            canvas.drawRect(
              Rect.fromLTWH(
                left + 10 + col * 14,
                top + 12 + row * 14,
                6,
                6,
              ),
              windowPaint,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
