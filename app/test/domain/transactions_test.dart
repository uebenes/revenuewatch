/// Portierte PoC-Testfälle aus `poc/tests/test_transactions.py`
/// (synthetische Fixtures, keine Kundendaten).
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/net_model.dart';
import 'package:revenuewatch/domain/transactions.dart';

void main() {
  late Map<String, Object?> sub;
  late Map<String, Object?> transaction;
  late Map<String, Object?> event;
  late Map<String, Object?> eventBody;
  final stamp = DateTime.utc(2026, 8, 15, 12);

  setUp(() {
    sub = {
      'id': 'sub-fixture',
      'store': 'app_store',
      'environment': 'production',
      'ownership': 'purchased',
      'status': 'active',
      'gives_access': true,
      'auto_renewal_status': 'will_renew',
      'current_period_ends_at': 1798761600000,
    };
    transaction = {
      'id': 'test-sale',
      'purchased_at': DateTime.utc(2026, 8, 14, 9).millisecondsSinceEpoch,
      'product_store_identifier': 'annual-fixture',
      'revenue_in_local_currency': {'currency': 'EUR', 'gross': 119, 'tax': 19, 'commission': 15, 'proceeds': 85},
      'revenue_in_usd': {'currency': 'USD', 'gross': 999},
    };
    eventBody = {
      'transaction_id': 'test-sale',
      'store': 'APP_STORE',
      'environment': 'PRODUCTION',
      'country_code': 'DE',
      'period_type': 'NORMAL',
      'renewal_number': 1,
      'subscriber_attributes': {'email': 'not-for-output@example.test'},
    };
    event = {'type': 'PURCHASES_INITIAL_PURCHASE', 'body': eventBody};
  });

  TxRow? row([List<Map<String, Object?>>? events, String report = 'EUR']) => normalizeTransaction(
    transaction: transaction,
    subscription: sub,
    events: events ?? [event],
    customerId: 'fixture-private-customer',
    updatedAt: stamp,
    reportCurrency: report,
  );

  test('exakter EUR-Betrag, Originalkomponenten, Netto-Modell separat', () {
    final r = row()!;
    expect(r.amountReport, 119);
    expect(NetModel.defaults.apply(r.amountReport), closeTo(85, 1e-9));
    expect(r.proceeds, 85);
    expect(r.tax, 19);
    expect(r.type, TxType.initialPurchase);
    expect(r.country, 'DE');
    expect(r.publicId, hasLength(64));
    final text = jsonEncode({'c': r.customerRef, 'e': r.event, 's': r.subscription, 'p': r.product});
    expect(text, isNot(contains('fixture-private-customer')));
    expect(text, isNot(contains('subscriber_attributes')));
    expect(text, isNot(contains('not-for-output')));
  });

  test('keine USD-Umetikettierung oder Umrechnung', () {
    transaction['revenue_in_local_currency'] = {'currency': 'CHF', 'gross': 39};
    var r = row()!;
    expect((r.amount, r.currency), (39.0, 'CHF'));
    expect(r.amountReport, isNull);
    transaction.remove('revenue_in_local_currency');
    r = row([])!;
    expect(r.amount, isNull);
    expect(r.amountReport, isNull);
  });

  test('exakter Event-Betrag als Fallback', () {
    transaction.remove('revenue_in_local_currency');
    eventBody.addAll({'currency': 'EUR', 'price_in_purchased_currency': 19.99, 'price': 800});
    expect(row()!.amountReport, 19.99);
  });

  test('Berichtswährung USD: nur USD-Beträge zählen', () {
    expect(row(null, 'USD')!.amountReport, isNull);
  });

  test('kein Match bzw. Kündigung ist weder Verlängerung noch Erstattung', () {
    event['type'] = 'PURCHASES_CANCELLATION';
    eventBody['cancel_reason'] = 'CUSTOMER_SUPPORT';
    final r = row()!;
    expect(r.type, TxType.unknown);
    expect(r.status, TxStatus.paid);
    expect(r.country, isNull);
    expect(r.event, isNull);
    event['type'] = 'PURCHASES_RENEWAL';
    eventBody['transaction_id'] = 'different-sale';
    expect(row()!.type, TxType.unknown);
  });

  test('Erstattung nur bei exaktem Match', () {
    final refund = {'type': 'PURCHASES_REFUND', 'body': Map<String, Object?>.of(eventBody)};
    expect(row([event, refund])!.status, TxStatus.refunded);
    (refund['body']! as Map)['transaction_id'] = 'different-sale';
    expect(row([event, refund])!.status, TxStatus.paid);
  });

  test('Ausschlüsse: Sandbox, Familie, Promo', () {
    for (final e in {'environment': 'sandbox', 'ownership': 'family_shared', 'store': 'promotional'}.entries) {
      final original = sub[e.key];
      sub[e.key] = e.value;
      expect(row(), isNull, reason: e.key);
      sub[e.key] = original;
    }
    eventBody['is_family_share'] = true;
    expect(row(), isNull);
  });

  test('Dedupe: Transfer reichert an, Erstattung bleibt, Store trennt', () {
    final missing = row([])!.copyWith(status: TxStatus.refunded);
    final full = row()!;
    final result = dedupeTransactions([missing, full]);
    expect(result, hasLength(1));
    expect(result.single.type, TxType.initialPurchase);
    expect(result.single.status, TxStatus.refunded);
    sub['store'] = 'play_store';
    expect(row([])!.publicId, isNot(full.publicId));
  });

  test('Dedupe: doppelter Abruf ergibt genau eine Zeile mit neuerem Stand', () {
    final a = row()!;
    final b = normalizeTransaction(
      transaction: transaction,
      subscription: {...sub, 'status': 'expired'},
      events: [event],
      customerId: 'fixture-private-customer',
      updatedAt: stamp.add(const Duration(hours: 1)),
      reportCurrency: 'EUR',
    )!;
    final result = dedupeTransactions([a, b]);
    expect(result, hasLength(1));
    expect(result.single.subscription['status'], 'expired');
  });

  test('Sortierung: neueste zuerst', () {
    final a = row()!;
    transaction['id'] = 'later';
    transaction['purchased_at'] = DateTime.utc(2026, 8, 15).millisecondsSinceEpoch;
    final b = row([])!;
    expect(dedupeTransactions([a, b]).first.transactionId, 'later');
  });

  group('Einmalkäufe', () {
    late Map<String, Object?> purchase;
    late Map<String, Object?> saleEvent;
    setUp(() {
      purchase = {
        'id': 'purch-fixture',
        'product_id': 'prod-rc-1',
        'purchased_at': DateTime.utc(2026, 8, 14, 9).millisecondsSinceEpoch,
        'revenue_in_usd': {'currency': 'USD', 'gross': 5.49, 'tax': 0.88, 'commission': 0.69, 'proceeds': 3.92},
        'quantity': 1,
        'status': 'owned',
        'environment': 'production',
        'store': 'play_store',
        'store_purchase_identifier': 'GPA.1234-5678',
        'ownership': 'purchased',
        'country': 'at',
        'entitlements': {
          'items': [
            {
              'lookup_key': 'premium',
              'products': {
                'items': [
                  {'id': 'prod-rc-1', 'store_identifier': 'revenuewatch_premium'},
                ],
              },
            },
          ],
        },
      };
      saleEvent = {
        'type': 'NON_RENEWING_PURCHASE',
        'occurred_at': 1,
        'body': {
          'transaction_id': 'GPA.1234-5678',
          'store': 'PLAY_STORE',
          'environment': 'PRODUCTION',
          'country_code': 'DE',
          'currency': 'EUR',
          'price_in_purchased_currency': 4.99,
        },
      };
    });

    TxRow? one([List<Map<String, Object?>>? events, String currency = 'EUR']) => normalizePurchase(
      purchase: purchase,
      events: events ?? [saleEvent],
      customerId: 'cust-1',
      updatedAt: stamp,
      reportCurrency: currency,
    );

    test('Betrag in Kaufwährung aus dem Event, Typ Einmalkauf, Store-Produkt', () {
      final r = one()!;
      expect(r.type, TxType.nonRenewing);
      expect((r.amount, r.currency, r.amountReport), (4.99, 'EUR', 4.99));
      expect(r.product, 'revenuewatch_premium');
      expect(r.country, 'DE');
      expect(r.status, TxStatus.paid);
      expect(r.store, 'play_store');
      expect(r.transactionId, 'GPA.1234-5678');
      // USD-Komponenten passen nicht zur Kaufwährung.
      expect((r.tax, r.commission, r.proceeds), (null, null, null));
      expect(isOneTimePurchase(r), isTrue);
    });

    test('ohne Event: von RevenueCat gelieferter USD-Betrag, nicht umgerechnet', () {
      final r = one([])!;
      expect(r.type, TxType.nonRenewing);
      expect((r.amount, r.currency), (5.49, 'USD'));
      expect(r.amountReport, isNull); // zählt nicht zur EUR-Summe
      expect((r.tax, r.commission, r.proceeds), (0.88, 0.69, 3.92));
      expect(r.country, 'AT');
      expect(one([], 'USD')!.amountReport, 5.49);
    });

    test('Erstattung über Status oder passendes Event', () {
      purchase['status'] = 'refunded';
      expect(one()!.status, TxStatus.refunded);
      purchase['status'] = 'owned';
      final refund = {
        'type': 'REFUND',
        'occurred_at': 2,
        'body': {'transaction_id': 'GPA.1234-5678', 'store': 'PLAY_STORE', 'environment': 'PRODUCTION'},
      };
      expect(one([saleEvent, refund])!.status, TxStatus.refunded);
    });

    test('Ausschlüsse: Sandbox, Familie, fremder Store, fehlende Kennung', () {
      final original = Map<String, Object?>.from(purchase);
      for (final change in <void Function()>[
        () => purchase['environment'] = 'sandbox',
        () => purchase['ownership'] = 'family_shared',
        () => purchase['store'] = 'stripe',
        () => purchase.remove('store_purchase_identifier'),
      ]) {
        purchase
          ..clear()
          ..addAll(original);
        change();
        expect(one(), isNull);
      }
    });
  });
}
