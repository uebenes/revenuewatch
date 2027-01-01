/// Feste Zeitraumkarten mit Vergleichszeiträumen (period-comparison,
/// design.md Entscheidung 3). Reine Funktion ohne UI.
library;

import 'periods.dart';

enum CardPeriod { today, yesterday, days7, thisMonth, lastMonth, thisYear, lastYear }

class PeriodCardRange {
  const PeriodCardRange(this.period, this.range, this.compare);
  final CardPeriod period;
  final DateRange range;
  final DateRange compare;

  @override
  bool operator ==(Object other) =>
      other is PeriodCardRange && other.period == period && other.range == range && other.compare == compare;

  @override
  int get hashCode => Object.hash(period, range, compare);

  @override
  String toString() => 'PeriodCardRange(${period.name}, $range, $compare)';
}

DateTime _min(DateTime a, DateTime b) => a.isBefore(b) ? a : b;

/// Karten in Anzeigereihenfolge für den Kalendertag [today] einer Quelle
/// (RevenueCat: UTC-Tag; AdMob: Tag in der Reporting-Zeitzone).
///
/// - Heute ggü. gleichem Wochentag der Vorwoche
/// - Gestern ggü. gleichem Wochentag der Vorwoche
/// - Letzte 7 Tage (bis gestern) ggü. den 7 Tagen davor
/// - Dieser Monat (1. bis gestern) ggü. gleich vielen Tagen des Vormonats,
///   höchstens bis dessen Monatsende; entfällt am Monatsersten
/// - Letzter Monat ggü. vorletztem Monat
/// - Dieses Jahr (1. Januar bis gestern) ggü. gleichem Zeitraum des Vorjahres
///   (29. Februar → 28. Februar); entfällt am 1. Januar
/// - Letztes Jahr (1. Januar bis 31. Dezember) ggü. vorletztem Jahr; immer da
List<PeriodCardRange> comparisonCards(DateTime today) {
  final t = DateTime.utc(today.year, today.month, today.day);
  final y = t.subtract(const Duration(days: 1));
  DateTime back(DateTime d, int days) => d.subtract(Duration(days: days));
  final cards = <PeriodCardRange>[
    PeriodCardRange(CardPeriod.today, DateRange(t, t), DateRange(back(t, 7), back(t, 7))),
    PeriodCardRange(CardPeriod.yesterday, DateRange(y, y), DateRange(back(y, 7), back(y, 7))),
    PeriodCardRange(CardPeriod.days7, DateRange(back(t, 7), y), DateRange(back(t, 14), back(t, 8))),
  ];
  final monthStart = DateTime.utc(t.year, t.month, 1);
  final prevMonthStart = addMonths(monthStart, -1);
  if (t.day > 1) {
    final end = _min(DateTime.utc(prevMonthStart.year, prevMonthStart.month, y.day), lastDayOfMonth(prevMonthStart));
    cards.add(PeriodCardRange(CardPeriod.thisMonth, DateRange(monthStart, y), DateRange(prevMonthStart, end)));
  }
  cards.add(
    PeriodCardRange(
      CardPeriod.lastMonth,
      DateRange(prevMonthStart, back(monthStart, 1)),
      DateRange(addMonths(prevMonthStart, -1), back(prevMonthStart, 1)),
    ),
  );
  if (!(t.month == 1 && t.day == 1)) {
    final prevYearMonth = DateTime.utc(y.year - 1, y.month, 1);
    final end = _min(DateTime.utc(y.year - 1, y.month, y.day), lastDayOfMonth(prevYearMonth));
    cards.add(
      PeriodCardRange(
        CardPeriod.thisYear,
        DateRange(DateTime.utc(t.year, 1, 1), y),
        DateRange(DateTime.utc(t.year - 1, 1, 1), end),
      ),
    );
  }
  DateRange year(int y) => DateRange(DateTime.utc(y, 1, 1), DateTime.utc(y, 12, 31));
  cards.add(PeriodCardRange(CardPeriod.lastYear, year(t.year - 1), year(t.year - 2)));
  return cards;
}
