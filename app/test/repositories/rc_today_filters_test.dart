// Heute-Wert, Rückfall, Heute-Delta (4.3/4.4) und gefilterter Cache/Options (4.5).
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/delta.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_filters.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/domain/rc_today.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../fixtures/rc_charts.dart';
import '../fixtures/rc_options.dart';
import '../helpers/fake_http.dart';

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeClock clock;
  final today = DateTime.utc(2026, 12, 9);

  RealRevenueCatRepository repo() => RealRevenueCatRepository(
    db: db,
    project: 'proj',
    currency: 'EUR',
    clock: clock,
    client: () async => RevenueCatClient(
      apiKey: 'sk_test',
      projectId: 'proj',
      dio: fakeDio(http),
      clock: FakeClock(),
      chartLimiter: RateLimiter(clock: FakeClock()),
    ),
  );

  var txSeq = 0;
  Future<void> tx(
    DateTime at, {
    double? amountReport,
    String reportCurrency = 'EUR',
    String status = 'paid',
    String? currency,
  }) => db
      .into(db.rcTransactions)
      .insert(
        RcTransactionsCompanion.insert(
          project: 'proj',
          store: 'app_store',
          transactionId: 't${txSeq++}',
          publicId: 'h$txSeq',
          customerRef: 'c',
          purchasedAt: at.toUtc().toIso8601String(),
          date: isoDate(dateOnly(at)),
          type: 'renewal',
          amountReport: Value(amountReport),
          reportCurrency: Value(reportCurrency),
          currency: Value(currency ?? reportCurrency),
          status: status,
          updatedAt: at.toUtc().toIso8601String(),
        ),
      );

  Future<void> coverage({required bool complete, required DateTime? payersAt}) async {
    await db
        .into(db.rcSyncState)
        .insertOnConflictUpdate(
          RcSyncStateCompanion.insert(project: 'proj', mode: 'full', coverageComplete: Value(complete)),
        );
    await db
        .into(db.rcSyncState)
        .insertOnConflictUpdate(
          RcSyncStateCompanion.insert(project: 'proj', mode: 'quick', lastOk: Value(payersAt?.millisecondsSinceEpoch)),
        );
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    clock = FakeClock(DateTime.utc(2026, 12, 9, 14, 30));
    txSeq = 0;
  });
  tearDown(() => db.close());

  group('4.3 Heute-Wert', () {
    test('Echtzeit-Punkt landet in rc_today, nie in den Kurven-Tabellen', () async {
      http.path('/charts/revenue', FakeReply(200, revenueTodayFixture(today, 42.5)));
      final r = repo();
      expect(await r.cachedToday(), isNull);
      await r.fetchToday();
      final q = http.requests.single.uri.queryParameters;
      expect(q['start_date'], '2026-12-09');
      expect(q['end_date'], '2026-12-09');
      expect(q['realtime'], 'true');
      final t = (await r.cachedToday())!;
      expect(t.value, 42.5);
      expect(t.source, RcTodaySource.api);
      expect(t.date, today);
      expect(await db.select(db.rcChartPoints).get(), isEmpty);
      expect(await db.select(db.rcChartFetches).get(), isEmpty);
    });

    test('Abgleich: Transaktionen von heute laut API und im Index (jeder Status)', () async {
      final cohort = today.millisecondsSinceEpoch ~/ 1000;
      http.path(
        '/charts/revenue',
        FakeReply(
          200,
          chartFixture(
            ['Revenue', 'Transactions'],
            [
              {'cohort': cohort, 'measure': 0, 'value': 30.0, 'incomplete': true},
              {'cohort': cohort, 'measure': 1, 'value': 3, 'incomplete': true},
            ],
          ),
        ),
      );
      await tx(DateTime.utc(2026, 12, 9, 8), amountReport: 4.99);
      await tx(DateTime.utc(2026, 12, 9, 12), amountReport: 9.99, status: 'refunded');
      await tx(DateTime.utc(2026, 12, 8, 23, 59), amountReport: 100); // gestern
      final c = (await repo().fetchToday()).single;
      expect(c.day, today);
      expect(c.api, 3);
      expect(c.index, 2);
    });

    test('Abgleich: Chart ohne Transaktionszahl → unbekannt', () async {
      final cohort = today.millisecondsSinceEpoch ~/ 1000;
      http.path(
        '/charts/revenue',
        FakeReply(
          200,
          chartFixture(
            ['Revenue'],
            [
              {'cohort': cohort, 'measure': 0, 'value': 42.5, 'incomplete': true},
            ],
          ),
        ),
      );
      final c = (await repo().fetchToday()).single;
      expect(c.api, isNull);
      expect(c.index, 0);
    });

    test('Kurvenabruf über heute: unvollständiger Punkt wird nie gespeichert', () async {
      http.path('/charts/revenue', FakeReply(200, revenueTodayFixture(today, 42.5)));
      await repo().fetchSeries(RcMetric.gross, DateRange(today, today), Resolution.day);
      expect(await db.select(db.rcChartPoints).get(), isEmpty);
      expect((await db.select(db.rcChartFetches).get()).single.excluded, 1);
    });

    test('Rückfall: API ohne Punkt → bezahlte Käufe des UTC-Tages, fremde Währungen gezählt', () async {
      http.path('/charts/revenue', FakeReply(200, chartFixture(['Revenue'], const [])));
      await tx(DateTime.utc(2026, 12, 9, 8), amountReport: 4.99);
      await tx(DateTime.utc(2026, 12, 9, 9), amountReport: 39.99);
      await tx(DateTime.utc(2026, 12, 9, 10), amountReport: 5.49, reportCurrency: 'USD');
      await tx(DateTime.utc(2026, 12, 9, 11), currency: 'JPY'); // ohne Betrag in Berichtswährung
      await tx(DateTime.utc(2026, 12, 9, 12), amountReport: 9.99, status: 'refunded');
      await tx(DateTime.utc(2026, 12, 8, 23, 59), amountReport: 100); // gestern
      final r = repo();
      await r.fetchToday();
      final t = (await r.cachedToday())!;
      expect(t.source, RcTodaySource.transactionIndex);
      expect(t.value, closeTo(44.98, 1e-9));
      expect(t.otherCurrencyPurchases, 2);
    });

    test('anderer Tag im Speicher gilt nicht als heute', () async {
      http.path('/charts/revenue', FakeReply(200, revenueTodayFixture(today, 42.5)));
      final r = repo();
      await r.fetchToday();
      clock.advance(const Duration(hours: 10)); // 10.12. 00:30 UTC
      expect(await r.cachedToday(), isNull);
    });
  });

  group('4.4 Heute-Delta', () {
    Future<RcTodaySnapshot> todayWith({required bool complete, required Duration payersAge}) async {
      http.path('/charts/revenue', FakeReply(200, revenueTodayFixture(today, 50)));
      await coverage(complete: complete, payersAt: clock.now().subtract(payersAge));
      final r = repo();
      await r.fetchToday();
      return (await r.cachedToday())!;
    }

    test('bis zur gleichen UTC-Uhrzeit, nur bezahlte mit Betrag in Berichtswährung', () async {
      await tx(DateTime.utc(2026, 12, 9, 9), amountReport: 30);
      await tx(DateTime.utc(2026, 12, 9, 15), amountReport: 999); // nach jetzt (14:30)
      await tx(DateTime.utc(2026, 12, 2, 10), amountReport: 20);
      await tx(DateTime.utc(2026, 12, 2, 14, 31), amountReport: 500); // Vorwoche nach gleicher Uhrzeit
      await tx(DateTime.utc(2026, 12, 2, 11), amountReport: 7, status: 'refunded');
      await tx(DateTime.utc(2026, 12, 2, 12), currency: 'USD');
      final t = await todayWith(complete: true, payersAge: const Duration(minutes: 5));
      expect(t.delta, computeDelta(30, 20));
      expect(t.delta!.direction, DeltaDirection.up);
      expect(t.delta!.percent, closeTo(50, 1e-9));
    });

    test('Index nicht vollständig geprüft → kein Delta', () async {
      await tx(DateTime.utc(2026, 12, 9, 9), amountReport: 30);
      final t = await todayWith(complete: false, payersAge: const Duration(minutes: 1));
      expect(t.delta, isNull);
    });

    test('Zahler älter als 15 Minuten → kein Delta', () async {
      final t = await todayWith(complete: true, payersAge: const Duration(minutes: 16));
      expect(t.delta, isNull);
    });

    test('Nenner 0 → Delta ohne Prozent („–“)', () async {
      await tx(DateTime.utc(2026, 12, 9, 9), amountReport: 30);
      final t = await todayWith(complete: true, payersAge: const Duration(minutes: 15));
      expect(t.delta!.noBase, isTrue);
    });

    test('reine Funktion: ohne Zahler-Stand kein Delta', () {
      expect(
        todayDelta(
          current: const PaidSum(sum: 1, otherCurrency: 0),
          previous: const PaidSum(sum: 1, otherCurrency: 0),
          indexComplete: true,
          lastPayers: null,
          now: DateTime.utc(2026),
        ),
        isNull,
      );
    });
  });

  group('4.5 Filter-Cache und Options', () {
    final range = DateRange(DateTime.utc(2026, 7, 1), DateTime.utc(2026, 7, 31));

    test('gefilterte und ungefilterte Reihen werden getrennt gecacht', () async {
      http.path('/charts/revenue/options', FakeReply(200, revenueOptionsFixture));
      http.handler = (o) {
        if (!o.uri.path.endsWith('/charts/revenue')) return null;
        final filtered = o.uri.queryParameters.containsKey('filters');
        return FakeReply(
          200,
          chartFixture(
            ['Revenue'],
            [
              {'cohort': ts(2026, 7, 1), 'measure': 0, 'value': filtered ? 30.0 : 100.0},
            ],
          ),
        );
      };
      final r = repo();
      const store = RcFilterSelection({RcFilterDimension.store: 'app_store'});
      expect((await r.filterOptions(RcMetric.gross)).supports(RcFilterDimension.store), isTrue);
      await r.fetchSeries(RcMetric.gross, range, Resolution.day);
      expect(await r.cachedSeries(RcMetric.gross, range, Resolution.day, filter: store), isNull);
      await r.fetchSeries(RcMetric.gross, range, Resolution.day, filter: store);
      final sent = jsonDecode(http.requests.last.uri.queryParameters['filters']!) as List;
      expect((sent.single as Map)['name'], 'store');
      expect((await r.cachedSeries(RcMetric.gross, range, Resolution.day))!.points.single.value, 100);
      expect((await r.cachedSeries(RcMetric.gross, range, Resolution.day, filter: store))!.points.single.value, 30);
      // Netto teilt sich die Brutto-Chart samt Filter.
      expect((await r.cachedSeries(RcMetric.net, range, Resolution.day, filter: store))!.points.single.value, 30);
    });

    test('Options je Projekt/Kennzahl 24 Stunden gecacht', () async {
      http.path('/charts/mrr/options', FakeReply(200, mrrOptionsFixture));
      final r = repo();
      await r.filterOptions(RcMetric.mrr);
      clock.advance(const Duration(hours: 23));
      final o = await r.filterOptions(RcMetric.mrr);
      expect(o.dimensions[RcFilterDimension.country]!.filterId, 'first_country');
      expect(http.requests.where((q) => q.uri.path.endsWith('/options')), hasLength(1));
      clock.advance(const Duration(hours: 2));
      await r.filterOptions(RcMetric.mrr);
      expect(http.requests.where((q) => q.uri.path.endsWith('/options')), hasLength(2));
    });

    test('Options-Fehler: letzter Stand bleibt; ohne Stand keine Filter', () async {
      http.path('/charts/mrr/options', const FakeReply(500, {}));
      final r = repo();
      expect((await r.filterOptions(RcMetric.mrr)).dimensions, isEmpty);
    });

    test('nicht unterstützter Filter wird ignoriert: ungefilterter Abruf und Cache', () async {
      http.path('/charts/customers_new/options', FakeReply(200, customersNewOptionsFixture));
      http.path('/charts/customers_new', FakeReply(200, newCustomersFixture));
      final r = repo();
      await r.filterOptions(RcMetric.newCustomers);
      const store = RcFilterSelection({RcFilterDimension.store: 'app_store'});
      await r.fetchSeries(RcMetric.newCustomers, range, Resolution.day, filter: store);
      expect(http.requests.last.uri.queryParameters.containsKey('filters'), isFalse);
      expect(await r.cachedSeries(RcMetric.newCustomers, range, Resolution.day), isNotNull);
    });
  });
}
