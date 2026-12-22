// Demo-Modus redesign-v2 (Tasks 5.1/5.2): Heute-Wert, gefilterte Reihen, Options
// und Abgleich mit app-mockup-v2.html für den Stichtag 2026-12-09.
// Referenzwerte: Mockup-Generator (JS) mit Node für 2026-12-09, 14:00 UTC, Version 1.0.0.
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/delta.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_filters.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/domain/rc_today.dart';
import 'package:revenuewatch/repositories/demo_repositories.dart';
import 'package:revenuewatch/sources/demo/demo_generator.dart';

void main() {
  final now = DateTime.utc(2026, 12, 9, 14);
  final data = generateDemoData(appVersion: '1.0.0', now: now);
  final lastMonth = DateRange(DateTime.utc(2026, 11, 1), DateTime.utc(2026, 11, 30));

  group('5.2 Abgleich mit dem Mockup (Stichtag 2026-12-09)', () {
    test('Tageswerte, Übersicht, Monatsreihen', () {
      final gross = data.rcDaily[RcMetric.gross]!;
      expect(gross[DateTime.utc(2026, 12, 8)], 130.54);
      expect(gross[DateTime.utc(2026, 12, 2)], 91.21);
      expect(gross[DateTime.utc(2026, 11, 15)], 120.8);
      expect(gross[DateTime.utc(2025, 12, 24)], 76.15);
      expect(data.overview.mrr, 1470.13);
      expect(data.overview.activeSubscriptions, 336);
      expect(data.overview.activeCustomers28d, 8696);
      expect(data.overview.revenue28d, 2594.47);
      expect(data.rcSeries(RcMetric.gross, lastMonth, Resolution.month).single.value, 2655.25);
      expect(data.rcSeries(RcMetric.mrr, lastMonth, Resolution.month).single.value, 1453.46);
    });

    test('Heute: Wert und Vorwochenwert bis zur gleichen Uhrzeit', () {
      final t = data.rcToday(now);
      expect(t.previous, closeTo(53.20583333333333, 1e-9));
      expect(t.value, closeTo(47.37861805170743, 1e-9));
    });

    test('Transaktionen und AdMob', () {
      expect(data.transactions, hasLength(420));
      final first = data.transactions.first;
      expect(first.transactionId, 'demo-0101');
      expect(first.purchasedAt, DateTime.utc(2026, 12, 9, 9, 43));
      expect(first.amount, 39.99);
      final micros = data.adRows
          .where((r) => r.date == DateTime.utc(2026, 12, 8))
          .fold<int>(0, (s, r) => s + r.counts.earningsMicros);
      expect(micros, 20717009);
    });

    test('Demo-Repository liefert Heute mit Delta, Options und Filter', () async {
      final repo = DemoRevenueCatRepository(data, now: () => now);
      final t = (await repo.cachedToday())!;
      expect(t.value, 47.38);
      expect(t.source, RcTodaySource.api);
      expect(t.delta!.direction, DeltaDirection.down);
      final o = await repo.filterOptions(RcMetric.mrr);
      expect(o.dimensions[RcFilterDimension.country]!.filterId, 'first_country');
      final s = await repo.cachedSeries(
        RcMetric.gross,
        lastMonth,
        Resolution.month,
        filter: const RcFilterSelection({RcFilterDimension.store: 'app_store'}),
      );
      expect(s!.points.single.value, closeTo(2655.25 * 0.58, 1e-9));
    });
  });

  group('5.1 Generator', () {
    test('deterministisch: gleiche Version und gleicher Tag → gleiche Werte inkl. Heute', () {
      final a = generateDemoData(appVersion: '1.0.0', now: now);
      final b = generateDemoData(appVersion: '1.0.0', now: now.add(const Duration(hours: 3)));
      expect(a.rcDaily[RcMetric.gross], b.rcDaily[RcMetric.gross]);
      expect(a.rcToday(now).value, b.rcToday(now).value);
      const f = RcFilterSelection({RcFilterDimension.country: 'DE'});
      expect(
        a.rcSeries(RcMetric.mrr, lastMonth, Resolution.day, filter: f).map((p) => p.value),
        b.rcSeries(RcMetric.mrr, lastMonth, Resolution.day, filter: f).map((p) => p.value),
      );
    });

    test('Heute wächst mit der Uhrzeit (0 um Mitternacht, voller Vorwochentag am Tagesende)', () {
      final midnight = data.rcToday(DateTime.utc(2026, 12, 9));
      final noon = data.rcToday(DateTime.utc(2026, 12, 9, 12));
      final evening = data.rcToday(DateTime.utc(2026, 12, 9, 20));
      expect(midnight.value, 0);
      expect(evening.value, greaterThan(noon.value));
      expect(data.rcToday(DateTime.utc(2026, 12, 9, 23, 59, 59)).previous, closeTo(91.21, 0.01));
    });

    test('heutige Transaktionen liegen am heutigen UTC-Tag (Grundlage des Deltas)', () {
      final todays = data.transactions.where((t) => t.date == '2026-12-09');
      expect(todays, isNotEmpty);
      expect(todays.every((t) => t.purchasedAt.isBefore(DateTime.utc(2026, 12, 9, 10))), isTrue);
    });

    for (final metric in [RcMetric.gross, RcMetric.mrr, RcMetric.subscriptions, RcMetric.newCustomers]) {
      test('Summe der Filteranteile = ungefiltert (${metric.name})', () {
        final options = data.filterOptions(metric);
        final unfiltered = data.rcSeries(metric, lastMonth, Resolution.day);
        for (final e in options.dimensions.entries) {
          final sum = List<double>.filled(unfiltered.length, 0);
          for (final v in e.value.values) {
            final part = data.rcSeries(metric, lastMonth, Resolution.day, filter: RcFilterSelection({e.key: v.id}));
            for (var i = 0; i < part.length; i++) {
              sum[i] += part[i].value!;
            }
          }
          for (var i = 0; i < unfiltered.length; i++) {
            expect(sum[i], closeTo(unfiltered[i].value!, 1e-6), reason: '${e.key} ${unfiltered[i].date}');
          }
        }
      });
    }

    test('Options wie die API: Neue Kunden nur Land (country), Umsatz Land über country', () {
      final nc = data.filterOptions(RcMetric.newCustomers);
      expect(nc.dimensions.keys, [RcFilterDimension.country]);
      expect(nc.dimensions[RcFilterDimension.country]!.filterId, 'country');
      expect(data.filterOptions(RcMetric.gross).dimensions[RcFilterDimension.country]!.filterId, 'country');
      for (final d in RcFilterDimension.values) {
        final sum = demoFilterWeights[d]!.values.fold<double>(0, (a, b) => a + b);
        expect(sum, closeTo(1, 1e-9), reason: d.name);
      }
    });

    test('Quoten bleiben bei Filtern unverändert, nicht unterstützte Filter ignoriert', () {
      const f = RcFilterSelection({RcFilterDimension.store: 'app_store'});
      final months = periodRange(PeriodId.months12, now);
      expect(
        data.rcSeries(RcMetric.churn, months, Resolution.month, filter: f).map((p) => p.value),
        data.rcSeries(RcMetric.churn, months, Resolution.month).map((p) => p.value),
      );
      expect(
        data.rcSeries(RcMetric.newCustomers, lastMonth, Resolution.day, filter: f).map((p) => p.value),
        data.rcSeries(RcMetric.newCustomers, lastMonth, Resolution.day).map((p) => p.value),
      );
    });
  });

  test('Demo-Transaktionen: Abdeckung in Zahlern, ohne Berechtigungshinweis und ohne Netzwerk', () async {
    final cov = await DemoTransactionsRepository(data).coverage();
    expect(cov.complete, isTrue);
    expect(cov.countsPayers, isTrue);
    expect(cov.audienceForbidden, isFalse);
  });
}
