/// Chips und Chip-Zeilen (Mockup `.chip`): neutral oder in Quellfarbe,
/// aktive Chips gefüllt; horizontale, scrollbare Zeile.
library;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'glass.dart';
import 'rw_icons.dart';

enum ChipAccent { neutral, rc, ad }

class RwChip extends StatelessWidget {
  const RwChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.dropdown = false,
    this.icon,
    this.leading,
    this.accent = ChipAccent.neutral,
    this.compact = false,
    this.semanticsLabel,
  });

  final String label;
  final bool selected;

  /// null → deaktiviert.
  final VoidCallback? onTap;

  /// Pfeil nach unten (öffnet eine Auswahl).
  final bool dropdown;
  final IconData? icon;

  /// Bild vor der Beschriftung (Projekt-Icon).
  final Widget? leading;
  final ChipAccent accent;

  /// Kleinere Chips in Einstellungsblöcken.
  final bool compact;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    final (Color bg, Color fg) = !selected
        ? (Colors.transparent, onTap == null ? c.text3 : c.text)
        : switch (accent) {
            ChipAccent.neutral => (c.text, c.bg),
            ChipAccent.rc => (c.rc, c.onRc),
            ChipAccent.ad => (c.ad, c.onAd),
          };
    final height = compact ? 30.0 : 34.0;
    final iconColor = selected ? fg : c.text2;
    final chip = Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: icon != null && label.isEmpty ? 0 : (compact ? 10 : 12)),
      constraints: BoxConstraints(minWidth: icon != null && label.isEmpty ? height : 0),
      decoration: BoxDecoration(
        color: selected ? bg : (glassOpaque(context) ? c.surfaceOpaque : c.surface),
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: selected ? Colors.transparent : c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 6)],
          if (icon != null) Icon(icon, size: 18, color: iconColor),
          if (icon != null && label.isNotEmpty) const SizedBox(width: 4),
          if (label.isNotEmpty)
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: compact ? 12.5 : 13.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: fg,
              ),
            ),
          if (dropdown) ...[const SizedBox(width: 2), Icon(RwIcons.expandMore, size: 18, color: iconColor)],
        ],
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // Trefferfläche mindestens 44 dp hoch.
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: (44 - height) / 2),
          child: chip,
        ),
      ),
    );
  }
}

/// Horizontal scrollbare Chip-Zeile; [bleed] lässt sie bis an den Rand laufen.
class FilterChipRow extends StatelessWidget {
  const FilterChipRow({super.key, required this.children, this.bleed = 16, this.spacing = 8});
  final List<Widget> children;
  final double bleed;
  final double spacing;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    padding: EdgeInsets.symmetric(horizontal: bleed),
    child: Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: spacing), children[i]],
      ],
    ),
  );
}

/// Zeile eines Einstellungsblocks („Zeitraum | Chips“).
class ControlRow extends StatelessWidget {
  const ControlRow({super.key, required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    final text = Text(label, style: TextStyle(fontSize: 13, color: c.text2));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: MediaQuery.textScalerOf(context).scale(13) > 13 * 1.35
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [const SizedBox(height: 6), text, child])
          : Row(
              children: [
                SizedBox(width: 92, child: text),
                const SizedBox(width: 10),
                Expanded(child: child),
              ],
            ),
    );
  }
}

/// Segment-Auswahl in Einstellungsblöcken (Tag/Woche/Monat, Brutto/Netto).
class InlineSegments<T> extends StatelessWidget {
  const InlineSegments({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.enabled,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Optional: welche Werte wählbar sind.
  final bool Function(T)? enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: c.chip, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Builder(
                builder: (context) {
                  final on = values[i] == selected;
                  final active = enabled?.call(values[i]) ?? true;
                  return Semantics(
                    button: true,
                    selected: on,
                    enabled: active,
                    inMutuallyExclusiveGroup: true,
                    child: GestureDetector(
                      key: ValueKey('inline-${values[i]}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: active ? () => onChanged(values[i]) : null,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 38),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                        decoration: BoxDecoration(
                          color: on ? c.surface2 : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          labels[i],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                            color: !active
                                ? c.text3
                                : on
                                ? c.text
                                : c.text2,
                            decoration: active ? null : TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
