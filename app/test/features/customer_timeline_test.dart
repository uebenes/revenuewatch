// Gemeinsame Zeitleiste (customer-detail-unified-timeline Tasks 2.1, 2.2).
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/features/customers/customer_timeline.dart';
import 'package:revenuewatch/l10n/generated/app_localizations.dart';

import '../helpers/customer_fakes.dart';

final l = lookupAppLocalizations(const Locale('de'));
final now = DateTime.utc(2026, 12, 22, 12);
DateTime at(int month, int day, [int hour = 9, int minute = 0]) => DateTime.utc(2026, month, day, hour, minute);

const monthly = 'premium_monthly';
const yearly = 'premium_yearly';

/// Kurzform: Zahlungen „€ id“, mit Wechsel „€ id: Text“, Ereignisse als Text.
List<String> timeline({
  List<CustomerSubscription> subs = const [],
  List<LifecycleEvent> events = const [],
  List<TxRow> txs = const [],
  CustomerUsage? usage,
}) {
  final entries = customerTimeline(
    l,
    CustomerDetail(
      row: const RcCustomer(
        project: 'p',
        appUserId: 'k',
        customerRef: 'ref',
        state: 'active',
        trial: false,
        billingWithAccess: false,
        activeDays: 0,
        subscriptionCount: 1,
        checkedAt: 0,
      ),
      subscriptions: subs,
      events: events,
      transactions: txs,
      revenue: const CustomerRevenue(),
      renewals: 0,
      usage: usage,
    ),
    now,
  );
  // Jede Transaktion steht genau einmal in der Zeitleiste.
  expect(
    [for (final e in entries.whereType<TimelinePayment>()) e.tx.transactionId]..sort(),
    [for (final t in txs) t.transactionId]..sort(),
  );
  for (var i = 1; i < entries.length; i++) {
    expect(entries[i].at.isAfter(entries[i - 1].at), isFalse);
  }
  return [
    for (final e in entries)
      switch (e) {
        TimelineLastOpened() => 'geöffnet',
        TimelineEvent(:final text) => text,
        TimelinePayment(:final tx, :final change) => '€ ${tx.transactionId}${change == null ? '' : ': $change'}',
      },
  ];
}

TxRow tx(String id, DateTime when, {String sub = 's', String product = monthly, TxType type = TxType.renewal}) =>
    customerTx('k', id, at: when, subscriptionId: sub, product: product, type: type);

LifecycleEvent ev(LifecycleType type, DateTime when, {String sub = 's', String? reason, String? from, String? to}) =>
    LifecycleEvent(
      type: type,
      at: when,
      subscriptionId: sub,
      cancelReason: reason,
      expirationReason: reason,
      productId: from,
      newProductId: to,
    );

