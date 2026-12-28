/// Kennzahlkarten der RevenueCat-Übersicht (revenuecat-overview „Bezugsfenster
/// und Deltas der Kennzahlkarten“) und Kopfwert/Statistik der Detailseiten
/// („Kopfwert und Statistik nach Kennzahlart“). Reine Funktionen.
library;

import 'delta.dart';
import 'load_plan.dart';
import 'net_model.dart';
import 'periods.dart';
import 'rc_metrics.dart';

/// Karten in Anzeigereihenfolge.
enum RcKpi { gross, net, subscriptions, mrr, arr, newCustomers, activeCustomers, churn, arpu }

RcMetric kpiMetric(RcKpi k) => switch (k) {
  RcKpi.mrr => RcMetric.mrr,
  RcKpi.arr => RcMetric.arr,
  RcKpi.gross => RcMetric.gross,
  RcKpi.net => RcMetric.net,
  RcKpi.subscriptions => RcMetric.subscriptions,
  RcKpi.newCustomers => RcMetric.newCustomers,
  RcKpi.activeCustomers => RcMetric.activeCustomers,
  RcKpi.churn => RcMetric.churn,
  RcKpi.arpu => RcMetric.arpu,
};

/// Bezugsfenster der Karte.
enum KpiWindow { current, last28, lastMonth, arpu30 }

KpiWindow kpiWindow(RcKpi k) => switch (k) {
  RcKpi.mrr || RcKpi.arr || RcKpi.subscriptions => KpiWindow.current,
  RcKpi.gross || RcKpi.net || RcKpi.newCustomers || RcKpi.activeCustomers => KpiWindow.last28,
  RcKpi.churn => KpiWindow.lastMonth,
  RcKpi.arpu => KpiWindow.arpu30,
};

/// Aktuelle Werte aus der RevenueCat-Übersicht (Overview-Endpunkt).
class RcOverviewValues {
  const RcOverviewValues({this.mrr, this.activeSubscriptions, this.activeCustomers28d, this.missing = const {}});
  final double? mrr;
  final double? activeSubscriptions;
  final double? activeCustomers28d;

  /// Projekte ohne Wert je Kennzahl (Teilsummen über mehrere Projekte).
  final Map<RcMetric, List<String>> missing;

  /// Wert für die Karten der Chart-Kennzahl [chart]; null, wenn der
  /// Overview-Endpunkt keinen liefert.
  double? of(RcMetric chart) => switch (chart) {
    RcMetric.mrr => mrr,
    RcMetric.subscriptions => activeSubscriptions,
    RcMetric.activeCustomers => activeCustomers28d,
    _ => null,
  };
}

/// Chart-Kennzahlen, deren Karten den aktuellen Wert aus der
/// RevenueCat-Übersicht zeigen.
const rcOverviewMetrics = {RcMetric.mrr, RcMetric.subscriptions, RcMetric.activeCustomers};

/// Aktuelle Werte über mehrere Projekte: je Projekt der Wert der
/// RevenueCat-Übersicht, sonst der jüngste Kurvenwert (MRR und Abos: gestern),
/// danach die Summe. [overview] und [series] je Projekt-ID, [today] ist der
/// Tag nach dem Ende der Reihe einer Kennzahl.
RcOverviewValues sumOverviewValues({
  required Iterable<String> projects,
  required RcOverviewValues? Function(String project) overview,
  required List<SeriesPoint>? Function(String project, RcMetric metric) series,
  required DateTime Function(RcMetric metric) today,
}) {
  final missing = <RcMetric, List<String>>{};
  double? total(RcMetric m) {
    final yesterday = dateOnly(today(m)).subtract(const Duration(days: 1));
    double? sum;
    for (final id in projects) {
      final o = overview(id);
      final days = _byDate(series(id, m));
      final v =
          o?.of(m) ?? (m == RcMetric.activeCustomers ? days.values.lastOrNull : days[yesterday]);
      if (v == null) {
        (missing[m] ??= []).add(id);
      } else {
        sum = (sum ?? 0) + v;
      }
    }
    return sum;
  }

  return RcOverviewValues(
    mrr: total(RcMetric.mrr),
    activeSubscriptions: total(RcMetric.subscriptions),
    activeCustomers28d: total(RcMetric.activeCustomers),
    missing: missing,
  );
}

