/// Ableitung der Kundensicht (customer-lifecycle-view, Spec revenuecat-customers):
/// Zustand eines Abos, Zustand eines Kunden, Kündigung und Ablaufgrund,
/// Zuordnung der Ereignisse, aktive Zeit, Parser (Datenminimierung).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/customers.dart';

import '../fixtures/rc_customer.dart';

final now = DateTime.utc(2026, 12, 22, 12);

CustomerSubscription sub(
  String id, {
  String status = 'active',
  String? renew = 'will_renew',
  bool? access = true,
  required DateTime start,
  DateTime? periodEnd,
  DateTime? ends,
  String product = 'premium_monthly',
  String? storeId,
}) => CustomerSubscription(
  id: id,
  storeSubscriptionId: storeId,
  productId: product,
  store: 'app_store',
  status: status,
  autoRenewalStatus: renew,
  givesAccess: access,
  startsAt: start,
  currentPeriodEndsAt: periodEnd,
  endsAt: ends ?? periodEnd,
);

LifecycleEvent ev(LifecycleType t, DateTime at, String subId, {String? cancel, String? exp, String? newProduct}) =>
    LifecycleEvent(
      type: t,
      at: at,
      subscriptionId: subId,
      cancelReason: cancel,
      expirationReason: exp,
      newProductId: newProduct,
    );

DerivedCustomer derive(
  List<CustomerSubscription> subs, [
  List<LifecycleEvent> events = const [],
  bool purchases = false,
]) => deriveCustomer(subscriptions: subs, events: events, hasPurchases: purchases, now: now)!;

DateTime ago(int days) => now.subtract(Duration(days: days));
DateTime ahead(int days) => now.add(Duration(days: days));