void main() {
  final change = l.timelineProductChange(monthly, yearly);

  test('Gemischter Verlauf: Ablauf, Kündigung, Verlängerung, Erstkauf', () {
    expect(
      timeline(
        subs: [
          customerSub(
            's',
            status: 'expired',
            renew: 'will_not_renew',
            access: false,
            start: at(10, 12),
            periodEnd: at(12, 12),
          ),
        ],
        events: [
          ev(LifecycleType.cancellation, at(11, 20), reason: 'UNSUBSCRIBE'),
          ev(LifecycleType.expiration, at(12, 12), reason: 'UNSUBSCRIBE'),
        ],
        txs: [
          tx('verlängert', at(11, 12)),
          tx('erst', at(10, 12), type: TxType.initialPurchase),
        ],
      ),
      ['Abgelaufen (freiwillig)', 'Gekündigt (freiwillig)', '€ verlängert', '€ erst'],
    );
  });

  test('Nur Einmalkauf', () {
    expect(
      timeline(
        txs: [tx('einmal', at(5, 1), sub: 'kauf', type: TxType.nonRenewing)],
      ),
      ['€ einmal'],
    );
  });

  test('Verlängerung nach dem letzten Öffnen steht darüber; genau ein Eintrag „Zuletzt geöffnet“', () {
    final sub = customerSub('s', start: at(11, 12), periodEnd: DateTime.utc(2027, 1, 12));
    final txs = [tx('v', at(12, 12)), tx('e', at(11, 12))];
    expect(
      timeline(
        subs: [sub],
        txs: txs,
        usage: CustomerUsage(lastSeenAt: at(12, 5)),
      ),
      ['€ v', 'geöffnet', '€ e'],
    );
  });

  test('Zeitpunkt unbekannt: kein Eintrag', () {
    final txs = [tx('e', at(11, 12), sub: 'kauf')];
    expect(timeline(txs: txs), ['€ e']);
    expect(
      timeline(
        txs: txs,
        usage: const CustomerUsage(platform: 'iOS', country: 'DE'),
      ),
      ['€ e'],
    );
  });

  test('Gleicher Zeitpunkt: zuletzt geöffnet, Ereignis, Zahlung', () {
    expect(
      timeline(
        txs: [
          tx('a', at(12, 1), sub: 'x'),
          tx('b', at(12, 1), sub: 'x'),
        ],
        events: [ev(LifecycleType.uncancellation, at(12, 1))],
        usage: CustomerUsage(lastSeenAt: at(12, 1)),
      ),
      ['geöffnet', l.timelineUncancelled, '€ a', '€ b'],
    );
  });

  group('Abo-Beginn', () {
    List<String> started(Duration gap) => timeline(
      subs: [customerSub('s', start: at(12, 1), periodEnd: DateTime.utc(2027))],
      txs: [tx('z', at(12, 1).add(gap))],
    );

    test('mit Zahlung innerhalb einer Stunde: ein Eintrag', () {
      for (final gap in const [Duration.zero, Duration(hours: 1), Duration(minutes: -5)]) {
        expect(started(gap), ['€ z'], reason: '$gap');
      }
    });

    test('Testphase: Beginn und Zahlung 7 Tage später getrennt', () {
      expect(started(const Duration(days: 7)), ['€ z', l.timelineStarted(monthly)]);
      expect(started(const Duration(hours: 1, seconds: 1)), ['€ z', l.timelineStarted(monthly)]);
    });

    test('Zahlung eines anderen Abos zählt nicht', () {
      expect(
        timeline(
          subs: [customerSub('s', start: at(12, 1), periodEnd: DateTime.utc(2027))],
          txs: [tx('z', at(12, 1), sub: 'anderes')],
        ),
        [l.timelineStarted(monthly), '€ z'],
      );
    });

    test('Zwei Abos nacheinander: jedes mit seiner ersten Zahlung, das Ende bleibt', () {
      expect(
        timeline(
          subs: [
            customerSub('a', status: 'expired', access: false, start: at(3, 1), periodEnd: at(5, 1)),
            customerSub('b', start: at(8, 1), periodEnd: DateTime.utc(2027)),
          ],
          txs: [
            tx('b1', at(8, 1), sub: 'b'),
            tx('a2', at(4, 1), sub: 'a'),
            tx('a1', at(3, 1), sub: 'a'),
          ],
        ),
        ['€ b1', l.timelineEnded(monthly), '€ a2', '€ a1'],
      );
    });
  });

  group('Produktwechsel', () {
    test('mit sofortiger Zahlung: ein Eintrag mit beiden Produkten', () {
      expect(
        timeline(
          events: [ev(LifecycleType.productChange, at(11, 1), from: monthly, to: yearly)],
          txs: [
            tx('neu', at(11, 1, 9, 2), product: yearly),
            tx('alt', at(10, 12)),
          ],
        ),
        ['€ neu: $change', '€ alt'],
      );
    });

    test('zur nächsten Verlängerung: zwei Einträge', () {
      expect(
        timeline(
          events: [ev(LifecycleType.productChange, at(11, 1), from: monthly, to: yearly)],
          txs: [tx('neu', at(11, 12), product: yearly)],
        ),
        ['€ neu', change],
      );
    });

    test('Zahlung des alten Produkts zählt nicht', () {
      expect(
        timeline(
          events: [ev(LifecycleType.productChange, at(11, 1), from: monthly, to: yearly)],
          txs: [tx('alt', at(11, 1))],
        ),
        [change, '€ alt'],
      );
    });

    test('zwei Zahlungen nahe am Wechsel: die nächste gewinnt', () {
      expect(
        timeline(
          events: [ev(LifecycleType.productChange, at(11, 1, 9, 10), from: monthly, to: yearly)],
          txs: [
            tx('fern', at(11, 1, 9, 50), product: yearly),
            tx('nah', at(11, 1, 9, 5), product: yearly),
          ],
        ),
        ['€ fern', '€ nah: $change'],
      );
    });

    test('zwei Wechsel, eine Zahlung: nur der nächste wird zusammengefasst', () {
      expect(
        timeline(
          events: [
            ev(LifecycleType.productChange, at(11, 1, 9, 0), from: monthly, to: yearly),
            ev(LifecycleType.productChange, at(11, 1, 9, 30), from: monthly, to: yearly),
          ],
          txs: [tx('z', at(11, 1, 9, 31), product: yearly)],
        ),
        ['€ z: $change', change],
      );
    });
  });
}
