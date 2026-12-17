import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/connectivity.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/sync_status.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/data/database.dart';

import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

void main() {
  final now = DateTime.utc(2026, 8, 15, 12);
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    await t.pumpAndSettle();
  }

  Future<ProviderContainer> pump(
    WidgetTester t,
    FakeRcRepo repo,
    FakeConnectivity net,
    AppArea area, {
    bool tx = false,
    FakeClock? clock,
  }) async {
    await t.binding.setSurfaceSize(const Size(420, 1400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock ?? FakeClock(now)),
          revenueCatRepositoryProvider.overrideWithValue(repo),
          transactionsRepositoryProvider.overrideWithValue(IdleTxRepo()),
          connectivitySourceProvider.overrideWithValue(net),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              nav: area == AppArea.revenueCat && tx
                  ? const NavState(area: AppArea.revenueCat, rcView: RcView.transactions)
                  : NavState(area: area),
              rc: const RcConnection(projectId: 'p', projectName: 'P', maskedKey: 'sk_…1'),
              rcStatus: SourceStatus.connected,
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  testWidgets('Flugmodus: gecachte Werte mit „Offline – Stand“, kein Abruf; online wird nachgeholt', (t) async {
    final repo = FakeRcRepo(now);
    // Cache aus einem früheren Abruf.
    await t.runAsync(() async {
      await repo.fetchOverview();
    });
    final net = FakeConnectivity(online: false);
    await pump(t, repo, net, AppArea.revenueCat);
    expect(repo.fetches, isEmpty);
    expect(find.text('€529.38'), findsOneWidget); // gecachte Übersicht sichtbar
    // Meta-Zeile im Kopf: offline mit Stand; keine Fehlerkarten.
    expect(find.byKey(const ValueKey('meta-offline')), findsOneWidget);
    expect(find.byKey(const ValueKey('kpi-retry')), findsNothing);

    net.set(true);
    await settle(t);
    expect(repo.fetches, isNotEmpty);
    expect(find.byKey(const ValueKey('meta-offline')), findsNothing);
    expect(find.byKey(const ValueKey('meta-fresh')), findsOneWidget);
  });

  testWidgets('Transaktionen offline: kein Sync, Offline-Hinweis', (t) async {
    final net = FakeConnectivity(online: false);
    await pump(t, FakeRcRepo(now), net, AppArea.revenueCat, tx: true);
    expect(find.byKey(const ValueKey('tx-progress')), findsNothing);
    expect(find.byKey(const ValueKey('meta-offline')), findsOneWidget);
  });

  testWidgets('Sync-Status in den Einstellungen: letzter Abruf und letzter Fehler', (t) async {
    final repo = FakeRcRepo(now);
    final clock = FakeClock(now);
    final c = await pump(t, repo, FakeConnectivity(), AppArea.revenueCat, clock: clock);
    final ok = c.read(syncStatusProvider)[DataSource.revenueCat]!;
    expect(ok.lastOk, now);
    expect(ok.failedLast, isFalse);

    repo.failSeries = true;
    clock.advance(const Duration(minutes: 1));
    await t.fling(find.byType(Scrollable).first, const Offset(0, 400), 1000);
    await settle(t);
    final failed = c.read(syncStatusProvider)[DataSource.revenueCat]!;
    expect(failed.lastError, ErrorKind.server);
    expect(failed.failedLast, isTrue);

    await c.read(settingsProvider.notifier).setArea(AppArea.settings);
    await settle(t);
    await t.tap(find.byKey(const ValueKey('settings-rc')));
    await settle(t);
    expect(find.byKey(const ValueKey('sync-status-revenueCat')), findsOneWidget);
    expect(find.textContaining('Last error: Server'), findsOneWidget);
    // Persistiert über einen Neustart.
    final stored = await t.runAsync(() => db.getSetting('sync_status_revenueCat'));
    expect(SourceSync.fromJson(stored).lastError, ErrorKind.server);
  });
}
