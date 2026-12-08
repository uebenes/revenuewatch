/// Zusammenführung von RevenueCat-Abo-Umsatz und AdMob-Werbeeinnahmen
/// (combined-overview). Summen nur, wenn beide Anteile in derselben Währung
/// vorliegen; fehlende Anteile sind unbekannt, nie 0.
library;

import 'metrics.dart';
import 'periods.dart';

class CombinedPoint {
  const CombinedPoint(this.date, {this.subscriptions, this.ads, this.total, this.incomplete = false});
  final DateTime date;

  /// Abo-Anteil (Brutto oder Netto-Modell); null = unbekannt.
  final double? subscriptions;

  /// Werbe-Anteil (geschätzte AdMob-Einnahmen); null = unbekannt.
  final double? ads;

  /// Summe; null, wenn nicht vergleichbar oder ein Anteil fehlt.
  final double? total;

  /// Ein verbundener Anteil fehlt oder ist unvollständig.
  final bool incomplete;
}

class CombinedInput {
  const CombinedInput({
    required this.range,
    required this.resolution,
    required this.rcConnected,
    required this.adConnected,
    required this.rcByBucket,
    required this.adDays,
    required this.rcCurrency,
    required this.adCurrency,
    this.adProvisional = const {},
    this.subscriptionsTransform,
  });

  final DateRange range;
  final Resolution resolution;
  final bool rcConnected;
  final bool adConnected;

  /// Abo-Umsatz je Bucket-Anfang (fehlender Schlüssel = unbekannt).
  final Map<DateTime, double?> rcByBucket;

  /// AdMob-Tageswerte der ausgewählten Apps (fehlender Tag = nicht abgedeckt).
  final Map<DateTime, AdCounts> adDays;
  final Set<DateTime> adProvisional;
  final String rcCurrency;
  final String adCurrency;

  /// z. B. Netto-Modell; wirkt nur auf den Abo-Anteil.
  final double? Function(double?)? subscriptionsTransform;

  bool get sameCurrency => rcCurrency.toUpperCase() == adCurrency.toUpperCase();
}

List<CombinedPoint> combinePoints(CombinedInput i) {
  final adBuckets = {
    for (final b in aggregateAdDays(
      days: i.adDays,
      range: i.range,
      resolution: i.resolution,
      provisionalDays: i.adProvisional,
    ))
      b.start: b,
  };
  final both = i.rcConnected && i.adConnected;
  return [
    for (final start in bucketsIn(i.range, i.resolution))
      () {
        final rawSubs = i.rcConnected ? i.rcByBucket[start] : null;
        final subs = i.subscriptionsTransform == null ? rawSubs : i.subscriptionsTransform!(rawSubs);
        final b = i.adConnected ? adBuckets[start] : null;
        final ads = b?.counts?.earnings;
        final adIncomplete = i.adConnected && (b == null || b.counts == null || b.coveredDays < b.totalDays);
        final rcMissing = i.rcConnected && subs == null;
        double? total;
        if (both) {
          if (subs != null && ads != null && !adIncomplete && i.sameCurrency) total = subs + ads;
        } else {
          total = i.rcConnected ? subs : ads;
        }
        return CombinedPoint(
          start,
          subscriptions: subs,
          ads: ads,
          total: total,
          incomplete: rcMissing || adIncomplete || (both && !i.sameCurrency),
        );
      }(),
  ];
}

class CombinedSummary {
  const CombinedSummary({this.total, this.subscriptions, this.ads, this.adSharePercent, required this.complete});
  final double? total;
  final double? subscriptions;
  final double? ads;
  final double? adSharePercent;

  /// Alle Punkte des Zeitraums vollständig.
  final bool complete;
}

CombinedSummary summarizeCombined(List<CombinedPoint> points, {required bool sameCurrency}) {
  double? sum(Iterable<double?> v) {
    final known = v.whereType<double>().toList();
    return known.isEmpty ? null : known.fold<double>(0, (a, b) => a + b);
  }

  final complete = points.isNotEmpty && points.every((p) => !p.incomplete);
  final subs = sum(points.map((p) => p.subscriptions));
  final ads = sum(points.map((p) => p.ads));
  final total = complete ? sum(points.map((p) => p.total)) : null;
  final share = complete && sameCurrency && total != null && total != 0 && ads != null ? ads / total * 100 : null;
  return CombinedSummary(total: total, subscriptions: subs, ads: ads, adSharePercent: share, complete: complete);
}

/// Veränderung gegenüber der Vorperiode in Prozent; null, wenn eine der
/// Perioden unvollständig ist oder die Vorperiode 0 ergibt.
double? periodChangePercent(CombinedSummary current, CombinedSummary previous) {
  if (!current.complete || !previous.complete) return null;
  final c = current.total;
  final p = previous.total;
  if (c == null || p == null || p == 0) return null;
  return (c - p) / p.abs() * 100;
}
