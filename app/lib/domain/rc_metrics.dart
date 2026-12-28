/// RevenueCat-Kennzahlen und Chart-Reduktion, portiert aus
/// `poc/moneta/analytics.py`. Measure-Namen zentral (design.md D6), bei
/// Implementierung gegen die Live-API zu prüfen (Task 7.6).
library;

import 'metrics.dart' show MetricUnit;
import 'net_model.dart';
import 'periods.dart';

enum RcMetric { gross, net, newCustomers, activeCustomers, mrr, arr, subscriptions, churn, arpu }

/// Kennzahl, deren Chart abgerufen und gespeichert wird: Netto entsteht aus
/// Brutto, ARR aus MRR. Umgerechnet wird erst bei der Anzeige
/// ([rcMetricValue]).
RcMetric chartMetricFor(RcMetric m) => switch (m) {
  RcMetric.net => RcMetric.gross,
  RcMetric.arr => RcMetric.mrr,
  _ => m,
};

/// Wert der Kennzahl [m] aus dem Chart-Wert von [chartMetricFor]; null (Lücke)
/// bleibt null.
double? rcMetricValue(RcMetric m, double? chartValue, {required NetModel netModel}) => switch (m) {
  RcMetric.net => netModel.apply(chartValue),
  RcMetric.arr => chartValue == null ? null : chartValue * 12,
  _ => chartValue,
};

/// Wie eine Kennzahl über die Zeit zusammengefasst wird.
enum RcAggregate { sum, last, none }

class RcMetricDef {
  const RcMetricDef({
    required this.metric,
    required this.chart,
    required this.measure,
    required this.unit,
    required this.aggregate,
    this.summable = true,
    this.cohortMaturity = false,
    this.selectors,
  });

  final RcMetric metric;
  final String chart;
  final String measure;
  final MetricUnit unit;
  final RcAggregate aggregate;

  /// Über mehrere Projekte summierbar; Raten (Churn, Umsatz pro Nutzer) nie.
  final bool summable;
  final bool cohortMaturity;
  final Map<String, Object?>? selectors;
}

const rcMetricDefs = <RcMetric, RcMetricDef>{
  RcMetric.gross: RcMetricDef(
    metric: RcMetric.gross,
    chart: 'revenue',
    measure: 'Revenue',
    unit: MetricUnit.currency,
    aggregate: RcAggregate.sum,
  ),
  // Netto nutzt dieselbe Chart wie Brutto; das Modell wird lokal angewendet.
  RcMetric.net: RcMetricDef(
    metric: RcMetric.net,
    chart: 'revenue',
    measure: 'Revenue',
    unit: MetricUnit.currency,
    aggregate: RcAggregate.sum,
  ),
  RcMetric.newCustomers: RcMetricDef(
    metric: RcMetric.newCustomers,
    chart: 'customers_new',
    measure: 'New Customers',
    unit: MetricUnit.count,
    aggregate: RcAggregate.sum,
  ),
  RcMetric.activeCustomers: RcMetricDef(
    metric: RcMetric.activeCustomers,
    chart: 'customers_active',
    measure: 'Active Customers',
    unit: MetricUnit.count,
    aggregate: RcAggregate.none,
  ),
  RcMetric.mrr: RcMetricDef(
    metric: RcMetric.mrr,
    chart: 'mrr',
    measure: 'MRR',
    unit: MetricUnit.currency,
    aggregate: RcAggregate.last,
  ),
  // ARR = MRR × 12, aus derselben Chart.
  RcMetric.arr: RcMetricDef(
    metric: RcMetric.arr,
    chart: 'mrr',
    measure: 'MRR',
    unit: MetricUnit.currency,
    aggregate: RcAggregate.last,
  ),
  RcMetric.subscriptions: RcMetricDef(
    metric: RcMetric.subscriptions,
    chart: 'actives',
    measure: 'Actives',
    unit: MetricUnit.count,
    aggregate: RcAggregate.last,
  ),
  RcMetric.churn: RcMetricDef(
    metric: RcMetric.churn,
    chart: 'churn',
    measure: 'Churn Rate',
    unit: MetricUnit.percent,
    aggregate: RcAggregate.none,
    summable: false,
  ),
  RcMetric.arpu: RcMetricDef(
    metric: RcMetric.arpu,
    chart: 'ltv_per_customer',
    measure: 'Realized LTV (30 days) / Customer',
    unit: MetricUnit.currency,
    aggregate: RcAggregate.none,
    summable: false,
    cohortMaturity: true,
    selectors: {'customer_lifetime': '30_days'},
  ),
};

int rcResolutionCode(Resolution r) => switch (r) {
  Resolution.day => 0,
  Resolution.week => 1,
  Resolution.month => 2,
};

class SeriesPoint {
  const SeriesPoint(
    this.date,
    this.value, {
    this.incomplete = false,
    this.provisional = false,
    this.missing = const [],
  });
  final DateTime date;

  /// null = unbekannt (Lücke).
  final double? value;
  final bool incomplete;
  final bool provisional;

  /// Summe über Projekte: IDs der Projekte ohne Wert an diesem Datum
  /// (Teilsumme); sonst leer.
  final List<String> missing;

  @override
  bool operator ==(Object other) =>
      other is SeriesPoint &&
      other.date == date &&
      other.value == value &&
      other.incomplete == incomplete &&
      other.provisional == provisional &&
      other.missing.join('\u0000') == missing.join('\u0000');

  @override
  int get hashCode => Object.hash(date, value, incomplete, provisional, Object.hashAll(missing));