void main() {
  group('Zustand eines Abos', () {
    test('Gekündigt in der laufenden Periode', () {
      final s = sub('a', renew: 'will_not_renew', start: ago(20), periodEnd: ahead(10));
      final v = subscriptionView(s, const [], now);
      expect(v.state, CustomerState.cancelled);
      expect(derive([s]).endsAt, ahead(10));
    });

    test('Fehlende Zustimmung zur Preiserhöhung gilt als gekündigt', () {
      final s = sub('a', renew: 'requires_price_increase_consent', start: ago(20), periodEnd: ahead(10));
      expect(subscriptionView(s, const [], now).state, CustomerState.cancelled);
    });

    test('Billing Retry: Zahlungsproblem ohne Zugang', () {
      final v = subscriptionView(sub('a', status: 'in_billing_retry', access: false, start: ago(40)), const [], now);
      expect(v.state, CustomerState.billingIssue);
      expect(v.billingWithAccess, isFalse);
    });

    test('Grace Period: Zahlungsproblem mit Zugang', () {
      final v = subscriptionView(sub('a', status: 'in_grace_period', start: ago(40)), const [], now);
      expect(v.state, CustomerState.billingIssue);
      expect(v.billingWithAccess, isTrue);
    });

    test('pausiert', () {
      expect(
        subscriptionView(sub('a', status: 'paused', access: false, start: ago(40)), const [], now).state,
        CustomerState.paused,
      );
    });

    test('Unbekannter Status mit Zugang → aktiv, ohne Fehler', () {
      expect(
        subscriptionView(sub('a', status: 'brand_new', access: true, start: ago(1)), const [], now).state,
        CustomerState.active,
      );
      expect(
        subscriptionView(sub('b', status: 'incomplete', access: false, start: ago(1)), const [], now).state,
        CustomerState.expired,
      );
      expect(
        subscriptionView(sub('c', status: 'unknown', access: null, start: ago(1)), const [], now).state,
        CustomerState.expired,
      );
    });

    test('Testphase: aktiv mit Merkmal Testphase', () {
      final s = sub('a', status: 'trialing', start: ago(2), periodEnd: ahead(5));
      final c = derive([s]);
      expect(c.state, CustomerState.active);
      expect(c.trial, isTrue);
    });

    for (final r in ['has_already_renewed', 'will_change_product', 'will_pause']) {
      test('aktiv bei $r', () {
        expect(subscriptionView(sub('a', renew: r, start: ago(2)), const [], now).state, CustomerState.active);
      });
    }
  });

  group('Zustand eines Kunden', () {
    test('Wiederaufnahme nach Ablauf', () {
      final c = derive([
        sub('alt', status: 'expired', renew: 'will_not_renew', access: false, start: ago(200), periodEnd: ago(170)),
        sub('neu', start: ago(30), periodEnd: ahead(1)),
      ]);
      expect(c.state, CustomerState.active);
      expect(c.subscriptionCount, 2);
    });

    test('Nur Einmalkauf', () {
      final c = deriveCustomer(subscriptions: const [], events: const [], hasPurchases: true, now: now)!;
      expect(c.state, CustomerState.oneTime);
    });

    test('ohne Abos und ohne Käufe erscheint der Kunde nicht', () {
      expect(deriveCustomer(subscriptions: const [], events: const [], hasPurchases: false, now: now), isNull);
    });

    test('ohne Abo mit Zugang bestimmt das zuletzt beendete', () {
      final c = derive([
        sub('a', status: 'expired', renew: 'will_not_renew', access: false, start: ago(300), periodEnd: ago(10)),
        sub('b', status: 'paused', access: false, start: ago(100), periodEnd: ago(50)),
      ]);
      expect(c.state, CustomerState.expired);
    });
  });

  group('Kündigung und Ablaufgrund', () {
    final expired = sub(
      'a',
      status: 'expired',
      renew: 'will_not_renew',
      access: false,
      start: ago(60),
      periodEnd: ago(30),
    );

    test('Abgelaufen nach Zahlungsfehler', () {
      final c = derive([expired], [ev(LifecycleType.cancellation, ago(32), 'a', cancel: 'BILLING_ERROR')]);
      expect(c.state, CustomerState.expired);
      expect(c.expiryReason, ExpiryReason.billingError);
      expect(c.cancelledAt, ago(32));
    });

    test('Ablaufereignis ohne Kündigung', () {
      final c = derive([expired], [ev(LifecycleType.expiration, ago(30), 'a', exp: 'UNSUBSCRIBE')]);
      expect(c.expiryReason, ExpiryReason.voluntary);
      expect(c.cancelledAt, isNull);
    });

    test('Ablaufgrund aus dem Ablaufereignis hat Vorrang vor der Kündigung', () {
      final c = derive(
        [expired],
        [
          ev(LifecycleType.cancellation, ago(40), 'a', cancel: 'UNSUBSCRIBE'),
          ev(LifecycleType.expiration, ago(30), 'a', exp: 'BILLING_ERROR'),
        ],
      );
      expect(c.expiryReason, ExpiryReason.billingError);
    });

    test('Kündigung zurückgenommen', () {
      final s = sub('a', start: ago(60), periodEnd: ahead(5));
      final c = derive(
        [s],
        [
          ev(LifecycleType.cancellation, ago(10), 'a', cancel: 'UNSUBSCRIBE'),
          ev(LifecycleType.uncancellation, ago(8), 'a'),
        ],
      );
      expect(c.state, CustomerState.active);
      expect(c.cancelledAt, isNull);
      expect(c.cancelReason, isNull);
    });

    test('Kein Ereignis → Grund unbekannt', () {
      expect(derive([expired]).expiryReason, ExpiryReason.unknown);
    });

    test('Kündigung eines anderen Abos zählt nicht', () {
      expect(
        derive([expired], [ev(LifecycleType.cancellation, ago(40), 'b', cancel: 'BILLING_ERROR')]).expiryReason,
        ExpiryReason.unknown,
      );
    });

    test('Zuordnung der Gründe', () {
      expect(expiryReasonOf('PRICE_INCREASE'), ExpiryReason.voluntary);
      expect(expiryReasonOf('UNSUBSCRIBE'), ExpiryReason.voluntary);
      expect(expiryReasonOf('BILLING_ERROR'), ExpiryReason.billingError);
      for (final r in ['CUSTOMER_SUPPORT', 'DEVELOPER_INITIATED', 'SUBSCRIPTION_PAUSED', 'UNKNOWN', 'NEU', null]) {
        expect(expiryReasonOf(r), ExpiryReason.unknown, reason: '$r');
      }
    });
  });

  group('Zustand zwischen zwei Abrufen', () {
    test('Ablaufdatum überschritten → abgelaufen mit Grund der Kündigung', () {
      final s = sub('a', renew: 'will_not_renew', start: ago(31), periodEnd: ago(1));
      final c = derive([s], [ev(LifecycleType.cancellation, ago(10), 'a', cancel: 'UNSUBSCRIBE')]);
      expect(c.state, CustomerState.expired);
      expect(c.expiryReason, ExpiryReason.voluntary);
      expect(c.endsAt, ago(1));
    });
  });

  group('Zuordnung der Ereignisse zu Abos', () {
    final first = sub('s1', status: 'expired', access: false, start: ago(200), periodEnd: ago(170), storeId: 'orig-1');
    final second = sub('s2', status: 'expired', access: false, start: ago(100), periodEnd: ago(70), storeId: 'orig-2');

    test('über die Store-Kennung', () {
      expect(assignSubscription([first, second], originalTransactionId: 'orig-2', at: ago(180)), 's2');
    });

    test('Erneutes Abo im App Store: über das Zeitfenster', () {
      expect(assignSubscription([first, second], originalTransactionId: 'orig-0', at: ago(175)), 's1');
      expect(assignSubscription([first, second], originalTransactionId: 'orig-0', at: ago(69)), 's2');
      expect(assignSubscription([first, second], at: ago(120)), isNull);
    });

    test('bei Überschneidung das zuletzt begonnene', () {
      final change = sub('s3', start: ago(172), periodEnd: ahead(200));
      expect(assignSubscription([first, change], at: ago(171)), 's3');
    });
  });

  group('Aktive Zeit', () {
    test('Produktwechsel: 4 Monate Monatsabo + direkt anschließend 2 Monate Jahresabo = 6 Monate', () {
      final switchAt = ago(61);
      final c = derive([
        sub('m', status: 'expired', renew: 'will_not_renew', access: false, start: ago(61 + 122), periodEnd: switchAt),
        sub('y', product: 'premium_yearly', start: switchAt, periodEnd: ahead(300)),
      ]);
      expect(c.activeDays, 183);
      expect(activeBucketOf(c.activeDays), ActiveBucket.threeToTwelve);
    });

    test('Pause zwischen zwei Abos: 3 + 1 Monate = 4 Monate', () {
      final c = derive([
        sub('a', status: 'expired', renew: 'will_not_renew', access: false, start: ago(270), periodEnd: ago(180)),
        sub('b', start: ago(30), periodEnd: ahead(1)),
      ]);
      expect(c.activeDays, 120);
    });

    test('Überlappung wird nicht doppelt gezählt; künftiges Ende zählt bis heute', () {
      final c = derive([
        sub('a', status: 'expired', access: false, start: ago(100), periodEnd: ago(40)),
        sub('b', start: ago(60), periodEnd: ahead(100)),
      ]);
      expect(c.activeDays, 100);
    });

    test('Klassen', () {
      expect(activeBucketOf(0), ActiveBucket.underOneMonth);
      expect(activeBucketOf(29), ActiveBucket.underOneMonth);
      expect(activeBucketOf(30), ActiveBucket.oneToThree);
      expect(activeBucketOf(364), ActiveBucket.threeToTwelve);
      expect(activeBucketOf(365), ActiveBucket.overTwelve);
    });
  });

  group('Parser', () {
    final start = DateTime.utc(2026, 3, 30, 16);

    test('übernimmt nur die Felder aus D1 und die Store-Produktkennung', () {
      final s = parseSubscription(
        rcSubscription('sub1', start: start, periodEnd: DateTime.utc(2027, 3, 30), storeId: 'orig-1'),
        storeProduct: 'premium_yearly',
      )!;
      expect(s.id, 'sub1');
      expect(s.productId, 'premium_yearly');
      expect(s.storeSubscriptionId, 'orig-1');
      expect(s.startsAt, start);
      expect(s.currentPeriodEndsAt, DateTime.utc(2027, 3, 30));
      expect(parseSubscription(rcSubscription('sub1', start: start))!.productId, 'prod955322e051');
    });

    test('verwirft Sandbox, promotional und Family Sharing', () {
      expect(parseSubscription(rcSubscription('x', start: start, environment: 'sandbox')), isNull);
      expect(parseSubscription(rcSubscription('x', start: start, store: 'promotional')), isNull);
      expect(parseSubscription(rcSubscription('x', start: start, ownership: 'family_shared')), isNull);
    });

    test('unbekannter Status führt nicht zu einem Fehler', () {
      final s = parseSubscription(rcSubscription('x', start: start, status: 'quantum', access: true))!;
      expect(subscriptionView(s, const [], now).state, CustomerState.active);
      expect(parseSubscription({'id': 'kaputt', 'environment': 'production', 'store': 'app_store'}), isNull);
    });

    test('Ereignis mit Zusatzfeldern: nur Typ, Zeitpunkt, Abo-/Produktbezug und Grund', () {
      final subs = [
        parseSubscription(rcSubscription('sub1', start: start, periodEnd: start.add(const Duration(days: 30))))!,
      ];
      final e = parseLifecycleEvent(
        rcEvent('CANCELLATION', at: start.add(const Duration(days: 3)), cancelReason: 'UNSUBSCRIBE'),
        subs,
      )!;
      expect(e.type, LifecycleType.cancellation);
      expect(e.subscriptionId, 'sub1');
      expect(e.cancelReason, 'UNSUBSCRIBE');
      expect(e.productId, 'premium_monthly');
      // Die Klasse hat keine Felder für Attribute, E-Mail oder Beträge; die
      // Werte tauchen auch in keiner Darstellung auf.
      final text = [
        e.type,
        e.at,
        e.subscriptionId,
        e.productId,
        e.newProductId,
        e.cancelReason,
        e.expirationReason,
      ].join('|');
      expect(text, isNot(contains(fixtureCustomerEmail)));
      expect(text, isNot(contains('kunde-fixture')));
    });

    test('Produktwechsel mit neuem Produkt', () {
      final e = parseLifecycleEvent(rcEvent('PRODUCT_CHANGE', at: start, newProduct: 'premium_yearly'), const [])!;
      expect(e.type, LifecycleType.productChange);
      expect(e.newProductId, 'premium_yearly');
      expect(e.subscriptionId, isNull);
    });

    test('andere Event-Typen und Sandbox werden ignoriert', () {
      expect(parseLifecycleEvent(rcEvent('RENEWAL', at: start), const []), isNull);
      expect(parseLifecycleEvent(rcEvent('TRANSFER', at: start), const []), isNull);
      expect(parseLifecycleEvent(rcEvent('CANCELLATION', at: start, environment: 'SANDBOX'), const []), isNull);
      expect(parseLifecycleEvent({'type': 'PURCHASES_EXPIRATION'}, const []), isNull);
    });
  });

  group('Letzte Nutzung (Kundenobjekt)', () {
    test('übernimmt die fünf Felder, Attribute und andere Felder nicht', () {
      final u = parseCustomerUsage(rcCustomer(lastSeen: ago(2)));
      expect(
        (u.lastSeenAt, u.country, u.appVersion, u.platform, u.platformVersion),
        (ago(2), 'DE', '2.2.8', 'iOS', 'Version 27.2.1 (Build 24B156)'),
      );
    });

    test('null, leere und fehlende Werte sind unbekannt', () {
      for (final json in [
        <String, Object?>{},
        rcCustomer(country: null, appVersion: null, platform: null, platformVersion: null),
        rcCustomer(country: '', appVersion: ' ', platform: '', platformVersion: ''),
      ]) {
        final u = parseCustomerUsage(json);
        expect([u.lastSeenAt, u.country, u.appVersion, u.platform, u.platformVersion], everyElement(isNull));
        expect(u.platformLabel, isNull);
      }
    });

    for (final (platform, version, label) in [
      ('iOS', 'Version 27.2.1 (Build 24B156)', 'iOS 27.2.1'),
      ('android', '37', 'Android (API 37)'),
      ('android', '7.1', 'Android 7.1'),
      ('visionOS', 'Version 3.0 (Build 1A1)', 'visionOS 3.0'),
      ('amazon', '30', 'amazon 30'),
      ('iOS', null, 'iOS'),
      ('android', null, 'Android'),
    ]) {
      test('Anzeige: $platform, $version → $label', () {
        expect(CustomerUsage(platform: platform, platformVersion: version).platformLabel, label);
      });
    }
  });

  test('Dashboard-Link kodiert die Kennung', () {
    expect(
      customerDashboardUrl('proj1234abcd', r'$RCAnonymousID:a b').toString(),
      r'https://app.revenuecat.com/customers/proj1234abcd/%24RCAnonymousID%3Aa%20b',
    );
  });
}
