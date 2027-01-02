/// Neutrale Gestaltung mit Frosted Glass in Hell und Dunkel (redesign-v2,
/// design.md Entscheidung 9). Werte aus den CSS-Variablen von
/// `openspec/design/app-mockup-v2.html`.
///
/// Flächen- und Balkenfarben entsprechen dem Mockup. Für Text gibt es je
/// Farbe eine `…Text`-Variante, die auf Hintergrund, Glas, Chip und
/// getönten Pills mindestens WCAG AA (4,5 : 1) erreicht; im Dunkelmodus ist
/// sie bis auf `text3` identisch, im Hellmodus leicht abgedunkelt.
library;

import 'package:flutter/material.dart';

/// Farben einer Ereignisart: Fläche (Pill-Tönung) und Text.
@immutable
class EventColor {
  const EventColor(this.fill, this.text);
  final Color fill;
  final Color text;

  static EventColor lerp(EventColor a, EventColor b, double t) =>
      EventColor(Color.lerp(a.fill, b.fill, t)!, Color.lerp(a.text, b.text, t)!);
}

@immutable
class RwColors extends ThemeExtension<RwColors> {
  const RwColors({
    required this.brightness,
    required this.bg,
    required this.blob1,
    required this.blob2,
    required this.blob3,
    required this.surface,
    required this.surface2,
    required this.sheet,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.text2,
    required this.text3,
    required this.grid,
    required this.chip,
    required this.rc,
    required this.rcSoft,
    required this.rcText,
    required this.ad,
    required this.adSoft,
    required this.adText,
    required this.up,
    required this.upText,
    required this.down,
    required this.downText,
    required this.nav,
    required this.banner,
    required this.bannerText,
    required this.scrim,
    required this.evGreen,
    required this.evBlue,
    required this.evCyan,
    required this.evPink,
    required this.evRed,
    required this.evGray,
  });

  final Brightness brightness;
  final Color bg;
  final Color blob1;
  final Color blob2;
  final Color blob3;

  /// Glas (Karten).
  final Color surface;

  /// Hervorgehobenes Glas (aktiver Segment-Tab, Ablesebox).
  final Color surface2;
  final Color sheet;
  final Color border;
  final Color borderStrong;
  final Color text;
  final Color text2;
  final Color text3;
  final Color grid;
  final Color chip;

  /// Quellfarben RevenueCat (Violett) und AdMob (Amber).
  final Color rc;
  final Color rcSoft;
  final Color rcText;
  final Color ad;
  final Color adSoft;
  final Color adText;

  /// Anstieg/Rückgang.
  final Color up;
  final Color upText;
  final Color down;
  final Color downText;

  /// Tönung der Navigation unter Symbolen und Beschriftungen: so kräftig, dass
  /// sie auch über einem voll gefüllten Chip oder Balken WCAG AA erreichen.
  final Color nav;
  final Color banner;
  final Color bannerText;
  final Color scrim;

  /// Ereignisfarben (immer zusätzlich mit Symbol und Text).
  final EventColor evGreen;
  final EventColor evBlue;
  final EventColor evCyan;
  final EventColor evPink;
  final EventColor evRed;
  final EventColor evGray;

  bool get isDark => brightness == Brightness.dark;

  /// [nav] in zwei Lagen: [navEdge] auf der ganzen Fläche, damit am Rand die
  /// Lichtbrechung zu sehen ist, [navCore] zusätzlich im Inneren.
  Color get navEdge => nav.withValues(alpha: 0.28);
  Color get navCore => nav.withValues(alpha: 1 - (1 - nav.a) / (1 - navEdge.a));

  /// Glas als deckende Fläche (Rückfall bei reduzierter Bewegung).
  Color get surfaceOpaque => Color.alphaBlend(surface, bg);

  /// Text auf einer gefüllten Quellfarbe (aktiver Chip).
  Color get onRc => isDark ? const Color(0xFF16112E) : Colors.white;
  Color get onAd => const Color(0xFF1A1406);

