import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/period_cards.dart';
import 'package:revenuewatch/domain/periods.dart';

DateRange r(int y1, int m1, int d1, int y2, int m2, int d2) =>
    DateRange(DateTime.utc(y1, m1, d1), DateTime.utc(y2, m2, d2));

Map<CardPeriod, PeriodCardRange> cards(int y, int m, int d) => {
  for (final c in comparisonCards(DateTime.utc(y, m, d))) c.period: c,
};

void main() {
  test('normaler Tag (9. Dezember): Reihenfolge, Zeiträume, Vergleiche', () {
    final list = comparisonCards(DateTime.utc(2026, 12, 9, 14, 30));
    expect(list.map((c) => c.period), CardPeriod.values);
    final c = {for (final x in list) x.period: x};
    expect(c[CardPeriod.today]!.range, r(2026, 12, 9, 2026, 12, 9));
    expect(c[CardPeriod.today]!.compare, r(2026, 12, 2, 2026, 12, 2));
    expect(c[CardPeriod.yesterday]!.range, r(2026, 12, 8, 2026, 12, 8));
    expect(c[CardPeriod.yesterday]!.compare, r(2026, 12, 1, 2026, 12, 1));
    expect(c[CardPeriod.days7]!.range, r(2026, 12, 2, 2026, 12, 8));
    expect(c[CardPeriod.days7]!.compare, r(2026, 11, 25, 2026, 12, 1));
    expect(c[CardPeriod.thisMonth]!.range, r(2026, 12, 1, 2026, 12, 8));
    expect(c[CardPeriod.thisMonth]!.compare, r(2026, 11, 1, 2026, 11, 8));
    expect(c[CardPeriod.lastMonth]!.range, r(2026, 11, 1, 2026, 11, 30));
    expect(c[CardPeriod.lastMonth]!.compare, r(2026, 10, 1, 2026, 10, 31));
    expect(c[CardPeriod.thisYear]!.range, r(2026, 1, 1, 2026, 12, 8));
    expect(c[CardPeriod.thisYear]!.compare, r(2025, 1, 1, 2025, 12, 8));
    expect(c[CardPeriod.lastYear]!.range, r(2025, 1, 1, 2025, 12, 31));
    expect(c[CardPeriod.lastYear]!.compare, r(2024, 1, 1, 2024, 12, 31));
  });

  test('Monatsende: 31. März vergleicht mit dem ganzen Februar', () {
    expect(cards(2026, 3, 31)[CardPeriod.thisMonth]!.compare, r(2026, 2, 1, 2026, 2, 28));
    expect(cards(2028, 3, 31)[CardPeriod.thisMonth]!.compare, r(2028, 2, 1, 2028, 2, 29));
    expect(cards(2026, 3, 31)[CardPeriod.thisMonth]!.range, r(2026, 3, 1, 2026, 3, 30));
  });

  test('Schaltjahr: gestern 29. Februar → Vorjahr endet am 28. Februar', () {
    final c = cards(2028, 3, 1);
    expect(c[CardPeriod.thisYear]!.range, r(2028, 1, 1, 2028, 2, 29));
    expect(c[CardPeriod.thisYear]!.compare, r(2027, 1, 1, 2027, 2, 28));
    expect(c[CardPeriod.lastMonth]!.range, r(2028, 2, 1, 2028, 2, 29));
  });

  test('Monatserster: keine Karte „Dieser Monat“', () {
    final c = cards(2026, 9, 1);
    expect(c.containsKey(CardPeriod.thisMonth), isFalse);
    expect(c[CardPeriod.lastMonth]!.range, r(2026, 8, 1, 2026, 8, 31));
    expect(c[CardPeriod.lastMonth]!.compare, r(2026, 7, 1, 2026, 7, 31));
  });

  test('1. Januar: weder „Dieser Monat“ noch „Dieses Jahr“; Vorjahresmonate und „Letztes Jahr“', () {
    final c = cards(2027, 1, 1);
    expect(c.keys, [
      CardPeriod.today,
      CardPeriod.yesterday,
      CardPeriod.days7,
      CardPeriod.lastMonth,
      CardPeriod.lastYear,
    ]);
    expect(c[CardPeriod.yesterday]!.range, r(2026, 12, 31, 2026, 12, 31));
    expect(c[CardPeriod.lastMonth]!.range, r(2026, 12, 1, 2026, 12, 31));
    expect(c[CardPeriod.lastMonth]!.compare, r(2026, 11, 1, 2026, 11, 30));
    expect(c[CardPeriod.lastYear]!.range, r(2026, 1, 1, 2026, 12, 31));
    expect(c[CardPeriod.lastYear]!.compare, r(2025, 1, 1, 2025, 12, 31));
  });

  test('2. Januar: Jahr = nur 1. Januar', () {
    final c = cards(2027, 1, 2);
    expect(c[CardPeriod.thisYear]!.range, r(2027, 1, 1, 2027, 1, 1));
    expect(c[CardPeriod.thisYear]!.compare, r(2026, 1, 1, 2026, 1, 1));
    expect(c[CardPeriod.thisMonth]!.compare, r(2026, 12, 1, 2026, 12, 1));
    expect(c.keys.last, CardPeriod.lastYear);
    expect(c[CardPeriod.lastYear]!.range, r(2026, 1, 1, 2026, 12, 31));
  });

  test('Letztes Jahr war ein Schaltjahr: 366 gegen 365 Tage', () {
    for (final c in [cards(2029, 1, 1), cards(2029, 7, 14), cards(2029, 12, 31)]) {
      expect(c[CardPeriod.lastYear]!.range, r(2028, 1, 1, 2028, 12, 31));
      expect(c[CardPeriod.lastYear]!.range.days, 366);
      expect(c[CardPeriod.lastYear]!.compare, r(2027, 1, 1, 2027, 12, 31));
      expect(c[CardPeriod.lastYear]!.compare.days, 365);
    }
  });

  test('7 Tage gleich lang wie Vergleich', () {
    for (final d in [DateTime.utc(2026, 3, 1), DateTime.utc(2026, 1, 3), DateTime.utc(2028, 2, 29)]) {
      final c = {for (final x in comparisonCards(d)) x.period: x};
      expect(c[CardPeriod.days7]!.range.days, 7);
      expect(c[CardPeriod.days7]!.compare.days, 7);
      expect(c[CardPeriod.days7]!.compare.end.add(const Duration(days: 1)), c[CardPeriod.days7]!.range.start);
    }
  });
}
