/// Glasflächen (design.md Entscheidung 9): halbtransparente Fläche mit Linie
/// und Rundung. Weichzeichnung nur, wo Inhalt darunter scrollt (Navigation,
/// Kopf-Schaltflächen); bei „Bewegung reduzieren“ deckend und ohne Blur.
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Deckende Fläche statt Glas (reduzierte Bewegung).
bool glassOpaque(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.onTap,
    this.blur = false,
    this.color,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;

  /// Hintergrund weichzeichnen (teuer; nur für wenige Flächen).
  final bool blur;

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
    Widget card = Material(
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
    if (blur && !opaque) {
      card = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24), child: card),
      );
    }
    return card;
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
              child: GlassCard(
                radius: 20,
                padding: EdgeInsets.zero,
                blur: true,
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
