import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/sources/demo/demo_generator.dart';

void main() {
  final now = DateTime.utc(2026, 8, 15, 9);

  test('identische Ausgaben bei gleichem Datum und gleicher Version', () {
    final a = generateDemoData(appVersion: '1.0.0', now: now);
    final b = generateDemoData(appVersion: '1.0.0', now: now.add(const Duration(hours: 10)));
    expect(a.rcDaily[RcMetric.gross], b.rcDaily[RcMetric.gross]);
    expect(
      a.transactions.map((t) => (t.transactionId, t.amount, t.purchasedAt)),
      b.transactions.map((t) => (t.transactionId, t.amount, t.purchasedAt)),
    );
    expect(a.adRows.map((r) => r.counts), b.adRows.map((r) => r.counts));
    final c = generateDemoData(appVersion: '1.0.0', now: now.add(const Duration(days: 1)));
    expect(c.rcDaily[RcMetric.gross], isNot(a.rcDaily[RcMetric.gross]));
  });

  test('24 Monate, Lücken, vorläufige Tage', () {
    final d = generateDemoData(appVersion: '1.0.0', now: now);
    final range = periodRange(PeriodId.months24, now);
    final gross = d.rcSeries(RcMetric.gross, range, Resolution.month);
    expect(gross, hasLength(24));
    final daily = d.rcSeries(RcMetric.gross, range, Resolution.day);
    expect(daily.length, lessThan(range.days));
    final ads = aggregateAdDays(
      days: d.adDays({for (final a in d.adApps) a.appId}),
      range: periodRange(PeriodId.months24, now),
      resolution: Resolution.day,
    );
    expect(ads.where((b) => b.counts == null), hasLength(3));
    expect(d.adProvisionalDays, contains(DateTime.utc(2026, 8, 15)));
    expect(d.adProvisionalDays, hasLength(7));
  });

  test('Transaktionen: Erstattungen, EUR/USD/JPY, alle Ereignistypen, heute enthalten', () {
    final d = generateDemoData(appVersion: '1.0.0', now: now);
    final tx = d.transactions;
    expect(tx.map((t) => t.currency).toSet(), containsAll(['EUR', 'USD', 'JPY']));
    expect(tx.map((t) => t.type).toSet(), containsAll(TxType.values));
    expect(tx.any((t) => t.status == TxStatus.refunded), isTrue);
    expect(tx.any((t) => t.date == '2026-08-15'), isTrue);
    expect(tx.map((t) => t.store).toSet(), {'app_store', 'play_store'});
  });

  test('Aktive Kunden nur 28 Tage, ARPU ohne unreife Kohorten', () {
    final d = generateDemoData(appVersion: '1.0.0', now: now);
    expect(d.rcDaily[RcMetric.activeCustomers], hasLength(28));
    final arpu = d.rcSeries(RcMetric.arpu, monthsRange(3, now), Resolution.month);
    expect(arpu.every((p) => p.date.add(const Duration(days: 31)).isBefore(DateTime.utc(2026, 8, 15))), isTrue);
  });

  group('Demo-Kunden (customer-lifecycle-view 6.1)', () {
    final d = generateDemoData(appVersion: '1.0.0', now: now);
    final derived = {
      for (final c in d.customers)
        c.appUserId: deriveCustomer(
          subscriptions: c.subscriptions,
          events: c.events,
          hasPurchases: true,
          now: d.today,
        )!,
    };

    test('etwa 300 Kunden, jeder Zustand kommt vor', () {
      expect(d.customers.length, inInclusiveRange(250, 300));
      final states = derived.values.map((c) => c.state).toSet();
      expect(states, containsAll(CustomerState.values));
      // Testphase, Zahlungsproblem mit und ohne Zugang, Ablauf aus beiden Gründen.
      expect(derived.values.where((c) => c.trial), isNotEmpty);
      final billing = derived.values.where((c) => c.state == CustomerState.billingIssue);
      expect(billing.map((c) => c.billingWithAccess).toSet(), {true, false});
      final reasons = derived.values.where((c) => c.state == CustomerState.expired).map((c) => c.expiryReason).toSet();
      expect(reasons, containsAll([ExpiryReason.voluntary, ExpiryReason.billingError]));
      expect(d.customers.expand((c) => c.events).map((e) => e.type).toSet(), containsAll(LifecycleType.values));
    });

    test('identisch am selben Tag', () {
      final e = generateDemoData(appVersion: '1.0.0', now: now.add(const Duration(hours: 10)));
      String dump(DemoData x) => [
        for (final c in x.customers)
          '${c.appUserId}:${[for (final s in c.subscriptions) '${s.id}/${s.status}/${s.startsAt}/${s.endsAt}']}'
              ':${[for (final ev in c.events) '${ev.type}/${ev.at}']}',
      ].join('\n');
      expect(dump(e), dump(d));
    });

    test('jede Demo-Transaktion gehört zu einem Demo-Kunden', () {
      final refs = {for (final c in d.customers) customerRef(c.appUserId)};
      for (final t in d.transactions) {
        expect(refs, contains(t.customerRef), reason: t.transactionId);
      }
    });
  });
}