  static const dark = RwColors(
    brightness: Brightness.dark,
    bg: Color(0xFF0A0A0C),
    blob1: Color(0x387C6CF2), // rgba(124,108,242,.22)
    blob2: Color(0x1FFBBF24), // rgba(251,191,36,.12)
    blob3: Color(0x29787887), // rgba(120,120,135,.16)
    surface: Color(0x94202025), // rgba(32,32,37,.58)
    surface2: Color(0xB82E2E34), // rgba(46,46,52,.72)
    sheet: Color(0xEB1E1E22), // rgba(30,30,34,.92)
    border: Color(0x14FFFFFF), // rgba(255,255,255,.08)
    borderStrong: Color(0x24FFFFFF), // rgba(255,255,255,.14)
    text: Color(0xFFF4F4F6),
    text2: Color(0xFFA3A3AD),
    text3: Color(0xFF8E8E96), // Mockup #6E6E78 → AA
    grid: Color(0x12FFFFFF), // rgba(255,255,255,.07)
    chip: Color(0x12FFFFFF),
    rc: Color(0xFFA394FF),
    rcSoft: Color(0x29A394FF), // .16
    rcText: Color(0xFFA394FF),
    ad: Color(0xFFFBBF24),
    adSoft: Color(0x26FBBF24), // .15
    adText: Color(0xFFFBBF24),
    up: Color(0xFF4ADE80),
    upText: Color(0xFF4ADE80),
    down: Color(0xFFF87171),
    downText: Color(0xFFF87171),
    nav: Color(0xD6121215), // .84
    banner: Color(0xFFE9E9EC),
    bannerText: Color(0xFF3F3F46),
    scrim: Color(0x8C000000), // .55
    evGreen: EventColor(Color(0xFF4ADE80), Color(0xFF4ADE80)),
    evBlue: EventColor(Color(0xFF60A5FA), Color(0xFF60A5FA)),
    evCyan: EventColor(Color(0xFF22D3EE), Color(0xFF22D3EE)),
    evPink: EventColor(Color(0xFFF472B6), Color(0xFFF472B6)),
    evRed: EventColor(Color(0xFFF87171), Color(0xFFF87171)),
    evGray: EventColor(Color(0xFFA3A3AD), Color(0xFFA3A3AD)),
  );

  static const light = RwColors(
    brightness: Brightness.light,
    bg: Color(0xFFF2F2F5),
    blob1: Color(0x296D5AE6), // rgba(109,90,230,.16)
    blob2: Color(0x1FF59E0B), // rgba(245,158,11,.12)
    blob3: Color(0x2EA0A0AF), // rgba(160,160,175,.18)
    surface: Color(0x9EFFFFFF), // rgba(255,255,255,.62)
    surface2: Color(0xD9FFFFFF), // .85
    sheet: Color(0xF0FAFAFC), // .94
    border: Color(0x1214141E), // rgba(20,20,30,.07)
    borderStrong: Color(0x1F14141E), // .12
    text: Color(0xFF111114),
    text2: Color(0xFF5C5C68),
    text3: Color(0xFF696972), // Mockup #92929E → AA
    grid: Color(0x0F000000), // rgba(0,0,0,.06)
    chip: Color(0x0D14141E), // .05
    rc: Color(0xFF6D5AE6),
    rcSoft: Color(0x1F6D5AE6), // .12
    rcText: Color(0xFF6352D1),
    ad: Color(0xFFD98A06),
    adSoft: Color(0x1FD98A06), // .12
    adText: Color(0xFF945E04),
    up: Color(0xFF16A34A),
    upText: Color(0xFF107937),
    down: Color(0xFFDC2626),
    downText: Color(0xFFC22121),
    nav: Color(0xD6FFFFFF), // .84
    banner: Color(0xFFFFFFFF),
    bannerText: Color(0xFF3F3F46),
    scrim: Color(0x4714141E), // rgba(20,20,30,.28)
    evGreen: EventColor(Color(0xFF16A34A), Color(0xFF107535)),
    evBlue: EventColor(Color(0xFF2563EB), Color(0xFF225AD6)),
    evCyan: EventColor(Color(0xFF0891B2), Color(0xFF066E87)),
    evPink: EventColor(Color(0xFFDB2777), Color(0xFFB82164)),
    evRed: EventColor(Color(0xFFDC2626), Color(0xFFBD2121)),
    evGray: EventColor(Color(0xFF71717A), Color(0xFF65656D)),
  );

  static RwColors of(BuildContext context) => Theme.of(context).extension<RwColors>() ?? dark;

  @override
  RwColors copyWith() => this;

  @override
  RwColors lerp(RwColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return RwColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: c(bg, other.bg),
      blob1: c(blob1, other.blob1),
      blob2: c(blob2, other.blob2),
      blob3: c(blob3, other.blob3),
      surface: c(surface, other.surface),
      surface2: c(surface2, other.surface2),
      sheet: c(sheet, other.sheet),
      border: c(border, other.border),
      borderStrong: c(borderStrong, other.borderStrong),
      text: c(text, other.text),
      text2: c(text2, other.text2),
      text3: c(text3, other.text3),
      grid: c(grid, other.grid),
      chip: c(chip, other.chip),
      rc: c(rc, other.rc),
      rcSoft: c(rcSoft, other.rcSoft),
      rcText: c(rcText, other.rcText),
      ad: c(ad, other.ad),
      adSoft: c(adSoft, other.adSoft),
      adText: c(adText, other.adText),
      up: c(up, other.up),
      upText: c(upText, other.upText),
      down: c(down, other.down),
      downText: c(downText, other.downText),
      nav: c(nav, other.nav),
      banner: c(banner, other.banner),
      bannerText: c(bannerText, other.bannerText),
      scrim: c(scrim, other.scrim),
      evGreen: EventColor.lerp(evGreen, other.evGreen, t),
      evBlue: EventColor.lerp(evBlue, other.evBlue, t),
      evCyan: EventColor.lerp(evCyan, other.evCyan, t),
      evPink: EventColor.lerp(evPink, other.evPink, t),
      evRed: EventColor.lerp(evRed, other.evRed, t),
      evGray: EventColor.lerp(evGray, other.evGray, t),
    );
  }
}

