// Vergleichswerte für heute (period-comparison, design.md Entscheidung 4).
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/delta.dart';
import 'package:revenuewatch/domain/overview.dart';
import 'package:revenuewatch/domain/rc_today.dart';
import 'package:revenuewatch/domain/zone_day.dart';

void main() {
  final today = DateTime.utc(2026, 12, 9);
  final lastWeek = DateTime.utc(2026, 12, 2);

  RcTodayBasis basis({
    double? revenue = 100,
    double until = 50,
    double day = 100,
    bool complete = true,
    DateTime? payers,
    DateTime? scan,
  }) => RcTodayBasis(
    day: lastWeek,
    dayRevenue: revenue,
    indexUntil: until,
    indexDay: day,
    indexComplete: complete,
    payersSince: payers ?? today,
    scanSince: scan ?? today,
  );
  final at14 = DateTime.utc(2026, 12, 9, 14);

  group('RevenueCat', () {
    RcTodaySnapshot snap(double? value, {double? previous, double? day, DateTime? at}) => RcTodaySnapshot(
      date: today,
      value: value,
      source: RcTodaySource.api,
      fetchedAt: at ?? at14,
      previous: previous,
      previousDay: day,
    );

    test('Vergleich bis zur gleichen Uhrzeit: Hälfte von 100 €, 60 € heute → ▲ 20 %', () {
      final previous = rcTodayPrevious(basis(), at14);
      expect(previous, 50);
      final d = snap(60, previous: previous).delta!;
      expect(d.direction, DeltaDirection.up);
      expect(d.percent, closeTo(20, 1e-9));
    });

    test('Betrag folgt dem Chart-Wert, auch wenn der Index eine andere Summe führt', () {
      expect(rcTodayPrevious(basis(revenue: 90, until: 20, day: 80), at14), closeTo(22.5, 1e-9));
    });

    test('Umsatz 0 → Vergleichswert 0, unbekannter Umsatz → keiner', () {
      expect(rcTodayPrevious(basis(revenue: 0, until: 0, day: 0), at14), 0);
      expect(rcTodayPrevious(basis(revenue: null), at14), isNull);
    });

    test('Nur Käufe in anderer Währung: 40 € um 12:00 UTC → 20 €', () {
      final b = basis(revenue: 40, until: 0, day: 0);
      expect(rcTodayPrevious(b, DateTime.utc(2026, 12, 9, 12)), closeTo(20, 1e-9));
    });

    test('Index: vollständig und nach Ende des Vorwochentags aktualisiert', () {
      expect(rcTodayPrevious(basis(complete: false), at14), isNull);
      final end = DateTime.utc(2026, 12, 3);
      final before = end.subtract(const Duration(seconds: 1));
      expect(rcTodayPrevious(basis(payers: end, scan: end), at14), 50);
      expect(rcTodayPrevious(basis(payers: before), at14), isNull);
      expect(rcTodayPrevious(basis(scan: before), at14), isNull);
    });

    test('Teilsumme über Projekte: nur Projekte mit Heute-Wert werden verglichen', () {
      final s = sumToday({
        'a': snap(30, previous: 20, day: 80),
        'b': snap(null, previous: 1000, day: 2000),
        'c': snap(30, previous: 30, day: 70, at: DateTime.utc(2026, 12, 9, 13)),
      })!;
      expect((s.value, s.previous, s.previousDay), (60, 50, 150));
      expect(s.delta!.percent, closeTo(20, 1e-9));
      expect(s.missing, ['b']);
      expect(s.fetchedAt, DateTime.utc(2026, 12, 9, 13));
    });

    test('Fehlt einem Projekt der Vergleichswert, entfällt er für die Summe', () {
      final s = sumToday({'a': snap(30, previous: 20), 'b': snap(30)})!;
      expect((s.value, s.previous), (60, null));
      expect(s.delta, isNull);
    });
  });

  group('AdMob', () {
    final days = {lastWeek: 1.0};
    test('Mittags: 1,00 € am Vorwochentag, Stand 12:00 Kontozeit → 0,50 €', () {
      // 12:00 in Berlin = 11:00 UTC.
      final v = adPreviousUntil(days, today, zone: 'Europe/Berlin', asOf: DateTime.utc(2026, 12, 9, 11));
      expect(v, closeTo(0.5, 1e-9));
    });

    test('Älterer Stand: verglichen wird bis zum Stand, nicht bis jetzt', () {
      final v = adPreviousUntil({lastWeek: 24}, today, zone: 'UTC', asOf: DateTime.utc(2026, 12, 9, 10));
      expect(v, closeTo(10, 1e-9));
    });

    test('Grundlage fehlt', () {
      expect(adPreviousUntil(const {}, today, zone: 'UTC', asOf: at14), isNull);
      expect(adPreviousUntil(days, today, zone: 'UTC'), isNull);
    });

    test('Tage mit 23 und 25 Stunden, Anteil zwischen 0 und 1', () {
      // Umstellung in Berlin: 29.3.2026 (23 h), 25.10.2026 (25 h).
      final spring = DateTime.utc(2026, 3, 29);
      final autumn = DateTime.utc(2026, 10, 25);
      expect(elapsedDayShare('Europe/Berlin', spring, DateTime.utc(2026, 3, 29, 10)), closeTo(11 / 23, 1e-9));
      expect(elapsedDayShare('Europe/Berlin', autumn, DateTime.utc(2026, 10, 25, 11)), closeTo(13 / 25, 1e-9));
      expect(elapsedDayShare('Europe/Berlin', today, DateTime.utc(2026, 12, 8, 12)), 0);
      expect(elapsedDayShare('Europe/Berlin', today, DateTime.utc(2026, 12, 11)), 1);
    });
  });

  group('Summe', () {
    OverviewInput input({
      double? rc = 55,
      double? rcPrevious = 45,
      double? adPrevious = 5,
      Map<DateTime, double>? ad,
      String adCurrency = 'EUR',
      bool adOn = true,
    }) => OverviewInput(
      rcConnected: true,
      adConnected: adOn,
      rcToday: today,
      adToday: today,
      adDays: ad ?? {today: 5, lastWeek: 10},
      adCurrency: adCurrency,
      rcTodayValue: rc,
      rcTodayPrevious: rcPrevious,
      rcTodayPreviousDay: 90,
      adTodayPrevious: adPrevious,
    );

    test('Vergleich am Mittag: 60 € gegen 50 €, ganzer Vorwochentag 100 €', () {
      final i = input();
      expect((todayTotal(i), todayPreviousTotal(i), todayPreviousDayTotal(i)), (60, 50, 100));
    });

    test('Fehlt ein heutiger oder ein Vergleichswert, gibt es keinen Vergleich', () {
      expect(todayPreviousTotal(input(rc: null)), isNull);
      expect(todayPreviousTotal(input(rcPrevious: null)), isNull);
      expect(todayPreviousTotal(input(adPrevious: null)), isNull);
      expect(todayPreviousTotal(input(ad: {lastWeek: 10})), isNull);
      expect(todayPreviousDayTotal(input(ad: {today: 5})), isNull);
    });

    test('Abweichende Währungen: weder Summe noch Vergleich', () {
      final i = input(adCurrency: 'USD');
      expect((todayTotal(i), todayPreviousTotal(i), todayPreviousDayTotal(i)), (null, null, null));
    });

    test('Nur eine Quelle verbunden: nur deren Werte zählen', () {
      final i = input(adOn: false);
      expect((todayTotal(i), todayPreviousTotal(i), todayPreviousDayTotal(i)), (55, 45, 90));
    });
  });
}
