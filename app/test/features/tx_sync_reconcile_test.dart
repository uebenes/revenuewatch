// Neue Käufer schneller finden: Pull-to-Refresh und der Abgleich mit der
// Echtzeit-Chart fordern einen Durchlauf der Vervollständigung an.
import 'package:dio/dio.dart' show CancelToken;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/connectivity.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/features/transactions/tx_sync_controller.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';

/// Merkt sich jeden Sync-Aufruf; alles endet sofort erfolgreich.
class RecordingTxRepo implements TransactionsRepository {
  RecordingTxRepo(this.clock);
  final FakeClock clock;
  final calls = <({bool payers, bool forceScan})>[];
  DateTime? lastPayers;

  /// Ergebnis der Vervollständigung (z. B. abgebrochen).
  TxSyncOutcome scanOutcome = TxSyncOutcome.completed;

  @override
  Future<TxCoverage> coverage() async => TxCoverage(
    lastPayers: lastPayers,
    lastComplete: null,
    complete: true,
    scanPending: false,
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
  }) async {
    calls.add((payers: payers, forceScan: forceScan));
    if (payers) {
      lastPayers = clock.now();
      return const TxSyncResult(TxSyncOutcome.completed);
    }
    return TxSyncResult(scanOutcome);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.utc(2026, 8, 15, 12);
  final day = DateTime.utc(2026, 8, 15);
  late AppDatabase db;
  late RecordingTxRepo repo;
  late ProviderContainer c;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final clock = FakeClock(now);
    repo = RecordingTxRepo(clock);
    c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        connectivitySourceProvider.overrideWithValue(FakeConnectivity()),
        transactionsRepositoryProvider.overrideWithValue(repo),
        initialSettingsProvider.overrideWithValue(
          const AppSettings(
            rc: RcConnection(projectId: 'proj', projectName: 'P', maskedKey: 'sk_…1'),
            rcStatus: SourceStatus.connected,
          ),
        ),
      ],
    );
    c.listen(onlineProvider, (_, _) {});
    c.listen(txSyncControllerProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });

  TxSyncController ctrl() => c.read(txSyncControllerProvider.notifier);

  /// Wartet, bis der Hintergrundteil (Vervollständigung) durch ist.
  Future<void> idle() async {
    for (var i = 0; i < 20 && c.read(txSyncControllerProvider).running; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  test('Pull-to-Refresh (scan): Zahler und erzwungener Durchlauf', () async {
    await ctrl().refresh(force: true, scan: true);
    await idle();
    expect(repo.calls, [(payers: true, forceScan: false), (payers: false, forceScan: true)]);
  });

  test('Öffnen ohne scan: Durchlauf nur nach Intervall (nicht erzwungen)', () async {
    await ctrl().refresh();
    await idle();
    expect(repo.calls.last, (payers: false, forceScan: false));
  });

  test('Abgebrochener erzwungener Durchlauf: Anforderung bleibt für den nächsten Lauf', () async {
    repo.scanOutcome = TxSyncOutcome.cancelled;
    await ctrl().refresh(force: true, scan: true);
    await idle();
    repo.scanOutcome = TxSyncOutcome.completed;
    await ctrl().refresh(force: true);
    await idle();
    expect(repo.calls.last, (payers: false, forceScan: true));
    await ctrl().refresh(force: true);
    await idle();
    expect(repo.calls.last, (payers: false, forceScan: false));
  });

  group('Abgleich mit der Echtzeit-Chart', () {
    test('mehr Transaktionen laut API als im Index: Durchlauf sofort', () async {
      await ctrl().reconcileToday(day: day, apiCount: 3, indexCount: 2);
      await idle();
      expect(repo.calls, [(payers: true, forceScan: false), (payers: false, forceScan: true)]);
    });

    test('Index vollständig oder API ohne Wert: nichts tun', () async {
      await ctrl().reconcileToday(day: day, apiCount: 2, indexCount: 2);
      await ctrl().reconcileToday(day: day, apiCount: 1, indexCount: 2);
      await ctrl().reconcileToday(day: day, apiCount: null, indexCount: 0);
      await idle();
      expect(repo.calls, isEmpty);
    });

    test('dauerhafte Differenz löst nur einmal aus, ein neuer Höchststand erneut', () async {
      await ctrl().reconcileToday(day: day, apiCount: 3, indexCount: 2);
      await idle();
      expect(repo.calls, hasLength(2));
      // Z. B. Web-Kauf, den der Index nicht führt: gleiche Zahl, kein neuer Lauf.
      await ctrl().reconcileToday(day: day, apiCount: 3, indexCount: 2);
      await idle();
      expect(repo.calls, hasLength(2));
      await ctrl().reconcileToday(day: day, apiCount: 4, indexCount: 2);
      await idle();
      expect(repo.calls, hasLength(4));
      // Neuer Tag: neu bewerten.
      await ctrl().reconcileToday(day: day.add(const Duration(days: 1)), apiCount: 1, indexCount: 0);
      await idle();
      expect(repo.calls, hasLength(6));
    });
  });
}
