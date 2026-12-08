import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/features/admob/admob_screen.dart';
import 'package:revenuewatch/features/charts/revenue_chart.dart';
import 'package:revenuewatch/repositories/repositories.dart';

import '../fixtures/admob_reports.dart';
import '../helpers/fake_http.dart';
import '../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  final now = DateTime.utc(2026, 8, 15, 12);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
  });
  tearDown(() => db.close());

  /// Zwei Apps (Android ausgewählt, iOS nicht) mit Tageswerten im Juli.
  Future<void> seed(WidgetTester t, {bool backfillDone = true, String? cursor, String? oldest}) => t.runAsync(() async {
    await db
        .into(db.admobApps)
        .insert(AdmobAppsCompanion.insert(publisher: 'pub-1', appId: androidApp, name: 'Alpha', platform: 'Android'));
    await db
        .into(db.admobApps)
        .insert(
          AdmobAppsCompanion.insert(
            publisher: 'pub-1',
            appId: iosApp,
            name: 'Beta',
            platform: 'iOS',
            selected: const Value(false),
          ),
        );
    for (final d in daysIn(DateRange(DateTime.utc(2026, 7, 1), DateTime.utc(2026, 7, 31)))) {
      for (final (app, platform) in [(androidApp, 'ANDROID'), (iosApp, 'IOS')]) {
        await db
            .into(db.admobDaily)
            .insert(
              AdmobDailyCompanion.insert(
                publisher: 'pub-1',
                appId: app,
                platform: platform,
                date: isoDate(d),
                earningsMicros: const Value(2000000),
                currency: 'EUR',
                impressions: const Value(1000),
                requests: const Value(2000),
                matched: const Value(1500),
                clicks: const Value(10),
                fetchedAt: 0,
              ),
            );
      }
      await db.into(db.admobCoverage).insert(AdmobCoverageCompanion.insert(publisher: 'pub-1', date: isoDate(d)));
    }
    await db
        .into(db.admobSyncState)
        .insert(
          AdmobSyncStateCompanion.insert(
            publisher: 'pub-1',
            timezone: const Value('Europe/Berlin'),
            currency: const Value('EUR'),
            lastOk: Value(now.subtract(const Duration(minutes: 5)).millisecondsSinceEpoch),
            backfillDone: Value(backfillDone),
            backfillCursor: Value(cursor),
            oldestData: Value(oldest),
          ),
        );
  });

  Future<ProviderContainer> pump(WidgetTester t, {Resolution resolution = Resolution.day}) async {
    await t.binding.setSurfaceSize(const Size(420, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          networkClientFactoryProvider.overrideWithValue(FakeFactory(http)),
          adMobAuthProvider.overrideWithValue(FakeAuth()),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              area: AppArea.adMob,
              adMob: const AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: 'Europe/Berlin'),
              adMobStatus: SourceStatus.connected,
              selections: {
                ...defaultSelections,
                AppArea.adMob: AreaSelection(metric: 'revenue', period: PeriodId.lastMonth, resolution: resolution),
              },
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  testWidgets('Kacheln nur ausgewählte Apps, Plattformaufteilung, Umfang, Zeitzone', (t) async {
    await seed(t);
    await pump(t);
    expect(find.text('€62.00'), findsOneWidget); // 31 × 2 € nur Android
    expect(find.text('Android €62.00 · iOS €0.00'), findsOneWidget);
    expect(find.text('€2.00'), findsOneWidget); // eCPM = 62 / 31000 × 1000
    expect(find.text('31,000'), findsOneWidget);
    expect(find.text('1 of 2 apps'), findsOneWidget);
    expect(find.text('Report days in Europe/Berlin'), findsOneWidget);
    expect(t.widget<RevenueChart>(find.byType(RevenueChart)).points, hasLength(31));
    expect(http.requests, isEmpty); // frisch: kein Abruf
  });

  testWidgets('Auflösungs- und App-Auswahlwechsel ohne API-Aufruf', (t) async {
    await seed(t);
    final c = await pump(t);
    await t.tap(find.text('Month'));
    await settle(t);
    expect(t.widget<RevenueChart>(find.byType(RevenueChart)).points, hasLength(1));
    await t.runAsync(() => c.read(adMobRepositoryProvider)!.setSelection({androidApp, iosApp}));
    c.read(dataVersionProvider.notifier).bump();
    await settle(t);
    expect(find.text('€124.00'), findsOneWidget);
    expect(find.text('2 of 2 apps'), findsOneWidget);
    expect(http.requests, isEmpty);
  });

  testWidgets('Backfill-Fortschritt und nicht verfügbare Historie', (t) async {
    // Fortschritt: Cursor 6 Monate zurück → 25 %. Backfill-Abruf scheitert (404) und stoppt.
    await seed(t, backfillDone: false, cursor: '2026-02-15', oldest: '2026-07-01');
    await pump(t);
    expect(find.byKey(const ValueKey('backfill-progress')), findsOneWidget);
    expect(find.textContaining('25 %'), findsOneWidget);
  });

  testWidgets('Junges Konto: „keine Daten verfügbar“ vor dem ersten Tag', (t) async {
    await seed(t, oldest: '2026-07-10');
    await pump(t);
    expect(find.textContaining('No data available before'), findsOneWidget);
    expect(find.byKey(const ValueKey('backfill-progress')), findsNothing);
  });

  test('Backfill-Prozent', () {
    AdMobSnapshot snap({DateTime? cursor, bool done = false}) => AdMobSnapshot(
      days: const {},
      provisional: const {},
      apps: const [],
      currency: 'EUR',
      currencyMismatch: false,
      backfillCursor: cursor,
      backfillDone: done,
    );
    final today = DateTime.utc(2026, 8, 15);
    expect(backfillPercent(snap(), today), 0);
    expect(backfillPercent(snap(cursor: DateTime.utc(2025, 8, 1)), today), 50);
    expect(backfillPercent(snap(done: true), today), 100);
  });
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
  }
  await t.pumpAndSettle();
}
