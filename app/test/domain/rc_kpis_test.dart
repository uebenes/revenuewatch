// Kennzahlkarten und Detail-Zusammenfassung (redesign-v2 Tasks 7.1/7.3).
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/delta.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_kpis.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';

void main() {
  final today = DateTime.utc(2026, 8, 15);
  final y = DateTime.utc(2026, 8, 14);
  List<SeriesPoint> days(DateRange r, double Function(DateTime) v) => [for (final d in daysIn(r)) SeriesPoint(d, v(d))];

  test('Umsatz: 28 Tage ggü. 28 davor; Lücke → kein Delta', () {
    final r = DateRange(y.subtract(const Duration(days: 89)), y);
    final d28start = y.subtract(const Duration(days: 27));
    final s = days(r, (d) => d.isBefore(d28start) ? 1000 / 28 : 1200 / 28);
    final f = kpiFigure(RcKpi.gross, series: {RcMetric.gross: s}, today: today);
    expect(f.value, closeTo(1200, 1e-6));
    expect(f.previous, closeTo(1000, 1e-6));
    expect(f.delta!.direction, DeltaDirection.up);
    expect(f.spark, hasLength(28));
    final gap = [...s]..removeWhere((p) => p.date == DateTime.utc(2026, 7, 1));
    expect(kpiFigure(RcKpi.gross, series: {RcMetric.gross: gap}, today: today).delta, isNull);
  });

  test('MRR: Übersichtswert, Delta zum Stand vor 28 Tagen, Sparkline 90 Tage', () {
    final r = DateRange(y.subtract(const Duration(days: 89)), y);
    final f = kpiFigure(
      RcKpi.mrr,
      series: {RcMetric.mrr: days(r, (d) => 100)},
      today: today,
      overview: const RcOverviewValues(mrr: 120),
    );
    expect(f.value, 120);
    expect(f.delta!.percent, closeTo(20, 1e-9));
    expect(f.spark, hasLength(90));
  });

  test('Churn: Rate des letzten Monats, kein Delta; ARPU letzte reife Kohorte', () {
    final months = [for (var m = 1; m <= 7; m++) SeriesPoint(DateTime.utc(2026, m, 1), m.toDouble())];
    final churn = kpiFigure(RcKpi.churn, series: {RcMetric.churn: months}, today: today);
    expect(churn.value, 7);
    expect(churn.delta, isNull);
    final arpu = kpiFigure(RcKpi.arpu, series: {RcMetric.arpu: months.take(5).toList()}, today: today);
    expect(arpu.value, 5);
  });

  test('Detail: Fluss = Summe/Ø/Max mit Delta; Bestand = letzter Wert; Rate ohne Delta', () {
    final flow = summarizeDetail(RcMetric.gross, [10, null, 20], [5, 5, 5]);
    expect(flow.head, 30);
    expect(flow.stats[DetailStat.average], 15);
    expect(flow.stats[DetailStat.max], 20);
    expect(flow.delta!.percent, closeTo(100, 1e-9));
    final stock = summarizeDetail(RcMetric.mrr, [10, 30, 20], [15]);
    expect(stock.head, 20);
    expect(stock.stats[DetailStat.min], 10);
    expect(stock.delta, isNotNull);
    final rate = summarizeDetail(RcMetric.churn, [4, 5], [3, 3]);
    expect(rate.head, 5);
    expect(rate.delta, isNull);
    expect(rate.stats.containsKey(DetailStat.average), isFalse);
  });

  test('Vorperiode nach Position ausgerichtet und auf gleiche Länge gekürzt', () {
    final cur = DateRange(DateTime.utc(2026, 3, 1), DateTime.utc(2026, 3, 31));
    final prev = DateRange(DateTime.utc(2026, 2, 1), DateTime.utc(2026, 2, 28));
    final a = alignDetail(
      days(cur, (d) => d.day.toDouble()),
      days(prev, (d) => -d.day.toDouble()),
      cur,
      prev,
      Resolution.day,
    );
    expect(a.current, hasLength(31));
    expect(a.previous, hasLength(31));
    expect(a.previous[0], -1);
    expect(a.previous[27], -28);
    expect(a.previous[28], isNull); // Februar hat keine 29.–31.
  });
}
