import 'package:flutter/material.dart';

/// Bold 2-color game palette:
/// - Jet Black: `#09090B`
/// - Electric Volt: `#D8FF00`
class DuoTrapColors {
  DuoTrapColors._();

  static const Color black = Color(0xFF09090B);
  static const Color volt = Color(0xFFD8FF00);

  // Subtle alpha-derived variants strictly from the two base colors.
  static final Color blackSurface = volt.withValues(alpha: 0.07);
  static final Color voltSoft = volt.withValues(alpha: 0.14);
  static final Color voltMuted = volt.withValues(alpha: 0.68);
  static final Color voltBorder = volt.withValues(alpha: 0.35);
  static final Color blackMuted = black.withValues(alpha: 0.72);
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
  const TeamIconOption({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

class AvatarOption {
  const AvatarOption({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

class DuoTrapCatalog {
  DuoTrapCatalog._();

  static final List<TeamStylePreset> teamStyles = [
    const TeamStylePreset(
      id: 'volt',
      defaultName: 'Team Volt',
      fillColor: DuoTrapColors.volt,
      borderColor: DuoTrapColors.volt,
      foregroundColor: DuoTrapColors.black,
    ),
    const TeamStylePreset(
      id: 'blackout',
      defaultName: 'Team Blackout',
      fillColor: DuoTrapColors.black,
      borderColor: DuoTrapColors.volt,
      foregroundColor: DuoTrapColors.volt,
    ),
    TeamStylePreset(
      id: 'surge',
      defaultName: 'Team Surge',
      fillColor: DuoTrapColors.voltSoft,
      borderColor: DuoTrapColors.volt,
      foregroundColor: DuoTrapColors.volt,
    ),
    TeamStylePreset(
      id: 'strike',
      defaultName: 'Team Strike',
      fillColor: DuoTrapColors.volt.withValues(alpha: 0.85),
      borderColor: DuoTrapColors.black,
      foregroundColor: DuoTrapColors.black,
    ),
    TeamStylePreset(
      id: 'pulse',
      defaultName: 'Team Pulse',
      fillColor: DuoTrapColors.black,
      borderColor: DuoTrapColors.voltMuted,
      foregroundColor: DuoTrapColors.volt,
    ),
    const TeamStylePreset(
      id: 'apex',
      defaultName: 'Team Apex',
      fillColor: DuoTrapColors.volt,
      borderColor: DuoTrapColors.black,
      foregroundColor: DuoTrapColors.black,
    ),
  ];

  static const List<TeamIconOption> teamIcons = [
    TeamIconOption(id: 'bolt', label: 'Bolt', icon: Icons.bolt_rounded),
    TeamIconOption(id: 'shield', label: 'Shield', icon: Icons.shield_rounded),
    TeamIconOption(id: 'moon', label: 'Moon', icon: Icons.nightlight_round),
    TeamIconOption(id: 'hexagon', label: 'Hex', icon: Icons.hexagon_rounded),
    TeamIconOption(id: 'star', label: 'Star', icon: Icons.auto_awesome),
    TeamIconOption(
      id: 'flame',
      label: 'Flare',
      icon: Icons.local_fire_department_rounded,
    ),
    TeamIconOption(id: 'diamond', label: 'Prism', icon: Icons.diamond_rounded),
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
    primary: DuoTrapColors.volt,
    onPrimary: DuoTrapColors.black,
    secondary: DuoTrapColors.volt,
    onSecondary: DuoTrapColors.black,
    error: DuoTrapColors.volt,
    onError: DuoTrapColors.black,
    surface: DuoTrapColors.black,
    onSurface: DuoTrapColors.volt,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DuoTrapColors.black,
    canvasColor: DuoTrapColors.black,
    appBarTheme: const AppBarTheme(
      backgroundColor: DuoTrapColors.black,
      foregroundColor: DuoTrapColors.volt,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: DuoTrapColors.volt,
        fontSize: 20,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.0,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: DuoTrapColors.voltBorder,
      thickness: 1.5,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: DuoTrapColors.volt,
        foregroundColor: DuoTrapColors.black,
        disabledBackgroundColor: DuoTrapColors.voltSoft,
        disabledForegroundColor: DuoTrapColors.voltMuted,
        elevation: 0,
        minimumSize: const Size.fromHeight(56),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 17,
          letterSpacing: 0.8,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DuoTrapColors.volt,
        side: const BorderSide(color: DuoTrapColors.volt, width: 2.2),
        minimumSize: const Size.fromHeight(56),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 17,
          letterSpacing: 0.8,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DuoTrapColors.volt,
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DuoTrapColors.black,
      hintStyle: TextStyle(color: DuoTrapColors.voltMuted),
      labelStyle: const TextStyle(
        color: DuoTrapColors.volt,
        fontWeight: FontWeight.w700,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: DuoTrapColors.volt, width: 1.6),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: DuoTrapColors.volt, width: 2.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: DuoTrapColors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: DuoTrapColors.volt, width: 2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DuoTrapColors.volt,
      contentTextStyle: const TextStyle(
        color: DuoTrapColors.black,
        fontWeight: FontWeight.w900,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
