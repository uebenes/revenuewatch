import 'package:flutter_test/flutter_test.dart';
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
    final arpu = d.rcSeries(RcMetric.arpu, periodRange(PeriodId.months3, now), Resolution.month);
    expect(arpu.every((p) => p.date.add(const Duration(days: 31)).isBefore(DateTime.utc(2026, 8, 15))), isTrue);
  });
}
