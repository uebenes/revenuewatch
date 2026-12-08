import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/periods.dart';

void main() {
  DateTime d(int m, int day) => DateTime.utc(2026, m, day);

  test('gewichtete Quoten (PoC Summary-Formeln)', () {
    const c = AdCounts(earningsMicros: 39530000, impressions: 12531, requests: 20000, matched: 15000, clicks: 125);
    expect(c.ecpm, closeTo(39.53 / 12531 * 1000, 1e-9));
    expect(c.matchRate, closeTo(75, 1e-9));
    expect(c.showRate, closeTo(12531 / 15000 * 100, 1e-9));
    expect(c.ctr, closeTo(125 / 12531 * 100, 1e-9));
  });

  test('Division durch 0 ist unbekannt', () {
    const c = AdCounts(earningsMicros: 1000000);
    expect(c.ecpm, isNull);
    expect(c.matchRate, isNull);
    expect(c.showRate, isNull);
    expect(c.ctr, isNull);
    expect(c.value(AdMetric.revenue), 1.0);
  });

  test('Wochen-eCPM ist Summe/Summe, kein Mittel der Tageswerte', () {
    // Montag 2026-08-03 .. Sonntag 2026-08-09
    final days = {
      d(8, 3): const AdCounts(earningsMicros: 10000000, impressions: 1000), // eCPM 10
      d(8, 4): const AdCounts(earningsMicros: 1000000, impressions: 9000), // eCPM 0,111
    };
    final b = aggregateAdDays(days: days, range: DateRange(d(8, 3), d(8, 9)), resolution: Resolution.week);
    expect(b, hasLength(1));
    expect(b.single.value(AdMetric.ecpm), closeTo(11 / 10000 * 1000, 1e-9));
    expect(b.single.value(AdMetric.ecpm), isNot(closeTo((10 + 1 / 9) / 2, 1e-3)));
    expect(b.single.coveredDays, 2);
    expect(b.single.incomplete, isTrue);
  });

  test('Match Rate, Show Rate und CTR über Wochen gewichtet', () {
    final days = {
      d(8, 3): const AdCounts(requests: 100, matched: 90, impressions: 80, clicks: 8),
      d(8, 4): const AdCounts(requests: 900, matched: 450, impressions: 400, clicks: 4),
    };
    final b = aggregateAdDays(days: days, range: DateRange(d(8, 3), d(8, 4)), resolution: Resolution.week).single;
    expect(b.value(AdMetric.matchRate), closeTo(540 / 1000 * 100, 1e-9));
    expect(b.value(AdMetric.showRate), closeTo(480 / 540 * 100, 1e-9));
    expect(b.value(AdMetric.ctr), closeTo(12 / 480 * 100, 1e-9));
  });

  test('Lücken bleiben Lücken, keine Nullen', () {
    final days = {d(8, 1): const AdCounts(earningsMicros: 5000000, impressions: 10)};
    final b = aggregateAdDays(days: days, range: DateRange(d(8, 1), d(8, 4)), resolution: Resolution.day);
    expect(b.map((e) => e.value(AdMetric.revenue)), [5.0, null, null, null]);
    expect(b[1].counts, isNull);
    final s = summarizeAdDays(days, DateRange(d(8, 1), d(8, 4)));
    expect(s.coveredDays, 1);
    expect(s.totalDays, 4);
  });

  test('Monatsaggregation und vorläufige Tage', () {
    final days = {
      for (var i = 1; i <= 31; i++) d(7, i): const AdCounts(earningsMicros: 1000000, impressions: 100),
      d(8, 1): const AdCounts(earningsMicros: 2000000, impressions: 100),
    };
    final b = aggregateAdDays(
      days: days,
      range: DateRange(d(7, 1), d(8, 1)),
      resolution: Resolution.month,
      provisionalDays: {d(8, 1)},
    );
    expect(b, hasLength(2));
    expect(b[0].value(AdMetric.revenue), closeTo(31, 1e-9));
    expect(b[0].incomplete, isFalse);
    expect(b[1].provisional, isTrue);
    expect(b[1].incomplete, isTrue);
  });

  test('Plattformaufteilung', () {
    const c = AdCounts(earningsMicros: 3000000, androidMicros: 1000000, iosMicros: 2000000);
    expect(c.value(AdMetric.androidRevenue)! + c.value(AdMetric.iosRevenue)!, closeTo(c.earnings, 1e-9));
  });
}
