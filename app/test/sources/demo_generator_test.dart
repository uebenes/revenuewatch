import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/domain/overview.dart';
import 'package:revenuewatch/domain/period_cards.dart';
import 'package:revenuewatch/domain/zone_day.dart';
import 'package:revenuewatch/repositories/demo_repositories.dart';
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

  group('AdMob heute wächst mit der Kontozeit', () {
    // Vormittag in der Demo-Kontozeitzone am selben UTC-Tag.
    final d = generateDemoData(appVersion: '1.0.0', now: now);
    final all = {for (final a in d.adApps) a.appId};
    double value(DateTime at) {
      final s = d.adAt(at);
      return s.days(all)[s.today]!.earnings;
    }

    test('Wachstum über den Tag, deterministisch je Uhrzeit', () {
      final hours = [for (var h = 8; h < 24; h += 3) value(DateTime.utc(2026, 8, 15, h))];
      for (var i = 1; i < hours.length; i++) {
        expect(hours[i], greaterThan(hours[i - 1]));
      }
      final again = generateDemoData(appVersion: '1.0.0', now: DateTime.utc(2026, 8, 15, 20));
      final at = DateTime.utc(2026, 8, 15, 17);
      expect(again.adAt(at).days(all), d.adAt(at).days(all));
    });

    test('abgeschlossene Tage bleiben unverändert, spätere gibt es nicht', () {
      final s = d.adAt(DateTime.utc(2026, 8, 15, 18));
      final full = d.adDays(all);
      final y = s.today.subtract(const Duration(days: 1));
      expect(s.days(all)[y], full[y]);
      expect(s.days(all).keys.any((x) => x.isAfter(s.today)), isFalse);
      expect(s.provisional, contains(s.today));
      expect(s.provisional.length, 7);
    });

    test('plausibler Vergleich der Summe zu mehreren Uhrzeiten', () async {
      for (final h in [9, 12, 16, 21]) {
        final at = DateTime.utc(2026, 8, 15, h);
        final rc = (await DemoRevenueCatRepository(d, now: () => at).cachedToday())!;
        final ads = await DemoAdMobRepository(d, now: () => at).snapshot();
        expect(ads.recentAt, at);
        final adToday = todayInZone(ads.timeZone, at);
        final days = {for (final e in ads.days.entries) e.key: e.value.earnings};
        final i = OverviewInput(
          rcConnected: true,
          adConnected: true,
          rcToday: DateTime.utc(2026, 8, 15),
          adToday: adToday,
          adDays: days,
          rcTodayValue: rc.value,
          rcTodayPrevious: rc.previous,
          rcTodayPreviousDay: rc.previousDay,
          adTodayPrevious: adPreviousUntil(days, adToday, zone: ads.timeZone, asOf: ads.recentAt),
        );
        final ratio = todayTotal(i)! / todayPreviousTotal(i)!;
        expect(ratio, inInclusiveRange(0.4, 2.5), reason: '$h Uhr');
        expect(todayPreviousTotal(i)!, lessThan(todayPreviousDayTotal(i)!));
      }
    });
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

  for (final day in [
    DateTime.utc(2027, 1, 1, 9),
    DateTime.utc(2027, 1, 20, 9),
    DateTime.utc(2027, 6, 15, 9),
    DateTime.utc(2027, 12, 31, 9),
  ]) {
    test('Jahreskarten und Lücken am ${isoDate(day)}', () {
      final d = generateDemoData(appVersion: '1.0.0', now: day);
      final ads = d.adDays({for (final a in d.adApps) a.appId});
      final cards = {
        for (final c in overviewCards(
          OverviewInput(
            rcConnected: true,
            adConnected: true,
            rcToday: d.today,
            adToday: d.today,
            rcDays: d.rcDaily[RcMetric.gross]!,
            adDays: {for (final e in ads.entries) e.key: e.value.earnings},
          ),
        ))
          c.period: c,
      };
      final last = cards[CardPeriod.lastYear]!;
      expect(last.incomplete, isFalse);
      expect(last.compareUnavailable, isTrue); // Lücken im vorletzten Jahr
      expect(last.previous.rc, isNotNull);
      expect(last.previous.ad, isNotNull);
      if (day.month == 1 && day.day == 1) {
        expect(cards, isNot(contains(CardPeriod.thisYear)));
      } else {
        expect(cards[CardPeriod.thisYear]!.delta, isNotNull);
      }

      // Die Lücken bleiben in der Analyse über 24 Monate sichtbar.
      final days = daysIn(periodRange(PeriodId.months24, day)).toList();
      expect(days.where((x) => !d.rcDaily[RcMetric.gross]!.containsKey(x)), hasLength(2));
      expect(days.where((x) => !ads.containsKey(x)), hasLength(3));

      final again = generateDemoData(appVersion: '1.0.0', now: day.add(const Duration(hours: 5)));
      expect(again.rcDaily[RcMetric.gross], d.rcDaily[RcMetric.gross]);
      expect(again.adDays({for (final a in d.adApps) a.appId}), ads);
    });
  }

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

    test('Nutzungsdaten: wiederholbar, passend zum Store, zwischen erstem Kauf und jetzt', () {
      String dump(DemoData x) => [
        for (final c in x.customers)
          '${c.usage?.lastSeenAt}/${c.usage?.country}/${c.usage?.appVersion}/${c.usage?.platformLabel}',
      ].join('\n');
      expect(dump(generateDemoData(appVersion: '1.0.0', now: now.add(const Duration(hours: 10)))), dump(d));

      var travelling = 0;
      for (final c in d.customers) {
        final u = c.usage;
        if (u == null) continue;
        final rows = d.transactions.where((t) => t.customerRef == customerRef(c.appUserId)).toList();
        final store = derived[c.appUserId]!.store ?? rows.first.store;
        expect(u.platform, store == 'app_store' ? 'iOS' : 'android', reason: c.appUserId);
        expect(u.lastSeenAt!.isBefore(rows.last.purchasedAt), isFalse, reason: c.appUserId);
        expect(u.lastSeenAt!.isAfter(d.today), isFalse, reason: c.appUserId);
        if (u.country != rows.firstWhere((t) => t.country != null).country) travelling++;
      }
      expect(travelling, greaterThan(10));
      final without = d.customers.where((c) => c.usage == null).length;
      expect(without, inInclusiveRange(5, d.customers.length ~/ 4));
    });

    test('jede Demo-Transaktion gehört zu einem Demo-Kunden', () {
      final refs = {for (final c in d.customers) customerRef(c.appUserId)};
      for (final t in d.transactions) {
        expect(refs, contains(t.customerRef), reason: t.transactionId);
      }
    });
  });

  group('Demo-Projekte', () {
    final d = generateDemoData(appVersion: '1.0.0', now: now);

    test('zwei Projekte, eines ohne Icon, deterministisch', () {
      expect(d.projects.length, greaterThanOrEqualTo(2));
      expect(d.projects.any((p) => p.included.iconUrl == null), isTrue);
      expect(d.projects.any((p) => p.included.iconUrl != null), isTrue);
      final again = generateDemoData(appVersion: '1.0.0', now: now);
      for (final (i, p) in d.projects.indexed) {
        expect(again.projects[i].included, p.included);
        expect(again.projects[i].rcDaily[RcMetric.gross], p.rcDaily[RcMetric.gross]);
        expect(
          again.projects[i].transactions.map((t) => (t.transactionId, t.amount)),
          p.transactions.map((t) => (t.transactionId, t.amount)),
        );
      }
    });

    test('Summe der Demo-Projekte ergibt die Gesamtreihen', () {
      for (final m in RcMetric.values.where((m) => rcMetricDefs[m]!.summable && chartMetricFor(m) == m)) {
        final sum = <DateTime, double>{};
        for (final p in d.projects) {
          p.rcDaily[m]!.forEach((day, v) => sum[day] = (sum[day] ?? 0) + v);
        }
        final total = d.rcDaily[m]!;
        expect(sum.keys.toSet(), total.keys.toSet(), reason: m.name);
        for (final e in total.entries) {
          expect(sum[e.key], closeTo(e.value, 0.011), reason: '${m.name} ${e.key}');
        }
      }
    });

    test('ARR: dieselbe Reihe wie MRR, Summe der Projekte ergibt den Gesamtstand, Lücken bleiben', () {
      final y = d.today.subtract(const Duration(days: 1));
      // Reicht vor den Beginn der Demodaten zurück: Dort gibt es keine Punkte.
      final range = DateRange(y.subtract(const Duration(days: 1000)), y);
      List<SeriesPoint> arr(DemoRcData p) => p.rcSeries(RcMetric.arr, range, Resolution.month);
      final total = arr(d);
      expect(total, d.rcSeries(RcMetric.mrr, range, Resolution.month));
      expect(total.length, lessThan(bucketsIn(range, Resolution.month).length));
      final sum = sumProjectSeries({for (final p in d.projects) p.id: arr(p)});
      expect(sum.map((p) => p.date), total.map((p) => p.date));
      for (final (i, p) in sum.indexed) {
        expect(p.missing, isEmpty);
        expect(p.value, closeTo(total[i].value!, 0.011));
      }
      expect(d.filterOptions(RcMetric.arr).dimensions.keys, d.filterOptions(RcMetric.mrr).dimensions.keys);
    });

    test('Transaktionen, Kunden und Produkte gehören je genau einem Projekt', () {
      final tx = [for (final p in d.projects) ...p.transactions.map((t) => t.transactionId)];
      final customers = [for (final p in d.projects) ...p.customers.map((c) => c.appUserId)];
      expect(tx.length, d.transactions.length);
      expect(tx.toSet().length, tx.length);
      expect(customers.length, d.customers.length);
      expect(customers.toSet().length, customers.length);
      final products = [for (final p in d.projects) p.transactions.map((t) => t.product).toSet()];
      expect(products[0].intersection(products[1]), isEmpty);
      for (final p in d.projects) {
        expect(p.transactions, isNotEmpty);
        expect(p.customers, isNotEmpty);
      }
    });
  });
}
