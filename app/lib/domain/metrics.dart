/// Gewichtete AdMob-Quoten und Aggregation Tag/Woche/Monat,
/// portiert aus `poc/moneta/admob.py`.
///
/// Quoten werden immer aus Summen der Zählwerte gebildet, nie aus Mittelwerten
/// von Einzelquoten. Division durch 0 ergibt `null` (unbekannt).
library;

import 'periods.dart';

enum AdMetric { revenue, ecpm, impressions, requests, matchRate, showRate, ctr, androidRevenue, iosRevenue }

enum MetricUnit { currency, count, percent }

MetricUnit adMetricUnit(AdMetric m) => switch (m) {
  AdMetric.revenue || AdMetric.ecpm || AdMetric.androidRevenue || AdMetric.iosRevenue => MetricUnit.currency,
  AdMetric.impressions || AdMetric.requests => MetricUnit.count,
  AdMetric.matchRate || AdMetric.showRate || AdMetric.ctr => MetricUnit.percent,
};

double? ratio(num numerator, num denominator, [double multiplier = 100]) =>
    denominator == 0 ? null : numerator / denominator * multiplier;

/// Summierbare Zählwerte eines Tages oder Buckets.
class AdCounts {
  const AdCounts({
    this.earningsMicros = 0,
    this.androidMicros = 0,
    this.iosMicros = 0,
    this.impressions = 0,
    this.requests = 0,
    this.matched = 0,
    this.clicks = 0,
  });

  static const zero = AdCounts();

  final int earningsMicros;
  final int androidMicros;
  final int iosMicros;
  final int impressions;
  final int requests;
  final int matched;
  final int clicks;

  AdCounts operator +(AdCounts o) => AdCounts(
    earningsMicros: earningsMicros + o.earningsMicros,
    androidMicros: androidMicros + o.androidMicros,
    iosMicros: iosMicros + o.iosMicros,
    impressions: impressions + o.impressions,
    requests: requests + o.requests,
    matched: matched + o.matched,
    clicks: clicks + o.clicks,
  );

  double get earnings => earningsMicros / 1e6;

  double? get ecpm => ratio(earnings, impressions, 1000);
  double? get matchRate => ratio(matched, requests);
  double? get showRate => ratio(impressions, matched);
  double? get ctr => ratio(clicks, impressions);

  double? value(AdMetric m) => switch (m) {
    AdMetric.revenue => earnings,
    AdMetric.ecpm => ecpm,
    AdMetric.impressions => impressions.toDouble(),
    AdMetric.requests => requests.toDouble(),
    AdMetric.matchRate => matchRate,
    AdMetric.showRate => showRate,
    AdMetric.ctr => ctr,
    AdMetric.androidRevenue => androidMicros / 1e6,
    AdMetric.iosRevenue => iosMicros / 1e6,
  };

  @override
  bool operator ==(Object other) =>
      other is AdCounts &&
      other.earningsMicros == earningsMicros &&
      other.androidMicros == androidMicros &&
      other.iosMicros == iosMicros &&
      other.impressions == impressions &&
      other.requests == requests &&
      other.matched == matched &&
      other.clicks == clicks;

  @override
  int get hashCode => Object.hash(earningsMicros, androidMicros, iosMicros, impressions, requests, matched, clicks);
}

/// Ein aggregierter Punkt. [counts] ist null, wenn kein Tag des Buckets
/// abgedeckt ist (Lücke).
class AdBucket {
  const AdBucket({
    required this.start,
    required this.counts,
    required this.coveredDays,
    required this.totalDays,
    required this.provisional,
  });

  final DateTime start;
  final AdCounts? counts;
  final int coveredDays;
  final int totalDays;
  final bool provisional;

  /// Teilweise abgedeckt oder vorläufig.
  bool get incomplete => coveredDays < totalDays || provisional;

  double? value(AdMetric m) => counts?.value(m);
}

/// Aggregiert Tageswerte zu Buckets.
///
/// [days] enthält die Zählwerte je abgedecktem Tag (bereits auf die
/// ausgewählten Apps gefiltert und über Apps/Plattformen summiert).
/// Ein Tag ohne Eintrag gilt als nicht abgedeckt (unbekannt, nicht 0).
/// [provisionalDays] markiert vorläufige Tage.
List<AdBucket> aggregateAdDays({
  required Map<DateTime, AdCounts> days,
  required DateRange range,
  required Resolution resolution,
  Set<DateTime> provisionalDays = const {},
}) {
  final buckets = <AdBucket>[];
  for (final start in bucketsIn(range, resolution)) {
    final bucketEnd = switch (resolution) {
      Resolution.day => start,
      Resolution.week => start.add(const Duration(days: 6)),
      Resolution.month => lastDayOfMonth(start),
    };
    final clipped = DateRange(
      start.isBefore(range.start) ? range.start : start,
      bucketEnd.isAfter(range.end) ? range.end : bucketEnd,
    );
    AdCounts? sum;
    var covered = 0;
    var provisional = false;
    for (final d in daysIn(clipped)) {
      final c = days[d];
      if (c == null) continue;
      covered++;
      sum = (sum ?? AdCounts.zero) + c;
      if (provisionalDays.contains(d)) provisional = true;
    }
    buckets.add(
      AdBucket(start: start, counts: sum, coveredDays: covered, totalDays: clipped.days, provisional: provisional),
    );
  }
  return buckets;
}

/// Summe über alle abgedeckten Tage eines Zeitraums.
({AdCounts? counts, int coveredDays, int totalDays}) summarizeAdDays(Map<DateTime, AdCounts> days, DateRange range) {
  AdCounts? sum;
  var covered = 0;
  for (final d in daysIn(range)) {
    final c = days[d];
    if (c == null) continue;
    covered++;
    sum = (sum ?? AdCounts.zero) + c;
  }
  return (counts: sum, coveredDays: covered, totalDays: range.days);
}
