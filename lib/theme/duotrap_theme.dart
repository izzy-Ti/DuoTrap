import 'package:flutter/material.dart';

/// Restrained editorial tabletop-game palette:
/// Paper canvas, pure cards, deep charcoal ink, warm stone grey, and ONE vermilion accent.
class DuoTrapColors {
  DuoTrapColors._();

  static const Color canvas = Color(0xFFFAF9F5);
  static const Color card = Color(0xFFFFFFFF);
  static const Color inputFill = Color(0xFFF2F0EA);

  // Single signature chromatic accent: Signal Vermilion
  static const Color primary = Color(0xFFE03E2D);
  static const Color primaryDeep = Color(0xFFB82E20);
  static const Color primarySoft = Color(0xFFFDECE9);

  // Kept as semantic alias for danger/steal/imposter emphasis (same single accent family)
  static const Color coral = primary;
  static const Color coralSoft = primarySoft;

  static const Color ink = Color(0xFF141417);
  static const Color muted = Color(0xFF6E6E75);
  static const Color border = Color(0xFFE5E3DC);
  static const Color shadow = Color(0x00000000);
}

class TeamStylePreset {
  const TeamStylePreset({
    required this.id,
    required this.label,
    required this.color,
    required this.tint,
    required this.defaultName,
  });

  final String id;
  final String label;
  final Color color;
  final Color tint;
  final String defaultName;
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
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

class DuoTrapCatalog {
  DuoTrapCatalog._();

  // Internal style IDs ('blue', 'coral', 'mint', 'violet', 'gold', 'sky') remain intact
  // for protocol compatibility while rendering strictly in our monochrome + vermilion palette.
  static const List<TeamStylePreset> teamStyles = [
    TeamStylePreset(
      id: 'blue',
      label: 'Ink',
      color: DuoTrapColors.ink,
      tint: DuoTrapColors.inputFill,
      defaultName: 'Team Ink',
    ),
    TeamStylePreset(
      id: 'coral',
      label: 'Red',
      color: DuoTrapColors.primary,
      tint: DuoTrapColors.primarySoft,
      defaultName: 'Team Red',
    ),
    TeamStylePreset(
      id: 'mint',
      label: 'Slate',
      color: Color(0xFF2B2B31),
      tint: DuoTrapColors.inputFill,
      defaultName: 'Team Slate',
    ),
    TeamStylePreset(
      id: 'violet',
      label: 'Rust',
      color: DuoTrapColors.primaryDeep,
      tint: DuoTrapColors.primarySoft,
      defaultName: 'Team Rust',
    ),
    TeamStylePreset(
      id: 'gold',
      label: 'Stone',
      color: Color(0xFF4A4A52),
      tint: DuoTrapColors.inputFill,
      defaultName: 'Team Stone',
    ),
    TeamStylePreset(
      id: 'sky',
      label: 'Flare',
      color: DuoTrapColors.primary,
      tint: DuoTrapColors.primarySoft,
      defaultName: 'Team Flare',
    ),
  ];

  static const List<TeamIconOption> teamIcons = [
    TeamIconOption(id: 'shield', label: 'Shield', icon: Icons.shield_outlined),
    TeamIconOption(id: 'bolt', label: 'Bolt', icon: Icons.bolt_rounded),
    TeamIconOption(id: 'flare', label: 'Star', icon: Icons.star_outline_rounded),
    TeamIconOption(id: 'rocket', label: 'Diamond', icon: Icons.diamond_outlined),
    TeamIconOption(id: 'crown', label: 'Hex', icon: Icons.hexagon_outlined),
    TeamIconOption(id: 'planet', label: 'Circle', icon: Icons.radio_button_checked_rounded),
  ];

  static const List<AvatarOption> avatars = [
    AvatarOption(
      id: 'fox',
      label: 'Fox',
      icon: Icons.pets_rounded,
      color: DuoTrapColors.ink,
    ),
    AvatarOption(
      id: 'owl',
      label: 'Owl',
      icon: Icons.visibility_outlined,
      color: DuoTrapColors.ink,
    ),
    AvatarOption(
      id: 'wolf',
      label: 'Wolf',
      icon: Icons.change_history_rounded,
      color: DuoTrapColors.primary,
    ),
    AvatarOption(
      id: 'lynx',
      label: 'Lynx',
      icon: Icons.bolt_rounded,
      color: DuoTrapColors.ink,
    ),
    AvatarOption(
      id: 'bear',
      label: 'Bear',
      icon: Icons.square_outlined,
      color: DuoTrapColors.ink,
    ),
    AvatarOption(
      id: 'hawk',
      label: 'Hawk',
      icon: Icons.navigation_outlined,
      color: DuoTrapColors.primary,
    ),
  ];

  static TeamStylePreset styleFor(String colorId) {
    return teamStyles.firstWhere(
      (s) => s.id == colorId,
      orElse: () => teamStyles.first,
    );
  }

  static TeamIconOption teamIconFor(String iconId) {
    return teamIcons.firstWhere(
      (i) => i.id == iconId,
      orElse: () => teamIcons.first,
    );
  }

  static AvatarOption avatarFor(String avatarId) {
    return avatars.firstWhere(
      (a) => a.id == avatarId,
      orElse: () => avatars.first,
    );
  }
}

ThemeData buildDuoTrapTheme() {
  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: DuoTrapColors.ink,
    onPrimary: Colors.white,
    secondary: DuoTrapColors.primary,
    onSecondary: Colors.white,
    error: DuoTrapColors.primary,
    onError: Colors.white,
    surface: DuoTrapColors.card,
    onSurface: DuoTrapColors.ink,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DuoTrapColors.canvas,
    canvasColor: DuoTrapColors.canvas,
    dividerColor: DuoTrapColors.border,
    dividerTheme: const DividerThemeData(
      color: DuoTrapColors.border,
      thickness: 1,
      space: 1,
    ),
    fontFamilyFallback: const [
      'Nyala',
      'Ebrima',
      'Noto Sans Ethiopic',
      'Abyssinica SIL',
      'sans-serif',
    ],
    appBarTheme: const AppBarTheme(
      backgroundColor: DuoTrapColors.canvas,
      foregroundColor: DuoTrapColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: DuoTrapColors.ink,
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DuoTrapColors.card,
      hintStyle: const TextStyle(color: DuoTrapColors.muted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: DuoTrapColors.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: DuoTrapColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: DuoTrapColors.ink, width: 2),
      ),
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        color: DuoTrapColors.ink,
        fontSize: 34,
        fontWeight: FontWeight.w900,
        letterSpacing: -1.1,
        height: 1.05,
      ),
      headlineMedium: TextStyle(
        color: DuoTrapColors.ink,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      titleLarge: TextStyle(
        color: DuoTrapColors.ink,
        fontSize: 17,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
      bodyLarge: TextStyle(
        color: DuoTrapColors.ink,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: TextStyle(
        color: DuoTrapColors.muted,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
