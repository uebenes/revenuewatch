import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/admob/admob_client.dart';
import 'package:revenuewatch/sources/admob/admob_sync.dart';

import '../fixtures/admob_reports.dart';
import '../helpers/fake_http.dart';

/// Simuliertes AdMob-Konto: Tageswerte ab [firstDay], je Tag eine Android-Zeile.
class FakeAccount {
  FakeAccount(this.firstDay);
  final DateTime firstDay;
  final Map<DateTime, int> override = {};
  bool fail = false;
  int status = 200;
  bool empty = false;

  /// Antwortwährung; null = wie angefordert.
  String? currency;

  FakeReply? handle(RequestOptions o) {
    if (!o.uri.path.contains('networkReport')) return null;
    if (status != 200) return FakeReply(status, const {});
    final spec = (o.data as Map)['reportSpec'] as Map;
    final range = spec['dateRange'] as Map;
    DateTime p(Object? m) {
      final d = m! as Map;
      return DateTime.utc(d['year']! as int, d['month']! as int, d['day']! as int);
    }

    final rows = <Map<String, Object?>>[];
    if (!empty) {
      for (final d in daysIn(DateRange(p(range['startDate']), p(range['endDate'])))) {
        if (d.isBefore(firstDay)) continue;
        rows.add(reportRow(isoDate(d).replaceAll('-', ''), androidApp, 'Android', micros: override[d] ?? 1000000));
      }
    }
    final requested = (spec['localizationSettings'] as Map)['currencyCode'] as String;
    return FakeReply(200, reportJson(rows, currency: currency ?? requested));
  }
}

