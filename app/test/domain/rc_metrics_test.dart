import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';

import '../fixtures/rc_charts.dart';

void main() {
  final today = DateTime.utc(2026, 8, 15);
  final july = DateRange(DateTime.utc(2026, 7, 1), DateTime.utc(2026, 7, 31));

  ({List<SeriesPoint> points, int excluded}) extract(Map<String, Object?> fixture, RcMetric m, [DateRange? range]) {
    final def = rcMetricDefs[m]!;
    return extractRcPoints(fixture, def.measure, range ?? july, cohortMaturity: def.cohortMaturity, today: today);
  }

  test('Brutto: richtiges Measure, unvollständiger Punkt ausgeschlossen', () {
    final r = extract(revenueFixture, RcMetric.gross);
    expect(r.points.map((p) => p.value), [119.0, 59.5]);
    expect(r.excluded, 1);
    expect(summarizeSeries(r.points, RcAggregate.sum), 178.5);
  });

  test('Segmentierte Antwort nutzt nur Segment 0 (Total)', () {
    final r = extract(segmentedRevenueFixture, RcMetric.gross);
    expect(r.points.single.value, 100.0);
  });

  test('MRR: Bestand, Zusammenfassung ist letzter Wert', () {
    final r = extract(mrrFixture, RcMetric.mrr, DateRange(DateTime.utc(2026, 5, 1), DateTime.utc(2026, 7, 31)));
    expect(r.points, hasLength(3));
    expect(summarizeSeries(r.points, rcMetricDefs[RcMetric.mrr]!.aggregate), 1150.0);
  });

  test('Aktive Abos: Measure Actives', () {
    expect(extract(activesFixture, RcMetric.subscriptions).points.single.value, 210);
  });

  test('Neue Kunden', () {
    expect(extract(newCustomersFixture, RcMetric.newCustomers).points, hasLength(2));
  });

  test('Aktive Kunden: 28-Tage-Fenster', () {
    final r = extract(
      activeCustomersFixture,
      RcMetric.activeCustomers,
      DateRange(DateTime.utc(2026, 7, 18), DateTime.utc(2026, 7, 31)),
    );
    expect(r.points, hasLength(14));
  });

  test('Churn: Prozentwert nicht × 100, richtiges Measure (PoC test_measure_mapping)', () {
    final r = extract(churnFixture, RcMetric.churn);
    expect(r.points, [SeriesPoint(DateTime.utc(2026, 7, 1), 4.2)]);
    expect(r.excluded, 1);
  });

  test('ARPU: unreife Kohorten ausgeschlossen', () {
    final r = extract(arpuFixture, RcMetric.arpu, DateRange(DateTime.utc(2026, 5, 1), DateTime.utc(2026, 7, 31)));
    expect(r.points.single.date, DateTime.utc(2026, 5, 1));
    expect(r.excluded, 1);
  });

  test('Fehlendes Measure ist Formatfehler', () {
    expect(() => extractRcPoints(mrrFixture, 'Revenue', july, today: today), throwsA(isA<ChartFormatException>()));
  });

  test('Acht Kennzahlen mit Auflösungscodes', () {
    expect(rcMetricDefs, hasLength(8));
    expect(Resolution.values.map(rcResolutionCode), [0, 1, 2]);
  });

  group('Summe über Projekte', () {
    final d1 = DateTime.utc(2026, 7, 1);
    final d2 = DateTime.utc(2026, 7, 2);

    test('Summierbar sind genau Umsatz, Kunden, MRR und Abos', () {
      expect(
        {for (final e in rcMetricDefs.entries) if (e.value.summable) e.key},
        {
          RcMetric.gross,
          RcMetric.net,
          RcMetric.newCustomers,
          RcMetric.activeCustomers,
          RcMetric.mrr,
          RcMetric.subscriptions,
        },
      );
    });

    test('MRR zweier Projekte', () {
      expect(sumProjectSeries({'a': [SeriesPoint(d1, 100)], 'b': [SeriesPoint(d1, 50)]}), [SeriesPoint(d1, 150)]);
    });

    test('Unvollständiger Punkt eines Projekts: Teilsumme mit fehlendem Projekt', () {
      final s = sumProjectSeries({
        'a': [SeriesPoint(d1, 100), SeriesPoint(d2, 100)],
        'b': [SeriesPoint(d1, 50), SeriesPoint(d2, 7, incomplete: true)],
      });
      expect(s, [SeriesPoint(d1, 150), SeriesPoint(d2, 100, missing: const ['b'])]);
      expect(missingProjects(s), ['b']);
    });

    test('Kein Projekt liefert einen Wert: Lücke; 0 ist ein Wert', () {
      expect(sumProjectSeries({'a': [SeriesPoint(d1, null)], 'b': null}), isEmpty);
      expect(sumProjectSeries({'a': [SeriesPoint(d1, 0)], 'b': [SeriesPoint(d1, 0)]}), [SeriesPoint(d1, 0)]);
    });
  });
}
