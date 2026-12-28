// Live-Messung: Wie viele Anfragen braucht die Zahler-Aktualisierung, wie
// schnell antworten die Kunden-Endpunkte, und wann drosselt RevenueCat?
//
// Nur lesend, In-Memory-DB. Ausgaben enthalten nur Zählwerte und Zeiten.
//
//   ./do test --live test/live/tx_parallel_probe_test.dart
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

const _live = bool.fromEnvironment('LIVE_TESTS');

String _kind(String path) => switch (path.split('/').last) {
  final s when const {'subscriptions', 'purchases', 'events', 'transactions', 'preview', 'customers'}.contains(s) => s,
  _ => 'andere',
};

class _Stats extends Interceptor {
  final watch = Stopwatch()..start();
  final times = <String, List<int>>{};
  final status = <String, int>{};
  final retryAfter = <String>[];
  final usage = <String>[];
  int open = 0;
  int maxOpen = 0;

  @override
  void onRequest(RequestOptions o, RequestInterceptorHandler h) {
    o.extra['t'] = watch.elapsedMilliseconds;
    maxOpen = math.max(maxOpen, ++open);
    h.next(o);
  }

  @override
  void onResponse(Response<Object?> r, ResponseInterceptorHandler h) {
    open--;
    final kind = _kind(r.requestOptions.uri.path);
    (times[kind] ??= []).add(watch.elapsedMilliseconds - (r.requestOptions.extra['t']! as int));
    final s = '$kind ${r.statusCode}';
    status[s] = (status[s] ?? 0) + 1;
    if (r.statusCode == 429) retryAfter.add('${watch.elapsedMilliseconds}ms→${r.headers.value('retry-after')}');
    final n = times.values.fold(0, (a, b) => a + b.length);
    if (n % 100 == 0) {
      usage.add(
        '$n@${watch.elapsedMilliseconds}ms: ${r.headers.value('revenuecat-rate-limit-current-usage')}'
        '/${r.headers.value('revenuecat-rate-limit-current-limit')} ($kind)',
      );
    }
    h.next(r);
  }

  @override
  void onError(DioException e, ErrorInterceptorHandler h) {
    open--;
    h.next(e);
  }

  void report(String title) {
    // ignore: avoid_print
    void log(String s) => print(s);
    log('== $title: ${watch.elapsedMilliseconds} ms, höchstens $maxOpen gleichzeitig');
    for (final e in times.entries) {
      final t = [...e.value]..sort();
      log('  ${e.key}: ${t.length}×, Median ${t[t.length ~/ 2]} ms, p95 ${t[(t.length * 95) ~/ 100]} ms, max ${t.last} ms');
    }
    log('  Status $status');
    log('  Verbrauch $usage');
    log('  429: ${retryAfter.length} ${retryAfter.take(12).toList()}');
  }
}

void main() {
  final f = File('.secrets/live_test.json');
  final cfg = f.existsSync() ? jsonDecode(f.readAsStringSync()) as Map : const <String, Object?>{};
  final key = '${cfg['RC_API_KEY'] ?? ''}'.trim();
  final project = '${cfg['RC_PROJECT_ID'] ?? ''}'.trim();
  final skip = !_live ? 'nur mit LIVE_TESTS=true' : (key.isEmpty || project.isEmpty ? 'Zugangsdaten fehlen' : null);
  setUpAll(() => HttpOverrides.global = null);

  test('Zahler-Aktualisierung: Anfragen, Antwortzeiten, Drosselung', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    Future<void> run(String title, {required bool payers}) async {
      final stats = _Stats();
      final dio = RevenueCatClient.createRevenueCatDio()..interceptors.add(stats);
      final r = await TxSync(
        db: db,
        client: RevenueCatClient(apiKey: key, projectId: project, dio: dio),
        project: project,
        reportCurrency: 'EUR',
        owner: 'live',
        // Sonst lädt erst ein Lauf nach einer Stunde keine Details mehr.
        detailsSettle: Duration.zero,
      ).run(today: false, payers: payers, scan: !payers, forceScan: !payers);
      stats.report('$title, ${r.outcome.name}');
      expect(r.outcome, TxSyncOutcome.completed);
    }

    await run('Erstaufbau über die Audience-Abfrage', payers: false);
    await Future<void>.delayed(const Duration(seconds: 62));
    await run('Zahler-Aktualisierung ohne Änderungen', payers: true);
    await Future<void>.delayed(const Duration(seconds: 62));
    await db.delete(db.rcPayerDetails).go();
    await run('Zahler-Aktualisierung mit allen Details', payers: true);
    await Future<void>.delayed(const Duration(seconds: 62));
    await run('Vervollständigung ohne neue Zahler', payers: false);
  }, skip: skip, timeout: const Timeout(Duration(minutes: 6)));
}