/// Kurzzugriff `context.rw`.
extension RwColorsContext on BuildContext {
  RwColors get rw => RwColors.of(this);
}

/// Kontrastverhältnis nach WCAG 2.x (für Tests und Prüfungen).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? RwColors.dark : RwColors.light;
  final surfaceOpaque = c.surfaceOpaque;
  final scheme = ColorScheme(
    brightness: brightness,
    surface: c.bg,
    onSurface: c.text,
    surfaceContainerLowest: c.bg,
    surfaceContainerLow: surfaceOpaque,
    surfaceContainer: surfaceOpaque,
    surfaceContainerHigh: Color.alphaBlend(c.surface2, c.bg),
    surfaceContainerHighest: Color.alphaBlend(c.surface2, c.bg),
    onSurfaceVariant: c.text2,
    // Neutrale Akzente: gefüllte Elemente in Textfarbe (wie aktive Chips im Mockup).
    primary: c.text,
    onPrimary: c.bg,
    primaryContainer: Color.alphaBlend(c.chip, surfaceOpaque),
    onPrimaryContainer: c.text,
    secondary: c.rc,
    onSecondary: c.onRc,
    tertiary: c.ad,
    onTertiary: c.onAd,
    error: c.downText,
    onError: Colors.white,
    outline: c.borderStrong,
    outlineVariant: c.border,
    shadow: Colors.black,
    scrim: c.scrim,
    inverseSurface: c.text,
    onInverseSurface: c.bg,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: brightness);
  final text = base.textTheme.apply(bodyColor: c.text, displayColor: c.text);
  return base.copyWith(
    extensions: [c],
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: c.bg,
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelSmall: text.labelSmall?.copyWith(color: c.text3, letterSpacing: 0.4),
      bodySmall: text.bodySmall?.copyWith(color: c.text2),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600, color: c.text),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: c.border),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.sheet,
      modalBackgroundColor: c.sheet,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.text3.withValues(alpha: 0.5),
      modalBarrierColor: c.scrim,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Color.alphaBlend(c.sheet, c.bg),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      barrierColor: c.scrim,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: c.surface,
      selectedColor: c.text,
      disabledColor: c.chip,
      side: BorderSide(color: c.border),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(color: c.text, fontSize: 13.5, fontWeight: FontWeight.w500),
      secondaryLabelStyle: TextStyle(color: c.bg, fontSize: 13.5, fontWeight: FontWeight.w600),
      checkmarkColor: c.bg,
      showCheckmark: false,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
        side: WidgetStatePropertyAll(BorderSide(color: c.border)),
        backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.surface2 : c.chip),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.text3
              : s.contains(WidgetState.selected)
              ? c.text
              : c.text2,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.text,
        foregroundColor: c.bg,
        minimumSize: const Size(44, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.text,
        minimumSize: const Size(44, 48),
        side: BorderSide(color: c.borderStrong),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: c.text, minimumSize: const Size(44, 44)),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: c.text, minimumSize: const Size(44, 44)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.up : c.chip),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.transparent : c.border,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.text2, linearTrackColor: c.chip),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.text2),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.border, space: 1),
    listTileTheme: ListTileThemeData(minVerticalPadding: 10, iconColor: c.text2, textColor: c.text),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.text,
      contentTextStyle: TextStyle(color: c.bg),
      behavior: SnackBarBehavior.floating,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}

/// Markenfarben des App-Logos (unabhängig vom Erscheinungsbild),
/// aus `openspec/design/icons/RevenueWatch.svg`.
const logoRed = Color(0xFFE94037);
const logoGold = Color(0xFFFABB10);
const logoCoral = Color(0xFFF3605E);
const logoBlue = Color(0xFF427FEA);

/// Kachelhintergrund des App-Icons.
const logoBackground = Color(0xFF12223B);

/// Hintergrund mit drei weichen Farbschleiern (Violett, Amber, Grau).
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    Widget blob(Alignment center, double radius, Color color, Widget child) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(center: center, radius: radius, colors: [color, color.withValues(alpha: 0)]),
      ),
      child: child,
    );
    return ColoredBox(
      color: c.bg,
      child: blob(
        const Alignment(0.7, -0.88),
        0.75,
        c.blob1,
        blob(const Alignment(-0.84, -0.16), 0.7, c.blob2, blob(const Alignment(0.4, 0.7), 0.85, c.blob3, child)),
      ),
    );
  }
}
