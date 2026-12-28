// Audience-Fenster (audience-based-payer-sync D1/D2, revenuecat-fast-load-net-arr 3.2).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/sources/revenuecat/audience.dart';

void main() {
  final day = DateTime.utc(2026, 8, 15, 23, 59);

  test('Tag des letzten Kaufs: Bedingung mostRecentPurchaseAt für genau einen UTC-Tag', () {
    final c = AudienceWindow.lastPurchaseOn(day).conditions.single;
    expect((c.field, c.operator), ('mostRecentPurchaseAt', 'between'));
    expect(jsonDecode(c.value), {'from': '2026-08-15', 'to': '2026-08-15'});
  });

  test('Teilung nach Store, dann nach Land; die Bedingung des Tages bleibt', () {
    final w = AudienceWindow.lastPurchaseOn(day);
    final stores = w.split()!;
    expect(stores, hasLength(audienceSplitStores.length + 1));
    expect(stores.first.conditions.map((c) => c.field), ['mostRecentPurchaseAt', 'latestStore']);
    expect(stores.last.conditions.last.operator, 'isNotAnyOf');
    final countries = stores.first.split()!;
    expect(countries, hasLength(3));
    expect(countries.first.conditions.map((c) => c.field), [
      'mostRecentPurchaseAt',
      'latestStore',
      'latestStoreCountry',
    ]);
    // Bis zum einzelnen Land teilbar, dann nicht weiter.
    var one = countries.first;
    for (var parts = one.split(); parts != null; parts = one.split()) {
      one = parts.first;
    }
    expect(one.countries, hasLength(1));
    expect(one.field, audienceLastPurchase);
  });

  test('JSON: Feld nur bei Abweichung vom Erstkauf, alte Checkpoints bleiben lesbar', () {
    const first = AudienceWindow('2026-01-01', '2026-02-01');
    expect(first.toJson(), {'from': '2026-01-01', 'to': '2026-02-01'});
    expect(AudienceWindow.fromJson(first.toJson()).field, audienceFirstPurchase);
    final last = AudienceWindow.lastPurchaseOn(day).split()!.first;
    expect(AudienceWindow.fromJson(last.toJson()).toJson(), last.toJson());
    expect(AudienceWindow.fromJson(last.toJson()).field, audienceLastPurchase);
  });
}
