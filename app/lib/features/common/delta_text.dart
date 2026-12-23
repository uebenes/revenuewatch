/// Delta-Anzeige: Richtungssymbol + Text + Farbe (Richtung auch ohne Farbe
/// erkennbar), z. B. „▲ 20,00 € (20 %)“ bzw. nur „▲ 20 %“.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../domain/delta.dart';
import '../../l10n/generated/app_localizations.dart';
import 'cards.dart' show largeText;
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
    this.alignEnd = false,
  });

  final double current;
  final double previous;
  final String currency;
  final double fontSize;

  /// Rechtsbündig (neben dem Wert einer Karte).
  final bool alignEnd;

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
    final align = alignEnd ? TextAlign.end : TextAlign.start;
    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            text,
            key: const ValueKey('approx-delta'),
            textAlign: align,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: deltaColor(c, d),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (alignEnd) const SizedBox(height: 4),
          Text(
            l.cmpSameTime,
            textAlign: align,
            style: TextStyle(fontSize: 12, color: c.text3),
          ),
        ],
      ),
    );
  }
}

/// Wert einer Heute-Karte mit dem angenäherten Vergleich rechts daneben wie auf
/// den Zeitraumkarten; bei großer Schrift darunter. Ohne [previous] nur der Wert.
class TodayValueRow extends StatelessWidget {
  const TodayValueRow({
    super.key,
    required this.value,
    required this.current,
    required this.previous,
    required this.currency,
    this.deltaKey,
  });

  final Widget value;
  final double? current;
  final double? previous;
  final String currency;
  final Key? deltaKey;

  static const _gap = 12.0;

  /// Mindestbreite des Vergleichs; ein sehr langer Wert wird dafür verkleinert.
  static const _minDelta = 120.0;

  @override
  Widget build(BuildContext context) {
    final cur = current;
    final prev = previous;
    if (cur == null || prev == null) return value;
    final stacked = largeText(context);
    final delta = ApproxDeltaText(
      key: deltaKey,
      current: cur,
      previous: prev,
      currency: currency,
      fontSize: 12.5,
      alignEnd: !stacked,
    );
    if (stacked) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [value, const SizedBox(height: 4), delta]);
    }
    return LayoutBuilder(
      builder: (context, box) => Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: math.max(0, box.maxWidth - _gap - _minDelta)),
            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: value),
          ),
          const SizedBox(width: _gap),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: delta),
          ),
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
