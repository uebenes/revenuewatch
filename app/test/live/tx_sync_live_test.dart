// Live-Messung des Transaktions-Syncs gegen ein echtes RevenueCat-Projekt.
//
// Nur mit `./do test --live test/live/tx_sync_live_test.dart`; Zugangsdaten aus
// `.secrets/live_test.json`. Nur lesende Abrufe, In-Memory-DB. Ausgaben
// enthalten keine Keys und keine Kunden-IDs, nur Zählwerte und Zeiten.
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

const _live = bool.fromEnvironment('LIVE_TESTS');

/// Dauer der Vervollständigungs-Etappe (Standard 60 s).
const _seconds = int.fromEnvironment('TX_LIVE_SECONDS', defaultValue: 60);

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
        'Etappe 1 (${t1.inSeconds} s, ${r1.outcome.name}): ${cov1.scanListed} Kunden gelistet, '
        '${cov1.scanChecked} geprüft, ${payers.length} Zahler, ${await rows()} Transaktionen; '
        'erster Zahler nach ${firstRow?.inMilliseconds ?? '-'} ms; '
        '≈ ${(cov1.scanChecked / t1.inMilliseconds * 60000).round()} Kunden/min',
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
}
