// Übersicht: Karten, Heute, 30-Tage-Balken (redesign-v2 Gruppe 6), Monatsbalken
// (overview-last-12-months).
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/delta.dart';
import 'package:revenuewatch/domain/overview.dart';
import 'package:revenuewatch/domain/period_cards.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/zone_day.dart';

void main() {
  final today = DateTime.utc(2026, 12, 9);
  Map<DateTime, double> fill(DateTime from, DateTime to, double v) => {
    for (final d in daysIn(DateRange(from, to))) d: v,
  };
  final allRc = fill(DateTime.utc(2024, 1, 1), DateTime.utc(2026, 12, 8), 8);
  final allAd = fill(DateTime.utc(2024, 1, 1), DateTime.utc(2026, 12, 9), 2);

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
      CardPeriod.lastYear,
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
  });

  group('Gleicher Kalenderzeitraum beider Quellen', () {
    DateRange year(int y) => DateRange(DateTime.utc(y, 1, 1), DateTime.utc(y, 12, 31));

    /// RevenueCat 8 €, AdMob 2 € je Tag; der laufende AdMob-Tag erst 0,50 €.
    OverviewInput at(DateTime utc, String zone, {bool rcOn = true}) {
      final rcToday = dateOnly(utc);
      final adToday = todayInZone(zone, utc);
      return OverviewInput(
        rcConnected: rcOn,
        adConnected: true,
        rcToday: rcToday,
        adToday: adToday,
        rcDays: fill(DateTime.utc(2024, 1, 1), rcToday.subtract(const Duration(days: 1)), 8),
        adDays: {...fill(DateTime.utc(2024, 1, 1), adToday.subtract(const Duration(days: 1)), 2), adToday: 0.5},
      );
    }

    test('Jahreswechsel, AdMob in Los Angeles: beide Anteile 2026, Vergleich 2025', () {
      final i = at(DateTime.utc(2027, 1, 1, 3), 'America/Los_Angeles');
      expect(i.adToday, DateTime.utc(2026, 12, 31));
      final cards = overviewCards(i);
      final c = card(cards, CardPeriod.lastYear);
      expect((c.rcRange!.range, c.adRange!.range), (year(2026), year(2026)));
      expect((c.rcRange!.compare, c.adRange!.compare), (year(2025), year(2025)));
      // Der noch laufende 31. Dezember zählt mit seinem vorläufigen Wert.
      expect(c.current.rc, 365 * 8);
      expect(c.current.ad, 364 * 2 + 0.5);
      expect(c.incomplete, isFalse);
      expect(c.delta, isNotNull);
      final m = card(cards, CardPeriod.lastMonth);
      expect(m.adRange!.range, DateRange(DateTime.utc(2026, 12, 1), DateTime.utc(2026, 12, 31)));
      // „Gestern“ bleibt je Quelle abgegrenzt.
      final y = card(cards, CardPeriod.yesterday);
      expect(y.rcRange!.range.start, DateTime.utc(2026, 12, 31));
      expect(y.adRange!.range.start, DateTime.utc(2026, 12, 30));
    });

    test('Laufender AdMob-Tag noch nicht abgerufen: unvollständig, kein Delta', () {
      final base = at(DateTime.utc(2027, 1, 1, 3), 'America/Los_Angeles');
      final i = OverviewInput(
        rcConnected: true,
        adConnected: true,
        rcToday: base.rcToday,
        adToday: base.adToday,
        rcDays: base.rcDays,
        adDays: Map.of(base.adDays)..remove(base.adToday),
      );
      final c = card(overviewCards(i), CardPeriod.lastYear);
      expect(c.incomplete, isTrue);
      expect(c.delta, isNull);
    });

    test('Monatswechsel, AdMob in Los Angeles: beide Anteile Februar, Vergleich Januar', () {
      final c = card(overviewCards(at(DateTime.utc(2026, 3, 1, 3), 'America/Los_Angeles')), CardPeriod.lastMonth);
      final feb = DateRange(DateTime.utc(2026, 2, 1), DateTime.utc(2026, 2, 28));
      final jan = DateRange(DateTime.utc(2026, 1, 1), DateTime.utc(2026, 1, 31));
      expect((c.rcRange!.range, c.adRange!.range), (feb, feb));
      expect((c.rcRange!.compare, c.adRange!.compare), (jan, jan));
      expect(c.current.ad, 27 * 2 + 0.5);
    });

    test('AdMob-Zeitzone vor UTC (Tokio): beide Anteile 2025', () {
      final i = at(DateTime.utc(2026, 12, 31, 20), 'Asia/Tokyo');
      expect(i.adToday, DateTime.utc(2027, 1, 1));
      final c = card(overviewCards(i), CardPeriod.lastYear);
      expect((c.rcRange!.range, c.adRange!.range), (year(2025), year(2025)));
      expect((c.rcRange!.compare, c.adRange!.compare), (year(2024), year(2024)));
    });

    test('Nur AdMob verbunden: das Jahr der AdMob-Zeitzone', () {
      final i = at(DateTime.utc(2027, 1, 1, 3), 'America/Los_Angeles', rcOn: false);
      final c = card(overviewCards(i), CardPeriod.lastYear);
      expect(c.rcRange, isNull);
      expect(c.adRange!.range, year(2025));
    });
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

  group('12 Monate', () {
    OverviewBar month(List<OverviewBar> bars, int y, int m) => bars.firstWhere((b) => b.date == DateTime.utc(y, m, 1));

    test('zwölf abgeschlossene Monate, ältester zuerst; letzter gleich der Karte „Letzter Monat“', () {
      final i = input();
      final bars = overviewMonthBars(i);
      expect(bars.map((b) => b.date), [for (var k = 0; k < 12; k++) DateTime.utc(2025, 12 + k, 1)]);
      expect(bars.every((b) => !b.incomplete), isTrue);
      expect(month(bars, 2026, 2).total, 28 * 10);
      final c = card(overviewCards(i), CardPeriod.lastMonth).current;
      expect((bars.last.rc, bars.last.ad, bars.last.total), (c.rc, c.ad, c.total));
      expect((bars.last.rc, bars.last.ad, bars.last.total), (240, 60, 300));
    });

    test('AdMob erst seit 10. Juni: Mai unbekannt und nicht 0, Juni Teilsumme, Juli vollständig', () {
      final bars = overviewMonthBars(input(ad: fill(DateTime.utc(2026, 6, 10), DateTime.utc(2026, 12, 9), 2)));
      final may = month(bars, 2026, 5);
      expect((may.rc, may.ad, may.total, may.incomplete), (248, null, 248, true));
      final june = month(bars, 2026, 6);
      expect((june.rc, june.ad, june.total, june.incomplete), (240, 42, 282, true));
      expect(month(bars, 2026, 7).incomplete, isFalse);
    });

    test('Nur eine Quelle: nicht wegen der anderen unvollständig', () {
      final rc = overviewMonthBars(input(adOn: false, ad: {}));
      expect(rc.every((b) => !b.incomplete && b.ad == null && b.total == b.rc), isTrue);
      final ad = overviewMonthBars(input(rcOn: false, rc: {}));
      expect(ad.every((b) => !b.incomplete && b.rc == null && b.total == b.ad), isTrue);
    });

    test('Abweichende Währung: keine Summe, Anteile bleiben', () {
      final b = overviewMonthBars(input(adCurrency: 'USD')).last;
      expect((b.rc, b.ad, b.total), (240, 60, null));
    });

    test('Fehlendes Projekt an zwei Tagen: Teilsumme nennt es einmal', () {
      final base = input();
      final bars = overviewMonthBars(
        OverviewInput(
          rcConnected: true,
          adConnected: true,
          rcToday: today,
          adToday: today,
          rcDays: base.rcDays,
          adDays: base.adDays,
          rcMissing: {
            DateTime.utc(2026, 7, 3): const ['b'],
            DateTime.utc(2026, 7, 9): const ['b'],
          },
        ),
      );
      final july = month(bars, 2026, 7);
      expect((july.missing.single, july.incomplete, july.rc), ('b', true, 248));
      expect(month(bars, 2026, 8).incomplete, isFalse);
    });

    test('Monatswechsel, AdMob in Los Angeles: Februar für beide, laufender Tag vorläufig', () {
      final utc = DateTime.utc(2026, 3, 1, 3);
      final adToday = todayInZone('America/Los_Angeles', utc);
      expect(adToday, DateTime.utc(2026, 2, 28));
      final bars = overviewMonthBars(
        OverviewInput(
          rcConnected: true,
          adConnected: true,
          rcToday: dateOnly(utc),
          adToday: adToday,
          rcDays: fill(DateTime.utc(2024, 1, 1), DateTime.utc(2026, 2, 28), 8),
          adDays: {...fill(DateTime.utc(2024, 1, 1), DateTime.utc(2026, 2, 27), 2), adToday: 0.5},
        ),
      );
      expect(bars.first.date, DateTime.utc(2025, 3, 1));
      expect(bars.last.date, DateTime.utc(2026, 2, 1));
      expect((bars.last.rc, bars.last.ad, bars.last.incomplete), (28 * 8, 27 * 2 + 0.5, false));
    });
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
