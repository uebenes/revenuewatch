// Zahler-Aktualisierung beim Öffnen von Übersicht und RC-Übersicht (redesign-v2 Task 4.6).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/connectivity.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/shell.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';

import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';
import 'tx_sync_controller_test.dart' show ScriptedTxRepo;

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 8, 15, 12);
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
    await t.pump();
  }

  test('Auslösende Ansichten: Übersicht und RC-Übersicht, nicht Transaktionen/AdMob/Einstellungen', () {
    expect(payerRefreshView(const NavState()), isTrue);
    expect(payerRefreshView(const NavState(area: AppArea.revenueCat)), isTrue);
    expect(payerRefreshView(const NavState(area: AppArea.revenueCat, rcView: RcView.transactions)), isFalse);
    expect(payerRefreshView(const NavState(area: AppArea.adMob)), isFalse);
    expect(payerRefreshView(const NavState(area: AppArea.settings)), isFalse);
  });

  testWidgets('Öffnen startet die Zahler; kein zweiter Lauf parallel; nach 15 Minuten erneut', (t) async {
    final clock = FakeClock(now);
    final repo = ScriptedTxRepo(db, clock);
    await t.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          connectivitySourceProvider.overrideWithValue(FakeConnectivity()),
          transactionsRepositoryProvider.overrideWithValue(repo),
          revenueCatRepositoryProvider.overrideWithValue(FakeRcRepo(now)),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(
              rc: RcConnection(projectId: 'proj', projectName: 'P', maskedKey: 'sk_…1'),
              rcStatus: SourceStatus.connected,
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    int payerRuns() => repo.calls.where((c) => c.$1).length;
    expect(payerRuns(), 1);

    final c = ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
    final settings = c.read(settingsProvider.notifier);
    // Wechsel zur RC-Übersicht, während die Zahler noch laufen: kein zweiter Lauf.
    await settings.setArea(AppArea.revenueCat);
    await settle(t);
    await settings.setArea(AppArea.overview);
    await settle(t);
    expect(payerRuns(), 1);

    repo.payersGate.complete();
    await settle(t);
    // Zahler frisch: erneutes Öffnen startet nichts.
    await settings.setArea(AppArea.settings);
    await settle(t);
    await settings.setArea(AppArea.overview);
    await settle(t);
    expect(payerRuns(), 1);

    clock.advance(const Duration(minutes: 16));
    await settings.setArea(AppArea.settings);
    await settle(t);
    await settings.setArea(AppArea.revenueCat);
    await settle(t);
    expect(payerRuns(), 2);
    repo.scanGate.complete();
    await settle(t);
  });
}
