/// Midnight-Glass-Gestaltung, übernommen aus `poc/static/dark-glass.css`.
library;

import 'package:flutter/material.dart';

abstract final class Palette {
  static const bg = Color(0xFF080D16);
  static const paper = Color(0xFF172235);
  static const paperDeep = Color(0xFF0E1828);
  static const ink = Color(0xFFF0F5FB);
  static const muted = Color(0xFFA6B6C9);
  static const line = Color(0x29B7D1EF); // rgba(183,209,239,.16)
  static const mint = Color(0xFF84E7CF);
  static const violet = Color(0xFFB4ABFF);
  static const blue = Color(0xFF99C7FF);
  static const peach = Color(0xFFEDAA78);
  static const glass = Color(0xD9111A29); // rgba(17,26,41,.85)
  static const danger = Color(0xFFFFB1BA);
  static const warning = Color(0xFFEFC08E);
  static const success = Color(0xFF98E9C9);

  /// Ereignisfarben (immer zusätzlich mit Textlabel).
  static const eventRenewal = Color(0xFF98E9C9);
  static const eventInitial = Color(0xFFA7CDFF);
  static const eventOneTime = Color(0xFFEFC08E);
  static const eventChange = Color(0xFFCAB5FF);
  static const eventRefund = Color(0xFFFFB1BA);
  static const eventUnknown = Color(0xFFB9C3D1);
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    surface: Palette.bg,
    onSurface: Palette.ink,
    surfaceContainerLowest: Palette.bg,
    surfaceContainerLow: Palette.paperDeep,
    surfaceContainer: Palette.paper,
    surfaceContainerHigh: Color(0xFF19283A),
    surfaceContainerHighest: Color(0xFF1F2F45),
    onSurfaceVariant: Palette.muted,
    primary: Palette.mint,
    onPrimary: Color(0xFF06231C),
    primaryContainer: Color(0xFF16443A),
    onPrimaryContainer: Color(0xFFB5F3E7),
    secondary: Palette.violet,
    onSecondary: Color(0xFF1C1640),
    tertiary: Palette.peach,
    onTertiary: Color(0xFF3A1E08),
    error: Palette.danger,
    onError: Color(0xFF3B0A12),
    outline: Color(0xFF42516A),
    outlineVariant: Palette.line,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: Brightness.dark);
  final text = base.textTheme.apply(bodyColor: Palette.ink, displayColor: Palette.ink);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelSmall: text.labelSmall?.copyWith(color: Palette.muted, letterSpacing: 0.4),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: Palette.glass,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Palette.line),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xF20B1220),
      indicatorColor: Palette.mint.withValues(alpha: 0.18),
      surfaceTintColor: Colors.transparent,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 11.5,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? Palette.mint : Palette.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? Palette.mint : Palette.muted),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Palette.paperDeep,
      selectedColor: Palette.mint.withValues(alpha: 0.2),
      side: const BorderSide(color: Palette.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: const TextStyle(color: Palette.ink, fontSize: 13),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
        side: const WidgetStatePropertyAll(BorderSide(color: Palette.line)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Palette.mint.withValues(alpha: 0.18) : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Palette.mint : Palette.ink,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        side: const BorderSide(color: Palette.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(44, 44))),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size(44, 44))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.paperDeep,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Palette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Palette.line),
      ),
    ),
    dividerTheme: const DividerThemeData(color: Palette.line, space: 1),
    listTileTheme: const ListTileThemeData(minVerticalPadding: 10, iconColor: Palette.muted),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}

/// Hintergrund mit den beiden weichen Farbschleiern des PoC.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    // Gradient ersetzt in BoxDecoration die Farbe → eigene opake Grundfläche.
    color: Palette.bg,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.8, -1),
          radius: 1.2,
          colors: [Color(0x304B4387), Color(0x00080D16)],
        ),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.7, -0.3),
            radius: 1.1,
            colors: [Color(0x21177985), Color(0x00080D16)],
          ),
        ),
        child: child,
      ),
    ),
  );
}

/// Glasfläche (Karte) mit Linie und Rundung.
class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: padding, child: child),
  );
}