class KpiFigure {
  const KpiFigure({this.value, this.previous, this.delta, this.spark = const [], this.missing = const []});
  final double? value;

  /// Vergleichswert des Deltas.
  final double? previous;

  /// Nur MRR, ARR, Aktive Abos (ggü. Stand vor 28 Tagen), Umsatz, Netto und
  /// Neue Kunden (ggü. den 28 Tagen davor), jeweils bei vollständigen Fenstern.
  final Delta? delta;

  /// Sparkline-Werte; null = Lücke.
  final List<double?> spark;

  /// Projekte, deren Wert im Kartenwert (teilweise) fehlt: Teilsumme.
  final List<String> missing;
}

Map<DateTime, double> _byDate(List<SeriesPoint>? s) => {
  for (final p in s ?? const <SeriesPoint>[])
    if (p.value != null && !p.incomplete) p.date: p.value!,
};

List<double?> _over(Map<DateTime, double> m, DateRange r, Resolution res) => [for (final b in bucketsIn(r, res)) m[b]];

({double? sum, bool complete}) _sum(Map<DateTime, double> m, DateRange r) {
  double? s;
  var complete = true;
  for (final d in daysIn(r)) {
    final v = m[d];
    if (v == null) {
      complete = false;
    } else {
      s = (s ?? 0) + v;
    }
  }
  return (sum: s, complete: complete);
}

/// Wert einer Karte. [series] je Kennzahl gemäß `kpiPlan`; ARR und Netto
/// werden daraus umgerechnet. [today] ist der Tag nach dem Ende der Reihe,
/// damit auch ein älterer Stand in sich stimmig ist.
KpiFigure kpiFigure(
  RcKpi k, {
  required Map<RcMetric, List<SeriesPoint>?> series,
  required DateTime today,
  RcOverviewValues overview = const RcOverviewValues(),
  NetModel netModel = NetModel.defaults,
}) {
  final metric = kpiMetric(k);
  final chart = chartMetricFor(metric);
  double? convert(double? v) => rcMetricValue(metric, v, netModel: netModel);
  final t = dateOnly(today);
  final y = t.subtract(const Duration(days: 1));
  final d28 = DateRange(y.subtract(const Duration(days: 27)), y);
  final prev28 = DateRange(y.subtract(const Duration(days: 55)), y.subtract(const Duration(days: 28)));
  final points = series[chart] ?? const <SeriesPoint>[];
  final m = _byDate(points).map((d, v) => MapEntry(d, convert(v)!));
  switch (k) {
    case RcKpi.mrr || RcKpi.arr || RcKpi.subscriptions:
      final current = convert(overview.of(chart)) ?? m[y];
      final before = m[y.subtract(const Duration(days: 28))];
      return KpiFigure(
        value: current,
        previous: before,
        delta: current == null || before == null ? null : computeDelta(current, before),
        spark: _over(m, kpiDayWindow(t), Resolution.day),
        missing: overview.missing[chart] ?? const [],
      );
    case RcKpi.gross || RcKpi.net || RcKpi.newCustomers:
      final cur = _sum(m, d28);
      final prev = _sum(m, prev28);
      return KpiFigure(
        value: cur.sum,
        previous: prev.sum,
        delta: cur.complete && prev.complete ? computeDelta(cur.sum!, prev.sum!) : null,
        spark: _over(m, d28, Resolution.day),
        missing: missingProjects(points.where((p) => !p.date.isBefore(d28.start) && !p.date.isAfter(d28.end))),
      );
    case RcKpi.activeCustomers:
      final r = last28Days(t);
      final spark = _over(m, r, Resolution.day);
      return KpiFigure(
        value: overview.activeCustomers28d ?? spark.whereType<double>().lastOrNull,
        spark: spark,
        missing: overview.missing[RcMetric.activeCustomers] ?? const [],
      );
    case RcKpi.churn:
      final last = periodRange(PeriodId.lastMonth, t).start;
      return KpiFigure(value: m[last], spark: _over(m, kpiMonthWindow(t), Resolution.month));
    case RcKpi.arpu:
      final spark = _over(m, kpiMonthWindow(t), Resolution.month);
      return KpiFigure(value: spark.whereType<double>().lastOrNull, spark: spark);
  }
}

