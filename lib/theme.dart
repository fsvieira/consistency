import 'package:flutter/material.dart';

/// Warm orange seed that keeps the old app's orange clue identity.
const Color kSeedColor = Color(0xFFFF7A3D);

/// Background gradient of the casual-modern light look.
const List<Color> kBackgroundGradient = [
  Color(0xFFFFD9B8), // peach
  Color(0xFFFFF2E2), // cream
  Color(0xFFFFFFFF), // white
];

const Color kTextBrown = Color(0xFF5A3426);
const Color kSelectionTeal = Color(0xFF1F7A74);
const Color kErrorRed = Color(0xFFC8453C);
const Color kHintAmber = Color(0xFFFFC98A);
const List<Color> kBoardRowColors = [
  Color(0xFFFFEBD9), // pêssego claro
  Color(0xFFE8F0E0), // sálvia clara
  Color(0xFFE3EDF3), // azul-pálido
  Color(0xFFEFE9F6), // lilás claro
];
const Color kBoardGridLine = Color(0xFFD9B894);

/// Builds the app-wide Material 3 light theme.
ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: kSeedColor).copyWith(
  onSurface: kTextBrown,
  onSurfaceVariant: kTextBrown.withValues(alpha: 0.66),
);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: 'Nunito',
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      iconTheme: IconThemeData(color: scheme.primary),
    ),
    cardTheme: CardThemeData(
      elevation: 1,
      shadowColor: kSeedColor.withValues(alpha: 0.25),
      color: Colors.white.withValues(alpha: 0.92),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0x22000000),
      thickness: 1,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white.withValues(alpha: 0.9),
      selectedColor: scheme.primaryContainer,
      side: BorderSide(color: scheme.primary.withValues(alpha: 0.4)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : Colors.white.withValues(alpha: 0.85),
        ),
        foregroundColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurfaceVariant,
        ),
        side: WidgetStateProperty.all(
          BorderSide(color: scheme.primary.withValues(alpha: 0.35)),
        ),
      ),
    ),
  );
}