FakeReply appsReply(List<(String, String, String)> apps) => FakeReply(200, {
  'apps': [
    for (final (id, platform, name) in apps)
      {
        'name': 'accounts/pub-1/apps/x',
        'appId': id,
        'platform': platform,
        'manualAppInfo': {'displayName': '$name (manuell)'},
        'linkedAppInfo': {'appStoreId': 'com.example', 'displayName': name},
        'appApprovalState': 'APPROVED',
      },
  ],
});

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeClock clock;
  late FakeAccount account;
  late AdMobSync sync;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    clock = FakeClock(DateTime.utc(2026, 8, 15, 12));
    account = FakeAccount(DateTime.utc(2025, 12, 10));
    http.handler = account.handle;
    http.path('/apps', appsReply([(androidApp, 'ANDROID', 'Puzzle Pro')]));
    sync = AdMobSync(
      db: db,
      client: AdMobClient(token: () async => 't', dio: fakeDio(http), clock: clock),
      publisherId: 'pub-1',
      currency: 'EUR',
      clock: clock,
    );
    await db
        .into(db.admobSyncState)
        .insert(AdmobSyncStateCompanion.insert(publisher: 'pub-1', timezone: const Value('UTC')));
  });
  tearDown(() => db.close());

  Future<List<AdmobDailyData>> rows() => db.select(db.admobDaily).get();

  test('Wiederholter Abruf erzeugt keine Dubletten, Korrektur wird übernommen', () async {
    await sync.refreshRecent();
    expect(await rows(), hasLength(8));
    account.override[DateTime.utc(2026, 8, 12)] = 4200000;
    await sync.refreshRecent();
    final all = await rows();
    expect(all, hasLength(8));
    expect(all.firstWhere((r) => r.date == '2026-08-12').earningsMicros, 4200000);
  });

  test('Vorläufig: heute und Korrekturfrist; ältere Tage endgültig', () async {
    await sync.refreshRecent();
    await sync.backfillStep();
    final all = await rows();
    expect(all.firstWhere((r) => r.date == '2026-08-15').provisional, isTrue);
    expect(all.firstWhere((r) => r.date == '2026-08-09').provisional, isTrue);
    expect(all.firstWhere((r) => r.date == '2026-08-08').provisional, isFalse);
    expect((await sync.state())!.lastCompleteDay, '2026-08-14');
  });

  test('Leerer Bericht löscht nichts', () async {
    await sync.refreshRecent();
    account.empty = true;
    await sync.refreshRecent();
    expect(await rows(), hasLength(8));
  });

  test('429 behält Daten, speichert Fehlerklasse, kein Teilstand', () async {
    await sync.refreshRecent();
    account.status = 429;
    await expectLater(sync.refreshRecent(), throwsA(isA<SourceException>()));
    expect(await rows(), hasLength(8));
    final s = (await sync.state())!;
    expect(s.lastError, 'rateLimit');
    expect(s.lastOk, isNotNull);
    expect(s.lastErrorAt! >= s.lastOk!, isTrue);
  });

  test('Backfill: Unterbrechung und Fortsetzen am Cursor, junges Konto', () async {
    await sync.refreshRecent();
    // Zwei Monatsblöcke, dann „App geschlossen“.
    expect(await sync.backfillStep(), isTrue);
    expect((await sync.state())!.backfillCursor, '2026-08-01');
    expect(await sync.backfillStep(), isTrue);
    expect((await sync.state())!.backfillCursor, '2026-07-01');

    // Neuer Sync-Lauf (neue Instanz) setzt fort.
    final resumed = AdMobSync(
      db: db,
      client: AdMobClient(token: () async => 't', dio: fakeDio(http), clock: clock),
      publisherId: 'pub-1',
      currency: 'EUR',
      clock: clock,
    );
    final before = http.requests.length;
    var steps = 0;
    while (await resumed.backfillStep()) {
      steps++;
    }
    final firstAfterResume = http.requests[before].data as Map;
    final end = ((firstAfterResume['reportSpec'] as Map)['dateRange'] as Map)['endDate'] as Map;
    expect(end, {'year': 2026, 'month': 6, 'day': 30});
    expect(steps, greaterThan(0));

    final s = (await sync.state())!;
    expect(s.backfillDone, isTrue);
    expect(s.oldestData, '2025-12-10');
    // Vor dem ersten Datentag: nicht abgedeckt = „keine Daten verfügbar“.
    final coverage = await db.select(db.admobCoverage).get();
    expect(coverage.any((c) => c.date == '2025-12-09'), isFalse);
    expect(coverage.any((c) => c.date == '2025-12-10'), isTrue);
    // Kein Abruf vor dem 1. Januar des vorletzten Jahres.
    for (final r in http.requests.where((r) => r.uri.path.contains('networkReport'))) {
      final start = ((((r.data as Map)['reportSpec'] as Map)['dateRange'] as Map)['startDate'] as Map);
      expect(DateTime.utc(start['year']! as int, start['month']! as int).isBefore(DateTime.utc(2024)), isFalse);
    }
  });

  List<RequestOptions> reports() => http.requests.where((r) => r.uri.path.contains('networkReport')).toList();
  DateRange rangeOf(RequestOptions o) {
    final r = ((o.data as Map)['reportSpec'] as Map)['dateRange'] as Map;
    DateTime d(Object? m) => DateTime.utc((m! as Map)['year'] as int, (m as Map)['month'] as int, m['day'] as int);
    return DateRange(d(r['startDate']), d(r['endDate']));
  }

  RealAdMobRepository repository() =>
      RealAdMobRepository(db: db, publisherId: 'pub-1', sync: () async => sync, clock: clock);
  Future<Set<String>> covered() async => {for (final c in await db.select(db.admobCoverage).get()) c.date};
  Future<int?> earnings(String date) async => (await rows()).where((r) => r.date == date).firstOrNull?.earningsMicros;

  group('Historie bis zum 1. Januar des vorletzten Jahres', () {
    /// Zustand einer früheren App-Version: Historie an [cursor] beendet, Tage
    /// ab dem ersten Datentag des Kontos gespeichert.
    Future<void> finishedAt(DateTime cursor, {DateTime? firstDay}) async {
      account = FakeAccount(firstDay ?? DateTime.utc(2023));
      http.handler = account.handle;
      await sync.refreshRecent();
      final oldest = firstDay == null || firstDay.isBefore(cursor) ? cursor : firstDay;
      for (final d in daysIn(DateRange(oldest, DateTime.utc(2026, 8, 7)))) {
        await db
            .into(db.admobDaily)
            .insert(
              AdmobDailyCompanion.insert(
                publisher: 'pub-1',
                appId: androidApp,
                platform: 'ANDROID',
                date: isoDate(d),
                earningsMicros: const Value(7000000),
                currency: 'EUR',
                fetchedAt: 0,
              ),
            );
        await db.into(db.admobCoverage).insert(AdmobCoverageCompanion.insert(publisher: 'pub-1', date: isoDate(d)));
      }
      await db
          .update(db.admobSyncState)
          .write(
            AdmobSyncStateCompanion(
              backfillCursor: Value(isoDate(cursor)),
              backfillDone: const Value(true),
              oldestData: Value(isoDate(oldest)),
            ),
          );
    }

    test('Ältester Tag: 24 Monate im Januar, 35 im Dezember', () {
      expect(oldestReportDay(DateTime.utc(2027, 1, 1)), DateTime.utc(2025));
      expect(oldestReportDay(DateTime.utc(2027, 12, 31)), DateTime.utc(2025));
      expect(oldestReportDay(DateTime.utc(2026, 8, 15)), DateTime.utc(2024));
    });

    test('Konto mit langer Historie: ältester Abruf beginnt am 1. Januar 2024', () async {
      account = FakeAccount(DateTime.utc(2022));
      http.handler = account.handle;
      await sync.refreshRecent();
      while (await sync.backfillStep()) {}
      expect(reports().map((r) => rangeOf(r).start).reduce((a, b) => a.isBefore(b) ? a : b), DateTime.utc(2024));
      final s = (await sync.state())!;
      expect((s.backfillDone, s.oldestData), (true, '2024-01-01'));
      final snap = await repository().snapshot();
      expect((snap.backfillDone, snap.hasGaps), (true, false));
      // Unvollständig hieße: „Letztes Jahr“ ohne Delta.
      expect(snap.days.keys.where((d) => d.year == 2024), hasLength(366));
    });

    test('Nach alter Grenze beendet: bis zur neuen Grenze fortgesetzt, danach fertig', () async {
      await finishedAt(DateTime.utc(2024, 8));
      expect((await repository().snapshot()).backfillDone, isFalse);
      final before = reports().length;
      expect(await sync.backfillStep(), isTrue);
      // Unterbrochen: Der Zustand trägt die laufende Historie weiter.
      expect((await repository().snapshot()).backfillDone, isFalse);
      while (await sync.backfillStep()) {}
      final ranges = [for (final r in reports().skip(before)) rangeOf(r)];
      expect(ranges, hasLength(7)); // Juli bis Januar 2024
      expect(ranges.first, DateRange(DateTime.utc(2024, 7, 1), DateTime.utc(2024, 7, 31)));
      expect(ranges.last, DateRange(DateTime.utc(2024, 1, 1), DateTime.utc(2024, 1, 31)));
      final snap = await repository().snapshot();
      expect((snap.backfillDone, snap.hasGaps, snap.oldestData), (true, false, DateTime.utc(2024)));
      // Vorhandene Tage bleiben unverändert erhalten.
      expect(await earnings('2024-08-01'), 7000000);
      expect(await earnings('2026-08-07'), 7000000);
      expect(await sync.backfillStep(), isFalse);
      expect(reports(), hasLength(before + 7));
    });

    test('Erster Datentag deutlich nach der alten Grenze: ältere Daten werden trotzdem vollständig geladen', () async {
      // Zehn leere Monate vor dem ersten gespeicherten Tag, davor wieder Daten.
      await finishedAt(DateTime.utc(2024, 8), firstDay: DateTime.utc(2025, 6));
      account = FakeAccount(DateTime.utc(2023));
      http.handler = account.handle;
      while (await sync.backfillStep()) {}
      final snap = await repository().snapshot();
      expect((snap.backfillDone, snap.hasGaps, snap.oldestData), (true, false, DateTime.utc(2024)));
      expect(await earnings('2025-06-01'), 7000000);
    });

    test('Wegen zwölf leerer Monate beendet: keine Anfrage', () async {
      await finishedAt(DateTime.utc(2024, 8), firstDay: DateTime.utc(2025, 8, 20));
      final before = reports().length;
      expect((await repository().snapshot()).backfillDone, isTrue);
      expect(await sync.backfillStep(), isFalse);
      expect(reports(), hasLength(before));
    });

    test('Ohne jede Daten beendet: keine Anfrage', () async {
      account.empty = true;
      await sync.refreshRecent();
      while (await sync.backfillStep()) {}
      final s = (await sync.state())!;
      expect((s.backfillDone, s.oldestData), (true, null));
      expect(parseIsoDate(s.backfillCursor!).isAfter(oldestReportDay(DateTime.utc(2026, 8, 15))), isTrue);
      final before = reports().length;
      expect((await repository().snapshot()).backfillDone, isTrue);
      expect(await sync.backfillStep(), isFalse);
      expect(reports(), hasLength(before));
    });

    test('Grenze erreicht, auch nach dem Jahreswechsel: keine Anfrage', () {
      bool complete(DateTime cursor, DateTime today, {bool done = true}) =>
          historyComplete(done: done, cursor: cursor, oldestData: cursor, today: today);
      expect(complete(DateTime.utc(2024), DateTime.utc(2026, 12, 31)), isTrue);
      expect(complete(DateTime.utc(2024), DateTime.utc(2027)), isTrue);
      expect(complete(DateTime.utc(2024, 2), DateTime.utc(2026, 12, 31)), isFalse);
      expect(complete(DateTime.utc(2024), DateTime.utc(2026, 12, 31), done: false), isFalse);
    });

    test('Lückenschluss reicht bis zur neuen Grenze, nicht weiter', () {
      final today = DateTime.utc(2026, 8, 15);
      final covered = daysIn(DateRange(DateTime.utc(2023, 10), today)).toSet()
        ..remove(DateTime.utc(2023, 12, 20))
        ..remove(DateTime.utc(2024, 1, 20));
      expect(coverageGaps(covered, today), [DateTime.utc(2024, 1, 20)]);
      expect(nextGapRange(covered, today), DateRange(DateTime.utc(2024, 1, 13), DateTime.utc(2024, 1, 20)));
    });
  });

  test('Apps aus dem Bericht; neue App nach Erstauswahl nicht automatisch ausgewählt', () async {
    await sync.refreshRecent();
    expect((await db.select(db.admobApps).get()).single.selected, isTrue);
    http.handler = (o) => o.uri.path.contains('networkReport')
        ? FakeReply(200, reportJson([reportRow('20260815', iosApp, 'iOS', name: 'New iOS')]))
        : null;
    await sync.refreshRecent();
    final ios = (await db.select(db.admobApps).get()).firstWhere((a) => a.appId == iosApp);
    expect(ios.selected, isFalse);
    expect(ios.acknowledged, isFalse);
    expect(ios.platform, 'IOS');
  });

  test('Heute in Konto-Zeitzone', () {
    // 2026-08-15 03:00 UTC ist in Los Angeles noch der 14.08.
    expect(todayInZone('America/Los_Angeles', DateTime.utc(2026, 8, 15, 3)), DateTime.utc(2026, 8, 14));
    expect(todayInZone('Europe/Berlin', DateTime.utc(2026, 8, 14, 23)), DateTime.utc(2026, 8, 15));
    expect(todayInZone('Invalid/Zone', DateTime.utc(2026, 8, 14, 23)), DateTime.utc(2026, 8, 14));
  });

  group('Heute und Vergleichstag', () {
    test('AdMob gerade verbunden: Vergleichstag liegt nach dem ersten Abruf vor, ist aber nicht vorläufig', () async {
      await sync.refreshRecent();
      final s = await repository().snapshot();
      expect(s.days[DateTime.utc(2026, 8, 8)]!.earnings, 1);
      expect(s.provisional, isNot(contains(DateTime.utc(2026, 8, 8))));
      expect(s.provisional, hasLength(7));
      expect(rangeOf(reports().single), DateRange(DateTime.utc(2026, 8, 8), DateTime.utc(2026, 8, 15)));
    });

    test('App-Liste und Bericht werden parallel abgerufen, Apps zuerst gespeichert', () async {
      final gates = {'/apps': Completer<void>(), 'networkReport': Completer<void>()};
      http.hold = (o) => gates.entries.firstWhere((e) => o.uri.path.contains(e.key)).value.future;
      final run = sync.refreshRecent();
      await pumpEventQueue();
      expect(http.requests, hasLength(2));
      gates['networkReport']!.complete();
      await pumpEventQueue();
      expect(await rows(), isEmpty, reason: 'Bericht wartet auf die Apps');
      gates['/apps']!.complete();
      await run;
      expect(await rows(), hasLength(8));
    });

    test('Zwei gleichzeitige Aufrufe teilen einen Abruf, danach folgt ein neuer', () async {
      final repo = repository();
      await Future.wait([repo.refresh(), repo.refresh()]);
      expect(reports(), hasLength(1));
      await repo.refresh();
      expect(reports(), hasLength(2));
    });

    test('Ein gescheiterter Abruf blockiert den nächsten nicht', () async {
      final repo = repository();
      account.status = 429;
      await expectLater(repo.refresh(), throwsA(isA<SourceException>()));
      account.status = 200;
      await repo.refresh();
      expect(await rows(), hasLength(8));
    });

    test('recentAt bleibt nach einem Backfill-Schritt der Stand der letzten Tage', () async {
      final at = clock.now();
      await sync.refreshRecent();
      clock.advance(const Duration(minutes: 20));
      await sync.backfillStep();
      final s = await repository().snapshot();
      expect(s.recentAt!.isAtSameMomentAs(at), isTrue);
      expect(s.lastOk!.isAfter(at), isTrue);
    });

    test('recentAt ohne Zeilen: ersatzweise lastOk', () async {
      account.empty = true;
      await sync.refreshRecent();
      final s = await repository().snapshot();
      expect(s.recentAt, isNotNull);
      expect(s.recentAt, s.lastOk);
    });
  });

  group('Wechsel der Berichtswährung', () {
    AdMobSync syncIn(String currency) => AdMobSync(
      db: db,
      client: AdMobClient(token: () async => 't', dio: fakeDio(http), clock: clock),
      publisherId: 'pub-1',
      currency: currency,
      clock: clock,
    );
    RealAdMobRepository repo(String currency) => RealAdMobRepository(
      db: db,
      publisherId: 'pub-1',
      sync: () async => syncIn(currency),
      currency: currency,
      clock: clock,
    );
    Future<void> loadAll(AdMobSync s) async {
      await s.refreshRecent();
      while (await s.backfillStep()) {}
    }

    Future<Set<String>> currencies() async => {for (final r in await rows()) r.currency};

    test('EUR → USD: Tage und Historie werden neu geladen, kein EUR-Betrag bleibt', () async {
      await loadAll(sync);
      final before = await rows();
      expect((await repo('EUR').snapshot()).currencyOutdated, isFalse);
      // Gewechselt, noch nicht abgerufen: alter Stand in alter Währung.
      var s = await repo('USD').snapshot();
      expect((s.currencyOutdated, s.currency, s.days.length), (true, 'EUR', before.length));

      for (final d in daysIn(DateRange(DateTime.utc(2025, 12, 10), DateTime.utc(2026, 8, 15)))) {
        account.override[d] = 2000000;
      }
      await repo('USD').refresh();
      s = await repo('USD').snapshot();
      expect((s.currencyOutdated, s.currency, s.backfillDone), (false, 'USD', false));
      expect(s.days, hasLength(8)); // ältere Tage fehlen, statt EUR als USD zu zeigen
      while (await repo('USD').backfillStep()) {}
      s = await repo('USD').snapshot();
      expect(await currencies(), {'USD'});
      expect(s.days, hasLength(before.length));
      expect(s.days.values.every((d) => d.earningsMicros == 2000000), isTrue);
      expect((s.backfillDone, s.hasGaps, s.oldestData), (true, false, DateTime.utc(2025, 12, 10)));
    });

    test('Erster Abruf scheitert: alter Stand bleibt und gilt weiter als veraltet', () async {
      await loadAll(sync);
      final n = (await rows()).length;
      account.status = 500;
      await expectLater(repo('USD').refresh(), throwsA(isA<SourceException>()));
      final s = await repo('USD').snapshot();
      expect((s.currency, s.days.length, s.currencyOutdated, s.backfillDone), ('EUR', n, true, true));
    });

    test('Vermischter Altbestand: nicht addiert, nächster Abruf repariert', () async {
      await loadAll(sync);
      // Frühere Version: letzte Tage und Zustand in USD, Historie noch in EUR.
      await (db.update(db.admobDaily)..where((t) => t.date.isBiggerOrEqualValue('2026-08-08'))).write(
        const AdmobDailyCompanion(currency: Value('USD')),
      );
      await db.update(db.admobSyncState).write(const AdmobSyncStateCompanion(currency: Value('USD')));
      await db.deleteSetting(admobRequestedCurrencyKey('pub-1'));
      var s = await repo('USD').snapshot();
      expect(s.days.keys.toSet(), daysIn(DateRange(DateTime.utc(2026, 8, 8), DateTime.utc(2026, 8, 15))).toSet());
      await loadAll(syncIn('USD'));
      s = await repo('USD').snapshot();
      expect(await currencies(), {'USD'});
      expect((s.backfillDone, s.hasGaps), (true, false));
      expect(s.days.containsKey(DateTime.utc(2025, 12, 10)), isTrue);
    });

    test('Wechsel während des Nachladens: auch ein später EUR-Schritt endet vollständig in USD', () async {
      await sync.refreshRecent();
      await sync.backfillStep();
      await syncIn('USD').refreshRecent();
      await sync.backfillStep(); // lief beim Wechsel noch in EUR
      expect(await currencies(), {'EUR'});
      expect((await repo('USD').snapshot()).currencyOutdated, isTrue);
      await loadAll(syncIn('USD'));
      final s = await repo('USD').snapshot();
      expect(await currencies(), {'USD'});
      expect((s.backfillDone, s.hasGaps, s.currencyOutdated), (true, false, false));
      expect(s.oldestData, DateTime.utc(2025, 12, 10));
    });

    test('AdMob antwortet dauerhaft anders als angefordert: nicht ständig veraltet, nichts verworfen', () async {
      account.currency = 'USD';
      await loadAll(sync);
      final n = (await rows()).length;
      await sync.refreshRecent();
      final s = await repo('EUR').snapshot();
      expect((s.currency, s.currencyOutdated, s.days.length, s.backfillDone), ('USD', false, n, true));
    });
  });

  group('Lücken nach längerer Pause', () {
    Future<void> finishHistory() async {
      while (await sync.backfillStep()) {}
    }

    Future<int> closeGaps() async {
      final before = reports().length;
      while (await sync.backfillStep()) {}
      return reports().length - before;
    }

    /// Historie fertig, letzter Abruf am 15.8. um 10:00, dann [days] Tage Pause.
    Future<void> pause(int days, {bool history = true}) async {
      clock = FakeClock(DateTime.utc(2026, 8, 15, 10));
      sync = AdMobSync(
        db: db,
        client: AdMobClient(token: () async => 't', dio: fakeDio(http), clock: clock),
        publisherId: 'pub-1',
        currency: 'EUR',
        clock: clock,
      );
      account.override[DateTime.utc(2026, 8, 15)] = 400000; // Teilwert bis 10:00
      await sync.refreshRecent();
      if (history) await finishHistory();
      account.override.remove(DateTime.utc(2026, 8, 15));
      clock.advance(Duration(days: days));
    }

    test('App zwei Wochen nicht geöffnet: fehlende Tage werden nachgeladen', () async {
      await pause(14);
      await sync.refreshRecent();
      expect((await repository().snapshot()).hasGaps, isTrue);
      expect(await covered(), isNot(contains('2026-08-18')));
      expect(await closeGaps(), 1);
      // 29.8. − 7 = 22.8.: Lücke 16.–21.8., dazu die sieben Tage davor.
      expect(rangeOf(reports().last), DateRange(DateTime.utc(2026, 8, 9), DateTime.utc(2026, 8, 21)));
      final s = await repository().snapshot();
      expect(s.hasGaps, isFalse);
      for (final d in daysIn(DateRange(DateTime.utc(2026, 8, 1), DateTime.utc(2026, 8, 29)))) {
        expect(s.days[d]?.earnings, 1, reason: isoDate(d));
      }
    });

    test('Letzter Tag vor der Pause: Teilwert wird durch den ganzen Tag ersetzt', () async {
      await pause(14);
      expect(await earnings('2026-08-15'), 400000);
      await sync.refreshRecent();
      await closeGaps();
      expect(await earnings('2026-08-15'), 1000000);
    });

    test('Bereits vorhandene Lücke trotz abgeschlossener Historie', () async {
      await pause(0);
      await (db.delete(db.admobCoverage)..where((t) => t.date.isBetweenValues('2026-05-10', '2026-05-12'))).go();
      expect((await sync.state())!.backfillDone, isTrue);
      await sync.refreshRecent();
      expect(await closeGaps(), 1);
      expect(rangeOf(reports().last), DateRange(DateTime.utc(2026, 5, 3), DateTime.utc(2026, 5, 12)));
      expect((await repository().snapshot()).hasGaps, isFalse);
    });

    test('Mehrere Monate: neueste zuerst in Monatsblöcken; unterbrochen geht es weiter', () async {
      await pause(80); // 3.11.2026
      await sync.refreshRecent();
      final before = reports().length;
      expect(await sync.backfillStep(), isTrue);
      // Unterbrochen: neue Instanz, nächster Tag.
      sync = AdMobSync(
        db: db,
        client: AdMobClient(token: () async => 't', dio: fakeDio(http), clock: clock),
        publisherId: 'pub-1',
        currency: 'EUR',
        clock: clock,
      );
      await sync.refreshRecent();
      while (await sync.backfillStep()) {}
      final ranges = [for (final r in reports().skip(before)) rangeOf(r)];
      expect(ranges, [
        DateRange(DateTime.utc(2026, 10, 1), DateTime.utc(2026, 10, 26)),
        DateRange(DateTime.utc(2026, 10, 27), DateTime.utc(2026, 11, 3)),
        DateRange(DateTime.utc(2026, 9, 1), DateTime.utc(2026, 9, 30)),
        DateRange(DateTime.utc(2026, 8, 9), DateTime.utc(2026, 8, 31)),
      ]);
      expect((await repository().snapshot()).hasGaps, isFalse);
      expect(await earnings('2026-08-15'), 1000000);
    });

    test('Keine Lücke: keine Berichtsanfrage', () async {
      await pause(0);
      await sync.refreshRecent();
      expect((await repository().snapshot()).hasGaps, isFalse);
      expect(await closeGaps(), 0);
    });

    test('Unfertige Historie: erst die Lücke, dann weiter am Cursor', () async {
      await pause(14, history: false);
      await sync.refreshRecent();
      final cursor = (await sync.state())!.backfillCursor;
      expect(cursor, '2026-08-08');
      expect(await sync.backfillStep(), isTrue);
      expect(rangeOf(reports().last).end, DateTime.utc(2026, 8, 21));
      expect((await sync.state())!.backfillCursor, cursor);
      expect(await sync.backfillStep(), isTrue);
      expect(rangeOf(reports().last).end, DateTime.utc(2026, 8, 7));
      while (await sync.backfillStep()) {}
      expect((await sync.state())!.backfillDone, isTrue);
      expect((await repository().snapshot()).hasGaps, isFalse);
    });

    test('Lücke bezieht neue Apps nicht automatisch ein', () async {
      await pause(14);
      await sync.refreshRecent();
      http.handler = (o) => o.uri.path.contains('networkReport')
          ? FakeReply(200, reportJson([reportRow('20260818', iosApp, 'iOS', name: 'Neu')]))
          : null;
      await sync.backfillStep();
      final neu = await (db.select(db.admobApps)..where((t) => t.appId.equals(iosApp))).getSingle();
      expect((neu.selected, neu.acknowledged), (false, false));
    });
  });

  group('App-Liste (accounts.apps.list)', () {
    test('Erstverbindung: alle Apps mit Store-Namen ausgewählt, Scope admob.readonly', () async {
      http.path('/apps', appsReply([(androidApp, 'ANDROID', 'Puzzle Pro'), (iosApp, 'IOS', 'Puzzle iOS')]));
      await sync.refreshRecent();
      final apps = await db.select(db.admobApps).get();
      expect(apps.map((a) => (a.appId, a.name, a.platform, a.selected, a.acknowledged)), {
        (androidApp, 'Puzzle Pro', 'Android', true, true),
        (iosApp, 'Puzzle iOS', 'iOS', true, true),
      });
      expect(adMobScope, 'https://www.googleapis.com/auth/admob.readonly');
      final req = http.requests.firstWhere((r) => r.uri.path.endsWith('/apps'));
      expect(req.uri.path, '/v1/accounts/pub-1/apps');
    });

    test('Später hinzugekommene App: nicht ausgewählt, Hinweis offen', () async {
      await sync.refreshRecent();
      http.path('/apps', appsReply([(androidApp, 'ANDROID', 'Puzzle Pro'), (iosApp, 'IOS', 'Neu')]));
      await sync.refreshRecent();
      final neu = await (db.select(db.admobApps)..where((t) => t.appId.equals(iosApp))).getSingle();
      expect(neu.selected, isFalse);
      expect(neu.acknowledged, isFalse);
      expect(neu.name, 'Neu');
    });

    test('Name aus manualAppInfo, wenn nicht verknüpft; Pagination ohne Endlosschleife', () async {
      final h = FakeAdapter();
      h.sequence('/apps', [
        const FakeReply(200, {
          'apps': [
            {
              'appId': 'ca-app-pub-1~1',
              'platform': 'ANDROID',
              'manualAppInfo': {'displayName': 'Manuell'},
            },
          ],
          'nextPageToken': 'p2',
        }),
        const FakeReply(200, {
          'apps': [
            {'appId': 'ca-app-pub-1~2', 'platform': 'IOS'},
          ],
          'nextPageToken': 'p2',
        }),
      ]);
      final client = AdMobClient(token: () async => 't', dio: fakeDio(h), clock: clock);
      final apps = await client.listApps('pub-1');
      expect(apps.map((a) => (a.appId, a.name, a.platform)), [
        ('ca-app-pub-1~1', 'Manuell', 'Android'),
        ('ca-app-pub-1~2', 'ca-app-pub-1~2', 'iOS'),
      ]);
      expect(() => client.listApps('pub-1/../x'), throwsA(isA<SourceException>()));
    });

    test('403 beim App-Abruf (Scope fehlt) wird als Fehler gespeichert', () async {
      http.path('/apps', const FakeReply(403, {}));
      await expectLater(sync.refreshRecent(), throwsA(isA<SourceException>()));
      expect((await sync.state())!.lastError, isNotNull);
    });
  });
}