/// Art einer Kennzahl für Kopfwert und Statistik.
enum DetailKind { flow, stock, rate }

DetailKind detailKind(RcMetric m) => switch (m) {
  RcMetric.gross || RcMetric.net || RcMetric.newCustomers => DetailKind.flow,
  RcMetric.mrr || RcMetric.arr || RcMetric.subscriptions => DetailKind.stock,
  RcMetric.activeCustomers || RcMetric.churn || RcMetric.arpu => DetailKind.rate,
};

enum DetailStat { sum, average, max, last, min }

class DetailSummary {
  const DetailSummary({required this.kind, this.head, this.previousHead, this.delta, this.stats = const {}});
  final DetailKind kind;

  /// Summe (Fluss) bzw. letzter Wert (Bestand, Rate).
  final double? head;
  final double? previousHead;

  /// Nur Fluss- und Bestandskennzahlen.
  final Delta? delta;

  /// Fluss: Summe, Ø je Auflösungsschritt, Maximum; sonst letzter Wert,
  /// Minimum, Maximum. Keine Mittelung von Raten.
  final Map<DetailStat, double?> stats;
}

DetailSummary summarizeDetail(RcMetric metric, List<double?> current, List<double?> previous) {
  final kind = detailKind(metric);
  final known = current.whereType<double>().toList();
  final prevKnown = previous.whereType<double>().toList();
  double? max(List<double> v) => v.isEmpty ? null : v.reduce((a, b) => a > b ? a : b);
  double? min(List<double> v) => v.isEmpty ? null : v.reduce((a, b) => a < b ? a : b);
  double? sum(List<double> v) => v.isEmpty ? null : v.fold<double>(0, (a, b) => a + b);
  final head = kind == DetailKind.flow ? sum(known) : known.lastOrNull;
  final prevHead = kind == DetailKind.flow ? sum(prevKnown) : prevKnown.lastOrNull;
  final delta = kind == DetailKind.rate || head == null || prevHead == null ? null : computeDelta(head, prevHead);
  return DetailSummary(
    kind: kind,
    head: head,
    previousHead: prevHead,
    delta: delta,
    stats: kind == DetailKind.flow
        ? {
            DetailStat.sum: head,
            DetailStat.average: known.isEmpty ? null : head! / known.length,
            DetailStat.max: max(known),
          }
        : {DetailStat.last: head, DetailStat.min: min(known), DetailStat.max: max(known)},
  );
}

/// Werte je Bucket des Zeitraums (fehlend = Lücke) und die nach Position
/// ausgerichtete, auf gleiche Länge gekürzte Vorperiode.
({List<DateTime> buckets, List<double?> current, List<double?> previous, List<List<String>> missing}) alignDetail(
  List<SeriesPoint> current,
  List<SeriesPoint> previous,
  DateRange range,
  DateRange previousRange,
  Resolution res, {
  double? Function(double?)? transform,
}) {
  Map<DateTime, double?> by(List<SeriesPoint> s) => {
    for (final p in s)
      if (!p.incomplete) bucketStart(p.date, res): p.value,
  };
  double? tf(double? v) => transform == null ? v : transform(v);
  final cur = by(current);
  final missing = {for (final p in current) bucketStart(p.date, res): p.missing};
  final prev = by(previous);
  final buckets = bucketsIn(range, res).toList();
  final prevBuckets = bucketsIn(previousRange, res).take(buckets.length).toList();
  return (
    buckets: buckets,
    missing: [for (final b in buckets) missing[b] ?? const []],
    current: [for (final b in buckets) tf(cur[b])],
    previous: [for (var i = 0; i < buckets.length; i++) i < prevBuckets.length ? tf(prev[prevBuckets[i]]) : null],
  );
}
