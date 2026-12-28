// Transaktions-Sync über mehrere Projekte (multi-project-revenuecat 6.1, 6.3).
import 'package:dio/dio.dart' show CancelToken;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/rc_projects.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_rc_project.dart';

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeClock clock;
  late Map<String, FakeProject> fakes;

  /// Statuscode für alle Anfragen eines Projekts (z. B. 401).
  late Map<String, int> broken;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FakeClock();
    fakes = {'a': FakeProject(4, id: 'a'), 'b': FakeProject(4, id: 'b')};
    broken = {};
    http = FakeAdapter()
      ..handler = (o) {
        final id = o.uri.pathSegments[2];
        return broken[id] == null ? fakes[id]!.handle(o) : FakeReply(broken[id]!);
      };
  });
  tearDown(() => db.close());

  RealTransactionsRepository repo({
    String owner = 'fg',
    Map<String, SourceStatus> status = const {},
    List<String> ids = const ['a', 'b'],
  }) => RealTransactionsRepository(
    db: db,
    projects: [
      for (final id in ids)
        IncludedProject(id: id, name: id.toUpperCase(), status: status[id] ?? SourceStatus.connected),
    ],
    syncFactory: (id) async => TxSync(
      db: db,
      client: RevenueCatClient(
        apiKey: 'sk_$id',
        projectId: id,
        dio: fakeDio(http),
        clock: clock,
        maxRetries: 0,
        chartLimiter: RateLimiter(clock: clock),
        audienceLimiter: RateLimiter(maxPerWindow: 60, minGap: const Duration(seconds: 1), clock: clock),
      ),
      project: id,
      reportCurrency: 'EUR',
      owner: owner,
      clock: clock,
      concurrency: 1,
    ),
  );

  Future<Map<String, int>> rows() async {
    final by = <String, int>{};
    for (final r in await repo().page(const TxFilter(), limit: 100)) {
      by[r.project] = (by[r.project] ?? 0) + 1;
    }
    return by;
  }

  List<(TxSyncPhase, String?)> order(List<TxSyncProgress> progress) {
    final out = <(TxSyncPhase, String?)>[];
    for (final p in progress) {
      final e = (p.phase, p.project);
      if (out.isEmpty || out.last != e) out.add(e);
    }
    return out;
  }

  test('Pull-to-Refresh mit zwei Projekten: heutige Käufe aller, Zahler aller, dann je Projekt die Vervollständigung', () async {
    await repo().sync();
    clock.advance(const Duration(hours: 1));
    final progress = <TxSyncProgress>[];
    final r = await repo().sync(forceScan: true, onProgress: progress.add);
    expect(r.outcome, TxSyncOutcome.completed);
    expect(order(progress).map((e) => e.$1).toList(), [
      TxSyncPhase.today,
      TxSyncPhase.today,
      TxSyncPhase.payers,
      TxSyncPhase.payers,
      TxSyncPhase.scan,
      TxSyncPhase.scan,
    ]);
    expect(order(progress).map((e) => e.$2), ['a', 'b', 'a', 'b', 'a', 'b']);
    expect(await rows(), {'a': 4, 'b': 4});
    for (final q in http.requests) {
      expect(q.headers['Authorization'], 'Bearer sk_${q.uri.pathSegments[2]}');
    }
  });

  test('Heutiger Kauf im zweiten Projekt erscheint vor den Zahlern des ersten, ohne doppelte Prüfung', () async {
    for (final f in fakes.values) {
      f.audienceFromPayers();
    }
    await repo().sync();
    clock.advance(const Duration(hours: 1));
    for (final f in fakes.values) {
      f.checked.clear();
    }
    fakes['b']!
      ..renewedAt[2] = clock.now()
      ..audience[2]!.lastPurchase = clock.now();
    var before = -1;
    final r = await repo().sync(
      onProgress: (p) {
        if (p.phase == TxSyncPhase.today && p.project == 'b' && p.done == 1) before = fakes['a']!.checked.length;
      },
    );
    expect(r.newTransactions, 1);
    expect(before, 0);
    expect(fakes['a']!.checked, hasLength(4));
    expect(fakes['b']!.checked.first, 'c2');
    expect(fakes['b']!.checked, hasLength(4));
    expect(fakes['b']!.checked.toSet(), hasLength(4));
  });

  test('Neu hinzugefügtes Projekt: wird zuerst vervollständigt, Bestand des ersten bleibt', () async {
    await repo(ids: ['a']).sync();
    expect(await rows(), {'a': 4});
    clock.advance(const Duration(hours: 1));
    final progress = <TxSyncProgress>[];
    await repo().sync(forceScan: true, onProgress: progress.add);
    final scans = order(progress).where((e) => e.$1 == TxSyncPhase.scan).map((e) => e.$2);
    expect(scans, ['b', 'a']);
    expect(await rows(), {'a': 4, 'b': 4});
  });

  test('Übrige Projekte laufen weiter: 401 beendet nur den Teil dieses Projekts', () async {
    broken['a'] = 401;
    final r = repo();
    final first = await r.sync();
    expect(first.outcome, TxSyncOutcome.completed);
    expect(first.errors.keys, ['a']);
    expect(first.errors['a']!.kind, ErrorKind.auth);
    expect(await rows(), {'b': 4});
    // Keine Wiederholung mit dem abgelehnten Key.
    http.requests.clear();
    await r.sync(forceScan: true);
    expect(http.requests.where((q) => q.uri.pathSegments[2] == 'a'), isEmpty);
  });

  test('Projekte ohne gültigen Key werden übersprungen', () async {
    final r = await repo(status: {'a': SourceStatus.reauthRequired}).sync();
    expect(r.outcome, TxSyncOutcome.completed);
    expect(http.requests.map((q) => q.uri.pathSegments[2]).toSet(), {'b'});
  });

  test('Unterbrechung im zweiten Projekt: Checkpoint je Projekt, erstes bleibt fertig', () async {
    final cancel = CancelToken();
    final r = await repo().sync(
      cancel: cancel,
      onProgress: (p) {
        if (p.project == 'b' && p.phase == TxSyncPhase.scan && p.done >= 1) cancel.cancel();
      },
    );
    expect(r.outcome, TxSyncOutcome.cancelled);
    expect((await offlineTxSync(db, 'a', 'EUR').coverage()).complete, isTrue);
    final b = await offlineTxSync(db, 'b', 'EUR').coverage();
    expect((b.complete, b.scanPending), (false, true));
    final done = fakes['b']!.customerCalls;
    expect(done, lessThan(4));
    fakes['a']!.customerCalls = 0;
    await repo().sync(payers: false);
    expect(fakes['a']!.customerCalls, 0);
    expect(fakes['b']!.customerCalls, 4);
    expect(await rows(), {'a': 4, 'b': 4});
  });

  test('Zwei Projekte: gegenseitiger Ausschluss über alle Projekte', () async {
    final a = await repo(owner: 'bg').syncFactory('a');
    expect(await a.tryLock(), isTrue);
    final r = await repo().sync(projects: {'b'});
    expect(r.outcome, TxSyncOutcome.locked);
    expect(http.requests, isEmpty);
  });

  test('Abdeckung über alle Projekte: vollständig erst, wenn jedes geprüft ist', () async {
    await repo(ids: ['a']).sync();
    final c = await repo().coverage();
    expect(c.complete, isFalse);
    expect(c.lastPayers, isNull);
    await repo().sync();
    expect((await repo().coverage()).complete, isTrue);
  });
}
