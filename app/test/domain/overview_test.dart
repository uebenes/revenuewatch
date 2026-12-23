// Übersicht: Karten, Heute, 30-Tage-Balken (redesign-v2 Gruppe 6).
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/delta.dart';
import 'package:revenuewatch/domain/overview.dart';
import 'package:revenuewatch/domain/period_cards.dart';
import 'package:revenuewatch/domain/periods.dart';

void main() {
  final today = DateTime.utc(2026, 12, 9);
  Map<DateTime, double> fill(DateTime from, DateTime to, double v) => {
    for (final d in daysIn(DateRange(from, to))) d: v,
  };
  final allRc = fill(DateTime.utc(2025, 1, 1), DateTime.utc(2026, 12, 8), 8);
  final allAd = fill(DateTime.utc(2025, 1, 1), DateTime.utc(2026, 12, 9), 2);

  OverviewInput input({
    Map<DateTime, double>? rc,
    Map<DateTime, double>? ad,
    bool rcOn = true,
    bool adOn = true,
    String adCurrency = 'EUR',
    DateTime? adToday,
  }) => OverviewInput(
    rcConnected: rcOn,
    adConnected: adOn,
    rcToday: today,
    adToday: adToday ?? today,
    rcDays: rc ?? allRc,
    adDays: ad ?? allAd,
    adCurrency: adCurrency,
  );

  OverviewCard card(List<OverviewCard> cards, CardPeriod p) => cards.firstWhere((c) => c.period == p);

  test('Letzter Monat: 800 + 200 = 1000, Verhältnis 80/20, Delta vorhanden', () {
    final rc = {...allRc, ...fill(DateTime.utc(2026, 11, 1), DateTime.utc(2026, 11, 30), 800 / 30)};
    final ad = {...allAd, ...fill(DateTime.utc(2026, 11, 1), DateTime.utc(2026, 11, 30), 200 / 30)};
    final c = card(overviewCards(input(rc: rc, ad: ad)), CardPeriod.lastMonth);
    expect(c.current.total, closeTo(1000, 1e-9));
    expect(c.current.rc, closeTo(800, 1e-9));
    expect(c.current.ad, closeTo(200, 1e-9));
    expect(c.delta, isNotNull);
    expect(c.incomplete, isFalse);
  });

  test('Reihenfolge ohne Heute; Karten mit Delta bei vollständiger Historie', () {
    final cards = overviewCards(input());
    expect(cards.map((c) => c.period), [
      CardPeriod.yesterday,
      CardPeriod.days7,
      CardPeriod.thisMonth,
      CardPeriod.lastMonth,
      CardPeriod.thisYear,
    ]);
    expect(cards.every((c) => c.delta != null), isTrue);
    expect(card(cards, CardPeriod.days7).delta!.direction, DeltaDirection.flat);
  });

  test('AdMob-Historie zu kurz: Wert, aber Vergleich nicht verfügbar', () {
    final ad = fill(DateTime.utc(2026, 4, 1), DateTime.utc(2026, 12, 9), 2);
    final c = card(overviewCards(input(ad: ad)), CardPeriod.thisYear);
    expect(c.delta, isNull);
    expect(c.incomplete, isTrue); // Jan–März fehlen auch im aktuellen Jahr
    final m = card(
      overviewCards(input(ad: fill(DateTime.utc(2026, 11, 10), DateTime.utc(2026, 12, 9), 2))),
      CardPeriod.thisMonth,
    );
    expect(m.incomplete, isFalse);
    expect(m.compareUnavailable, isTrue);
  });

  test('Lücke in den letzten 7 Tagen: unvollständig, vorhandener Anteil, kein Delta', () {
    final ad = Map.of(allAd)..remove(DateTime.utc(2026, 12, 5));
    final c = card(overviewCards(input(ad: ad)), CardPeriod.days7);
    expect(c.incomplete, isTrue);
    expect(c.delta, isNull);
    expect(c.current.total, 7 * 8 + 6 * 2);
  });

  test('Abweichende Währung: keine Summe, Anteile bleiben', () {
    final c = card(overviewCards(input(adCurrency: 'USD')), CardPeriod.yesterday);
    expect(c.current.total, isNull);
    expect(c.current.rc, 8);
    expect(c.current.ad, 2);
    expect(c.delta, isNull);
  });

  test('Nur RevenueCat: nur Abo-Anteil, Delta normal', () {
    final c = card(overviewCards(input(adOn: false, ad: {})), CardPeriod.days7);
    expect(c.current.total, 56);
    expect(c.current.ad, isNull);
    expect(c.delta, isNotNull);
  });

  test('AdMob-Zeitzone: AdMob-Tag ist noch der Vortag', () {
    final i = input(adToday: DateTime.utc(2026, 12, 8));
    final c = card(overviewCards(i), CardPeriod.yesterday);
    expect(c.rcRange!.range.start, DateTime.utc(2026, 12, 8));
    expect(c.adRange!.range.start, DateTime.utc(2026, 12, 7));
    expect(adTodayValue(i), 2);
    expect(todayTotal(i, 5), 7);
    expect(todayTotal(input(adCurrency: 'USD'), 5), isNull);
  });

  test('30 Tage: fehlende Quelle → unvollständig, Summe nur vorhandener Anteil', () {
    final ad = Map.of(allAd)..remove(DateTime.utc(2026, 12, 1));
    final bars = overviewBars(input(ad: ad));
    expect(bars, hasLength(30));
    expect(bars.first.date, DateTime.utc(2026, 11, 9));
    expect(bars.last.date, DateTime.utc(2026, 12, 8));
    final gap = bars.firstWhere((b) => b.date == DateTime.utc(2026, 12, 1));
    expect(gap.incomplete, isTrue);
    expect(gap.total, 8);
    expect(gap.ad, isNull); // Werbe-Anteil nie als 0
    expect(bars.last.total, 10);
    expect(bars.last.incomplete, isFalse);
  });

  group('Mehrere Projekte', () {
    test('Zeitraumkarte mit fehlendem Projekt: Teilsumme gekennzeichnet, Delta trotzdem', () {
      final base = input();
      final i = OverviewInput(
        rcConnected: true,
        adConnected: true,
        rcToday: today,
        adToday: today,
        rcDays: base.rcDays,
        adDays: base.adDays,
        rcMissing: {
          DateTime.utc(2026, 12, 8): const ['b'],
        },
      );
      final c = card(overviewCards(i), CardPeriod.yesterday);
      expect(c.current.missing, ['b']);
      expect(c.incomplete, isTrue);
      expect(c.compareUnavailable, isFalse);
      expect(c.delta, isNotNull);
      final bar = overviewBars(i).last;
      expect(bar.rc, 8);
      expect(bar.missing, ['b']);
      expect(bar.incomplete, isTrue);
    });

    test('Vergleich nicht verfügbar nur, wenn alle Projektwerte fehlen', () {
      final rc = {...allRc}..remove(DateTime.utc(2026, 12, 1));
      final c = card(overviewCards(input(rc: rc)), CardPeriod.yesterday);
      expect(c.delta, isNull);
      expect(c.compareUnavailable, isTrue);
    });
  });
}
