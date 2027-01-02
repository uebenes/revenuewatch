// RevenueCat-Übersicht und Detailseiten (redesign-v2 Tasks 7.1–7.6,
// revenuecat-fast-load-net-arr).
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/repositories/multi_project_repository.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/connectivity.dart';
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
import 'package:revenuewatch/features/common/glass.dart';
import 'package:revenuewatch/features/common/glass_switch.dart';
import 'package:revenuewatch/features/common/header.dart';
import 'package:revenuewatch/features/customers/customers_page.dart';
import 'package:revenuewatch/features/revenuecat/rc_detail_page.dart';

import '../helpers/fake_connectivity.dart';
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
    bool online = true,
    bool pending = false,
  }) async {
    await t.binding.setSurfaceSize(const Size(420, 2800));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          revenueCatRepositoryProvider.overrideWithValue(repo),
          transactionsRepositoryProvider.overrideWithValue(IdleTxRepo()),
          if (!online) connectivitySourceProvider.overrideWithValue(FakeConnectivity(online: false)),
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
    await settle(t, pending: pending);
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
    testWidgets('neun Karten mit Bezugsfenster; Umsatz 1.200 € ggü. 1.000 €', (t) async {
      final d28 = DateRange(yesterday.subtract(const Duration(days: 27)), yesterday);
      final repo = FakeRcRepo(now)
        ..valueOf = (m, b, _) => m == RcMetric.gross ? (d28.contains(b) ? 1200 / 28 : 1000 / 28) : 10;
      await pump(t, repo);
      var top = 0.0;
      for (final k in [
        'gross', 'net', 'subscriptions', 'mrr', 'arr', 'newCustomers', 'activeCustomers', 'churn', 'arpu', //
      ]) {
        expect(find.byKey(ValueKey('kpi-$k')), findsOneWidget, reason: k);
        final y = t.getTopLeft(find.byKey(ValueKey('kpi-$k'))).dy;
        expect(y, greaterThan(top), reason: 'Reihenfolge: $k');
        top = y;
      }
      // Basis von MRR und ARR: beide nennen „brutto“.
      expect(inKey('kpi-mrr', find.text('Current · gross')), findsOneWidget);
      expect(inKey('kpi-arr', find.text('Current · gross')), findsOneWidget);
      expect(inKey('kpi-subscriptions', find.text('Current')), findsOneWidget);
      expect(inKey('kpi-mrr', find.text('Monthly recurring revenue (MRR)')), findsOneWidget);
      expect(inKey('kpi-arr', find.text('Annual recurring revenue (ARR)')), findsOneWidget);
      // Aktueller Stand: kein Datum auf den Karten.
      expect(find.byKey(const ValueKey('kpi-as-of')), findsNothing);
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

  group('Karten einzeln aktualisieren', () {
    Finder loading(String kpi) => inKey('kpi-$kpi', find.byKey(const ValueKey('kpi-loading')));
    String value(WidgetTester t, String kpi) => text(t, inKey('kpi-$kpi', find.byKey(const ValueKey('kpi-value'))));

    testWidgets('Langsame Kennzahl: alle übrigen Karten sind vorher neu, nur Umsatz pro Nutzer lädt', (t) async {
      final slow = Completer<void>();
      final repo = FakeRcRepo(now)..holdMetric[RcMetric.arpu] = slow.future;
      await pump(t, repo, pending: true);
      expect(value(t, 'arpu'), '…');
      for (final k in ['mrr', 'arr', 'gross', 'net', 'subscriptions', 'newCustomers', 'activeCustomers', 'churn']) {
        expect(value(t, k), isNot('…'), reason: k);
        expect(loading(k), findsNothing, reason: k);
      }
      slow.complete();
      await settle(t);
      expect(value(t, 'arpu'), '€10.00');
      expect(loading('arpu'), findsNothing);
    });

    testWidgets('Aktuelle Werte zuerst: MRR, ARR, Abos und Aktive Kunden vor den Kurven', (t) async {
      final gate = Completer<void>();
      final repo = FakeRcRepo(now)..holdSeries = gate.future;
      await pump(t, repo, pending: true);
      expect(repo.log.first, 'overview');
      expect(repo.log.where((e) => e == 'series'), hasLength(7));
      expect(value(t, 'mrr'), '€529.38');
      expect(value(t, 'arr'), '€6,352.56');
      expect(value(t, 'subscriptions'), '68');
      expect(value(t, 'activeCustomers'), '1,103');
      expect(value(t, 'gross'), '…');
      expect(loading('mrr'), findsOneWidget); // Die Kurve fehlt noch.
      gate.complete();
      await settle(t);
      expect(value(t, 'gross'), '€280.00');
      expect(loading('mrr'), findsNothing);
    });

    testWidgets('Die Kurven warten nicht auf die Antwort der aktuellen Werte', (t) async {
      final gate = Completer<void>();
      final repo = FakeRcRepo(now)..holdOverview = gate.future;
      await pump(t, repo, pending: true);
      expect(value(t, 'gross'), '€280.00');
      expect(loading('gross'), findsNothing);
      expect(loading('mrr'), findsOneWidget);
      gate.complete();
      await settle(t);
      expect(value(t, 'mrr'), '€529.38');
      expect(loading('mrr'), findsNothing);
    });

    testWidgets('Kein zusätzlicher Abruf: sieben Reihen, je eine für MRR/ARR und Brutto/Netto', (t) async {
      final repo = FakeRcRepo(now);
      await pump(t, repo);
      expect(repo.fetches.map((f) => f.$1), [
        RcMetric.mrr,
        RcMetric.gross,
        RcMetric.subscriptions,
        RcMetric.newCustomers,
        RcMetric.activeCustomers,
        RcMetric.churn,
        RcMetric.arpu,
      ]);
    });

    testWidgets('Aktualisierung während eines laufenden Abrufs: der ältere Lauf ändert nichts mehr', (t) async {
      final clock = FakeClock(now);
      final repo = FakeRcRepo(now)..clock = clock.now;
      await pump(t, repo);
      expect(value(t, 'gross'), '€280.00');
      // Erster Lauf bleibt hängen, der zweite ebenfalls.
      final first = Completer<void>();
      final second = Completer<void>();
      repo
        ..valueOf = ((_, _, _) => 20)
        ..holdSeries = first.future;
      Future<void> refresh() => t.widget<RefreshIndicator>(find.byType(RefreshIndicator).first).onRefresh();
      unawaited(refresh());
      await settle(t, pending: true);
      expect(loading('gross'), findsOneWidget);
      repo.holdSeries = second.future;
      unawaited(refresh());
      await settle(t, pending: true);
      first.complete();
      await settle(t, pending: true);
      expect(loading('gross'), findsOneWidget, reason: 'der neuere Lauf lädt noch');
      expect(value(t, 'gross'), '€280.00');
      second.complete();
      await settle(t);
      expect(loading('gross'), findsNothing);
      expect(value(t, 'gross'), '€560.00');
    });

    testWidgets('Wiederholen einer Karte lässt den laufenden Abruf der übrigen gelten', (t) async {
      final repo = FakeRcRepo(now)..failingMetrics.add(RcMetric.churn);
      final gate = Completer<void>();
      repo.holdMetric[RcMetric.gross] = gate.future;
      await pump(t, repo, pending: true);
      repo.failingMetrics.clear();
      await t.tap(inKey('kpi-churn', find.byKey(const ValueKey('kpi-retry'))));
      await settle(t, pending: true);
      expect(value(t, 'churn'), isNot('…'));
      gate.complete();
      await settle(t);
      expect(value(t, 'gross'), '€280.00');
      expect(find.byKey(const ValueKey('kpi-loading')), findsNothing);
    });
  });

  group('Letzter Stand nach Tageswechsel', () {
    final dayBefore = now.subtract(const Duration(days: 1));
    String value(WidgetTester t, String kpi) => text(t, inKey('kpi-$kpi', find.byKey(const ValueKey('kpi-value'))));
    String? asOf(WidgetTester t, String kpi) {
      final f = inKey('kpi-$kpi', find.byKey(const ValueKey('kpi-as-of')));
      return f.evaluate().isEmpty ? null : text(t, f);
    }

    /// Gestern vollständig geladen, seither nicht mehr.
    Future<void> loadedYesterday(FakeRcRepo repo) async {
      repo.clock = () => dayBefore;
      for (final f in kpiPlan(dayBefore)) {
        await repo.fetchSeries(f.metric, f.range, f.resolution);
      }
      await repo.fetchOverview();
      repo
        ..clock = null
        ..fetches.clear()
        ..log.clear();
    }

    testWidgets('Erstes Öffnen am Morgen: Werte von gestern mit Datum, danach die aktuellen', (t) async {
      final repo = FakeRcRepo(now);
      await loadedYesterday(repo);
      final gate = Completer<void>();
      repo
        ..valueOf = ((_, _, _) => 20)
        ..overviewMrr = 600
        ..holdSeries = gate.future
        ..holdOverview = gate.future;
      await pump(t, repo, pending: true);
      expect(value(t, 'gross'), '€280.00');
      expect(inKey('kpi-gross', find.byKey(const ValueKey('delta'))), findsOneWidget);
      expect(inKey('kpi-gross', find.byKey(const ValueKey('sparkline'))), findsOneWidget);
      expect(asOf(t, 'gross'), 'Data until Aug 13');
      expect(asOf(t, 'net'), 'Data until Aug 13');
      expect(value(t, 'mrr'), '€529.38');
      expect(asOf(t, 'mrr'), 'As of Aug 14'); // Abrufdatum der aktuellen Werte
      expect(asOf(t, 'arr'), 'As of Aug 14');
      expect(asOf(t, 'churn'), isNull); // Der letzte Monat hat nicht gewechselt.
      expect(inKey('kpi-gross', find.byKey(const ValueKey('kpi-loading'))), findsOneWidget);
      expect(repo.fetches, hasLength(7)); // Churn und ARPU: gleicher Monat, aber veraltet
      gate.complete();
      await settle(t);
      expect(value(t, 'gross'), '€560.00');
      expect(value(t, 'mrr'), '€600.00');
      expect(find.byKey(const ValueKey('kpi-as-of')), findsNothing);
    });

    testWidgets('Offline am nächsten Tag: Werte von gestern bleiben mit Datum sichtbar', (t) async {
      final repo = FakeRcRepo(now);
      await loadedYesterday(repo);
      await pump(t, repo, online: false);
      expect(repo.fetches, isEmpty);
      expect(value(t, 'gross'), '€280.00');
      expect(asOf(t, 'gross'), 'Data until Aug 13');
      expect(asOf(t, 'subscriptions'), 'As of Aug 14');
      expect(find.byKey(const ValueKey('kpi-loading')), findsNothing);
    });

    testWidgets('Zwei Projekte: gestern gemeinsam, ein schnelles Projekt ändert noch nichts', (t) async {
      const alpha = IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1');
      const beta = IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2');
      final a = FakeRcPart(now, alpha);
      final b = FakeRcPart(now, beta)..valueOf = (_, _, _) => 5;
      await loadedYesterday(a);
      await loadedYesterday(b);
      final gate = Completer<void>();
      a.valueOf = (_, _, _) => 20;
      b
        ..holdSeries = gate.future
        ..holdOverview = gate.future;
      await pump(t, MultiProjectRevenueCatRepository.of([a, b]), projects: const [alpha, beta], pending: true);
      expect(value(t, 'gross'), '€420.00');
      expect(asOf(t, 'gross'), 'Data until Aug 13');
      expect(inKey('kpi-gross', find.byKey(const ValueKey('kpi-note'))), findsNothing);
      expect(value(t, 'mrr'), '€1,058.76');
      gate.complete();
      await settle(t);
      expect(value(t, 'gross'), '€700.00'); // 28 × (20 + 5)
      expect(asOf(t, 'gross'), isNull);
    });

    testWidgets('Zwei Projekte offline am nächsten Tag: gemeinsamer Stand mit Datum', (t) async {
      const alpha = IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1');
      const beta = IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2');
      final a = FakeRcPart(now, alpha);
      final b = FakeRcPart(now, beta)..valueOf = (_, _, _) => 5;
      await loadedYesterday(a);
      await loadedYesterday(b);
      await pump(t, MultiProjectRevenueCatRepository.of([a, b]), projects: const [alpha, beta], online: false);
      expect(value(t, 'gross'), '€420.00');
      expect(asOf(t, 'gross'), 'Data until Aug 13');
      expect(asOf(t, 'mrr'), 'As of Aug 14');
    });

    testWidgets('Ein Projekt fällt nach dem Tageswechsel aus: neuer Zeitraum, Teilsumme und „Veraltet“', (t) async {
      const alpha = IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1');
      const beta = IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2');
      final a = FakeRcPart(now, alpha);
      final b = FakeRcPart(now, beta)..valueOf = (_, _, _) => 5;
      await loadedYesterday(a);
      await loadedYesterday(b);
      b
        ..failSeries = true
        ..failOverview = true;
      await pump(t, MultiProjectRevenueCatRepository.of([a, b]), projects: const [alpha, beta]);
      expect(value(t, 'gross'), '€415.00'); // 28 × 10 + 27 × 5
      final note = text(t, inKey('kpi-gross', find.byKey(const ValueKey('kpi-note'))));
      expect(note, contains('without project Beta'));
      expect(note, contains('Outdated: Beta'));
      expect(asOf(t, 'gross'), isNull);
      expect(text(t, inKey('kpi-mrr', find.byKey(const ValueKey('kpi-note')))), 'Outdated: Beta');
    });
  });

  group('Netto-Karte und ARR', () {
    String value(WidgetTester t, String kpi) => text(t, inKey('kpi-$kpi', find.byKey(const ValueKey('kpi-value'))));

    testWidgets('Netto der letzten 28 Tage: 1.190 € brutto → 850 €; Modelländerung wirkt sofort, nur auf Netto', (
      t,
    ) async {
      final repo = FakeRcRepo(now)..valueOf = (_, _, _) => 1190 / 28;
      final c = await pump(t, repo);
      expect(inKey('kpi-net', find.text('Net (model)')), findsOneWidget);
      expect(value(t, 'net'), '€850.00');
      expect(inKey('kpi-net', find.byKey(const ValueKey('delta'))), findsOneWidget);
      expect(inKey('kpi-net', find.byKey(const ValueKey('sparkline'))), findsOneWidget);
      final others = {
        for (final k in ['mrr', 'arr', 'gross', 'arpu']) k: value(t, k),
      };
      final n = repo.fetches.length;
      await c.read(settingsProvider.notifier).setNetModel(const NetModel(vatPercent: 19, storeFeePercent: 30));
      await t.pump();
      expect(value(t, 'net'), '€700.00');
      for (final e in others.entries) {
        expect(value(t, e.key), e.value, reason: e.key);
      }
      await settle(t);
      expect(repo.fetches, hasLength(n));
    });

    testWidgets('Abruf für Bruttoumsatz schlägt fehl: Fehler auf Brutto und Netto, übrige Karten bleiben', (t) async {
      final repo = FakeRcRepo(now)..failingMetrics.add(RcMetric.gross);
      await pump(t, repo);
      for (final k in ['gross', 'net']) {
        expect(inKey('kpi-$k', find.text('Could not be loaded')), findsOneWidget, reason: k);
      }
      for (final k in ['mrr', 'arr', 'subscriptions', 'newCustomers', 'activeCustomers', 'churn', 'arpu']) {
        expect(inKey('kpi-$k', find.byKey(const ValueKey('kpi-value'))), findsOneWidget, reason: k);
      }
      // Wiederholen auf der Netto-Karte lädt die gemeinsame Reihe.
      repo.failingMetrics.clear();
      repo.fetches.clear();
      await t.tap(inKey('kpi-net', find.byKey(const ValueKey('kpi-retry'))));
      await settle(t);
      expect(repo.fetches.map((f) => f.$1), [RcMetric.gross]);
      expect(value(t, 'net'), isNot('…'));
      expect(value(t, 'gross'), '€280.00');
    });

    testWidgets('ARR-Karte: MRR 500 € (vor 28 Tagen 400 €) → 6.000 € mit ▲ 1.200 € (25 %)', (t) async {
      final repo = FakeRcRepo(now)
        ..overviewMrr = 500
        ..valueOf = (_, _, _) => 400;
      await pump(t, repo);
      expect(value(t, 'arr'), '€6,000.00');
      expect(text(t, inKey('kpi-arr', find.byKey(const ValueKey('delta')))), '▲ €1,200.00 (25%)');
    });

    testWidgets('Netto-Karte öffnen: Seite Umsatz mit Basis Netto, dort auf Brutto umschaltbar', (t) async {
      final c = await pump(t, FakeRcRepo(now));
      expect(c.read(settingsProvider).nav.rcDetail.basis, RcBasis.gross);
      await open(t, 'net');
      expect(t.widget<RcDetailPage>(find.byType(RcDetailPage)).metric, RcMetric.gross);
      expect(c.read(settingsProvider).nav.rcDetail.basis, RcBasis.net);
      final net = c.read(netModelProvider).apply(300)!.toStringAsFixed(2);
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€$net');
      expect(find.byKey(const ValueKey('net-label')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('inline-RcBasis.gross')));
      await settle(t);
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€300.00');
      expect(find.byKey(const ValueKey('net-label')), findsNothing);
      await t.tap(find.byTooltip('Back'));
      await settle(t);
      // Nach „Netto“ öffnet die Karte Bruttoumsatz wieder mit Brutto.
      await open(t, 'net');
      await t.tap(find.byTooltip('Back'));
      await settle(t);
      await open(t, 'gross');
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€300.00');
    });

    testWidgets('ARR-Detailseite: Kopf, Statistik, Vorperiode und Filter × 12, Reihe von MRR', (t) async {
      final repo = FakeRcRepo(now)
        ..options = const RcChartFilterOptions({
          RcFilterDimension.country: RcFilterSpec('first_country', [RcFilterValue('DE', 'Germany')]),
        })
        ..valueOf = (m, b, f) => f.isEmpty ? b.day.toDouble() : 2;
      await pump(t, repo);
      await open(t, 'arr');
      expect(find.text('Annual recurring revenue (ARR)'), findsWidgets);
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€168.00'); // 14. August × 12
      expect(find.byKey(const ValueKey('delta')), findsOneWidget);
      expect(find.byKey(const ValueKey('basis-toggle')), findsNothing);
      expect(inKey('stat-max', find.text('€372.00')), findsOneWidget); // 31 × 12
      expect(inKey('stat-min', find.text('€12.00')), findsOneWidget);
      final chart = t.widget<RevenueChart>(find.byType(RevenueChart));
      expect(chart.points.last.value, 168);
      expect(chart.previous!.last, 15 * 12); // 15. Juli
      await t.tap(find.byKey(const ValueKey('metric-info')));
      await settle(t);
      expect(inKey('info-sheet', find.textContaining('MRR × 12')), findsOneWidget);
      expect(inKey('info-sheet', find.textContaining('not a forecast')), findsOneWidget);
      Navigator.of(t.element(find.byKey(const ValueKey('info-sheet')))).pop();
      await settle(t);
      await t.tap(find.byKey(const ValueKey('filter-country')));
      await settle(t);
      await t.tap(find.byKey(const ValueKey('filter-option-DE')));
      await settle(t);
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€24.00');
      // MRR liest danach denselben Cache.
      await t.tap(find.byTooltip('Back'));
      await settle(t);
      repo.fetches.clear();
      await open(t, 'mrr');
      expect(repo.fetches, isEmpty);
      expect(text(t, find.byKey(const ValueKey('detail-head'))), '€14.00');
    });

    testWidgets('ARR exportieren: Werte × 12, Basis nennt die Berechnung aus MRR', (t) async {
      final dir = Directory.systemTemp.createTempSync('rw_csv');
      addTearDown(() => dir.deleteSync(recursive: true));
      final messenger = t.binding.defaultBinaryMessenger;
      const paths = MethodChannel('plugins.flutter.io/path_provider');
      const share = MethodChannel('dev.fluttercommunity.plus/share');
      messenger.setMockMethodCallHandler(paths, (_) async => dir.path);
      messenger.setMockMethodCallHandler(share, (_) async => 'dev.fluttercommunity.plus/share/unavailable');
      addTearDown(() {
        messenger.setMockMethodCallHandler(paths, null);
        messenger.setMockMethodCallHandler(share, null);
      });
      await pump(t, FakeRcRepo(now));
      await open(t, 'arr');
      await t.tap(find.byKey(const ValueKey('share-button')));
      await settle(t);
      final file = dir.listSync().whereType<File>().single;
      expect(file.path, contains('_arr_'));
      final lines = file.readAsStringSync().trim().split('\n');
      expect(lines, hasLength(31));
      expect(lines.last, '2026-08-14,arr,120,EUR,day,"revenuecat; arr=mrr*12",');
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
    expect(rcCsvBasis(metric: RcMetric.gross, model: model, filter: RcFilterSelection.none), 'revenuecat');
    // ARR nennt die Berechnung aus MRR.
    expect(
      rcCsvBasis(metric: RcMetric.arr, model: model, filter: RcFilterSelection.none),
      'revenuecat; arr=mrr*12',
    );
    expect(
      rcCsvBasis(
        metric: RcMetric.net,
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

  testWidgets('Detailseite: Zurück, Info und Teilen als Lite Glass, weil sie in der Liste scrollen', (t) async {
    await pump(t, FakeRcRepo(now));
    await open(t, 'gross');
    final lenses = find.descendant(
      of: find.descendant(of: find.byType(DetailHeader), matching: find.byType(RoundGlassButton)),
      matching: find.byType(LiquidGlassLens),
    );
    expect(lenses, findsNWidgets(3));
    for (final lens in t.widgetList<LiquidGlassLens>(lenses)) {
      expect(lens.style.liteGlass, isTrue);
    }
  });

  testWidgets('Vergleich: Glas-Schalter mit Beschriftung und Zustand für Screenreader', (t) async {
    final h = t.ensureSemantics();
    await pump(t, FakeRcRepo(now));
    await open(t, 'gross');
    final compare = find.byKey(const ValueKey('compare-switch'));
    await t.ensureVisible(compare);
    await t.pumpAndSettle();
    final on = t.widget<GlassSwitch>(compare).value;
    Matcher state(bool on) =>
        isSemantics(label: 'Compare: Previous period', hasToggledState: true, isToggled: on, hasTapAction: true);
    expect(t.getSemantics(compare), state(on));
    await t.tap(compare);
    await t.pumpAndSettle();
    expect(t.getSemantics(compare), state(!on));
    h.dispose();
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

/// [pending]: Ein Abruf bleibt offen, die Statuszeile dreht sich weiter
/// (`pumpAndSettle` würde nie fertig).
Future<void> settle(WidgetTester t, {bool pending = false}) async {
  Future<void> frames() async {
    if (!pending) return t.pumpAndSettle().then((_) {});
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  for (var i = 0; i < 4; i++) {
    await frames();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
  }
  await frames();
}