  @override
  String toString() =>
      'SeriesPoint(${isoDate(date)}, $value${incomplete ? ', incomplete' : ''}'
      '${missing.isEmpty ? '' : ', ohne $missing'})';
}

class ChartFormatException implements Exception {
  const ChartFormatException(this.message);
  final String message;
  @override
  String toString() => 'ChartFormatException: $message';
}

/// Extrahiert die vollständigen Punkte eines Measures.
///
/// Unvollständige Punkte, Punkte außerhalb [range] und unreife Kohorten
/// (≤ 31 Tage vor [today]) werden ausgeschlossen und gezählt. Prozentwerte
/// werden unverändert übernommen (nicht × 100).
({List<SeriesPoint> points, int excluded}) extractRcPoints(
  Map<String, Object?> chart,
  String measureName,
  DateRange range, {
  bool cohortMaturity = false,
  required DateTime today,
}) {
  final measures = (chart['measures'] as List?) ?? const [];
  final idx = measures.indexWhere((m) => m is Map && m['display_name'] == measureName);
  if (idx < 0) throw ChartFormatException('Measure fehlt: $measureName');
  final segmented = (chart['segments'] as List?)?.isNotEmpty ?? false;
  final points = <SeriesPoint>[];
  final seen = <DateTime>{};
  var excluded = 0;
  final todayDate = dateOnly(today);
  for (final raw in (chart['values'] as List?) ?? const []) {
    if (raw is! Map) continue;
    if (((raw['measure'] as num?) ?? 0).toInt() != idx) continue;
    if (segmented && ((raw['segment'] as num?) ?? 0).toInt() != 0) continue;
    final cohort = raw['cohort'];
    if (cohort is! num) throw const ChartFormatException('cohort fehlt');
    final date = dateOnly(DateTime.fromMillisecondsSinceEpoch(cohort.toInt() * 1000, isUtc: true));
    if (raw['incomplete'] == true || date.isBefore(range.start) || date.isAfter(range.end)) {
      excluded++;
      continue;
    }
    if (cohortMaturity && !date.add(const Duration(days: 31)).isBefore(todayDate)) {
      excluded++;
      continue;
    }
    final value = raw['value'];
    if (value is! num || !value.isFinite) continue;
    if (!seen.add(date)) throw const ChartFormatException('Doppelter Punkt');
    points.add(SeriesPoint(date, value.toDouble()));
  }
  points.sort((a, b) => a.date.compareTo(b.date));
  return (points: points, excluded: excluded);
}

/// Summiert die Reihen mehrerer Projekte (Projekt-ID → Punkte; null = kein
/// Stand) je Datum. Fehlt ein Projekt an einem Datum, entsteht eine Teilsumme,
/// die es nennt; fehlende Werte zählen nie als 0. Fehlen alle, ist das Datum
/// eine Lücke (kein Punkt).
List<SeriesPoint> sumProjectSeries(Map<String, List<SeriesPoint>?> byProject) {
  final values = {
    for (final e in byProject.entries)
      e.key: {
        for (final p in e.value ?? const <SeriesPoint>[])
          if (p.value != null && !p.incomplete) p.date: p.value!,
      },
  };
  final dates = {for (final v in values.values) ...v.keys}.toList()..sort();
  return [
    for (final d in dates)
      SeriesPoint(
        d,
        values.values.fold<double>(0, (a, v) => a + (v[d] ?? 0)),
        missing: [
          for (final e in values.entries)
            if (!e.value.containsKey(d)) e.key,
        ],
      ),
  ];
}

/// Fehlende Projekte einer Teilsumme über mehrere Punkte, in der Reihenfolge
/// des ersten Auftretens.
List<String> missingProjects(Iterable<SeriesPoint> points) => {for (final p in points) ...p.missing}.toList();

/// Zusammenfassung über einen Zeitraum gemäß Kennzahltyp: Summe für
/// Flussgrößen, letzter Wert für Bestände, sonst null (keine Mittelung).
double? summarizeSeries(List<SeriesPoint> points, RcAggregate aggregate) {
  final known = points.where((p) => p.value != null && !p.incomplete).toList();
  if (known.isEmpty) return null;
  return switch (aggregate) {
    RcAggregate.sum => known.fold<double>(0, (s, p) => s + p.value!),
    RcAggregate.last => known.last.value,
    RcAggregate.none => known.last.value,
  };
}

/// Measure der Umsatz-Chart mit der Zahl der Transaktionen.
const rcTransactionsMeasure = 'Transactions';

/// Wert des Punkts für [today] aus einer Echtzeit-Antwort (auch wenn er als
/// unvollständig markiert ist); null, wenn die API keinen Punkt liefert.
double? rcTodayValue(Map<String, Object?> chart, String measureName, DateTime today) {
  final measures = chart['measures'];
  if (measures is! List) return null;
  final idx = measures.indexWhere((m) => m is Map && m['display_name'] == measureName);
  if (idx < 0) return null;
  final day = dateOnly(today);
  final values = chart['values'];
  for (final raw in values is List ? values : const <Object?>[]) {
    if (raw is! Map || ((raw['measure'] as num?) ?? 0).toInt() != idx) continue;
    final cohort = raw['cohort'];
    if (cohort is! num) continue;
    if (dateOnly(DateTime.fromMillisecondsSinceEpoch(cohort.toInt() * 1000, isUtc: true)) != day) continue;
    final v = raw['value'];
    return v is num && v.isFinite ? v.toDouble() : null;
  }
  return null;
}
