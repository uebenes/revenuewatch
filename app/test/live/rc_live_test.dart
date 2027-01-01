// Live-Tests gegen ein echtes RevenueCat-Projekt (Task 7.6).
//
// Nur mit `./do test --live` bzw. `--dart-define=LIVE_TESTS=true`; Zugangsdaten
// aus `.secrets/live_test.json` (nie eingecheckt). Ausgaben enthalten keine Keys.
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/load_plan.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/repositories/multi_project_repository.dart';
import 'package:revenuewatch/repositories/rc_loader.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

const _live = bool.fromEnvironment('LIVE_TESTS');

Map<String, String> _config() {
  final f = File('.secrets/live_test.json');
  if (!f.existsSync()) return const {};
  return (jsonDecode(f.readAsStringSync()) as Map).map((k, v) => MapEntry('$k', '${v ?? ''}'.trim()));
}

void main() {
  final cfg = _config();
  final key = cfg['RC_API_KEY'] ?? '';
  final skip = !_live
      ? 'nur mit LIVE_TESTS=true'
      : key.isEmpty
      ? 'RC_API_KEY fehlt in .secrets/live_test.json'
      : null;

  // Das Test-Binding (flutter_test_config.dart) blockiert echtes HTTP; Live-Tests brauchen es.
  setUpAll(() => HttpOverrides.global = null);

  late String project;
  late RevenueCatClient client;

  setUpAll(() async {
    if (skip != null) return;
    final probe = RevenueCatClient(apiKey: key);
    final projects = await probe.listProjects();
    expect(projects, isNotEmpty, reason: 'Key sieht kein Projekt');
    final wanted = cfg['RC_PROJECT_ID'] ?? '';
    project = wanted.isNotEmpty ? wanted : projects.first.id;
    expect(projects.map((p) => p.id), contains(project));
    client = RevenueCatClient(apiKey: key, projectId: project);
  });

  test('Übersicht liefert die Kachelwerte', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = RealRevenueCatRepository(db: db, project: project, currency: 'EUR', client: () async => client);
    await repo.fetchOverview();
    final o = (await repo.cachedOverview())!;
    // Werte dürfen 0 sein, müssen aber vorhanden sein.
    expect(o.mrr, isNotNull, reason: 'mrr');
    expect(o.activeSubscriptions, isNotNull, reason: 'active_subscriptions');
    expect(o.activeCustomers28d, isNotNull, reason: 'active_users P28D');
  }, skip: skip);

  // Jede Chart (Netto = Brutto-Chart) in jeder Auflösung über 24 Monate:
  // Measure-Namen, native Auflösung und Wertebereiche.
  final now = DateTime.now().toUtc();
  for (final metric in RcMetric.values.where((m) => m != RcMetric.net)) {
    for (final res in Resolution.values) {
      final period = metric == RcMetric.activeCustomers ? PeriodId.days30 : PeriodId.months24;
      if (metric == RcMetric.activeCustomers && res != Resolution.day) continue;
      test('${metric.name} / ${res.name}', () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = RealRevenueCatRepository(db: db, project: project, currency: 'EUR', client: () async => client);
        final range = periodRange(period, now);
        await repo.fetchSeries(metric, range, res);
        final s = (await repo.cachedSeries(metric, range, res))!;
        final maxPoints = switch (res) {
          Resolution.day => daysIn(range).length,
          Resolution.week => daysIn(range).length ~/ 7 + 2,
          Resolution.month => monthsBetween(range.start, range.end) + 1,
        };
        expect(s.points.length, lessThanOrEqualTo(maxPoints));
        for (final p in s.points) {
          expect(p.date.isBefore(range.start) || p.date.isAfter(range.end), isFalse);
          if (rcMetricDefs[metric]!.unit.name == 'percent') {
            // RevenueCat liefert netto auch negative Raten (Reaktivierungen).
            expect(p.value!, inInclusiveRange(-100, 100), reason: 'Prozent nicht ×100');
          } else if (metric != RcMetric.gross) {
            expect(p.value!, greaterThanOrEqualTo(0));
          }
        }
        printOnFailure('${metric.name}/${res.name}: ${s.points.length} Punkte, ${s.excluded} ausgeschlossen');
      }, skip: skip);
    }
  }

  // „Letztes Jahr“ ggü. vorletztem Jahr braucht bis zu drei Kalenderjahre in einer Anfrage.
  test('Brutto-Tagesreihe über drei volle Kalenderjahre liefert jeden Tag', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = RealRevenueCatRepository(db: db, project: project, currency: 'EUR', client: () async => client);
    final range = DateRange(DateTime.utc(now.year - 3, 1, 1), DateTime.utc(now.year - 1, 12, 31));
    await repo.fetchSeries(RcMetric.gross, range, Resolution.day);
    final s = (await repo.cachedSeries(RcMetric.gross, range, Resolution.day))!;
    expect(s.points.map((p) => p.date), daysIn(range));
    expect(s.points.where((p) => p.value == null), isEmpty, reason: 'Tage ohne Umsatz kommen als 0');
  }, skip: skip);

  test('Fremde Projekte sind gesperrt', () async {
    expect(() => client.get('/projects/other_project/metrics/overview'), throwsA(isA<Object>()));
  }, skip: skip);

  test('Transaktionsquellen erreichbar (Kundenliste, eine Seite)', () async {
    final page = await client.get(client.projectPath('/customers'), query: {'limit': 1});
    expect(page['items'], isA<List<Object?>>());
  }, skip: skip);

  test(
    'Zwei Projekte mit je einem Key: Summe entspricht den einzelnen Werten',
    () async {
      final second = cfg['RC_API_KEY_2']!;
      final other = (await RevenueCatClient(apiKey: second).listProjects()).first;
      expect(other.id, isNot(project));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      RealRevenueCatRepository part(String id, String apiKey) => RealRevenueCatRepository(
        db: db,
        project: id,
        currency: 'EUR',
        client: () async => RevenueCatClient(apiKey: apiKey, projectId: id),
      );
      final repo = MultiProjectRevenueCatRepository.of([part(project, key), part(other.id, second)]);
      final range = periodRange(PeriodId.days30, now);
      final fetch = RcFetch(RcMetric.gross, range, Resolution.day);
      final out = (await runRcPlan(repo, [fetch], now: now)).single;
      expect(out.errors, isEmpty);
      var sum = 0.0;
      for (final id in [project, other.id]) {
        final s = (await repo.cachedSeries(RcMetric.gross, range, Resolution.day, project: id))!;
        sum += s.points.fold<double>(0, (a, p) => a + (p.value ?? 0));
      }
      expect(out.snapshot!.points.fold<double>(0, (a, p) => a + (p.value ?? 0)), closeTo(sum, 1e-6));

      await repo.fetchOverview();
      final all = (await repo.cachedOverview())!;
      final a = (await repo.cachedOverview(project: project))!;
      final b = (await repo.cachedOverview(project: other.id))!;
      expect(all.mrr, closeTo((a.mrr ?? 0) + (b.mrr ?? 0), 1e-6));
      expect(all.activeSubscriptions, (a.activeSubscriptions ?? 0) + (b.activeSubscriptions ?? 0));
      final counts = await repo.fetchToday();
      expect(counts.map((c) => c.project).toSet(), {project, other.id});
    },
    // Im ganzen Lauf ist das Kontingent (25 Charts-Anfragen je Minute) hier verbraucht: Der Client wartet.
    timeout: const Timeout(Duration(minutes: 2)),
    skip: skip ?? ((cfg['RC_API_KEY_2'] ?? '').isEmpty ? 'RC_API_KEY_2 fehlt in .secrets/live_test.json' : null),
  );
}
