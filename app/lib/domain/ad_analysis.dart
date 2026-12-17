/// AdMob-Auswertung (admob-reporting): Filter nach App und Plattform,
/// CPC und Aufteilung nach App – alles lokal aus gespeicherten Tageswerten
/// der ausgewählten Apps, ohne Abruf.
library;

import '../app/settings.dart' show AdPlatformFilter;
import 'metrics.dart';
import 'periods.dart';

/// Tageswerte einer App auf einer Plattform.
class AdRow {
  const AdRow(this.date, this.appId, this.platform, this.counts);
  final DateTime date;
  final String appId;

  /// `ANDROID` oder `IOS`.
  final String platform;
  final AdCounts counts;
}

bool _platformMatches(String platform, AdPlatformFilter f) => switch (f) {
  AdPlatformFilter.all => true,
  AdPlatformFilter.android => platform.toUpperCase() == 'ANDROID',
  AdPlatformFilter.ios => platform.toUpperCase() == 'IOS',
};

/// Tageswerte nach App ([appId] null = alle ausgewählten) und Plattform.
/// Abgedeckt bleiben genau die Tage aus [days]; ein abgedeckter Tag ohne
/// passende Zeile zählt 0.
Map<DateTime, AdCounts> filterAdDays(
  Map<DateTime, AdCounts> days,
  List<AdRow> rows, {
  String? appId,
  AdPlatformFilter platform = AdPlatformFilter.all,
}) {
  if (appId == null && platform == AdPlatformFilter.all) return days;
  final out = {for (final d in days.keys) d: AdCounts.zero};
  for (final r in rows) {
    if (appId != null && r.appId != appId) continue;
    if (!_platformMatches(r.platform, platform)) continue;
    final cur = out[r.date];
    if (cur == null) continue; // nicht abgedeckter Tag
    out[r.date] = cur + r.counts;
  }
  return out;
}

/// Kosten je Klick = Einnahmen / Klicks; bei 0 Klicks unbekannt.
double? adCpc(AdCounts c) => c.clicks == 0 ? null : c.earnings / c.clicks;

/// Einnahmen einer App im Zeitraum und ihr Anteil (0–1, null bei Summe 0).
class AppShare {
  const AppShare({required this.appId, required this.earnings, required this.share});
  final String appId;
  final double earnings;
  final double? share;
}

/// Einnahmen je ausgewählter App ([appIds], Reihenfolge bleibt) im Zeitraum.
/// Die Anteile ergeben zusammen 100 %.
List<AppShare> appShares(List<String> appIds, List<AdRow> rows, DateRange range) {
  final sums = {for (final id in appIds) id: 0};
  for (final r in rows) {
    if (!sums.containsKey(r.appId) || r.date.isBefore(range.start) || r.date.isAfter(range.end)) continue;
    sums[r.appId] = sums[r.appId]! + r.counts.earningsMicros;
  }
  final total = sums.values.fold<int>(0, (a, b) => a + b);
  return [
    for (final id in appIds)
      AppShare(appId: id, earnings: sums[id]! / 1e6, share: total == 0 ? null : sums[id]! / total),
  ];
}

/// Kennzahlen der Analyse (ohne Plattform-Einnahmen: die ergeben sich über
/// den Plattformfilter).
const adAnalysisMetricList = [
  AdMetric.revenue,
  AdMetric.ecpm,
  AdMetric.impressions,
  AdMetric.requests,
  AdMetric.matchRate,
  AdMetric.showRate,
  AdMetric.ctr,
];

/// Quoten zeigen im Kopf kein Delta.
bool adMetricIsRate(AdMetric m) => m == AdMetric.matchRate || m == AdMetric.showRate || m == AdMetric.ctr;
