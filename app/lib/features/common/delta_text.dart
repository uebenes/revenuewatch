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

class DeltaText extends StatelessWidget {
  const DeltaText({
    super.key,
    required this.current,
    required this.previous,
    this.unit = DeltaUnit.currency,
    this.currency = 'EUR',
    this.fontSize = 13,
  });

  final double current;
  final double previous;
  final DeltaUnit unit;
  final String currency;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.rw;
    final d = computeDelta(current, previous);
    final text = deltaLabel(d, formattersOf(context), unit, currency: currency);
    final color = d.noBase
        ? c.text3
        : switch (d.direction) {
            DeltaDirection.up => c.upText,
            DeltaDirection.down => c.downText,
            DeltaDirection.flat => c.text3,
          };
    final plain = text.length > 2 ? text.substring(2) : text;
    final semantics = d.noBase
        ? l.deltaNoBase
        : switch (d.direction) {
            DeltaDirection.up => l.deltaUp(plain),
            DeltaDirection.down => l.deltaDown(plain),
            DeltaDirection.flat => l.deltaFlat(plain),
          };
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Text(
        text,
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
