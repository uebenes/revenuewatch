/// Zeiträume in UTC, portiert aus `poc/moneta/periods.py`.
///
/// Alle Daten sind reine Kalenderdaten (UTC-Mitternacht). Es werden nur
/// abgeschlossene Tage verwendet: „gestern“ ist der letzte abgeschlossene Tag.
library;

/// Zeiträume der Detail- und Analyseseiten in Anzeigereihenfolge (Standard 30 Tage).
enum PeriodId { days7, days30, days90, currentMonth, lastMonth, months12, months24 }

enum Resolution { day, week, month }

/// Geschlossenes Datumsintervall [start, end] auf UTC-Kalendertagen.
class DateRange {
  const DateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  int get days => end.difference(start).inDays + 1;

  bool contains(DateTime d) => !d.isBefore(start) && !d.isAfter(end);

  /// Gleich lange Vorperiode direkt vor diesem Zeitraum. Bei Kalendermonaten
  /// werden ebenso viele volle Monate davor verwendet.
  DateRange previous({bool calendarMonths = false}) {
    if (calendarMonths) {
      final months = monthsBetween(start, end) + 1;
      final s = addMonths(start, -months);
      return DateRange(s, start.subtract(const Duration(days: 1)));
    }
    final e = start.subtract(const Duration(days: 1));
    return DateRange(e.subtract(Duration(days: days - 1)), e);
  }

  @override
  bool operator ==(Object other) => other is DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'DateRange(${isoDate(start)}..${isoDate(end)})';
}

class PeriodUnavailable implements Exception {
  const PeriodUnavailable(this.reason);
  final String reason;
  @override
  String toString() => 'PeriodUnavailable: $reason';
}

DateTime utcDate(int y, int m, int d) => DateTime.utc(y, m, d);

DateTime dateOnly(DateTime t) {
  final u = t.toUtc();
  return DateTime.utc(u.year, u.month, u.day);
}

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseIsoDate(String s) {
  final p = s.split('-');
  if (p.length != 3) throw FormatException('Ungültiges Datum', s);
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

DateTime addMonths(DateTime d, int months) {
  final index = d.year * 12 + d.month - 1 + months;
  return DateTime.utc(index ~/ 12, index % 12 + 1, 1);
}

int monthsBetween(DateTime a, DateTime b) => (b.year - a.year) * 12 + b.month - a.month;

DateTime lastDayOfMonth(DateTime d) => DateTime.utc(d.year, d.month + 1, 0);

bool isCalendarMonthPeriod(PeriodId p) => p == PeriodId.lastMonth || p == PeriodId.months12 || p == PeriodId.months24;

/// „Laufender Monat“ ist am Monatsersten nicht auswählbar.
bool isPeriodAvailable(PeriodId p, DateTime now) => p != PeriodId.currentMonth || now.toUtc().day != 1;

/// Gespeicherten Zeitraum lesen; entfallene (3/6 Monate) und unbekannte Werte
/// → null (Aufrufer nimmt den Standard).
PeriodId? periodFromName(Object? name) => name is String ? PeriodId.values.asNameMap()[name] : null;

/// Berechnet den tatsächlichen Zeitraum für [p] relativ zu [now] (UTC).
DateRange periodRange(PeriodId p, DateTime now) {
  final today = dateOnly(now);
  final yesterday = today.subtract(const Duration(days: 1));
  final lastMonthEnd = DateTime.utc(today.year, today.month, 1).subtract(const Duration(days: 1));
  DateRange months(int n) => DateRange(addMonths(lastMonthEnd, -(n - 1)), lastMonthEnd);
  switch (p) {
    case PeriodId.currentMonth:
      if (today.day == 1) {
        throw const PeriodUnavailable('Der laufende Monat hat noch keinen abgeschlossenen Tag');
      }
      return DateRange(DateTime.utc(today.year, today.month, 1), yesterday);
    case PeriodId.lastMonth:
      return months(1);
    case PeriodId.days7:
      return DateRange(yesterday.subtract(const Duration(days: 6)), yesterday);
    case PeriodId.days30:
      return DateRange(yesterday.subtract(const Duration(days: 29)), yesterday);
    case PeriodId.days90:
      return DateRange(yesterday.subtract(const Duration(days: 89)), yesterday);
    case PeriodId.months12:
      return months(12);
    case PeriodId.months24:
      return months(24);
  }
}

/// Generische n-Monats-Variante (1–24) wie im PoC (`Nm`).
DateRange monthsRange(int n, DateTime now) {
  if (n < 1 || n > 24) {
    throw ArgumentError.value(n, 'n', 'Zeitraum muss zwischen 1 und 24 Monaten liegen');
  }
  final today = dateOnly(now);
  final end = DateTime.utc(today.year, today.month, 1).subtract(const Duration(days: 1));
  return DateRange(addMonths(end, -(n - 1)), end);
}

/// Die letzten 28 abgeschlossenen Tage (Aktive Kunden).
DateRange last28Days(DateTime now) {
  final today = dateOnly(now);
  return DateRange(today.subtract(const Duration(days: 28)), today.subtract(const Duration(days: 1)));
}

/// Beginn des Buckets, in den [d] bei Auflösung [r] fällt. Wochen beginnen
/// montags (ISO 8601).
DateTime bucketStart(DateTime d, Resolution r) {
  switch (r) {
    case Resolution.day:
      return d;
    case Resolution.week:
      return d.subtract(Duration(days: d.weekday - DateTime.monday));
    case Resolution.month:
      return DateTime.utc(d.year, d.month, 1);
  }
}

/// Alle Bucket-Anfänge, die [range] überdeckt (inklusive angeschnittener).
List<DateTime> bucketsIn(DateRange range, Resolution r) {
  final result = <DateTime>[];
  var cursor = bucketStart(range.start, r);
  while (!cursor.isAfter(range.end)) {
    result.add(cursor);
    cursor = switch (r) {
      Resolution.day => cursor.add(const Duration(days: 1)),
      Resolution.week => cursor.add(const Duration(days: 7)),
      Resolution.month => addMonths(cursor, 1),
    };
  }
  return result;
}

/// Alle Tage eines Zeitraums.
Iterable<DateTime> daysIn(DateRange range) sync* {
  var d = range.start;
  while (!d.isAfter(range.end)) {
    yield d;
    d = d.add(const Duration(days: 1));
  }
}
