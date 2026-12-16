import 'package:flutter/material.dart';

/// Bold 2-color Bunker Reactor palette:
/// - Obsidian Black: `#0A0A0E`
/// - Electric Amber: `#FF9F1C`
class DuoTrapColors {
  DuoTrapColors._();

  static const Color black = Color(0xFF0A0A0E);
  static const Color amber = Color(0xFFFF9F1C);

  static final Color amberSoft = amber.withValues(alpha: 0.14);
  static final Color amberMuted = amber.withValues(alpha: 0.70);
  static final Color amberBorder = amber.withValues(alpha: 0.36);
  static final Color blackMuted = black.withValues(alpha: 0.74);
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
      id: 'amber',
      defaultName: 'Team Amber',
      fillColor: DuoTrapColors.amber,
      borderColor: DuoTrapColors.amber,
      foregroundColor: DuoTrapColors.black,
    ),
    const TeamStylePreset(
      id: 'obsidian',
      defaultName: 'Team Obsidian',
      fillColor: DuoTrapColors.black,
      borderColor: DuoTrapColors.amber,
      foregroundColor: DuoTrapColors.amber,
    ),
    TeamStylePreset(
      id: 'reactor',
      defaultName: 'Team Reactor',
      fillColor: DuoTrapColors.amberSoft,
      borderColor: DuoTrapColors.amber,
      foregroundColor: DuoTrapColors.amber,
    ),
    TeamStylePreset(
      id: 'forge',
      defaultName: 'Team Forge',
      fillColor: DuoTrapColors.amber.withValues(alpha: 0.84),
      borderColor: DuoTrapColors.black,
      foregroundColor: DuoTrapColors.black,
    ),
    TeamStylePreset(
      id: 'bunker',
      defaultName: 'Team Bunker',
      fillColor: DuoTrapColors.black,
      borderColor: DuoTrapColors.amberMuted,
      foregroundColor: DuoTrapColors.amber,
    ),
    const TeamStylePreset(
      id: 'apex',
      defaultName: 'Team Apex',
      fillColor: DuoTrapColors.amber,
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
    primary: DuoTrapColors.amber,
    onPrimary: DuoTrapColors.black,
    secondary: DuoTrapColors.amber,
    onSecondary: DuoTrapColors.black,
    error: DuoTrapColors.amber,
    onError: DuoTrapColors.black,
    surface: DuoTrapColors.black,
    onSurface: DuoTrapColors.amber,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DuoTrapColors.black,
    canvasColor: DuoTrapColors.black,
    appBarTheme: const AppBarTheme(
      backgroundColor: DuoTrapColors.black,
      foregroundColor: DuoTrapColors.amber,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: DuoTrapColors.amber,
        fontSize: 20,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.2,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: DuoTrapColors.amberBorder,
      thickness: 1.5,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: DuoTrapColors.amber,
        foregroundColor: DuoTrapColors.black,
        disabledBackgroundColor: DuoTrapColors.amberSoft,
        disabledForegroundColor: DuoTrapColors.amberMuted,
        elevation: 0,
        minimumSize: const Size.fromHeight(58),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 17,
          letterSpacing: 0.9,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DuoTrapColors.amber,
        side: const BorderSide(color: DuoTrapColors.amber, width: 2.2),
        minimumSize: const Size.fromHeight(58),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 17,
          letterSpacing: 0.9,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DuoTrapColors.amber,
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DuoTrapColors.black,
      hintStyle: TextStyle(color: DuoTrapColors.amberMuted),
      labelStyle: const TextStyle(
        color: DuoTrapColors.amber,
        fontWeight: FontWeight.w800,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: DuoTrapColors.amber, width: 1.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: DuoTrapColors.amber, width: 2.6),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: DuoTrapColors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: DuoTrapColors.amber, width: 2.2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DuoTrapColors.amber,
      contentTextStyle: const TextStyle(
        color: DuoTrapColors.black,
        fontWeight: FontWeight.w900,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
