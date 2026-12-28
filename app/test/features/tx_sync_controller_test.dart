import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/connectivity.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/features/transactions/tx_sync_controller.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';
import 'transactions_screen_test.dart' show txRow;

/// Liest aus der echten DAO; der Sync wird über Gates vom Test gesteuert.
class ScriptedTxRepo implements TransactionsRepository {
  ScriptedTxRepo(AppDatabase db, this.clock) : dao = TxDao(db, 'proj');
  final TxDao dao;
  final FakeClock clock;
  final payersGate = Completer<void>();
  final scanGate = Completer<void>();
  final calls = <(bool payers, bool scan)>[];
  CancelToken? scanCancel;
  DateTime? lastPayers;

  @override
  Future<List<TxRow>> page(TxFilter filter, {int offset = 0, int limit = 50}) =>
      dao.page(filter, offset: offset, limit: limit);
  @override
  Future<List<TxDayGroup>> dayGroups(TxFilter filter) => dao.dayGroups(filter);
  @override
  Future<TxAggregate> total(TxFilter filter) => dao.total(filter);
  @override
  Future<TxFacets> facets({String? project}) => dao.facets();
  @override
  Future<TxRow?> detail(String publicId, {String? project}) => dao.byPublicId(publicId);
  @override
  Future<TxCoverage> coverage() async => TxCoverage(
    lastPayers: lastPayers,
    lastComplete: null,
    complete: false,
    scanPending: true,
    scanChecked: 0,
    scanListed: 0,
    running: false,
  );

  @override
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
    Set<String>? projects,
  }) async {
    calls.add((payers, scan));
    if (payers) {
      // Erster Zahler fertig, zweiter noch offen.
      await dao.upsertAll([txRow('payer1', '2026-08-15')]);
      onProgress?.call(const TxSyncProgress(phase: TxSyncPhase.payers, done: 1, total: 2, listingComplete: true));
      await payersGate.future;
      lastPayers = clock.now();
      return const TxSyncResult(TxSyncOutcome.completed);
    }
    scanCancel = cancel;
    await dao.upsertAll([txRow('found1', '2026-08-14')]);
    onProgress?.call(const TxSyncProgress(phase: TxSyncPhase.scan, done: 1200, total: 1300));
    await Future.any([scanGate.future, if (cancel != null) cancel.whenCancel]);
    if (cancel?.isCancelled ?? false) return const TxSyncResult(TxSyncOutcome.cancelled);
    return const TxSyncResult(TxSyncOutcome.completed);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

/// Wie [ScriptedTxRepo], aber mit Vervollständigung über die Audience-Abfrage
/// bzw. im Rückfall ohne Audiences-Berechtigung.
class AudienceTxRepo extends ScriptedTxRepo {
  AudienceTxRepo(super.db, super.clock, {required this.forbidden});
  final bool forbidden;

  @override
  Future<TxCoverage> coverage() async => TxCoverage(
    lastPayers: lastPayers,
    lastComplete: null,
    complete: false,
    scanPending: true,
    scanChecked: 0,
    scanListed: 0,
    running: false,
    countsPayers: !forbidden,
    audienceForbidden: forbidden,
  );

  @override
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
    Set<String>? projects,
  }) async {
    calls.add((payers, scan));
    if (payers) {
      lastPayers = clock.now();
      return const TxSyncResult(TxSyncOutcome.completed);
    }
    scanCancel = cancel;
    onProgress?.call(TxSyncProgress(phase: TxSyncPhase.scan, done: 120, total: 300, countsPayers: !forbidden));
    await Future.any([scanGate.future, if (cancel != null) cancel.whenCancel]);
    return const TxSyncResult(TxSyncOutcome.completed);
  }
}

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 8, 15, 12);
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 800)); // gedrosseltes Neuladen
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    await t.pump();
  }

  Finder tile(String id) => find.byKey(ValueKey('tx-${publicTxId('app_store', id)}'));

  testWidgets('Liste füllt sich während des Syncs; Zahler zuerst, Vervollständigung läuft weiter und pausiert im '
      'Hintergrund', (t) async {
    final clock = FakeClock(now);
    final repo = ScriptedTxRepo(db, clock);
    await t.binding.setSurfaceSize(const Size(420, 2000));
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
              nav: NavState(area: AppArea.revenueCat, rcView: RcView.transactions),
              rcProjects: [IncludedProject(id: 'proj', name: 'P', maskedKey: 'sk_…1', status: SourceStatus.connected)],
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);

    // Zahler-Phase läuft noch, der erste Treffer ist schon sichtbar.
    expect(repo.calls, [(true, false)]);
    expect(tile('payer1'), findsOneWidget);
    expect(find.byKey(const ValueKey('tx-progress')), findsOneWidget);
    expect(find.text('Updating paying customers · 1 of 2'), findsOneWidget);

    // Zahler fertig: Vervollständigung startet selbständig, die Liste wächst weiter.
    repo.payersGate.complete();
    await settle(t);
    expect(repo.calls, [(true, false), (false, true)]);
    expect(find.byKey(const ValueKey('tx-progress')), findsNothing);
    expect(tile('found1'), findsOneWidget);
    expect(find.text('Completing history in the background · 1,200 customers checked'), findsOneWidget);
    final c = ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
    expect(c.read(txSyncControllerProvider).phase, TxSyncPhase.scan);

    // App in den Hintergrund: am nächsten Checkpoint pausieren.
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await settle(t);
    expect(repo.scanCancel!.isCancelled, isTrue);
    expect(c.read(txSyncControllerProvider).running, isFalse);

    // Zurück: Zahler sind frisch, nur die Vervollständigung wird fortgesetzt.
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(t);
    expect(repo.calls.last, (false, true));
    repo.scanGate.complete();
    await settle(t);
    expect(c.read(txSyncControllerProvider).running, isFalse);
  });

  Future<AudienceTxRepo> pumpAudience(WidgetTester t, {required bool forbidden}) async {
    final repo = AudienceTxRepo(db, FakeClock(now), forbidden: forbidden);
    await t.binding.setSurfaceSize(const Size(420, 2000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(repo.clock),
          connectivitySourceProvider.overrideWithValue(FakeConnectivity()),
          transactionsRepositoryProvider.overrideWithValue(repo),
          revenueCatRepositoryProvider.overrideWithValue(FakeRcRepo(now)),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(
              nav: NavState(area: AppArea.revenueCat, rcView: RcView.transactions),
              rcProjects: [IncludedProject(id: 'proj', name: 'P', maskedKey: 'sk_…1', status: SourceStatus.connected)],
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    return repo;
  }

  testWidgets('Noch kein vollständiger Durchlauf: Fortschritt in geprüften Zahlern, kein Hinweis', (t) async {
    final repo = await pumpAudience(t, forbidden: false);
    expect(find.text('Completing history in the background · 120 paying customers checked'), findsOneWidget);
    expect(find.byKey(const ValueKey('tx-audience-hint')), findsNothing);
    repo.scanGate.complete();
    await settle(t);
  });

  testWidgets('Rückfall wegen fehlender Berechtigung: Fortschritt in Kunden und Hinweis', (t) async {
    final repo = await pumpAudience(t, forbidden: true);
    expect(find.text('Completing history in the background · 120 customers checked'), findsOneWidget);
    expect(find.byKey(const ValueKey('tx-audience-hint')), findsOneWidget);
    expect(find.textContaining('With Audiences read access'), findsOneWidget);
    repo.scanGate.complete();
    await settle(t);
  });
}
