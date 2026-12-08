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
          connectivitySourceProvider.overrideWithValue(net),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              area: area,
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
    expect(find.byKey(const ValueKey('offline-line')), findsWidgets);
    expect(find.textContaining('Offline – as of'), findsWidgets);
    expect(find.text('Could not load the chart.'), findsNothing); // kein Fehler

    net.set(true);
    await settle(t);
    expect(repo.fetches, isNotEmpty);
    expect(find.byKey(const ValueKey('offline-line')), findsNothing);
    expect(find.byKey(const ValueKey('asof-line')), findsWidgets);
  });

  testWidgets('Transaktionen offline: keine Sync-Schaltflächen, Offline-Hinweis', (t) async {
    final net = FakeConnectivity(online: false);
    await pump(t, FakeRcRepo(now), net, AppArea.transactions);
    expect(find.byKey(const ValueKey('tx-quick')), findsNothing);
    expect(find.byKey(const ValueKey('offline-line')), findsOneWidget);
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
