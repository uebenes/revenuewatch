// Vervollständigung über die Audience-Abfrage (audience-based-payer-sync 4.x, 5.x).
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/log.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_rc_project.dart';

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeClock clock;
  late FakeProject project;

  TxSync sync({String key = 'sk_x1234567890', int concurrency = 4}) => TxSync(
    db: db,
    client: RevenueCatClient(
      apiKey: key,
      projectId: 'proj',
      dio: fakeDio(http),
      clock: clock,
      chartLimiter: RateLimiter(clock: clock),
      audienceLimiter: RateLimiter(maxPerWindow: 60, minGap: const Duration(seconds: 1), clock: clock),
    ),
    project: 'proj',
    reportCurrency: 'EUR',
    owner: 'a',
    clock: clock,
    concurrency: concurrency,
  );

  Future<int> rowCount() async => (await TxDao(db, 'proj').page(const TxFilter(), limit: 5000)).length;

  void useProject(FakeProject p) {
    project = p;
    http.handler = p.handle;
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    clock = FakeClock();
    useProject(FakeProject(6));
  });
  tearDown(() => db.close());

  group('Aufzählung (D1)', () {
    test('180 Zahler unter 1000 Kunden: alle gefunden, keiner doppelt, keine Kundenliste', () async {
      useProject(FakeProject(1000, payers: {for (var i = 0; i < 900; i += 5) i})..audienceFromPayers());
      final progress = <TxSyncProgress>[];
      final r = await sync().run(onProgress: progress.add);
      expect(r.outcome, TxSyncOutcome.completed);
      expect(r.newTransactions, 180);
      expect(project.listCalls, 0);
      expect(project.checked, hasLength(180));
      expect(project.checked.toSet(), hasLength(180));
      // Für Nicht-Zahler fällt keine Customer-Anfrage an.
      expect(project.checked.every((id) => int.parse(id.substring(1)) % 5 == 0), isTrue);
      expect((await sync().knownPayers()).length, 180);
      final cov = await sync().coverage();
      expect(cov.complete, isTrue);
      expect(cov.scanPending, isFalse);
      expect(cov.countsPayers, isTrue);
      expect(progress.where((p) => p.phase == TxSyncPhase.scan).every((p) => p.countsPayers), isTrue);
      expect(progress.last.done, 180);
      expect(progress.last.total, 180);
      // Halbierung: rund 2 × Zahler/50 Abfragen, jedes Blatt höchstens 50.
      expect(project.previewCalls, lessThan(30));
    });

    test('neueste Fenster zuerst', () async {
      useProject(FakeProject(200, payers: {for (var i = 0; i < 200; i++) i})..audienceFromPayers());
      await sync(concurrency: 1).run();
      // Jüngere Nummer = späterer Erstkauf: der erste geprüfte stammt aus dem neuesten Blatt.
      final first = int.parse(project.checked.first.substring(1));
      expect(first, greaterThan(150));
    });

    test('Abbruch per Frist mitten im Lauf und Fortsetzen ergibt dasselbe Ergebnis', () async {
      useProject(FakeProject(1000, payers: {for (var i = 0; i < 900; i += 5) i})..audienceFromPayers());
      var runs = 0;
      TxSyncResult r;
      do {
        r = await sync(concurrency: 1).run(payers: false, deadline: clock.now().add(const Duration(seconds: 4)));
        runs++;
        if (r.outcome == TxSyncOutcome.partial) {
          final cp = (await sync().savedAudienceCheckpoint())!;
          expect(cp.found, greaterThanOrEqualTo(cp.checked));
        }
      } while (r.outcome == TxSyncOutcome.partial && runs < 50);
      expect(r.outcome, TxSyncOutcome.completed);
      expect(runs, greaterThan(2));
      expect(project.checked, hasLength(180));
      expect(project.checked.toSet(), hasLength(180));
      expect(await rowCount(), 180);
      expect((await sync().coverage()).complete, isTrue);
    });
  });

  group('Nicht teilbare Tagesfenster (D2)', () {
    test('70 Erstkäufe an einem Tag: Teilung nach Store findet alle', () async {
      final p = FakeProject(70, payers: {for (var i = 0; i < 70; i++) i});
      for (var i = 0; i < 70; i++) {
        p.audience[i] = FakeAudienceMember(
          firstPurchase: DateTime.utc(2026, 3, 3, 10),
          store: i < 40 ? 'app_store' : 'play_store',
        );
      }
      useProject(p);
      final r = await sync().run();
      expect(r.outcome, TxSyncOutcome.completed);
      expect(project.checked.toSet(), hasLength(70));
      expect((await sync().coverage()).complete, isTrue);
      expect(project.previews.any((c) => c.any((x) => x['field'] == 'latestStore')), isTrue);
    });

    test('70 Erstkäufe im selben Store und Land: Teilung nach Land, nicht vollständig', () async {
      final p = FakeProject(70, payers: {for (var i = 0; i < 70; i++) i});
      for (var i = 0; i < 70; i++) {
        p.audience[i] = FakeAudienceMember(firstPurchase: DateTime.utc(2026, 3, 3));
      }
      useProject(p);
      await sync().run();
      expect(project.previews.any((c) => c.any((x) => x['field'] == 'latestStoreCountry')), isTrue);
      expect(project.checked.toSet(), hasLength(50)); // die gelieferten werden geprüft
      var cov = await sync().coverage();
      expect(cov.complete, isFalse);
      expect((await sync().audienceState())!.incomplete, isTrue);
      expect(project.listCalls, 0);

      // Nächster fälliger Durchlauf: Rückfall-Scan über alle Kunden (höchstens alle 30 Tage).
      clock.advance(const Duration(hours: 2));
      await sync().run(payers: false);
      expect(project.listCalls, greaterThan(0));
      expect((await sync().knownPayers()).length, 70);
      cov = await sync().coverage();
      expect(cov.complete, isTrue);
      expect((await sync().audienceState())!.lastFallbackScan, isNotNull);

      // Danach wieder die Audience-Abfrage, kein weiterer Rückfall-Scan vor Ablauf von 30 Tagen.
      final lists = project.listCalls;
      final previews = project.previewCalls;
      clock.advance(const Duration(hours: 2));
      await sync().run(payers: false);
      expect(project.listCalls, lists);
      expect(project.previewCalls, greaterThan(previews));
    });
  });

  group('Änderungserkennung (D3)', () {
    /// 10 Zahler, deren letzter Kauf über 400 Tage zurückliegt und die
    /// gestern geprüft wurden.
    Future<void> oldPayersCheckedYesterday() async {
      final p = FakeProject(10, payers: {for (var i = 0; i < 10; i++) i})..audienceFromPayers();
      p.audience[3]!.status = 'expired';
      useProject(p);
      await sync().run();
      clock.advance(const Duration(days: 500));
      await sync().run(); // Sicherheitsnetz: alle 30 Tage alt → alle geprüft
      clock.advance(const Duration(days: 1));
      project.checked.clear();
    }

    test('Unveränderter Zahler: keine Details, auch bei geändertem Gesamtumsatz (Wechselkurs)', () async {
      await oldPayersCheckedYesterday();
      for (final m in project.audience.values) {
        m.totalSpent = m.totalSpent! * 1.03;
      }
      final r = await sync().run();
      expect(r.outcome, TxSyncOutcome.completed);
      expect(project.checked, isEmpty);
      expect((await sync().coverage()).complete, isTrue);
    });

    test('Kündigung ohne neuen Kauf: Statuswechsel lädt die Details', () async {
      await oldPayersCheckedYesterday();
      project.audience[2]!.status = 'expired';
      await sync().run();
      expect(project.checked, ['c2']);
    });

    test('Rückkehr eines alten Zahlers: abgelaufen → aktiv lädt die Details', () async {
      await oldPayersCheckedYesterday();
      project.audience[3]!.status = 'active';
      await sync().run();
      expect(project.checked, ['c3']);
    });

    test('Sicherheitsnetz: letzte Prüfung älter als 30 Tage', () async {
      await oldPayersCheckedYesterday();
      clock.advance(const Duration(days: 30));
      await sync().run();
      expect(project.checked.toSet(), hasLength(10));
    });

    test('Verlängerung: Zahler der Zahler-Phase werden im Durchlauf nicht doppelt geprüft', () async {
      useProject(FakeProject(10, payers: {for (var i = 0; i < 10; i++) i})..audienceFromPayers());
      await sync().run();
      clock.advance(const Duration(hours: 2));
      project.checked.clear();
      for (final m in project.audience.values) {
        m.totalSpent = m.totalSpent! + 9.99;
      }
      await sync().run();
      // Jeder Zahler genau einmal (Zahler-Phase), der Durchlauf lief trotzdem.
      expect(project.checked, hasLength(10));
      expect(project.checked.toSet(), hasLength(10));
      expect((await sync().coverage()).complete, isTrue);
    });

    test('Zahler ohne berücksichtigten Kauf (nur promotional) gilt nicht bei jedem Durchlauf als neu', () async {
      final p = FakeProject(4, payers: {0, 1})..audienceFromPayers();
      p.audience[2] = FakeAudienceMember(firstPurchase: DateTime.utc(2025, 6, 1), store: 'promotional');
      useProject(p);
      await sync().run();
      expect(project.checked, contains('c2'));
      expect((await sync().knownPayers()).keys, unorderedEquals(['c0', 'c1']));
      clock.advance(const Duration(hours: 2));
      project.checked.clear();
      await sync().run(payers: false);
      expect(project.checked, isEmpty);
    });
  });

  group('Auslöser (4.4)', () {
    test('Erstkauf eines bisher nicht zahlenden Kunden: forceScan findet ihn', () async {
      useProject(FakeProject(8, payers: {2})..audienceFromPayers());
      await sync().run();
      clock.advance(const Duration(minutes: 10));
      project.payers.add(5);
      final boughtAt = clock.now();

      await sync().run();
      expect(await rowCount(), 1); // Audience-Daten hinken nach, Durchlauf noch nicht fällig
      project.audience[5] = FakeAudienceMember(firstPurchase: boughtAt);

      final r = await sync().run(payers: false, forceScan: true);
      expect(r.outcome, TxSyncOutcome.completed);
      expect(r.newTransactions, 1);
      expect((await sync().knownPayers()).keys, unorderedEquals(['c2', 'c5']));
    });

    test('Angefangener Durchlauf hat den Käufer schon passiert: zu Ende führen und neuen anschließen', () async {
      useProject(FakeProject(400, payers: {for (var i = 0; i < 200; i++) i})..audienceFromPayers());
      await sync().run();
      clock.advance(const Duration(hours: 2));
      // Neuer Durchlauf bricht ab, nachdem er die neuesten Fenster abgearbeitet hat.
      final partial = await sync().run(payers: false, deadline: clock.now().add(const Duration(seconds: 5)));
      expect(partial.outcome, TxSyncOutcome.partial);
      // Danach kauft c300 zum ersten Mal, mit dem neuesten Erstkauf.
      project.payers.add(300);
      project.audience[300] = FakeAudienceMember(firstPurchase: clock.now());

      final r = await sync().run(payers: false, forceScan: true);
      expect(r.outcome, TxSyncOutcome.completed);
      expect((await sync().knownPayers()).keys, contains('c300'));
      expect(await sync().savedAudienceCheckpoint(), isNull);
    });

    test('Alter Checkpoint der Kundenliste wird verworfen, sobald die Preview verfügbar ist', () async {
      useProject(FakeProject(8, payers: {2}));
      // Offener Durchlauf über die Kundenliste aus der Zeit vor der Audience-Abfrage.
      final old = TxScanCheckpoint(
        startedAt: clock.now().millisecondsSinceEpoch,
        cutoff: null,
        nextPage: '/v2/projects/proj/customers?limit=100&after=4',
        listed: 4,
      );
      await db
          .into(db.rcSyncState)
          .insert(
            RcSyncStateCompanion.insert(project: 'proj', mode: 'full', checkpointJson: Value(jsonEncode(old.toJson()))),
          );
      expect(await sync().savedCheckpoint(), isNotNull);
      project.audienceFromPayers();
      final lists = project.listCalls;
      final r = await sync().run(payers: false);
      expect(r.outcome, TxSyncOutcome.completed);
      expect(project.listCalls, lists);
      expect(await sync().savedCheckpoint(), isNull);
      expect((await sync().coverage()).complete, isTrue);
      expect((await sync().audienceState())!.result, 'available');
    });
  });

  group('Heute zuerst (revenuecat-fast-load-net-arr)', () {
    /// 1.000 bekannte Zahler, zuletzt vor zwei Stunden aktualisiert.
    Future<void> thousandPayers() async {
      useProject(FakeProject(1200, payers: {for (var i = 0; i < 1000; i++) i})..audienceFromPayers(perDay: 5));
      await sync().run();
      clock.advance(const Duration(hours: 2));
      project.checked.clear();
      project.previews.clear();
    }

    test('Verlängerung eines Jahresabos: vor den übrigen Zahlern, mit einer Audience-Anfrage', () async {
      await thousandPayers();
      project
        ..renewedAt[0] = clock.now() // c0 hat den ältesten Kauf
        ..audience[0]!.lastPurchase = clock.now()
        ..audience[0]!.totalSpent = 19.98;
      var early = -1;
      final r = await sync(concurrency: 1).run(
        scan: false,
        onProgress: (p) {
          if (p.phase == TxSyncPhase.payers && early < 0) early = project.checked.length;
        },
      );
      expect(r.newTransactions, 1);
      expect(early, 1);
      expect(project.checked.first, 'c0');
      expect(project.checked, hasLength(1000));
      expect(project.checked.toSet(), hasLength(1000));
      expect(project.previews.single.single['field'], 'mostRecentPurchaseAt');
      // Audience-Werte werden wie in der Vervollständigung gespeichert.
      final row = (await db.select(db.rcPayers).get()).firstWhere((p) => p.customerId == 'c0');
      expect(row.totalSpent, 19.98);
    });

    test('Neuer Käufer: vor den Zahlern und der Vervollständigung, dort nicht noch einmal', () async {
      useProject(FakeProject(20, payers: {1, 2, 3})..audienceFromPayers());
      await sync().run();
      clock.advance(const Duration(hours: 2));
      project
        ..checked.clear()
        ..payers.add(9)
        ..audience[9] = FakeAudienceMember(firstPurchase: clock.now());
      final r = await sync(concurrency: 1).run(forceScan: true);
      expect(r.newTransactions, 1);
      expect(project.checked.first, 'c9');
      expect(project.checked, hasLength(4));
      expect(project.checked.toSet(), hasLength(4));
      expect((await sync().knownPayers()).keys, contains('c9'));
    });

    test('Erst die Audience-Treffer, dann die lokal fälligen, jeder Kunde einmal', () async {
      useProject(FakeProject(20, payers: {1, 2, 3, 4})..audienceFromPayers());
      project
        ..periodEnd[1] = clock.now().add(const Duration(hours: 10))
        ..periodEnd[2] = clock.now().add(const Duration(hours: 3));
      await sync().run();
      clock.advance(const Duration(hours: 1));
      project
        ..checked.clear()
        ..audience[1]!.lastPurchase = clock.now();
      await sync(concurrency: 1).run(scan: false);
      expect(project.checked, ['c1', 'c2', 'c4', 'c3']);
    });

    test('Mehr als 50 heutige Käufer: Tagesfenster nach Store geteilt', () async {
      useProject(FakeProject(70, payers: {for (var i = 0; i < 70; i++) i}));
      for (var i = 0; i < 70; i++) {
        project.audience[i] = FakeAudienceMember(
          firstPurchase: DateTime.utc(2026, 3, 1),
          lastPurchase: clock.now(),
          store: i < 40 ? 'app_store' : 'play_store',
        );
      }
      final r = await sync().run(scan: false);
      expect(r.newTransactions, 70);
      expect(project.checked, hasLength(70));
      expect(project.previews.every((c) => c.first['field'] == 'mostRecentPurchaseAt'), isTrue);
    });

    test('Key ohne Audiences-Berechtigung: fälliges Abo zuerst, kein „Erneut verbinden“', () async {
      useProject(FakeProject(8, payers: {1, 3, 6})..audienceStatus = 403);
      project.periodEnd[1] = clock.now().add(const Duration(hours: 1));
      await sync().run();
      clock.advance(const Duration(hours: 25)); // Der 403 darf erneut geprüft werden.
      project
        ..renewedAt[1] = clock.now()
        ..checked.clear();
      final previews = project.previewCalls;
      final r = await sync(concurrency: 1).run(scan: false);
      expect((r.outcome, r.error, r.newTransactions), (TxSyncOutcome.completed, null, 1));
      expect(project.checked, ['c1', 'c6', 'c3']);
      expect(project.previewCalls, previews + 1);
      expect((await sync().audienceState())!.result, 'forbidden');
      // Gespeichert: Der nächste Lauf fragt gar nicht erst.
      clock.advance(const Duration(minutes: 20));
      await sync().run(scan: false);
      expect(project.previewCalls, previews + 1);
    });

    test('Abgelehnte Bedingung oder Serverfehler: Zahler laufen weiter, Vervollständigung bleibt verfügbar', () async {
      for (final status in [400, 500]) {
        await db.clearRevenueCat();
        useProject(FakeProject(6, payers: {1, 4})..audienceFromPayers());
        await sync().run();
        clock.advance(const Duration(minutes: 20));
        project
          ..checked.clear()
          ..audienceStatus = status;
        final r = await sync().run(scan: false);
        expect(r.outcome, TxSyncOutcome.completed, reason: '$status');
        expect(project.checked.toSet(), {'c1', 'c4'}, reason: '$status');
        expect((await sync().audienceState())!.result, 'available', reason: '$status');
      }
    });

    test('401 beendet den Lauf wie bisher', () async {
      useProject(FakeProject(4, payers: {1})..audienceStatus = 401);
      final r = await sync().run(scan: false);
      expect((r.outcome, r.error?.kind), (TxSyncOutcome.failed, ErrorKind.auth));
      expect(project.checked, isEmpty);
    });
  });

  group('Rückfall (D5)', () {
    test('Key ohne Audiences-Berechtigung: Kundenliste, kein „Erneut verbinden“', () async {
      useProject(FakeProject(6, payers: {1, 4})..audienceStatus = 403);
      final r = await sync().run();
      expect(r.outcome, TxSyncOutcome.completed);
      expect(r.error, isNull);
      expect(project.listCalls, greaterThan(0));
      expect((await sync().knownPayers()).keys, unorderedEquals(['c1', 'c4']));
      final cov = await sync().coverage();
      expect(cov.complete, isTrue);
      expect(cov.audienceForbidden, isTrue);
      expect(cov.countsPayers, isFalse);
      expect(cov.lastError, isNull);

      // Vor Ablauf von 24 Stunden kein neuer Versuch.
      final previews = project.previewCalls;
      clock.advance(const Duration(hours: 2));
      await sync().run();
      expect(project.previewCalls, previews);
    });

    test('Berechtigung nachträglich ergänzt: nach 25 Stunden wieder die Audience-Abfrage', () async {
      useProject(FakeProject(6, payers: {1, 4})..audienceStatus = 403);
      await sync().run();
      clock.advance(const Duration(hours: 25));
      project
        ..audienceStatus = null
        ..audienceFromPayers();
      final lists = project.listCalls;
      await sync().run();
      expect(project.listCalls, lists);
      final cov = await sync().coverage();
      expect(cov.audienceForbidden, isFalse);
      expect(cov.countsPayers, isTrue);
    });

    test('Key-Änderung: sofort neuer Versuch', () async {
      useProject(FakeProject(6, payers: {1, 4})..audienceStatus = 403);
      await sync().run();
      project
        ..audienceStatus = null
        ..audienceFromPayers();
      clock.advance(const Duration(hours: 2));
      final previews = project.previewCalls;
      await sync(key: 'sk_neuerKey987654321').run();
      expect(project.previewCalls, greaterThan(previews));
      expect((await sync().audienceState())!.result, 'available');
    });

    test('Unbrauchbare Antwort und andere 4xx führen zum Rückfall', () async {
      for (final status in [400, 404, 422]) {
        await db.clearRevenueCat();
        useProject(FakeProject(4, payers: {1})..audienceStatus = status);
        final r = await sync().run();
        expect(r.outcome, TxSyncOutcome.completed, reason: '$status');
        expect(project.listCalls, greaterThan(0), reason: '$status');
      }
      await db.clearRevenueCat();
      useProject(FakeProject(4, payers: {1}));
      http.handler = (o) => o.uri.path.endsWith('/preview') ? const FakeReply(200, {'object': 'x'}) : project.handle(o);
      expect((await sync().run()).outcome, TxSyncOutcome.completed);
      expect((await sync().audienceState())!.result, 'invalid');
    });

    test('401 auf die Audience-Abfrage bleibt ein Autorisierungsfehler', () async {
      useProject(FakeProject(4, payers: {1})..audienceStatus = 401);
      final r = await sync().run(payers: false);
      expect(r.outcome, TxSyncOutcome.failed);
      expect(r.error?.kind, ErrorKind.auth);
      expect(project.listCalls, 0);
    });

    test('Feature-Flag: keine Audience-Anfrage, Rückfall-Scan', () async {
      useProject(FakeProject(6, payers: {1, 4})..audienceFromPayers());
      await db.setSetting(audienceDisabledSetting, 'true');
      final r = await sync().run();
      expect(r.outcome, TxSyncOutcome.completed);
      expect(project.previewCalls, 0);
      expect(project.listCalls, greaterThan(0));
      expect((await sync().coverage()).audienceForbidden, isFalse);
    });
  });

  test('Datenminimierung: E-Mail aus der Preview erscheint weder in DB noch Checkpoint noch Log', () async {
    const email = 'kunde.mit.adresse@example.com';
    final p = FakeProject(120, payers: {for (var i = 0; i < 120; i++) i})..audienceFromPayers();
    for (final m in p.audience.values) {
      m.email = email;
    }
    useProject(p);
    final log = <String>[];
    final oldSink = AppLog.sink;
    AppLog.sink = log.add;
    addTearDown(() => AppLog.sink = oldSink);

    final checkpoints = <String>[];
    var r = await sync().run(deadline: clock.now().add(const Duration(seconds: 2)));
    while (r.outcome == TxSyncOutcome.partial) {
      final raw = (await db.select(db.rcSyncState).get()).map((s) => s.checkpointJson).whereType<String>();
      checkpoints.addAll(raw);
      r = await sync().run(payers: false, deadline: clock.now().add(const Duration(seconds: 2)));
    }
    expect(checkpoints, isNotEmpty);
    expect(checkpoints.join(), isNot(contains(email)));
    expect(checkpoints.join(), isNot(contains('@')));

    final dump = StringBuffer();
    for (final t in db.allTables) {
      final rows = await db.customSelect('SELECT * FROM ${t.actualTableName}').get();
      for (final row in rows) {
        dump.writeln(jsonEncode(row.data));
      }
    }
    expect(dump.toString(), contains('c1')); // Dump ist nicht leer
    expect(dump.toString(), isNot(contains(email)));
    expect(log.join('\n'), isNot(contains(email)));
  });
}
