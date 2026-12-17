import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/periods.dart';

void main() {
  final now = DateTime.utc(2026, 8, 15, 10);

  test('1 bis 24 Monate sind volle, abgeschlossene Kalendermonate (PoC test_month_ranges)', () {
    for (var n = 1; n <= 24; n++) {
      final r = monthsRange(n, now);
      expect(r.start.day, 1);
      expect(monthsBetween(r.start, r.end) + 1, n);
      expect(r.end, DateTime.utc(2026, 7, 31));
    }
    for (final bad in [0, 25, 999]) {
      expect(() => monthsRange(bad, now), throwsArgumentError);
    }
  });

  test('Zeiträume relativ zu heute (UTC)', () {
    expect(periodRange(PeriodId.currentMonth, now), DateRange(DateTime.utc(2026, 8, 1), DateTime.utc(2026, 8, 14)));
    expect(periodRange(PeriodId.lastMonth, now), DateRange(DateTime.utc(2026, 7, 1), DateTime.utc(2026, 7, 31)));
    expect(periodRange(PeriodId.days30, now), DateRange(DateTime.utc(2026, 7, 16), DateTime.utc(2026, 8, 14)));
    expect(periodRange(PeriodId.days30, now).days, 30);
    expect(periodRange(PeriodId.days90, now).days, 90);
    expect(periodRange(PeriodId.days7, now), DateRange(DateTime.utc(2026, 8, 8), DateTime.utc(2026, 8, 14)));
    expect(periodRange(PeriodId.months12, now), DateRange(DateTime.utc(2025, 8, 1), DateTime.utc(2026, 7, 31)));
    expect(periodRange(PeriodId.months24, now).start, DateTime.utc(2024, 8, 1));
  });

  test('laufender Monat am Monatsersten nicht verfügbar', () {
    final first = DateTime.utc(2026, 9, 1, 0, 30);
    expect(isPeriodAvailable(PeriodId.currentMonth, first), isFalse);
    expect(() => periodRange(PeriodId.currentMonth, first), throwsA(isA<PeriodUnavailable>()));
    expect(isPeriodAvailable(PeriodId.currentMonth, now), isTrue);
  });

  test('UTC-Tagesgrenze: lokale Zeit wird nach UTC umgerechnet', () {
    // 2026-09-01 01:00 in UTC+2 ist noch der 31.08. in UTC.
    final local = DateTime.parse('2026-09-01T01:00:00+02:00');
    expect(isPeriodAvailable(PeriodId.currentMonth, local), isTrue);
    expect(periodRange(PeriodId.currentMonth, local).end, DateTime.utc(2026, 8, 30));
  });

  test('Jahreswechsel', () {
    final jan = DateTime.utc(2027, 1, 10);
    expect(periodRange(PeriodId.lastMonth, jan), DateRange(DateTime.utc(2026, 12, 1), DateTime.utc(2026, 12, 31)));
    expect(periodRange(PeriodId.months12, jan).start, DateTime.utc(2026, 1, 1));
  });

  test('28-Tage-Fenster', () {
    final r = last28Days(now);
    expect(r.days, 28);
    expect(r.end, DateTime.utc(2026, 8, 14));
  });

  test('Buckets: ISO-Wochen und Monate', () {
    // 2026-08-15 ist ein Samstag.
    expect(bucketStart(DateTime.utc(2026, 8, 15), Resolution.week), DateTime.utc(2026, 8, 10));
    final r = DateRange(DateTime.utc(2026, 7, 16), DateTime.utc(2026, 8, 14));
    expect(bucketsIn(r, Resolution.month), [DateTime.utc(2026, 7, 1), DateTime.utc(2026, 8, 1)]);
    expect(bucketsIn(r, Resolution.week).first, DateTime.utc(2026, 7, 13));
    expect(bucketsIn(r, Resolution.day).length, 30);
  });

  test('Vorperiode', () {
    final r = DateRange(DateTime.utc(2026, 5, 1), DateTime.utc(2026, 7, 31));
    expect(r.previous(calendarMonths: true), DateRange(DateTime.utc(2026, 2, 1), DateTime.utc(2026, 4, 30)));
    final d = DateRange(DateTime.utc(2026, 7, 16), DateTime.utc(2026, 8, 14));
    expect(d.previous(), DateRange(DateTime.utc(2026, 6, 16), DateTime.utc(2026, 7, 15)));
  });

  test('Reihenfolge und Standardliste ohne 3/6 Monate', () {
    expect(PeriodId.values, [
      PeriodId.days7,
      PeriodId.days30,
      PeriodId.days90,
      PeriodId.currentMonth,
      PeriodId.lastMonth,
      PeriodId.months12,
      PeriodId.months24,
    ]);
    expect(periodFromName('months3'), isNull);
    expect(periodFromName('months6'), isNull);
    expect(periodFromName('quatsch'), isNull);
    expect(periodFromName(42), isNull);
    expect(periodFromName('days7'), PeriodId.days7);
  });

  test('Monatserster: alle Zeiträume außer laufendem Monat, korrekte Grenzen', () {
    final first = DateTime.utc(2026, 3, 1, 8);
    for (final p in PeriodId.values) {
      if (p == PeriodId.currentMonth) {
        expect(isPeriodAvailable(p, first), isFalse);
        continue;
      }
      final r = periodRange(p, first);
      expect(r.end, DateTime.utc(2026, 2, 28), reason: p.name);
    }
    expect(periodRange(PeriodId.days7, first).start, DateTime.utc(2026, 2, 22));
    expect(periodRange(PeriodId.lastMonth, first), DateRange(DateTime.utc(2026, 2, 1), DateTime.utc(2026, 2, 28)));
    expect(periodRange(PeriodId.months24, first).start, DateTime.utc(2024, 3, 1));
  });

  test('Vorperiode 7 Tage und Kalendermonate', () {
    final r = periodRange(PeriodId.days7, now);
    expect(r.previous(), DateRange(DateTime.utc(2026, 8, 1), DateTime.utc(2026, 8, 7)));
    expect(isCalendarMonthPeriod(PeriodId.days7), isFalse);
    expect(isCalendarMonthPeriod(PeriodId.months12), isTrue);
  });
}
