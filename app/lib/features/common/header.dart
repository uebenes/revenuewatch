/// Köpfe der Bereiche (design.md Entscheidungen 10 und 12): großer Titel mit
/// Aktionen und DEMO-Badge ganz rechts, Detail-Kopf mit Zurück und Titel.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'glass.dart';
import 'rw_icons.dart';

/// DEMO-Kennzeichen (Text, nicht nur Farbe).
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.rw;
    return Semantics(
      label: l.demoBanner,
      excludeSemantics: true,
      child: Container(
        key: const ValueKey('demo-badge'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: c.chip,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.border),
        ),
        child: Text(
          l.demoBadge,
          style: TextStyle(color: c.text2, fontWeight: FontWeight.w700, letterSpacing: 0.8, fontSize: 11),
        ),
      ),
    );
  }
}

/// Großer Titel eines Hauptbereichs: eine Zeile mit Titel links, Aktionen und
/// DEMO-Badge rechts; darunter die Meta-Zeile.
class LargeTitleHeader extends ConsumerWidget {
  const LargeTitleHeader({super.key, required this.title, this.actions = const [], this.meta});

  final String title;

  /// Runde Aktionen rechts neben dem Titel (z. B. „tune“).
  final List<Widget> actions;

  /// Meta-Zeile unter dem Titel (Status, „Aktualisiert …“).
  final Widget? meta;

  static const _fontSize = 32.0;
  static const _lineHeight = 1.2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demo = ref.watch(demoModeProvider);
    // Gleiche Höhe ohne Aktionen und bei verkleinertem Titel, damit die Titel
    // beim Wechsel des Bereichs nicht springen.
    final rowHeight = math.max(44.0, MediaQuery.textScalerOf(context).scale(_fontSize) * _lineHeight);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 0, 2),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: rowHeight),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    // Bei Platzmangel kleiner statt umgebrochen oder gekürzt.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        title,
                        key: const ValueKey('large-title'),
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: _fontSize,
                          height: _lineHeight,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.8,
                          color: context.rw.text,
                        ),
                      ),
                    ),
                  ),
                ),
                for (final a in actions) Padding(padding: const EdgeInsets.only(left: 4), child: a),
                if (demo) const Padding(padding: EdgeInsets.only(left: 8), child: DemoBadge()),
              ],
            ),
          ),
        ),
        if (meta != null) Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 14), child: meta),
      ],
    );
  }
}

/// Kopf einer Detailseite: Zurück, zentrierter Titel, Aktionen und DEMO rechts.
class DetailHeader extends ConsumerWidget {
  const DetailHeader({super.key, required this.title, this.actions = const [], this.onBack});
  final String title;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demo = ref.watch(demoModeProvider);
    final right = [...actions, if (demo) const Padding(padding: EdgeInsets.only(left: 8), child: DemoBadge())];
    // Lange Kennzahlnamen brechen um, statt abgeschnitten zu werden.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          RoundGlassButton(
            icon: RwIcons.back,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: context.rw.text),
              ),
            ),
          ),
          // Gleich breiter Ausgleich links/rechts, damit der Titel mittig bleibt.
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44),
            child: Row(mainAxisSize: MainAxisSize.min, children: right),
          ),
        ],
      ),
    );
  }
}

/// Umschalter der Unteransichten unter dem Titel (Glas, Segment hervorgehoben).
class SegmentTabs<T> extends StatelessWidget {
  const SegmentTabs({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        radius: 14,
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: values[i] == selected,
                  inMutuallyExclusiveGroup: true,
                  child: GestureDetector(
                    key: ValueKey('segment-$i'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(values[i]),
                    child: AnimatedContainer(
                      duration: glassOpaque(context) ? Duration.zero : const Duration(milliseconds: 160),
                      constraints: const BoxConstraints(minHeight: 40),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      decoration: BoxDecoration(
                        color: values[i] == selected ? c.surface2 : Colors.transparent,
                        borderRadius: BorderRadius.circular(11),
                        boxShadow: values[i] == selected
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 3,
                                  offset: const Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: values[i] == selected ? FontWeight.w600 : FontWeight.w500,
                          color: values[i] == selected ? c.text : c.text2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// „tune“: öffnet die Verbindungsseite der Quelle (design.md Entscheidung 12).
class TuneButton extends StatelessWidget {
  const TuneButton({super.key, required this.tooltip, required this.onPressed});
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RoundGlassButton(icon: RwIcons.tune, tooltip: tooltip, onPressed: onPressed);
}

/// Teilen (CSV) auf Detail- und Analyseseiten. null → deaktiviert.
class ShareButton extends StatelessWidget {
  const ShareButton({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RoundGlassButton(
    key: const ValueKey('share-button'),
    icon: RwIcons.share,
    tooltip: AppLocalizations.of(context).exportCsv,
    onPressed: onPressed,
  );
}
