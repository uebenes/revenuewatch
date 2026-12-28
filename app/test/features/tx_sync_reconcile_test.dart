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

  /// Projekte je Aufruf (null = alle).
  final scopes = <Set<String>?>[];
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
    Set<String>? projects,
  }) async {
    calls.add((payers: payers, forceScan: forceScan));
    scopes.add(projects?.toSet()); // Kopie: Der Aufrufer leert seine Menge.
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
            rcProjects: [IncludedProject(id: 'proj', name: 'P', maskedKey: 'sk_…1', status: SourceStatus.connected)],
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

  RcTodayCount count(int? api, int index, {DateTime? day, String project = 'proj'}) =>
      RcTodayCount(project: project, day: day ?? DateTime.utc(2026, 8, 15), api: api, index: index);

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
      await ctrl().reconcileToday([count(3, 2)]);
      await idle();
      expect(repo.calls, [(payers: true, forceScan: false), (payers: false, forceScan: true)]);
    });

    test('Index vollständig oder API ohne Wert: nichts tun', () async {
      await ctrl().reconcileToday([count(2, 2)]);
      await ctrl().reconcileToday([count(1, 2)]);
      await ctrl().reconcileToday([count(null, 0)]);
      await idle();
      expect(repo.calls, isEmpty);
    });

    test('dauerhafte Differenz löst nur einmal aus, ein neuer Höchststand erneut', () async {
      await ctrl().reconcileToday([count(3, 2)]);
      await idle();
      expect(repo.calls, hasLength(2));
      // Z. B. Web-Kauf, den der Index nicht führt: gleiche Zahl, kein neuer Lauf.
      await ctrl().reconcileToday([count(3, 2)]);
      await idle();
      expect(repo.calls, hasLength(2));
      await ctrl().reconcileToday([count(4, 2)]);
      await idle();
      expect(repo.calls, hasLength(4));
      // Neuer Tag: neu bewerten.
      await ctrl().reconcileToday([count(1, 0, day: day.add(const Duration(days: 1)))]);
      await idle();
      expect(repo.calls, hasLength(6));
    });
  });

  group('Mehrere Projekte', () {
    setUp(() async {
      await c
          .read(settingsProvider.notifier)
          .updateProjects(
            (_) => const [
              IncludedProject(id: 'a', name: 'A', maskedKey: 'sk_…1'),
              IncludedProject(id: 'b', name: 'B', maskedKey: 'sk_…2'),
            ],
          );
    });

    test('Differenz nur in einem Projekt: nur dieses wird vorgezogen', () async {
      await ctrl().reconcileToday([count(3, 3, project: 'a'), count(3, 2, project: 'b')]);
      await idle();
      expect(repo.scopes, [{'b'}, {'b'}, null]);
      expect(repo.calls, [
        (payers: true, forceScan: false),
        (payers: false, forceScan: true),
        // Danach die übliche Vervollständigung aller Projekte.
        (payers: false, forceScan: false),
      ]);
    });

    test('Dauerhafte Differenz: Auslöse-Stand je Projekt und UTC-Tag', () async {
      await ctrl().reconcileToday([count(3, 2, project: 'b')]);
      await idle();
      final n = repo.calls.length;
      await ctrl().reconcileToday([count(3, 2, project: 'b')]);
      await idle();
      expect(repo.calls, hasLength(n));
      // Dieselbe Zahl in einem anderen Projekt ist eine neue Differenz.
      await ctrl().reconcileToday([count(3, 2, project: 'a'), count(3, 2, project: 'b')]);
      await idle();
      expect(repo.scopes.skip(n), [{'a'}, {'a'}, null]);
    });
  });
}
