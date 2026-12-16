import 'package:flutter/material.dart';

/// Restrained, airy white mobile game palette:
/// - Clean white surfaces (`#F6F7FB` / `#FFFFFF`)
/// - Royal Blue (`#2B59FF`) primary accent
/// - Coral Red (`#E8544E`) alert/heist accent
class DuoTrapColors {
  DuoTrapColors._();

  static const Color canvas = Color(0xFFF6F7FB);
  static const Color card = Color(0xFFFFFFFF);
  static const Color inputFill = Color(0xFFF0F3FA);

  static const Color primary = Color(0xFF2B59FF);
  static const Color primaryDeep = Color(0xFF1F45D8);
  static const Color primarySoft = Color(0xFFEEF2FF);

  static const Color coral = Color(0xFFE8544E);
  static const Color coralSoft = Color(0xFFFFF0EF);

  static const Color ink = Color(0xFF191D32);
  static const Color muted = Color(0xFF6B7394);
  static const Color border = Color(0xFFE6EAF5);
  static const Color shadow = Color(0x101E2B64);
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
    required this.icon,
    required this.tint,
    required this.softTint,
  });

  final String id;
  final IconData icon;
  final Color tint;
  final Color softTint;
}

class DuoTrapCatalog {
  DuoTrapCatalog._();

  static const List<TeamStylePreset> teamStyles = [
    TeamStylePreset(
      id: 'blue',
      defaultName: 'Team Blue',
      fillColor: DuoTrapColors.primarySoft,
      borderColor: DuoTrapColors.primary,
      foregroundColor: DuoTrapColors.primary,
    ),
    TeamStylePreset(
      id: 'coral',
      defaultName: 'Team Coral',
      fillColor: DuoTrapColors.coralSoft,
      borderColor: DuoTrapColors.coral,
      foregroundColor: DuoTrapColors.coral,
    ),
    TeamStylePreset(
      id: 'slate',
      defaultName: 'Team Slate',
      fillColor: DuoTrapColors.inputFill,
      borderColor: DuoTrapColors.ink,
      foregroundColor: DuoTrapColors.ink,
    ),
    TeamStylePreset(
      id: 'mint',
      defaultName: 'Team Wave',
      fillColor: DuoTrapColors.primarySoft,
      borderColor: DuoTrapColors.primaryDeep,
      foregroundColor: DuoTrapColors.primaryDeep,
    ),
    TeamStylePreset(
      id: 'violet',
      defaultName: 'Team Pulse',
      fillColor: DuoTrapColors.coralSoft,
      borderColor: DuoTrapColors.ink,
      foregroundColor: DuoTrapColors.ink,
    ),
    TeamStylePreset(
      id: 'gold',
      defaultName: 'Team Spark',
      fillColor: DuoTrapColors.card,
      borderColor: DuoTrapColors.primary,
      foregroundColor: DuoTrapColors.primary,
    ),
  ];

  static const List<TeamIconOption> teamIcons = [
    TeamIconOption(id: 'bolt', label: 'Bolt', icon: Icons.bolt_rounded),
    TeamIconOption(id: 'shield', label: 'Shield', icon: Icons.shield_rounded),
    TeamIconOption(id: 'moon', label: 'Moon', icon: Icons.nightlight_round),
    TeamIconOption(id: 'hexagon', label: 'Hex', icon: Icons.hexagon_rounded),
    TeamIconOption(id: 'star', label: 'Star', icon: Icons.auto_awesome_rounded),
    TeamIconOption(
      id: 'flame',
      label: 'Flame',
      icon: Icons.local_fire_department_rounded,
    ),
    TeamIconOption(id: 'diamond', label: 'Gem', icon: Icons.diamond_rounded),
    TeamIconOption(id: 'compass', label: 'Radar', icon: Icons.radar_rounded),
  ];

  static const List<AvatarOption> avatars = [
    AvatarOption(
      id: 'fox',
      icon: Icons.pets_rounded,
      tint: DuoTrapColors.coral,
      softTint: DuoTrapColors.coralSoft,
    ),
    AvatarOption(
      id: 'owl',
      icon: Icons.visibility_rounded,
      tint: DuoTrapColors.primary,
      softTint: DuoTrapColors.primarySoft,
    ),
    AvatarOption(
      id: 'wolf',
      icon: Icons.shield_moon_rounded,
      tint: DuoTrapColors.primary,
      softTint: DuoTrapColors.primarySoft,
    ),
    AvatarOption(
      id: 'cat',
      icon: Icons.bolt_rounded,
      tint: DuoTrapColors.coral,
      softTint: DuoTrapColors.coralSoft,
    ),
    AvatarOption(
      id: 'raven',
      icon: Icons.flight_takeoff_rounded,
      tint: DuoTrapColors.primary,
      softTint: DuoTrapColors.primarySoft,
    ),
    AvatarOption(
      id: 'bear',
      icon: Icons.emoji_nature_rounded,
      tint: DuoTrapColors.coral,
      softTint: DuoTrapColors.coralSoft,
    ),
    AvatarOption(
      id: 'viper',
      icon: Icons.track_changes_rounded,
      tint: DuoTrapColors.primary,
      softTint: DuoTrapColors.primarySoft,
    ),
    AvatarOption(
      id: 'hawk',
      icon: Icons.explore_rounded,
      tint: DuoTrapColors.coral,
      softTint: DuoTrapColors.coralSoft,
    ),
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
    brightness: Brightness.light,
    primary: DuoTrapColors.primary,
    onPrimary: DuoTrapColors.card,
    secondary: DuoTrapColors.coral,
    onSecondary: DuoTrapColors.card,
    error: DuoTrapColors.coral,
    onError: DuoTrapColors.card,
    surface: DuoTrapColors.card,
    onSurface: DuoTrapColors.ink,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DuoTrapColors.canvas,
    canvasColor: DuoTrapColors.canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: DuoTrapColors.canvas,
      foregroundColor: DuoTrapColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: DuoTrapColors.ink,
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: DuoTrapColors.border,
      thickness: 1,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: DuoTrapColors.primary,
        foregroundColor: DuoTrapColors.card,
        disabledBackgroundColor: DuoTrapColors.border,
        disabledForegroundColor: DuoTrapColors.muted,
        elevation: 0,
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: DuoTrapColors.card,
        foregroundColor: DuoTrapColors.ink,
        side: const BorderSide(color: DuoTrapColors.border, width: 1.5),
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DuoTrapColors.primary,
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DuoTrapColors.inputFill,
      hintStyle: const TextStyle(color: DuoTrapColors.muted),
      labelStyle: const TextStyle(
        color: DuoTrapColors.muted,
        fontWeight: FontWeight.w700,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: DuoTrapColors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: DuoTrapColors.primary, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: DuoTrapColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DuoTrapColors.ink,
      contentTextStyle: const TextStyle(
        color: DuoTrapColors.card,
        fontWeight: FontWeight.w700,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
