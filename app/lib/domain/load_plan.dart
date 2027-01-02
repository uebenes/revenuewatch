/// Ladeumfang je Ansicht (data-sync „Nur benötigte Daten laden“,
/// design.md Entscheidungen 4 und 7). Reine Funktionen: welche RevenueCat-
/// Reihen eine Ansicht braucht. Ausgeführt von [runRcPlan].
library;

import 'period_cards.dart';
import 'periods.dart';
import 'rc_filters.dart';
import 'rc_metrics.dart';

class RcFetch {
  const RcFetch(this.metric, this.range, this.resolution, {this.filter = RcFilterSelection.none, this.project});
  final RcMetric metric;
  final DateRange range;
  final Resolution resolution;
  final RcFilterSelection filter;

  /// Projekt-ID; null = alle einbezogenen Projekte (Summe). Beim Laden wird
  /// daraus ein Abruf je Projekt (`runRcPlan`).
  final String? project;

  @override
  bool operator ==(Object other) =>
      other is RcFetch &&
      other.metric == metric &&
      other.range == range &&
      other.resolution == resolution &&
      other.filter == filter &&
      other.project == project;

  @override
  int get hashCode => Object.hash(metric, range, resolution, filter, project);

  @override
  String toString() => 'RcFetch(${metric.name}, $range, ${resolution.name}${project == null ? '' : ', $project'})';
}

/// Tage des 30-Tage-Verlaufs der Übersicht (bis gestern).
DateRange overviewHistoryRange(DateTime todayUtc) {
  final y = dateOnly(todayUtc).subtract(const Duration(days: 1));
  return DateRange(y.subtract(const Duration(days: 29)), y);
}

/// Monate des 12-Monats-Verlaufs der Übersicht (abgeschlossene Kalendermonate).
DateRange overviewMonthsRange(DateTime todayUtc) => periodRange(PeriodId.months12, todayUtc);

/// Übersicht: genau eine Tagesreihe Bruttoumsatz über alle Zeitraumkarten
/// (inkl. Vergleichszeiträume), den 30-Tage- und den 12-Monats-Verlauf, bis
/// gestern. Der laufende Tag kommt getrennt aus `fetchToday`, AdMob aus dem
/// eigenen Sync.
List<RcFetch> overviewPlan(DateTime todayUtc) {
  final today = dateOnly(todayUtc);
  final y = today.subtract(const Duration(days: 1));
  final ranges = [
    overviewMonthsRange(today),
    for (final c in comparisonCards(today))
      if (c.period != CardPeriod.today) ...[c.range, c.compare],
  ];
  var start = overviewHistoryRange(today).start;
  for (final r in ranges) {
    if (r.start.isBefore(start)) start = r.start;
  }
  return [RcFetch(RcMetric.gross, DateRange(start, y), Resolution.day)];
}

/// Gemeinsames Tagesfenster der Kennzahlkarten (90 Tage bis gestern).
DateRange kpiDayWindow(DateTime todayUtc) {
  final y = dateOnly(todayUtc).subtract(const Duration(days: 1));
  return DateRange(y.subtract(const Duration(days: 89)), y);
}

/// Monatsfenster für Churn und ARPU (12 abgeschlossene Monate).
DateRange kpiMonthWindow(DateTime todayUtc) => periodRange(PeriodId.months12, todayUtc);

/// RevenueCat-Übersicht: die Reihen der Kennzahlkarten in Kartenreihenfolge.
/// MRR, Umsatz, Abos und Neue Kunden aus dem gemeinsamen 90-Tage-Fenster,
/// Aktive Kunden 28 Tage, Churn und ARPU 12 Monate → 7 Anfragen bei leerem
/// Cache. ARR und Netto entstehen aus MRR und Umsatz ([chartMetricFor]).
List<RcFetch> kpiPlan(DateTime todayUtc) {
  final days = kpiDayWindow(todayUtc);
  final months = kpiMonthWindow(todayUtc);
  return [
    RcFetch(RcMetric.mrr, days, Resolution.day),
    RcFetch(RcMetric.gross, days, Resolution.day),
    RcFetch(RcMetric.subscriptions, days, Resolution.day),
    RcFetch(RcMetric.newCustomers, days, Resolution.day),
    RcFetch(RcMetric.activeCustomers, last28Days(todayUtc), Resolution.day),
    RcFetch(RcMetric.churn, months, Resolution.month),
    RcFetch(RcMetric.arpu, months, Resolution.month),
  ];
}

/// Detailseite: gewählte Kennzahl samt Vorperiode, mit Filter.
List<RcFetch> detailPlan(
  RcMetric metric,
  PeriodId period,
  Resolution resolution,
  DateTime todayUtc, {
  RcFilterSelection filter = RcFilterSelection.none,
  bool compare = true,
}) {
  final range = periodRange(period, todayUtc);
  return [
    RcFetch(metric, range, resolution, filter: filter),
    if (compare)
      RcFetch(metric, range.previous(calendarMonths: isCalendarMonthPeriod(period)), resolution, filter: filter),
  ];
}
