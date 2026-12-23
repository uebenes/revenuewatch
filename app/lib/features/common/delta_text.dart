/// Delta-Anzeige: Richtungssymbol + Text + Farbe (Richtung auch ohne Farbe
/// erkennbar), z. B. „▲ 20,00 € (20 %)“ bzw. nur „▲ 20 %“.
library;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../domain/delta.dart';
import '../../l10n/generated/app_localizations.dart';
import 'formatting.dart';

enum DeltaUnit { currency, count, percentOnly }

/// Sichtbarer Delta-Text ohne Formatierung des Kontexts (testbar).
String deltaLabel(Delta d, Formatters f, DeltaUnit unit, {String currency = 'EUR'}) {
  if (d.noBase) return '–';
  final arrow = switch (d.direction) {
    DeltaDirection.up => '▲',
    DeltaDirection.down => '▼',
    DeltaDirection.flat => '•',
  };
  final pct = f.percent(d.percent!, fractionDigits: 0);
  if (unit == DeltaUnit.percentOnly) return '$arrow $pct';
  final abs = unit == DeltaUnit.currency ? f.currency(d.absolute, currency) : f.number(d.absolute);
  return '$arrow $abs ($pct)';
}

/// Farbe eines Deltas; ohne Prozentbasis neutral.
Color deltaColor(RwColors c, Delta d, {bool neutral = false}) => neutral
    ? c.text3
    : switch (d.direction) {
        DeltaDirection.up => c.upText,
        DeltaDirection.down => c.downText,
        DeltaDirection.flat => c.text3,
      };

/// Angenäherter Vergleich der Heute-Summe, z. B. „ca. ▲ 12,30 € (18 %)“. Beim
/// Vergleichswert 0 nur der Betrag, bei beidem 0 „unverändert“
/// (period-comparison „Vergleich der Heute-Summe“).
class ApproxDeltaText extends StatelessWidget {
  const ApproxDeltaText({
    super.key,
    required this.current,
    required this.previous,
    required this.currency,
    this.fontSize = 14,
  });

  final double current;
  final double previous;
  final String currency;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final d = computeDelta(current, previous);
    final (String text, String spoken) = switch (d) {
      Delta(noBase: true, absolute: 0) => (l.deltaUnchanged, '${l.deltaUnchanged}, ${l.cmpSameTime}'),
      _ => () {
        final label = d.noBase
            ? '${d.direction == DeltaDirection.up ? '▲' : '▼'} ${f.currency(d.absolute, currency)}'
            : deltaLabel(d, f, DeltaUnit.currency, currency: currency);
        final plain = label.substring(2);
        final change = switch (d.direction) {
          DeltaDirection.up => l.deltaUp(plain),
          DeltaDirection.down => l.deltaDown(plain),
          DeltaDirection.flat => l.deltaFlat(plain),
        };
        return (l.approxValue(label), l.deltaApproxSemantics(change, l.cmpSameTime));
      }(),
    };
    final c = context.rw;
    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            key: const ValueKey('approx-delta'),
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: deltaColor(c, d),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(l.cmpSameTime, style: TextStyle(fontSize: 12, color: c.text3)),
        ],
      ),
    );
  }
}

class DeltaText extends StatelessWidget {
  const DeltaText({
    super.key,
    required this.current,
    required this.previous,
    this.unit = DeltaUnit.currency,
    this.currency = 'EUR',
    this.fontSize = 13,
    this.approx = false,
  });

  final double current;
  final double previous;
  final DeltaUnit unit;
  final String currency;
  final double fontSize;

  /// Vergleichswert ist eine Näherung („ca.“).
  final bool approx;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.rw;
    final d = computeDelta(current, previous);
    final text = deltaLabel(d, formattersOf(context), unit, currency: currency);
    final color = deltaColor(c, d, neutral: d.noBase);
    final plain = text.length > 2 ? text.substring(2) : text;
    final change = switch (d.direction) {
      DeltaDirection.up => l.deltaUp(plain),
      DeltaDirection.down => l.deltaDown(plain),
      DeltaDirection.flat => l.deltaFlat(plain),
    };
    final marked = approx && !d.noBase;
    final semantics = d.noBase
        ? l.deltaNoBase
        : marked
        ? l.deltaApproxSemantics(change, l.cmpSameTime)
        : change;
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Text(
        marked ? l.approxValue(text) : text,
        key: const ValueKey('delta'),
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
