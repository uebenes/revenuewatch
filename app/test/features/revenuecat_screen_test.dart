// RevenueCat-Übersicht und Detailseiten (redesign-v2 Tasks 7.1–7.6).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/repositories/multi_project_repository.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/load_plan.dart';
import 'package:revenuewatch/domain/net_model.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_filters.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/features/charts/revenue_chart.dart';
import 'package:revenuewatch/features/customers/customers_page.dart';
import 'package:revenuewatch/features/revenuecat/rc_detail_page.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());
  final now = DateTime.utc(2026, 8, 15, 12);
  final yesterday = DateTime.utc(2026, 8, 14);

  Future<ProviderContainer> pump(
    WidgetTester t,
    RevenueCatRepository repo, {
    RcDetailSelection detail = const RcDetailSelection(),
    List<IncludedProject> projects = const [IncludedProject(id: 'p', name: 'P', maskedKey: 'sk_…1')],
    NavState? nav,
  }) async {
    await t.binding.setSurfaceSize(const Size(420, 2400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          revenueCatRepositoryProvider.overrideWithValue(repo),
          transactionsRepositoryProvider.overrideWithValue(IdleTxRepo()),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              rcProjects: projects,
              nav: nav ?? NavState(area: AppArea.revenueCat, rcDetail: detail),
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  Finder inKey(String key, Finder f) => find.descendant(of: find.byKey(ValueKey(key)), matching: f);
  String text(WidgetTester t, Finder f) => t.widget<Text>(f).data!;

  Future<void> open(WidgetTester t, String kpi) async {
    await t.tap(find.byKey(ValueKey('kpi-$kpi')));
    await settle(t);
  }

  group('Abruf erst bei sichtbarem Bereich', () {
    testWidgets('App-Start mit der Übersicht: keine Kennzahl-Anfragen, Abruf beim Öffnen des Bereichs', (t) async {
      final repo = FakeRcRepo(now);
      final c = await pump(t, repo, nav: const NavState());
      // Nur die Tagesreihe der Übersicht.
      expect(repo.fetches.map((f) => f.$1), [RcMetric.gross]);
      expect(await repo.cachedOverview(), isNull);
      await c.read(settingsProvider.notifier).setArea(AppArea.revenueCat);
      await settle(t);
      expect(repo.fetches.map((f) => f.$1).toSet(), containsAll([RcMetric.mrr, RcMetric.churn, RcMetric.arpu]));
      expect(text(t, inKey('kpi-mrr', find.byKey(const ValueKey('kpi-value')))), '€529.38');
      // Frisch: erneutes Öffnen lädt nichts.
      final n = repo.fetches.length;
      await c.read(settingsProvider.notifier).setArea(AppArea.settings);
      await settle(t);
      await c.read(settingsProvider.notifier).setArea(AppArea.revenueCat);
      await settle(t);
      expect(repo.fetches, hasLength(n));
    });

    testWidgets('Unteransicht Transaktionen: kein Abruf, erst beim Wechsel zur Übersicht', (t) async {
      final repo = FakeRcRepo(now);
      final c = await pump(
        t,
        repo,
        nav: const NavState(area: AppArea.revenueCat, rcView: RcView.transactions),
      );
      expect(repo.log, isEmpty);
      await c.read(settingsProvider.notifier).setNav((n) => n.copyWith(rcView: RcView.overview));
      await settle(t);
      expect(repo.fetches.map((f) => f.$1), contains(RcMetric.mrr));
    });

    testWidgets('Unsichtbar liest der Bereich den Cache: Werte stehen beim Öffnen sofort da', (t) async {
      final repo = FakeRcRepo(now);
      for (final f in kpiPlan(now)) {
        await repo.fetchSeries(f.metric, f.range, f.resolution);
      }
      await repo.fetchOverview();
      final c = await pump(t, repo, nav: const NavState());
      await c.read(settingsProvider.notifier).setArea(AppArea.revenueCat);
      await t.pump();
      expect(text(t, inKey('kpi-mrr', find.byKey(const ValueKey('kpi-value')))), '€529.38');
      await settle(t);
    });
  });

  group('7.1 Kennzahlkarten', () {
    testWidgets('sieben Karten mit Bezugsfenster; Umsatz 1.200 € ggü. 1.000 €', (t) async {
      final d28 = DateRange(yesterday.subtract(const Duration(days: 27)), yesterday);
      final repo = FakeRcRepo(now)
        ..valueOf = (m, b, _) => m == RcMetric.gross ? (d28.contains(b) ? 1200 / 28 : 1000 / 28) : 10;
      await pump(t, repo);
      for (final k in ['mrr', 'gross', 'subscriptions', 'newCustomers', 'activeCustomers', 'churn', 'arpu']) {
        expect(find.byKey(ValueKey('kpi-$k')), findsOneWidget, reason: k);
      }
      expect(inKey('kpi-mrr', find.text('Current')), findsOneWidget);
      expect(inKey('kpi-gross', find.text('Last 28 days')), findsOneWidget);
      expect(inKey('kpi-activeCustomers', find.text('Last 28 days')), findsOneWidget);
      expect(inKey('kpi-churn', find.text('Last month')), findsOneWidget);
      expect(inKey('kpi-arpu', find.text('30-day ARPU')), findsOneWidget);
      expect(text(t, inKey('kpi-gross', find.byKey(const ValueKey('kpi-value')))), '€1,200.00');
      expect(text(t, inKey('kpi-gross', find.byKey(const ValueKey('delta')))), '▲ €200.00 (20%)');
      // MRR aus der Übersicht, Delta zum Stand vor 28 Tagen.
      expect(text(t, inKey('kpi-mrr', find.byKey(const ValueKey('kpi-value')))), '€529.38');
      expect(inKey('kpi-mrr', find.byKey(const ValueKey('delta'))), findsOneWidget);
      expect(text(t, inKey('kpi-activeCustomers', find.byKey(const ValueKey('kpi-value')))), '1,103');
      // Ohne Delta: Aktive Kunden, Churn, ARPU.
      for (final k in ['activeCustomers', 'churn', 'arpu']) {
        expect(inKey('kpi-$k', find.byKey(const ValueKey('delta'))), findsNothing, reason: k);
      }
      expect(inKey('kpi-churn', find.byKey(const ValueKey('sparkline'))), findsOneWidget);
    });

    testWidgets('Ausfall einer Karte: Fehler mit Wiederholen, übrige Karten bleiben', (t) async {
      final repo = FakeRcRepo(now)..failingMetrics.add(RcMetric.churn);
      await pump(t, repo);
      expect(inKey('kpi-churn', find.byKey(const ValueKey('kpi-retry'))), findsOneWidget);
      expect(inKey('kpi-churn', find.text('Could not be loaded')), findsOneWidget);
      for (final k in ['mrr', 'gross', 'arpu']) {
        expect(inKey('kpi-$k', find.byKey(const ValueKey('kpi-value'))), findsOneWidget, reason: k);
      }
      repo.failingMetrics.clear();
      repo.fetches.clear();
      await t.tap(inKey('kpi-churn', find.byKey(const ValueKey('kpi-retry'))));
      await settle(t);
      expect(repo.fetches.map((f) => f.$1).toSet(), {RcMetric.churn});
      expect(inKey('kpi-churn', find.byKey(const ValueKey('kpi-value'))), findsOneWidget);
    });
  });

  group('7.3 Detailseite', () {
    testWidgets('MRR: letzter Wert mit Delta, Statistik letzter Wert/Min/Max; Vorperiode beim Ablesen', (t) async {
      final repo = FakeRcRepo(now)..valueOf = (m, b, _) => b.day.toDouble();
      await pump(t, repo);
      await open(t, 'mrr');
      expect(find.byType(RcDetailPage), findsOneWidget);
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€14.00'); // 14. August
      expect(find.byKey(const ValueKey('delta')), findsOneWidget);
      expect(find.byKey(const ValueKey('stat-last')), findsOneWidget);
      expect(find.byKey(const ValueKey('stat-min')), findsOneWidget);
      expect(find.byKey(const ValueKey('stat-average')), findsNothing);
      expect(text(t, find.byKey(const ValueKey('detail-range'))), contains('Jul 16, 2026'));
      // Ablesen nennt die Vorperiode.
      final chart = find.byKey(const ValueKey('revenue-chart'));
      final g = await t.startGesture(t.getRect(chart).centerLeft + const Offset(6, 0));
      await t.pump(const Duration(milliseconds: 500));
      expect(text(t, find.byKey(const ValueKey('chart-readout'))), contains('Previous period'));
      await g.up();
      await t.pump();
      // Vorperiode aus: keine Vergleichslinie, Legende nur Zeitraum.
      repo.fetches.clear();
      await t.tap(find.byKey(const ValueKey('compare-switch')));
      await settle(t);
      expect(t.widget<RevenueChart>(find.byType(RevenueChart)).previous, isNull);
      expect(find.text('Previous period'), findsOneWidget); // nur die Schalterbeschriftung
    });

    testWidgets('Churn: letzte Rate ohne Delta und ohne Durchschnitt', (t) async {
      await pump(
        t,
        FakeRcRepo(now),
        detail: const RcDetailSelection(period: PeriodId.months12, resolution: Resolution.month),
      );
      await open(t, 'churn');
      expect(find.byKey(const ValueKey('detail-head')), findsOneWidget);
      expect(find.byKey(const ValueKey('delta')), findsNothing);
      expect(find.byKey(const ValueKey('stat-average')), findsNothing);
      expect(find.byKey(const ValueKey('stat-last')), findsOneWidget);
    });

    testWidgets('Umsatz: Summe mit Delta, Statistik Summe/Ø/Max, Basis-Wahl, Monat bei 30 Tagen gesperrt', (t) async {
      await pump(t, FakeRcRepo(now));
      await open(t, 'gross');
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€300.00'); // 30 × 10 €
      expect(find.byKey(const ValueKey('delta')), findsOneWidget);
      expect(find.byKey(const ValueKey('stat-sum')), findsOneWidget);
      expect(find.byKey(const ValueKey('stat-average')), findsOneWidget);
      expect(find.byKey(const ValueKey('basis-toggle')), findsOneWidget);
      // Monat bei 30 Tagen nicht wählbar.
      await t.tap(find.byKey(const ValueKey('inline-Resolution.month')));
      await settle(t);
      expect(t.widget<RevenueChart>(find.byType(RevenueChart)).points, hasLength(30));
      // Info-Symbol mit Kennzahlbeschreibung.
      await t.tap(find.byKey(const ValueKey('metric-info')));
      await settle(t);
      expect(find.byKey(const ValueKey('info-sheet')), findsOneWidget);
    });

    testWidgets('Aktive Kunden: 28-Tage-Fenster, Zeitraum gesperrt; andere Seiten behalten 12 Monate', (t) async {
      final repo = FakeRcRepo(now);
      final c = await pump(
        t,
        repo,
        detail: const RcDetailSelection(period: PeriodId.months12, resolution: Resolution.month),
      );
      await open(t, 'activeCustomers');
      expect(find.byKey(const ValueKey('window28')), findsOneWidget);
      expect(t.widget<RevenueChart>(find.byType(RevenueChart)).points, hasLength(28));
      await t.tap(find.byKey(const ValueKey('period-days7')));
      await settle(t);
      expect(c.read(settingsProvider).nav.rcDetail.period, PeriodId.months12);
      expect(t.widget<RevenueChart>(find.byType(RevenueChart)).points, hasLength(28));
      await t.tap(find.byTooltip('Back'));
      await settle(t);
      await open(t, 'mrr');
      expect(t.widget<RevenueChart>(find.byType(RevenueChart)).points, hasLength(12));
    });
  });

  testWidgets('7.4 Netto: Kennzeichnung mit Prozentsätzen, Modelländerung wirkt sofort, Karte bleibt brutto', (
    t,
  ) async {
    final repo = FakeRcRepo(now);
    final c = await pump(t, repo);
    final cardBefore = text(t, inKey('kpi-gross', find.byKey(const ValueKey('kpi-value'))));
    await open(t, 'gross');
    await t.tap(find.byKey(const ValueKey('inline-RcBasis.net')));
    await settle(t);
    final model = c.read(netModelProvider);
    expect(text(t, find.byKey(const ValueKey('detail-head'))), '€${model.apply(300)!.toStringAsFixed(2)}');
    expect(text(t, find.byKey(const ValueKey('net-label'))), contains('19'));
    await c.read(settingsProvider.notifier).setNetModel(const NetModel(vatPercent: 0, storeFeePercent: 0));
    await settle(t);
    expect(text(t, find.byKey(const ValueKey('detail-head'))), '€300.00');
    await t.tap(find.byTooltip('Back'));
    await settle(t);
    expect(text(t, inKey('kpi-gross', find.byKey(const ValueKey('kpi-value')))), cardBefore);
  });

  group('7.5 Filter', () {
    const options = RcChartFilterOptions({
      RcFilterDimension.store: RcFilterSpec('store', [RcFilterValue('app_store', 'App Store')]),
      RcFilterDimension.country: RcFilterSpec('country', [RcFilterValue('DE', 'Germany')]),
      RcFilterDimension.product: RcFilterSpec('product_id', [RcFilterValue('pro', 'Pro')]),
    });

    testWidgets('Land = DE gilt für Kopf und Vorperiode, Karte bleibt ungefiltert, Reset beim Verlassen', (t) async {
      final repo = FakeRcRepo(now)
        ..options = options
        ..valueOf = (m, b, f) => f.values[RcFilterDimension.country] == 'DE' ? 4 : 10;
      await pump(t, repo);
      final card = text(t, inKey('kpi-gross', find.byKey(const ValueKey('kpi-value'))));
      await open(t, 'gross');
      for (final d in ['store', 'country', 'product']) {
        expect(find.byKey(ValueKey('filter-$d')), findsOneWidget, reason: d);
      }
      await t.tap(find.byKey(const ValueKey('filter-country')));
      await settle(t);
      await t.tap(find.byKey(const ValueKey('filter-option-DE')));
      await settle(t);
      expect(find.text('Country: Germany'), findsOneWidget);
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€120.00');
      final filtered = repo.filteredFetches.where((f) => f.$4.values[RcFilterDimension.country] == 'DE');
      expect(filtered, hasLength(2)); // Zeitraum und Vorperiode
      await t.tap(find.byTooltip('Back'));
      await settle(t);
      expect(text(t, inKey('kpi-gross', find.byKey(const ValueKey('kpi-value')))), card);
      await open(t, 'gross');
      expect(find.text('Country: Germany'), findsNothing);
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€300.00');
    });

    testWidgets('Nicht unterstützte Filter ausgeblendet (Neue Kunden: nur Land)', (t) async {
      final repo = FakeRcRepo(now)
        ..options = const RcChartFilterOptions({
          RcFilterDimension.country: RcFilterSpec('country', [RcFilterValue('DE', 'Germany')]),
        });
      await pump(t, repo);
      await open(t, 'newCustomers');
      expect(find.byKey(const ValueKey('filter-country')), findsOneWidget);
      expect(find.byKey(const ValueKey('filter-store')), findsNothing);
      expect(find.byKey(const ValueKey('filter-product')), findsNothing);
    });
  });

  group('customer-lifecycle-view 5.1 Einstieg in die Kundensicht', () {
    testWidgets('Kunden öffnen: Kunden-Seite im Bereich, Tab-Navigation bleibt sichtbar', (t) async {
      await pump(t, FakeRcRepo(now));
      final button = find.byKey(const ValueKey('rc-customers'));
      expect(button, findsOneWidget);
      expect(find.descendant(of: button, matching: find.text('Customers')), findsOneWidget);
      final size = t.getSize(button);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
      // Erstes Element der Liste, über den Kennzahlkarten.
      expect(t.getTopLeft(button).dy, lessThan(t.getTopLeft(find.byKey(const ValueKey('kpi-mrr'))).dy));
      await t.tap(button);
      await settle(t);
      expect(find.byType(CustomersPage), findsOneWidget);
      expect(find.byKey(const ValueKey('nav-pill')), findsOneWidget);
      expect(find.byKey(const ValueKey('tab-revenueCat')), findsOneWidget);
    });

    testWidgets('Umschalter unverändert: nur Übersicht und Transaktionen', (t) async {
      await pump(t, FakeRcRepo(now));
      expect(find.byKey(const ValueKey('segment-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('segment-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('segment-2')), findsNothing);
    });
  });

  test('7.6 CSV-Basis: Netto-Prozentsätze und Filter', () {
    const model = NetModel(vatPercent: 19, storeFeePercent: 15);
    expect(rcCsvBasis(net: false, model: model, filter: RcFilterSelection.none), 'revenuecat');
    expect(
      rcCsvBasis(
        net: true,
        model: model,
        filter: const RcFilterSelection({RcFilterDimension.country: 'DE', RcFilterDimension.store: 'app_store'}),
      ),
      'net_model vat=19% store_fee=15%; filter store=app_store country=DE',
    );
  });

  testWidgets('7.6 Teilen-Button auf der Detailseite', (t) async {
    await pump(t, FakeRcRepo(now));
    await open(t, 'gross');
    expect(find.byKey(const ValueKey('share-button')), findsOneWidget);
  });

  group('Mehrere Projekte', () {
    const alpha = IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1');
    const beta = IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2');
    const options = RcChartFilterOptions({
      RcFilterDimension.store: RcFilterSpec('store', [RcFilterValue('app_store', 'App Store')]),
      RcFilterDimension.country: RcFilterSpec('country', [RcFilterValue('DE', 'Germany')]),
      RcFilterDimension.product: RcFilterSpec('product_id', [RcFilterValue('pro', 'Pro')]),
    });
    late FakeRcPart a;
    late FakeRcPart b;
    setUp(() {
      a = FakeRcPart(now, alpha)..options = options;
      b = FakeRcPart(now, beta)
        ..options = options
        ..valueOf = (_, _, _) => 5;
    });
    Future<void> pumpBoth(WidgetTester t, {RcDetailSelection detail = const RcDetailSelection()}) =>
        pump(t, MultiProjectRevenueCatRepository.of([a, b]), detail: detail, projects: const [alpha, beta]);
    Future<void> pick(WidgetTester t, String option) async {
      await t.ensureVisible(find.byKey(const ValueKey('filter-project')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('filter-project')));
      await settle(t);
      await t.tap(find.byKey(ValueKey('project-option-$option')));
      await settle(t);
    }

    testWidgets('Umsatz-Karte mit zwei Projekten: Summe, ohne Kennzeichnung', (t) async {
      await pumpBoth(t);
      expect(text(t, inKey('kpi-gross', find.byKey(const ValueKey('kpi-value')))), '€420.00'); // 28 × (10 + 5)
      expect(text(t, inKey('kpi-mrr', find.byKey(const ValueKey('kpi-value')))), '€1,058.76');
      expect(inKey('kpi-gross', find.byKey(const ValueKey('kpi-note'))), findsNothing);
    });

    testWidgets('Projekt im Betrieb hinzugefügt: Zusammenfassung beider Projekte wird sofort geladen', (t) async {
      const a = IncludedProject(id: 'a', name: 'A', maskedKey: 'sk_…a');
      const b = IncludedProject(id: 'b', name: 'B', maskedKey: 'sk_…b');
      final parts = {
        for (final p in [a, b]) p.id: FakeRcPart(now, p),
      };
      await t.binding.setSurfaceSize(const Size(420, 2400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(FakeClock(now)),
            revenueCatRepositoryProvider.overrideWith(
              (ref) => MultiProjectRevenueCatRepository.of([
                for (final p in ref.watch(settingsProvider.select((s) => s.rcProjects))) parts[p.id]!,
              ]),
            ),
            transactionsRepositoryProvider.overrideWithValue(IdleTxRepo()),
            initialSettingsProvider.overrideWithValue(
              const AppSettings(
                rcProjects: [a],
                nav: NavState(area: AppArea.revenueCat),
              ),
            ),
          ],
          child: const RevenueWatchApp(tabBuilder: buildTab),
        ),
      );
      await settle(t);
      final c = ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
      await c.read(settingsProvider.notifier).updateProjects((_) => [a, b]);
      await settle(t);
      expect(await parts['b']!.cachedOverview(), isNotNull);
      expect(inKey('kpi-subscriptions', find.text('136')), findsOneWidget); // 68 + 68
    });

    testWidgets('Projekt ohne Stand fällt aus: Teilsumme nennt es', (t) async {
      b
        ..failSeries = true
        ..failOverview = true;
      await pumpBoth(t);
      expect(text(t, inKey('kpi-gross', find.byKey(const ValueKey('kpi-value')))), '€280.00');
      expect(text(t, inKey('kpi-gross', find.byKey(const ValueKey('kpi-note')))), contains('without project Beta'));
      expect(text(t, inKey('kpi-mrr', find.byKey(const ValueKey('kpi-note')))), contains('without project Beta'));
    });

    testWidgets('Churn-Karte mit mehreren Projekten: „je Projekt“, Antippen öffnet das erste', (t) async {
      await pumpBoth(
        t,
        detail: const RcDetailSelection(period: PeriodId.months12, resolution: Resolution.month),
      );
      for (final k in ['churn', 'arpu']) {
        expect(inKey('kpi-$k', find.text('per project')), findsOneWidget, reason: k);
        expect(inKey('kpi-$k', find.byKey(const ValueKey('kpi-value'))), findsNothing);
        expect(inKey('kpi-$k', find.byKey(const ValueKey('sparkline'))), findsNothing);
      }
      expect(a.fetches.where((f) => f.$1 == RcMetric.churn), isEmpty);
      await open(t, 'churn');
      expect(inKey('detail-project', find.text('Alpha')), findsOneWidget);
      expect(a.fetches.where((f) => f.$1 == RcMetric.churn), isNotEmpty);
      expect(b.fetches.where((f) => f.$1 == RcMetric.churn), isEmpty);
      // Churn-Rate bei mehreren Projekten: „Alle Projekte“ nicht wählbar.
      await t.tap(find.byKey(const ValueKey('filter-project')));
      await settle(t);
      expect(find.byKey(const ValueKey('project-option-all')), findsNothing);
      await t.tap(find.byKey(const ValueKey('project-option-b')));
      await settle(t);
      expect(inKey('detail-project', find.text('Beta')), findsOneWidget);
      expect(b.fetches.where((f) => f.$1 == RcMetric.churn), isNotEmpty);
    });

    testWidgets('Umsatz eines Projekts; Filter bei allen Projekten deaktiviert und beim Wechsel zurückgesetzt', (
      t,
    ) async {
      await pumpBoth(t);
      await open(t, 'gross');
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€450.00');
      expect(find.byKey(const ValueKey('filter-needs-project')), findsOneWidget);
      await t.ensureVisible(find.byKey(const ValueKey('filter-country')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('filter-country')), warnIfMissed: false);
      await settle(t);
      expect(find.byKey(const ValueKey('filter-option-DE')), findsNothing);

      await pick(t, 'b');
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€150.00');
      expect(find.byKey(const ValueKey('filter-needs-project')), findsNothing);
      await t.ensureVisible(find.byKey(const ValueKey('filter-country')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('filter-country')));
      await settle(t);
      await t.tap(find.byKey(const ValueKey('filter-option-DE')));
      await settle(t);
      expect(find.text('Country: Germany'), findsOneWidget);
      expect(b.filteredFetches.last.$4.values[RcFilterDimension.country], 'DE');

      await pick(t, 'all');
      expect(find.text('Country: Germany'), findsNothing);
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€450.00');
      expect(a.filteredFetches.every((f) => f.$4 == RcFilterSelection.none), isTrue);
    });

    testWidgets('Wechsel von Umsatz auf Churn: die Projektwahl gilt nur auf der Seite', (t) async {
      await pumpBoth(
        t,
        detail: const RcDetailSelection(period: PeriodId.months12, resolution: Resolution.month),
      );
      await open(t, 'gross');
      expect(inKey('detail-project', find.text('All projects')), findsOneWidget);
      await t.tap(find.byTooltip('Back'));
      await settle(t);
      await open(t, 'churn');
      expect(inKey('detail-project', find.text('Alpha')), findsOneWidget);
    });

    testWidgets('Kopfwert aus Teilsumme: Kennzeichnung, Ablesen nennt das Projekt, Delta ohne Hinweis', (t) async {
      final gap = DateTime.utc(2026, 8, 14);
      b.valueOf = (_, d, _) => d == gap ? null : 5;
      await pumpBoth(t);
      await open(t, 'gross');
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€445.00');
      expect(text(t, find.byKey(const ValueKey('detail-partial'))), contains('without project Beta'));
      expect(find.byKey(const ValueKey('delta')), findsOneWidget);
      final chart = t.getRect(find.byKey(const ValueKey('revenue-chart')));
      final g = await t.startGesture(chart.centerRight - const Offset(2, 0));
      await t.pump(const Duration(milliseconds: 500));
      expect(text(t, find.byKey(const ValueKey('chart-readout'))), contains('without project Beta'));
      await g.up();
      await t.pump();
    });
  });
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
  }
  await t.pumpAndSettle();
}
