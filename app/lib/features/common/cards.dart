/// Karten der Übersichten (design.md Entscheidung 10): Aufteilungsbalken,
/// Zeitraumkarte und Kennzahlkarte.
library;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'formatting.dart';
import 'glass.dart';
import 'rw_icons.dart';

const _tabular = [FontFeature.tabularFigures()];

/// Große Schrift: Spalten untereinander statt nebeneinander.
bool largeText(BuildContext context) => MediaQuery.textScalerOf(context).scale(14) > 14 * 1.35;

/// Zweifarbiger Balken RevenueCat (Violett) zu AdMob (Amber).
class SplitBar extends StatelessWidget {
  const SplitBar({super.key, required this.rc, required this.ad, this.height = 6});
  final double rc;
  final double ad;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    final f = formattersOf(context);
    final total = rc + ad;
    final share = total <= 0 ? 0.0 : (rc / total).clamp(0.0, 1.0);
    final rcFlex = (share * 1000).round();
    return Semantics(
      label: total <= 0
          ? null
          : AppLocalizations.of(context).splitSemantics(
              f.percent(share * 100, fractionDigits: 0),
              f.percent((1 - share) * 100, fractionDigits: 0),
            ),
      excludeSemantics: true,
      child: ClipRRect(
        key: const ValueKey('split-bar'),
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: total <= 0
              ? ColoredBox(color: c.chip)
              : Row(
                  children: [
                    if (rcFlex > 0)
                      Expanded(
                        flex: rcFlex,
                        child: ColoredBox(color: c.rc),
                      ),
                    if (rcFlex < 1000)
                      Expanded(
                        flex: 1000 - rcFlex,
                        child: ColoredBox(color: c.ad),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Punkt in Quellfarbe vor einem Betrag (Legende).
class SourceDot extends StatelessWidget {
  const SourceDot(this.color, {super.key, this.size = 8});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Legende „● 800 €  ● 200 €“ mit Quellnamen für Screenreader.
class SplitLegend extends StatelessWidget {
  const SplitLegend({super.key, required this.rcText, required this.adText});
  final String? rcText;
  final String? adText;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    final style = TextStyle(fontSize: 11.5, color: c.text2, fontFeatures: _tabular);
    Widget item(String source, Color color, String text) => Semantics(
      label: '$source $text',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SourceDot(color),
          const SizedBox(width: 5),
          Text(text, style: style),
        ],
      ),
    );
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: [
        if (rcText != null) item('RevenueCat', c.rc, rcText!),
        if (adText != null) item('AdMob', c.ad, adText!),
      ],
    );
  }
}

/// Aufteilung einer Zeitraumkarte nach Quelle.
class CardSplit {
  const CardSplit({required this.rc, required this.ad, this.rcText, this.adText});
  final double rc;
  final double ad;
  final String? rcText;
  final String? adText;
}

/// Zeitraumkarte (period-comparison): Titel, Wert, Delta bzw. Hinweis,
/// Vergleichstext und optional Aufteilung nach Quelle.
class PeriodCard extends StatelessWidget {
  const PeriodCard({
    super.key,
    required this.title,
    required this.value,
    required this.compareText,
    this.delta,
    this.note,
    this.split,
    this.onTap,
  });

  final String title;
  final String value;
  final String compareText;

  /// Delta-Widget; null → [note] (z. B. „Vergleich nicht verfügbar“).
  final Widget? delta;
  final String? note;
  final CardSplit? split;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    final stacked = largeText(context);
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.text),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          key: const ValueKey('period-value'),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
            color: c.text,
            fontFeatures: _tabular,
          ),
        ),
      ],
    );
    final right = Column(
      crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        ?delta,
        if (note != null)
          Text(
            note!,
            key: const ValueKey('period-note'),
            textAlign: stacked ? TextAlign.start : TextAlign.end,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.text2),
          ),
        const SizedBox(height: 4),
        Text(
          compareText,
          textAlign: stacked ? TextAlign.start : TextAlign.end,
          style: TextStyle(fontSize: 12, color: c.text3),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Semantics(
          // Kein eigener Knoten: Rolle und Tipp-Aktion der Karte gehören zusammen.
          button: onTap != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (stacked) ...[
                head,
                const SizedBox(height: 6),
                right,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: head),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Align(alignment: Alignment.centerRight, child: right),
                    ),
                  ],
                ),
              if (split != null) ...[
                const SizedBox(height: 10),
                SplitBar(rc: split!.rc, ad: split!.ad),
                const SizedBox(height: 8),
                SplitLegend(rcText: split!.rcText, adText: split!.adText),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Kennzahlkarte der RevenueCat-Übersicht: Kopf in Quellfarbe, Wert mit
/// Bezugsfenster und Delta, Sparkline rechts; eigener Lade-/Fehlerzustand.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.icon,
    required this.title,
    required this.window,
    this.value,
    this.delta,
    this.sparkline,
    this.onTap,
    this.loading = false,
    this.error,
    this.onRetry,
    this.accent,
    this.note,
    this.asOf,
    this.placeholder,
  });

  final IconData icon;
  final String title;

  /// Bezugsfenster, z. B. „Letzte 28 Tage“.
  final String window;
  final String? value;
  final Widget? delta;
  final Widget? sparkline;
  final VoidCallback? onTap;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;

  /// Kopf- und Symbolfarbe (Standard RevenueCat-Violett).
  final Color? accent;

  /// Hinweis unter dem Wert (Teilsumme, veraltete Projekte).
  final String? note;

  /// Datum eines älteren Stands, z. B. „Stand bis 27. Dez.“.
  final String? asOf;

  /// Ersetzt Wert und Sparkline („je Projekt“).
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    final l = AppLocalizations.of(context);
    final color = accent ?? c.rcText;
    final stacked = largeText(context);
    Widget body;
    if (placeholder != null) {
      body = Text(
        placeholder!,
        key: const ValueKey('kpi-placeholder'),
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: c.text2),
      );
    } else if (error != null && value == null) {
      body = Row(
        children: [
          Icon(RwIcons.error, size: 18, color: c.downText),
          const SizedBox(width: 6),
          Expanded(
            child: Text(error!, style: TextStyle(fontSize: 13, color: c.text2)),
          ),
          if (onRetry != null) TextButton(key: const ValueKey('kpi-retry'), onPressed: onRetry, child: Text(l.retry)),
        ],
      );
    } else {
      final main = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(window, style: TextStyle(fontSize: 12, color: c.text3)),
          if (asOf != null)
            Text(
              asOf!,
              key: const ValueKey('kpi-as-of'),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.text2),
            ),
          Text(
            value ?? (loading ? '…' : '–'),
            key: const ValueKey('kpi-value'),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.8,
              height: 1.15,
              color: c.text,
              fontFeatures: _tabular,
            ),
          ),
          ?delta,
          if (note != null)
            Text(
              note!,
              key: const ValueKey('kpi-note'),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.text2),
            ),
        ],
      );
      final spark = SizedBox(width: stacked ? double.infinity : 132, height: 46, child: sparkline);
      body = stacked
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [main, const SizedBox(height: 8), spark])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: main),
                const SizedBox(width: 12),
                spark,
              ],
            );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Semantics(
          container: true,
          button: onTap != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(icon, size: 19, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
                    ),
                  ),
                  // Statisch: der laufende Abruf steht in der Meta-Zeile.
                  if (loading && value != null)
                    Icon(RwIcons.sync, key: const ValueKey('kpi-loading'), size: 16, color: c.text3),
                  if (onTap != null) Icon(RwIcons.chevronRight, size: 20, color: c.text3),
                ],
              ),
              const SizedBox(height: 10),
              body,
            ],
          ),
        ),
      ),
    );
  }
}
