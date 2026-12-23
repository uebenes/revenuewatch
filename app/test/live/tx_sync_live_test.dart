// Live-Messung des Transaktions-Syncs gegen ein echtes RevenueCat-Projekt.
//
// Nur mit `./do test --live test/live/tx_sync_live_test.dart`; Zugangsdaten aus
// `.secrets/live_test.json`. Nur lesende Abrufe, In-Memory-DB. Ausgaben
// enthalten keine Keys und keine Kunden-IDs, nur Zählwerte und Zeiten.
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/rc_projects.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

const _live = bool.fromEnvironment('LIVE_TESTS');

/// Dauer der Vervollständigungs-Etappe (Standard 60 s).
const _seconds = int.fromEnvironment('TX_LIVE_SECONDS', defaultValue: 60);

/// Rückfall-Scan im Vergleich vollständig statt nur [_seconds] lang.
const _full = bool.fromEnvironment('TX_LIVE_FULL');

/// Zählt Anfragen nach Endpunkt (Audience-Preview bzw. Customer-Endpunkte).
class _Counter extends Interceptor {
  int previews = 0;
  int customers = 0;
  int lists = 0;
  @override
  void onRequest(RequestOptions o, RequestInterceptorHandler h) {
    final p = o.uri.path;
    if (p.contains('/audiences/')) previews++;
    if (p.contains('/customers/') || p.contains('/subscriptions/')) customers++;
    if (p.endsWith('/customers')) lists++;
    h.next(o);
  }
}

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

  test(
    'Vervollständigung in Etappen, danach schnelle Zahler-Aktualisierung',
    () async {
      final probe = RevenueCatClient(apiKey: key);
      final wanted = cfg['RC_PROJECT_ID'] ?? '';
      final project = wanted.isNotEmpty ? wanted : (await probe.listProjects()).first.id;
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      TxSync sync() => TxSync(
        db: db,
        client: RevenueCatClient(apiKey: key, projectId: project),
        project: project,
        reportCurrency: 'EUR',
        owner: 'live',
      );
      final dao = TxDao(db, project);
      Future<int> rows() async => (await dao.total(const TxFilter())).count;

      // Etappe 1: erste Vervollständigung (leerer Index, keine Zahler bekannt).
      final sw = Stopwatch()..start();
      Duration? firstRow;
      var lastProgress = const TxSyncProgress(phase: TxSyncPhase.scan, done: 0, total: 0);
      final s1 = sync();
      final r1 = await s1.run(
        deadline: DateTime.now().add(const Duration(seconds: _seconds)),
        onProgress: (p) async {
          lastProgress = p;
          if (firstRow == null && (await s1.knownPayers()).isNotEmpty) firstRow = sw.elapsed;
        },
      );
      final t1 = sw.elapsed;
      final payers = await sync().knownPayers();
      final cov1 = await sync().coverage();
      // ignore: avoid_print
      print(
        'Etappe 1 (${t1.inSeconds} s, ${r1.outcome.name}, '
        '${cov1.countsPayers ? 'Audience-Abfrage' : 'Kundenliste'}): ${cov1.scanListed} '
        '${cov1.countsPayers ? 'Zahler aufgezählt' : 'Kunden gelistet'}, '
        '${cov1.scanChecked} geprüft, ${payers.length} Zahler, ${await rows()} Transaktionen; '
        'erster Zahler nach ${firstRow?.inMilliseconds ?? '-'} ms; '
        '≈ ${(cov1.scanChecked / t1.inMilliseconds * 60000).round()} '
        '${cov1.countsPayers ? 'Zahler' : 'Kunden'}/min',
      );
      expect(r1.error, isNull, reason: 'Fehler: ${r1.error?.kind.name}');
      expect(cov1.scanChecked, greaterThan(0));
      if (r1.outcome == TxSyncOutcome.partial) {
        expect(cov1.scanPending, isTrue, reason: 'Checkpoint gespeichert');
        expect(lastProgress.listingComplete, isFalse);
      }

      // Etappe 2: Fortsetzen ab Checkpoint (nicht von vorn).
      if (cov1.scanPending) {
        final r2 = await sync().run(payers: false, deadline: DateTime.now().add(const Duration(seconds: 10)));
        final cov2 = await sync().coverage();
        // ignore: avoid_print
        print('Etappe 2 (${r2.outcome.name}): ${cov2.scanChecked} geprüft (vorher ${cov1.scanChecked})');
        expect(r2.error, isNull);
        expect(cov2.scanChecked, greaterThan(cov1.scanChecked));
      }

      // Zahler-Aktualisierung: nur bekannte Zahler, ohne Kundenliste.
      final known = (await sync().knownPayers()).length;
      final client = RevenueCatClient(apiKey: key, projectId: project);
      final sp = TxSync(db: db, client: client, project: project, reportCurrency: 'EUR', owner: 'live');
      final sw2 = Stopwatch()..start();
      final rp = await sp.run(scan: false);
      // ignore: avoid_print
      print(
        'Zahler-Aktualisierung (${rp.outcome.name}): $known Zahler in ${sw2.elapsed.inMilliseconds} ms, '
        '${client.calls} Anfragen',
      );
      expect(rp.outcome, TxSyncOutcome.completed);
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 5)),
  );

  test(
    'Audience-Abfrage gegen Rückfall-Scan: dieselben Zahler, weniger Customer-Anfragen',
    () async {
      final wanted = cfg['RC_PROJECT_ID'] ?? '';
      final project = wanted.isNotEmpty ? wanted : (await RevenueCatClient(apiKey: key).listProjects()).first.id;

      Future<({Set<String> payers, _Counter count, Duration took, TxSyncResult result})> pass({
        required bool audience,
        DateTime? deadline,
      }) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        if (!audience) await db.setSetting(audienceDisabledSetting, 'true');
        final counter = _Counter();
        final dio = RevenueCatClient.createRevenueCatDio()..interceptors.add(counter);
        final sync = TxSync(
          db: db,
          client: RevenueCatClient(apiKey: key, projectId: project, dio: dio),
          project: project,
          reportCurrency: 'EUR',
          owner: 'live',
        );
        final sw = Stopwatch()..start();
        var result = await sync.run(deadline: deadline);
        while (deadline == null && result.outcome == TxSyncOutcome.partial) {
          result = await sync.run(payers: false);
        }
        return (payers: (await sync.knownPayers()).keys.toSet(), count: counter, took: sw.elapsed, result: result);
      }

      final a = await pass(audience: true);
      // ignore: avoid_print
      print(
        'Audience (${a.result.outcome.name}, ${a.took.inSeconds} s): ${a.payers.length} Zahler, '
        '${a.count.previews} Preview-, ${a.count.customers} Customer-Anfragen, ${a.count.lists} Seiten der Kundenliste',
      );
      expect(a.result.error, isNull, reason: 'Fehler: ${a.result.error?.kind.name}');
      expect(a.result.outcome, TxSyncOutcome.completed);
      expect(a.count.lists, 0);

      final b = await pass(
        audience: false,
        deadline: _full ? null : DateTime.now().add(const Duration(seconds: _seconds)),
      );
      final missing = b.payers.difference(a.payers);
      // ignore: avoid_print
      print(
        'Rückfall (${b.result.outcome.name}, ${b.took.inSeconds} s${_full ? '' : ', begrenzt auf $_seconds s'}): '
        '${b.payers.length} Zahler, ${b.count.customers} Customer-Anfragen, ${b.count.lists} Seiten; '
        'davon nicht über die Audience-Abfrage gefunden: ${missing.length}',
      );
      expect(b.count.previews, 0);
      expect(missing, isEmpty);
      if (_full) {
        expect(b.payers, a.payers);
        expect(a.count.customers, lessThan(b.count.customers));
      }
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: _full ? 60 : 10)),
  );

  test(
    'Zwei Projekte: beide werden bearbeitet, Zahler vor Vervollständigung',
    () async {
      final keys = <String, String>{};
      for (final k in [key, cfg['RC_API_KEY_2']!]) {
        keys[(await RevenueCatClient(apiKey: k).listProjects()).first.id] = k;
      }
      expect(keys, hasLength(2));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      // Das Projekt ohne Käufe zuerst: Es ist schnell fertig, danach bekommt
      // das große Projekt den Rest der Zeit.
      final ids = keys.keys.toList().reversed.toList();
      final repo = RealTransactionsRepository(
        db: db,
        projects: [for (final id in ids) IncludedProject(id: id, name: id)],
        syncFactory: (id) async => TxSync(
          db: db,
          client: RevenueCatClient(apiKey: keys[id]!, projectId: id),
          project: id,
          reportCurrency: 'EUR',
          owner: 'live',
        ),
      );
      final phases = <(TxSyncPhase, String?)>{};
      final r = await repo.sync(
        deadline: DateTime.now().add(const Duration(seconds: _seconds)),
        onProgress: (p) => phases.add((p.phase, p.project)),
      );
      final cov = await repo.coverage();
      for (final (i, c) in cov.projects.indexed) {
        // ignore: avoid_print
        print(
          'Projekt ${i + 1}: vollständig=${c.coverage.complete}, ${c.coverage.scanChecked} geprüft, '
          '${(await TxDao(db, c.project).total(const TxFilter())).count} Transaktionen',
        );
        expect(c.coverage.lastPayers, isNotNull);
      }
      expect(r.errors, isEmpty);
      expect(r.outcome, anyOf(TxSyncOutcome.completed, TxSyncOutcome.partial));
      expect(cov.projects.first.coverage.complete, isTrue);
      expect(phases.where((p) => p.$1 == TxSyncPhase.scan).map((p) => p.$2), contains(ids.last));
    },
    skip: skip ?? ((cfg['RC_API_KEY_2'] ?? '').isEmpty ? 'RC_API_KEY_2 fehlt in .secrets/live_test.json' : null),
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
