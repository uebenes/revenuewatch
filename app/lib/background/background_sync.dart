/// Hintergrund-Aktualisierung (data-sync, design D15): periodischer
/// workmanager-Task (etwa stündlich, nur mit Netzwerk). Aktualisiert die
/// RevenueCat-Übersicht, macht einen Transaktions-Quick-Sync und lädt neue
/// AdMob-Tage – nie einen Full-Sync. Zeitbudget etwa 25 Sekunden.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:workmanager/workmanager.dart';

import '../app/providers.dart';
import '../app/settings.dart';
import '../core/errors.dart';
import '../core/log.dart';
import '../data/database.dart';
import '../sources/revenuecat/tx_sync.dart';

/// Eindeutiger Name und (unter iOS) BGTask-Kennung; muss mit Info.plist und
/// AppDelegate übereinstimmen.
const backgroundTaskId = 'dev.revenuewatch.revenuewatch.refresh';
const backgroundDebugTaskId = 'dev.revenuewatch.revenuewatch.refresh.debug';
const backgroundBudget = Duration(seconds: 25);

@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, input) async {
    WidgetsFlutterBinding.ensureInitialized();
    final db = AppDatabase.open();
    try {
      await runBackgroundSync(db: db);
    } catch (e) {
      AppLog.error('Hintergrund-Sync', e.runtimeType);
    } finally {
      await db.close();
    }
    // Immer „erledigt“: Ein ausgelassener Lauf wird im Vordergrund nachgeholt.
    return true;
  });
}

/// Ergebnis eines Laufs (für Tests und Debug-Ausgabe).
class BackgroundRunReport {
  final List<String> done = [];
  final List<String> skipped = [];
  bool timedOut = false;

  @override
  String toString() => 'done=$done skipped=$skipped timedOut=$timedOut';
}

/// Führt einen Hintergrundlauf aus. [overrides] erlaubt Tests, Netzwerk und
/// Uhr zu ersetzen.
Future<BackgroundRunReport> runBackgroundSync({
  required AppDatabase db,
  List<Override> overrides = const [],
  Duration budget = backgroundBudget,
}) async {
  final report = BackgroundRunReport();
  final settings = await SettingsStore(db).load();
  if (!settings.backgroundSync) {
    report.skipped.add('disabled');
    return report;
  }
  if (settings.demoMode) {
    report.skipped.add('demo');
    return report;
  }
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(settings),
      ...overrides,
    ],
  );
  try {
    Future<void> step(String name, bool enabled, Future<void> Function() job) async {
      if (!enabled) {
        report.skipped.add(name);
        return;
      }
      try {
        await job();
        report.done.add(name);
      } on SourceException catch (e) {
        // Autorisierung im Hintergrund nur still: kein Dialog, keine Statusänderung.
        // Der Vordergrund entscheidet beim nächsten Start („Erneut verbinden“).
        report.skipped.add('$name:${e.kind.name}');
      }
    }

    final run = () async {
      final rc = container.read(revenueCatRepositoryProvider);
      await step('rc-overview', settings.rcUsable && rc != null, () => rc!.fetchOverview());
      final tx = container.read(transactionsRepositoryProvider);
      await step('tx-quick', settings.rcUsable && tx != null, () async {
        final r = await tx!.sync(TxSyncMode.quick); // nie Full-Sync im Hintergrund
        if (r.error != null) throw r.error!;
      });
      final ad = container.read(adMobRepositoryProvider);
      await step('admob-recent', settings.adMobUsable && ad != null, () => ad!.refresh());
    }();
    await run.timeout(
      budget,
      onTimeout: () {
        report.timedOut = true;
      },
    );
  } finally {
    container.dispose();
  }
  return report;
}

/// Plant oder entfernt den periodischen Task gemäß Einstellung.
class BackgroundScheduler {
  const BackgroundScheduler();

  Future<void> initialize() => Workmanager().initialize(backgroundDispatcher);

  Future<void> apply({required bool enabled}) async {
    try {
      if (enabled) {
        await Workmanager().registerPeriodicTask(
          backgroundTaskId,
          backgroundTaskId,
          frequency: const Duration(hours: 1),
          constraints: Constraints(networkType: NetworkType.connected),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        );
      } else {
        await Workmanager().cancelByUniqueName(backgroundTaskId);
      }
    } catch (e) {
      AppLog.error('Hintergrund-Sync planen', e.runtimeType);
    }
  }

  /// Debug-Auslöser: führt den Task einmalig sofort über das System aus.
  Future<void> runOnceNow() => Workmanager().registerOneOffTask(
    backgroundDebugTaskId,
    backgroundTaskId,
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingWorkPolicy.replace,
  );
}

final backgroundSchedulerProvider = Provider<BackgroundScheduler?>((ref) => null);
