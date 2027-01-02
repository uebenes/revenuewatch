/// Glasflächen: [GlassCard] ist eine halbtransparente Fläche mit Linie und
/// Rundung, [GlassLens] das Liquid Glass von Navigation und
/// Kopf-Schaltflächen. Bei „Bewegung reduzieren“ sind beide deckend.
library;

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

import '../../core/theme.dart';

/// Deckende Fläche statt Glas (reduzierte Bewegung).
bool glassOpaque(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Einmal vor dem ersten Glas aufrufen: Ohne Impeller zeichnet das Paket Glas
/// ohne Brechung, statt den Hintergrund fortlaufend aufzunehmen.
void configureGlass() => LiquidGlassEngine.liteGlassOnSkia = true;

/// Liquid-Glass-Fläche mit Lichtkante in einer von drei Stufen:
/// deckend („Bewegung reduzieren“), Glas ohne Brechung (Lite Glass) oder Linse
/// mit Brechung. Ohne Shader-Unterstützung fällt das Paket selbst auf Lite
/// Glass zurück.
class GlassLens extends StatelessWidget {
  const GlassLens({
    super.key,
    required this.radius,
    required this.tint,
    this.coreTint,
    this.coreInsets = EdgeInsets.zero,
    this.lite = false,
    required this.child,
  });

  final double radius;

  /// Tönung der ganzen Fläche.
  final Color tint;

  /// Zusätzliche Tönung innerhalb von [coreInsets], wenn der Inhalt mehr
  /// Kontrast braucht, als der brechende Rand verträgt.
  final Color? coreTint;

  /// Randstreifen ohne [coreTint]; der Inhalt muss innerhalb liegen.
  final EdgeInsets coreInsets;

  /// Lite Glass erzwingen. In Listen gilt es immer: Androids Overscroll
  /// zeichnet die Liste in eine eigene Textur, in der eine Linse Schwarz läse.
  final bool lite;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    final corners = BorderRadius.circular(radius);
    final border = Border.all(color: c.border);
    if (glassOpaque(context)) {
      return DecoratedBox(
        decoration: BoxDecoration(color: c.surfaceOpaque, border: border, borderRadius: corners),
        child: ClipRRect(borderRadius: corners, child: child),
      );
    }
    return LiquidGlassLens(
      style: LiquidGlassStyle(
        shape: LiquidGlassShape.roundedRectangle(cornerRadius: radius),
        color: tint,
        blur: 4,
        refractionIndex: 1.25,
        refractionWidth: 16,
        liteGlass: lite || Scrollable.maybeOf(context) != null,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(border: border, borderRadius: corners),
        child: coreTint == null ? child : CustomPaint(painter: _CorePainter(coreTint!, coreInsets, radius), child: child),
      ),
    );
  }
}

/// Kern-Tönung mit weichem Übergang nach außen.
class _CorePainter extends CustomPainter {
  const _CorePainter(this.color, this.insets, this.radius);
  final Color color;
  final EdgeInsets insets;
  final double radius;

  static const _soft = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    // Um zwei Sigma nach außen versetzt: Ab [insets] gilt die volle Tönung.
    final core = insets.deflateRect(Offset.zero & size).inflate(2 * _soft);
    canvas.drawRRect(
      RRect.fromRectAndRadius(core, Radius.circular(radius)),
      Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _soft),
    );
  }

  @override
  bool shouldRepaint(_CorePainter old) => old.color != color || old.insets != insets || old.radius != radius;
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.onTap,
    this.color,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;

  /// Abweichende Glasfarbe (z. B. `surface2`).
  final Color? color;

  /// Inhalt auf die Rundung zuschneiden (Listen mit Trennlinien).
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    final opaque = glassOpaque(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: c.border),
    );
    final fill = color ?? c.surface;
    return Material(
      key: const ValueKey('glass-card'),
      color: opaque ? Color.alphaBlend(fill, c.bg) : fill,
      shape: shape,
      clipBehavior: clip || onTap != null ? Clip.antiAlias : Clip.none,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );
  }
}

/// Runde Glas-Schaltfläche im Kopf (40 dp sichtbar, 44 dp Trefferfläche).
class RoundGlassButton extends StatelessWidget {
  const RoundGlassButton({super.key, required this.icon, required this.tooltip, required this.onPressed});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onPressed,
          radius: 24,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: GlassLens(
                radius: 20,
                tint: c.surface,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(icon, size: 20, color: onPressed == null ? c.text3 : c.text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Abschnittsüberschrift („ZEITRÄUME“).
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(4, 22, 4, 10),
    this.uppercase = true,
  });
  final String text;
  final EdgeInsetsGeometry padding;

  /// Großbuchstaben wie im Mockup; aus für Abschnittstitel, die als Satz gelesen werden.
  final bool uppercase;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Semantics(
      header: true,
      child: Text(
        uppercase ? text.toUpperCase() : text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: context.rw.text3),
      ),
    ),
  );
}

/// Liste in einer Glaskarte mit Trennlinien.
class GlassList extends StatelessWidget {
  const GlassList({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: EdgeInsets.zero,
    clip: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: context.rw.border),
          children[i],
        ],
      ],
    ),
  );
}
