import 'dart:async';

import 'package:dio/dio.dart' show RequestOptions;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/sync_status.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/ad_analysis.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/features/admob/admob_analysis.dart';
import 'package:revenuewatch/features/admob/admob_screen.dart';
import 'package:revenuewatch/features/charts/revenue_chart.dart';
import 'package:revenuewatch/features/common/cards.dart';
import 'package:revenuewatch/features/common/glass_switch.dart';
import 'package:revenuewatch/features/connections/connectors.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/sources/admob/admob_auth.dart';

import '../fixtures/admob_reports.dart';
import '../helpers/fake_google_sign_in.dart';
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
  Future<void> seed(
    WidgetTester t, {
    bool backfillDone = true,
    String? cursor,
    String? oldest,
    bool bothSelected = false,
    int clicks = 10,
  }) => t.runAsync(() async {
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
            selected: Value(bothSelected),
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
                clicks: Value(clicks),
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

  Future<ProviderContainer> pump(
    WidgetTester t, {
    Resolution resolution = Resolution.day,
    AdView view = AdView.analysis,
    DateTime? at,
    AdMobAuth? auth,
  }) async {
    await t.binding.setSurfaceSize(const Size(420, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(at ?? now)),
          networkClientFactoryProvider.overrideWithValue(FakeFactory(http)),
          adMobAuthProvider.overrideWithValue(auth ?? FakeAuth()),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              adMob: const AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: 'Europe/Berlin'),
              adMobStatus: SourceStatus.connected,
              nav: NavState(
                area: AppArea.adMob,
                adView: view,
                adAnalysis: AdAnalysisSelection(period: PeriodId.lastMonth, resolution: resolution),
              ),
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  String textOf(WidgetTester t, String key, {Finder? within}) => t
      .widget<Text>(
        within == null ? find.byKey(ValueKey(key)) : find.descendant(of: within, matching: find.byKey(ValueKey(key))),
      )
      .data!;

  testWidgets('Übersicht: Heute vorläufig mit Kontozeit, Zeitraumkarten, Umfang', (t) async {
    await seed(t);
    await pump(t, view: AdView.overview);
    expect(textOf(t, 'ad-today-provisional'), 'Provisional · account time Europe/Berlin');
    expect(textOf(t, 'ad-apps-included'), '1 of 2 apps');
    // Letzter Monat (Juli) nur mit der ausgewählten Android-App: 31 × 2 €.
    expect(textOf(t, 'period-value', within: find.byKey(const ValueKey('ad-period-lastMonth'))), '€62.00');
    expect(find.text('Report days in Europe/Berlin'), findsOneWidget);
    expect(http.requests, isEmpty); // frisch: kein Abruf
  });

  for (final (label, at, value) in [
    ('1. Januar 2027', DateTime.utc(2027, 1, 1, 12), '€62.00'),
    ('15. August 2027', DateTime.utc(2027, 8, 15, 12), '€62.00'),
  ]) {
    testWidgets('Letztes Jahr ist am $label die letzte Karte; das Sheet zeigt denselben Betrag', (t) async {
      await seed(t);
      await pump(t, view: AdView.overview, at: at);
      final card = find.byKey(const ValueKey('ad-period-lastYear'));
      await t.ensureVisible(card);
      await t.pumpAndSettle();
      expect(find.descendant(of: card, matching: find.text('Last year')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('vs. year before')), findsOneWidget);
      expect(textOf(t, 'period-value', within: card), value); // Juli 2026: 31 × 2 €
      final year = find.byKey(const ValueKey('ad-period-thisYear'));
      expect(year, at.month == 1 ? findsNothing : findsOneWidget);
      final cards = t.widgetList<PeriodCard>(find.byType(PeriodCard)).toList();
      expect(cards.last.key, const ValueKey('ad-period-lastYear'));
      await t.tap(card);
      await t.pumpAndSettle();
      expect(textOf(t, 'ad-stat-revenue'), value);
    });
  }

  /// Tageswert der ausgewählten App mit Abrufzeit [at].
  Future<void> addDay(WidgetTester t, DateTime day, int micros, DateTime at) => t.runAsync(() async {
    await db
        .into(db.admobDaily)
        .insert(
          AdmobDailyCompanion.insert(
            publisher: 'pub-1',
            appId: androidApp,
            platform: 'ANDROID',
            date: isoDate(day),
            earningsMicros: Value(micros),
            currency: 'EUR',
            fetchedAt: at.millisecondsSinceEpoch,
          ),
        );
    await db.into(db.admobCoverage).insert(AdmobCoverageCompanion.insert(publisher: 'pub-1', date: isoDate(day)));
  });

  testWidgets('AdMob-Heute mit Vergleich: 0,60 € gegen die Hälfte von 1,00 €, rechts neben dem Wert', (t) async {
    final noon = DateTime.utc(2026, 8, 15, 10); // 12:00 in Berlin
    await seed(t);
    await addDay(t, DateTime.utc(2026, 8, 15), 600000, noon);
    await addDay(t, DateTime.utc(2026, 8, 8), 1000000, noon);
    await pump(t, view: AdView.overview, at: noon);
    expect(textOf(t, 'ad-today-value'), '€0.60');
    final delta = find.byKey(const ValueKey('ad-today-delta'));
    expect(textOf(t, 'approx-delta', within: delta), 'approx. ▲ €0.10 (20%)');
    expect(find.descendant(of: delta, matching: find.text('vs. last week, same time')), findsOneWidget);
    final value = t.getRect(find.byKey(const ValueKey('ad-today-value')));
    expect(t.getRect(delta).left, greaterThan(value.right));
    expect(t.getRect(delta).center.dy, closeTo(value.center.dy, 1));
  });

  testWidgets('AdMob-Vorwochentag fehlt: Wert ohne Vergleich', (t) async {
    final noon = DateTime.utc(2026, 8, 15, 10);
    await seed(t);
    await addDay(t, DateTime.utc(2026, 8, 15), 600000, noon);
    await pump(t, view: AdView.overview, at: noon);
    expect(textOf(t, 'ad-today-value'), '€0.60');
    expect(find.byKey(const ValueKey('ad-today-delta')), findsNothing);
  });

  testWidgets('Detail-Sheet: alle Kennzahlen inkl. CPC und App-Aufteilung', (t) async {
    await seed(t, bothSelected: true);
    await pump(t, view: AdView.overview);
    await t.ensureVisible(find.byKey(const ValueKey('ad-period-lastMonth')));
    await t.tap(find.byKey(const ValueKey('ad-period-lastMonth')));
    await t.pumpAndSettle();
    final sheet = find.byKey(const ValueKey('ad-sheet'));
    expect(sheet, findsOneWidget);
    expect(textOf(t, 'ad-stat-revenue'), '€124.00');
    expect(textOf(t, 'ad-stat-ecpm'), '€2.00'); // 124 / 62.000 × 1000
    expect(textOf(t, 'ad-stat-requests'), '124,000');
    expect(textOf(t, 'ad-stat-matched'), '93,000');
    expect(textOf(t, 'ad-stat-clicks'), '620');
    expect(textOf(t, 'ad-stat-cpc'), '€0.20'); // 124 / 620
    expect(textOf(t, 'ad-stat-matchRate'), '75%');
    expect(find.byKey(const ValueKey('ad-share-$androidApp')), findsOneWidget);
    expect(find.byKey(const ValueKey('ad-share-$iosApp')), findsOneWidget);
    expect(t.widgetList<Text>(find.byKey(const ValueKey('ad-share-pct'))).map((w) => w.data), ['50%', '50%']);
  });

  testWidgets('Detail-Sheet: 0 Klicks → CPC unbekannt', (t) async {
    await seed(t, clicks: 0);
    await pump(t, view: AdView.overview);
    await t.ensureVisible(find.byKey(const ValueKey('ad-period-lastMonth')));
    await t.tap(find.byKey(const ValueKey('ad-period-lastMonth')));
    await t.pumpAndSettle();
    expect(textOf(t, 'ad-stat-cpc'), 'unknown');
  });

  testWidgets('Analyse: gewichtete Quoten im Kopf ohne Delta, Filter ohne Abruf, Anteile 100 %', (t) async {
    await seed(t, bothSelected: true);
    await pump(t);
    expect(textOf(t, 'ad-head'), '€124.00');
    expect(t.widget<RevenueChart>(find.byKey(const ValueKey('ad-chart'))).points, hasLength(31));
    // Keine Plattform-Einnahmen als Kennzahl (über den Plattformfilter).
    expect(find.byKey(const ValueKey('ad-metric-androidRevenue')), findsNothing);
    await t.tap(find.byKey(const ValueKey('ad-metric-ecpm')));
    await settle(t);
    expect(textOf(t, 'ad-head'), '€2.00'); // Summe Einnahmen / Summe Impressionen × 1000
    await t.ensureVisible(find.byKey(const ValueKey('ad-metric-matchRate')));
    await t.tap(find.byKey(const ValueKey('ad-metric-matchRate')));
    await settle(t);
    expect(textOf(t, 'ad-head'), '75%');
    expect(find.byKey(const ValueKey('ad-head-delta')), findsNothing);
    await t.ensureVisible(find.byKey(const ValueKey('ad-metric-revenue')));
    await t.tap(find.byKey(const ValueKey('ad-metric-revenue')));
    await settle(t);
    // Plattform iOS: nur die iOS-App, ohne Anfrage an AdMob.
    await t.ensureVisible(find.byKey(const ValueKey('inline-AdPlatformFilter.ios')));
    await t.tap(find.byKey(const ValueKey('inline-AdPlatformFilter.ios')));
    await settle(t);
    expect(textOf(t, 'ad-head'), '€62.00');
    await t.tap(find.byKey(const ValueKey('inline-AdPlatformFilter.all')));
    await settle(t);
    // App-Filter: nur die Android-App.
    await t.ensureVisible(find.byKey(const ValueKey('ad-app-$androidApp')));
    await t.tap(find.byKey(const ValueKey('ad-app-$androidApp')));
    await settle(t);
    expect(textOf(t, 'ad-head'), '€62.00');
    // Nach App: beide Apps, Anteile zusammen 100 %.
    expect(t.widgetList<Text>(find.byKey(const ValueKey('ad-share-pct'))).map((w) => w.data), ['50%', '50%']);
    expect(http.requests, isEmpty);
  });

  testWidgets('Analyse: Teilen als Lite Glass; Vergleich mit Beschriftung schaltet um', (t) async {
    final h = t.ensureSemantics();
    await seed(t, bothSelected: true);
    await pump(t);
    final share = find.descendant(
      of: find.byKey(const ValueKey('share-button')),
      matching: find.byType(LiquidGlassLens),
    );
    expect(t.widget<LiquidGlassLens>(share).style.liteGlass, isTrue);
    final compare = find.byKey(const ValueKey('ad-compare-switch'));
    await t.ensureVisible(compare);
    await t.pumpAndSettle();
    final on = t.widget<GlassSwitch>(compare).value;
    Matcher state(bool on) =>
        isSemantics(label: 'Compare: Previous period', hasToggledState: true, isToggled: on, hasTapAction: true);
    expect(t.getSemantics(compare), state(on));
    await t.tap(compare);
    await settle(t);
    expect(t.getSemantics(compare), state(!on));
    h.dispose();
  });

  testWidgets('Analyse: nicht ausgewählte App fehlt im App-Filter; Auswahlwechsel ohne Abruf', (t) async {
    await seed(t);
    final c = await pump(t);
    expect(find.byKey(const ValueKey('ad-app-$iosApp')), findsNothing);
    expect(textOf(t, 'ad-head'), '€62.00');
    await t.ensureVisible(find.byKey(const ValueKey('inline-Resolution.month')));
    await t.tap(find.byKey(const ValueKey('inline-Resolution.month')));
    await settle(t);
    expect(t.widget<RevenueChart>(find.byKey(const ValueKey('ad-chart'))).points, hasLength(1));
    await t.runAsync(() => c.read(adMobRepositoryProvider)!.setSelection({androidApp, iosApp}));
    c.read(dataVersionProvider.notifier).bump();
    await settle(t);
    expect(textOf(t, 'ad-head'), '€124.00');
    expect(textOf(t, 'ad-apps-included'), '2 of 2 apps');
    expect(http.requests, isEmpty);
  });

  test('CPC: Einnahmen / Klicks, 0 Klicks unbekannt; CSV-Basis mit Filter', () {
    expect(adCpc(const AdCounts(earningsMicros: 3000000, clicks: 12)), 0.25);
    expect(adCpc(const AdCounts(earningsMicros: 3000000)), isNull);
    expect(adCsvBasis(null, AdPlatformFilter.all), 'admob_estimated');
    expect(adCsvBasis('app1', AdPlatformFilter.ios), 'admob_estimated; filter app=app1 platform=ios');
  });

  test('Anteile nach App ergeben 100 %', () {
    final d = DateTime.utc(2026, 7, 1);
    final rows = [
      AdRow(d, 'a', 'ANDROID', const AdCounts(earningsMicros: 1000000)),
      AdRow(d, 'b', 'IOS', const AdCounts(earningsMicros: 2000000)),
      AdRow(d, 'c', 'IOS', const AdCounts(earningsMicros: 0)),
    ];
    final s = appShares(['a', 'b', 'c'], rows, DateRange(d, d));
    expect(s.map((x) => x.share!).fold<double>(0, (a, b) => a + b), closeTo(1, 1e-9));
    expect(s[1].earnings, 2.0);
    expect(appShares(['a'], const [], DateRange(d, d)).single.share, isNull);
  });

  for (final view in AdView.values) {
    testWidgets('Refresh-Token abgelaufen (invalid_grant): „Erneut verbinden“ statt stillem Stillstand, $view', (
      t,
    ) async {
      GoogleSignInPlatform.instance = FakeGoogleSignInPlatform()..error = iosInvalidGrant();
      await seed(t);
      final c = await pump(
        t,
        view: view,
        at: now.add(const Duration(hours: 2)),
        auth: GoogleAdMobAuth(clientId: 'ios-client'),
      );
      expect(c.read(settingsProvider).adMobStatus, SourceStatus.reauthRequired);
      expect(find.text('AdMob access expired – reconnect'), findsOneWidget);
      expect(http.requests, isEmpty);
    });
  }

  testWidgets('Netzwerkfehler bei der Token-Erneuerung: bleibt verbunden, Fehler sichtbar', (t) async {
    GoogleSignInPlatform.instance = FakeGoogleSignInPlatform()..error = iosNetworkError();
    await seed(t);
    final c = await pump(
      t,
      view: AdView.overview,
      at: now.add(const Duration(hours: 2)),
      auth: GoogleAdMobAuth(clientId: 'ios-client'),
    );
    expect(c.read(settingsProvider).adMobStatus, SourceStatus.connected);
    expect(find.text('AdMob access expired – reconnect'), findsNothing);
    expect(find.textContaining('Update failed – showing last saved data'), findsOneWidget);
  });

  testWidgets('Backfill-Fortschritt und nicht verfügbare Historie', (t) async {
    // Fortschritt: Cursor 6 von 31 Monaten zurück → 19 %. Backfill-Abruf scheitert (404) und stoppt.
    await seed(t, backfillDone: false, cursor: '2026-02-15', oldest: '2026-07-01');
    await pump(t);
    expect(find.byKey(const ValueKey('backfill-progress')), findsOneWidget);
    expect(find.textContaining('19 %'), findsOneWidget);
  });

  testWidgets('Junges Konto: „keine Daten verfügbar“ vor dem ersten Tag', (t) async {
    await seed(t, oldest: '2026-07-10');
    await pump(t);
    expect(find.textContaining('No data available before'), findsOneWidget);
    expect(find.byKey(const ValueKey('backfill-progress')), findsNothing);
  });

  group('Lücken nach einer Pause', () {
    String rangeText(RequestOptions o) {
      final r = ((o.data as Map)['reportSpec'] as Map)['dateRange'] as Map;
      String d(Object? m) => '${(m! as Map)['month']}/${(m as Map)['day']}';
      return '${d(r['startDate'])}-${d(r['endDate'])}';
    }

    List<String> reports() => [
      for (final r in http.requests)
        if (r.uri.path.contains('networkReport')) rangeText(r),
    ];

    /// Liefert je angefragtem Tag 3 €.
    void account() => http.handler = (o) {
      if (o.uri.path.endsWith('/apps')) return const FakeReply(200, {'apps': <Object>[]});
      if (!o.uri.path.contains('networkReport')) return null;
      final r = ((o.data as Map)['reportSpec'] as Map)['dateRange'] as Map;
      DateTime d(Object? m) => DateTime.utc((m! as Map)['year'] as int, (m as Map)['month'] as int, m['day'] as int);
      return FakeReply(
        200,
        reportJson([
          for (final day in daysIn(DateRange(d(r['startDate']), d(r['endDate']))))
            reportRow(isoDate(day).replaceAll('-', ''), androidApp, 'ANDROID', micros: 3000000),
        ]),
      );
    };

    testWidgets('Übersicht aktualisiert: Heute zuerst, dann die Lücke, ohne Fortschrittsbalken', (t) async {
      await seed(t); // Historie fertig, Juli abgedeckt; seit 1.8. nichts
      account();
      final gap = Completer<void>();
      http.hold = (o) => o.uri.path.contains('networkReport') && reports().length > 1 ? gap.future : null;
      // Der Stand ist fünf Minuten alt: weder Bereich noch Übersicht laden von selbst.
      final c = await pump(t, view: AdView.overview);
      expect(http.requests, isEmpty);
      // Aktualisierung von außerhalb des Bereichs.
      await t.runAsync(
        () => c.read(syncStatusProvider.notifier).track(DataSource.adMob, c.read(adMobRepositoryProvider)!.refresh),
      );
      Future<void> frames() async {
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 50));
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        }
        await t.pump();
      }

      await frames();
      expect(reports(), ['8/8-8/15', '7/25-8/7']);
      // Die Lücke lädt noch, der Wert für heute steht schon da.
      expect(textOf(t, 'ad-today-value'), '€3.00');
      expect(find.byKey(const ValueKey('backfill-progress')), findsNothing);
      expect(c.read(backfillProgressProvider), isNull);
      final month = find.byKey(const ValueKey('ad-period-thisMonth'));
      expect(textOf(t, 'period-note', within: month), 'incomplete');
      gap.complete();
      await frames();
      await settle(t);
      expect(textOf(t, 'period-value', within: month), '€42.00'); // 14 Tage × 3 €
      expect(find.descendant(of: month, matching: find.byKey(const ValueKey('period-note'))), findsNothing);
      expect(reports(), hasLength(2)); // kein zweiter Lauf, keine weitere Anfrage
    });

    testWidgets('Berichtswährung gewechselt: sofort neu, Historie ebenfalls in der neuen Währung', (t) async {
      await seed(t);
      String requested(RequestOptions o) =>
          (((o.data as Map)['reportSpec'] as Map)['localizationSettings'] as Map)['currencyCode'] as String;
      http.handler = (o) {
        if (o.uri.path.endsWith('/apps')) return const FakeReply(200, {'apps': <Object>[]});
        if (!o.uri.path.contains('networkReport')) return null;
        final r = ((o.data as Map)['reportSpec'] as Map)['dateRange'] as Map;
        DateTime d(Object? m) => DateTime.utc((m! as Map)['year'] as int, (m as Map)['month'] as int, m['day'] as int);
        return FakeReply(
          200,
          reportJson([
            for (final day in daysIn(DateRange(d(r['startDate']), d(r['endDate']))))
              if (!day.isBefore(DateTime.utc(2026, 7, 1)))
                reportRow(isoDate(day).replaceAll('-', ''), androidApp, 'ANDROID', micros: 3000000),
          ], currency: requested(o)),
        );
      };
      // Stand fünf Minuten alt: ohne Wechsel kein Abruf.
      final c = await pump(t, view: AdView.overview);
      expect(http.requests, isEmpty);
      await t.runAsync(() => c.read(rcConnectorProvider).setReportCurrency('USD'));
      // Der Fortschrittsbalken läuft: einzelne Frames statt pumpAndSettle.
      for (var i = 0; i < 200 && (i < 5 || c.read(backfillProgressProvider) != null); i++) {
        await t.pump(const Duration(milliseconds: 50));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      }
      await settle(t);
      final sent = http.requests.where((r) => r.uri.path.contains('networkReport')).toList();
      expect(rangeText(sent.first), '8/8-8/15');
      expect(sent.map(requested).toSet(), {'USD'});
      final stored = await t.runAsync(() => db.select(db.admobDaily).get());
      expect({for (final r in stored!) r.currency}, {'USD'});
      final july = find.byKey(const ValueKey('ad-period-lastMonth'));
      expect(textOf(t, 'period-value', within: july), r'$93.00'); // 31 Tage × 3 $
    });

    testWidgets('Zwei Aktualisierungen nacheinander: kein paralleler zweiter Lauf', (t) async {
      await seed(t);
      account();
      final gap = Completer<void>();
      http.hold = (o) => o.uri.path.contains('networkReport') && rangeText(o) == '7/25-8/7' ? gap.future : null;
      final c = await pump(t, view: AdView.overview);
      final clock = c.read(clockProvider) as FakeClock;
      for (var i = 0; i < 2; i++) {
        await t.runAsync(
          () => c.read(syncStatusProvider.notifier).track(DataSource.adMob, c.read(adMobRepositoryProvider)!.refresh),
        );
        clock.advance(const Duration(seconds: 1));
        for (var k = 0; k < 4; k++) {
          await t.pump(const Duration(milliseconds: 50));
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        }
      }
      expect(reports().where((r) => r == '7/25-8/7'), hasLength(1));
      gap.complete();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settle(t);
      expect(reports().where((r) => r == '7/25-8/7'), hasLength(1));
    });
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
    // Bis zum 1. Januar 2024 sind es 31 Monate.
    expect(backfillPercent(snap(cursor: DateTime.utc(2026, 2, 15)), today), 19);
    expect(backfillPercent(snap(cursor: DateTime.utc(2024, 1, 1)), today), 100);
    expect(backfillPercent(snap(cursor: DateTime.utc(2023, 8, 1)), today), 100);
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
