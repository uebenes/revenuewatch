import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/combined.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/net_model.dart';
import 'package:revenuewatch/domain/periods.dart';

void main() {
  final range = DateRange(DateTime.utc(2026, 7, 1), DateTime.utc(2026, 7, 3));
  DateTime d(int day) => DateTime.utc(2026, 7, day);
  const ad = AdCounts(earningsMicros: 5000000);

  CombinedInput input({
    Map<DateTime, double?>? rc,
    Map<DateTime, AdCounts>? ads,
    String adCurrency = 'EUR',
    bool rcConnected = true,
    bool adConnected = true,
    Resolution resolution = Resolution.day,
    double? Function(double?)? transform,
  }) => CombinedInput(
    range: range,
    resolution: resolution,
    rcConnected: rcConnected,
    adConnected: adConnected,
    rcByBucket: rc ?? {d(1): 10, d(2): 10, d(3): 10},
    adDays: ads ?? {d(1): ad, d(2): ad, d(3): ad},
    rcCurrency: 'EUR',
    adCurrency: adCurrency,
    subscriptionsTransform: transform,
  );

  test('Beide Quellen: Anteile und Summe je Tag', () {
    final p = combinePoints(input());
    expect(p.map((x) => x.total), [15, 15, 15]);
    final s = summarizeCombined(p, sameCurrency: true);
    expect(s.total, 45);
    expect(s.subscriptions, 30);
    expect(s.ads, 15);
    expect(s.adSharePercent, closeTo(33.33, 0.01));
  });

  test('Fehlender AdMob-Tag: Abo-Anteil, unvollständig, Werbung nicht 0', () {
    final p = combinePoints(input(ads: {d(1): ad, d(3): ad}));
    expect(p[1].subscriptions, 10);
    expect(p[1].ads, isNull);
    expect(p[1].total, isNull);
    expect(p[1].incomplete, isTrue);
    final s = summarizeCombined(p, sameCurrency: true);
    expect(s.complete, isFalse);
    expect(s.total, isNull);
    expect(s.adSharePercent, isNull);
  });

  test('Währungsabweichung: keine Summe', () {
    final p = combinePoints(input(adCurrency: 'USD'));
    expect(p.every((x) => x.total == null && x.incomplete), isTrue);
    expect(summarizeCombined(p, sameCurrency: false).total, isNull);
  });

  test('Netto wirkt nur auf den Abo-Anteil', () {
    const net = NetModel(vatPercent: 19, storeFeePercent: 15);
    final p = combinePoints(input(transform: net.apply));
    expect(p.first.subscriptions, closeTo(10 / 1.19 * 0.85, 1e-9));
    expect(p.first.ads, 5);
  });

  test('Nur RevenueCat verbunden: Summe = Abo-Anteil', () {
    final p = combinePoints(input(adConnected: false));
    expect(p.map((x) => x.total), [10, 10, 10]);
    expect(p.any((x) => x.incomplete), isFalse);
  });

  test('Wochenauflösung: angeschnittene Woche zählt nur Tage im Zeitraum', () {
    final p = combinePoints(input(resolution: Resolution.week, rc: {DateTime.utc(2026, 6, 29): 30}));
    // Juli 1–3 liegt in der Woche ab 29.6.; abgedeckt sind alle drei Tage im Zeitraum.
    expect(p.single.total, 45);
  });

  test('Vorperiodenveränderung nur bei vollständigen Perioden', () {
    final cur = summarizeCombined(combinePoints(input()), sameCurrency: true);
    final prevFull = summarizeCombined(combinePoints(input(rc: {d(1): 5, d(2): 5, d(3): 5})), sameCurrency: true);
    final prevPartial = summarizeCombined(combinePoints(input(ads: {d(1): ad})), sameCurrency: true);
    expect(periodChangePercent(cur, prevFull), closeTo(50, 1e-9)); // 45 vs 30
    expect(periodChangePercent(cur, prevPartial), isNull);
  });
}
