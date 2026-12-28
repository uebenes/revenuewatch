/// Hintergrund-Aktualisierung (data-sync, design D15): periodischer
/// workmanager-Task (etwa stündlich, nur mit Netzwerk). Aktualisiert die
/// RevenueCat-Übersicht, lädt neue AdMob-Tage, aktualisiert die heutigen Käufe
/// und die bekannten zahlenden Kunden (zusammen höchstens die halbe Restzeit) und setzt mit der übrigen
/// Zeit die Vervollständigung der Transaktionshistorie fort – über die
/// Audience-Abfrage mit Checkpoint je Fenster bzw. Zahler-Block, im Rückfall
/// über die Kundenliste (audience-based-payer-sync D8).
/// Zeitbudget: iOS etwa 25 Sekunden (BGAppRefresh), Android 4 Minuten
/// (WorkManager erlaubt bis zu 10).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:workmanager/workmanager.dart';

import '../app/providers.dart';
import '../app/rc_migration.dart';
import '../app/settings.dart';
import '../core/errors.dart';
import '../core/log.dart';
import '../data/database.dart';
import '../repositories/real_repositories.dart' show stableSorted;
import '../repositories/repositories.dart';

/// Eindeutiger Name und (unter iOS) BGTask-Kennung; muss mit Info.plist und
/// AppDelegate übereinstimmen.
const backgroundTaskId = 'org.smartdeer.revenuewatch.refresh';
const backgroundDebugTaskId = 'org.smartdeer.revenuewatch.refresh.debug';
Duration get backgroundBudget => Platform.isIOS ? const Duration(seconds: 25) : const Duration(minutes: 4);

/// Reserve zwischen Ende des Transaktions-Syncs und Ablauf des Budgets.
const _budgetReserve = Duration(seconds: 3);

@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, input) async {
    WidgetsFlutterBinding.ensureInitialized();
    final db = AppDatabase.open();
    try {
      await runBackgroundSync(db: db);
    } catch (e) {
      AppLog.error('Hintergrund-Sync', e);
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
  Duration? budget,
}) async {
  final limit = budget ?? backgroundBudget;
  final report = BackgroundRunReport();
  // Update einer bestehenden Installation: Der erste Start nach dem Update
  // kann ein Hintergrundlauf sein.
  final setup = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db), ...overrides]);
  try {
    await migrateRcConnection(db, setup.read(secretStoreProvider));
  } finally {
    setup.dispose();
  }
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

    final clock = container.read(clockProvider);
    final deadline = clock.now().add(limit - _budgetReserve);
    final run = () async {
      final rc = container.read(revenueCatRepositoryProvider);
      await step('rc-overview', settings.rcUsable && rc != null, () => _refreshOverviews(rc!));
      final ad = container.read(adMobRepositoryProvider);
      await step('admob-recent', settings.adMobUsable && ad != null, () => ad!.refresh());
      // Zuletzt, weil er die restliche Zeit nutzt; endet am Checkpoint vor [deadline].
      final tx = container.read(transactionsRepositoryProvider);
      await step('tx', settings.rcUsable && tx != null, () async {
        // Höchstens die halbe Restzeit für die Zahler, damit die
        // Vervollständigung auch mit kurzem Budget (iOS) vorankommt.
        final now = clock.now();
        final half = now.add(deadline.difference(now) ~/ 2);
        final payers = await tx!.sync(scan: false, deadline: half);
        if (payers.error != null) throw payers.error!;
        final scan = await tx.sync(payers: false, deadline: deadline);
        if (scan.error != null) throw scan.error!;
      });
    }();
    await run.timeout(
      limit,
      onTimeout: () {
        report.timedOut = true;
      },
    );
  } finally {
    container.dispose();
  }
  return report;
}

/// RevenueCat-Zusammenfassungen nacheinander, ältester Stand zuerst, damit bei
/// knappem Budget kein Projekt dauerhaft übergangen wird. Der Fehler eines
/// Projekts hält die übrigen nicht auf; scheitern alle, gilt der erste.
Future<void> _refreshOverviews(RevenueCatRepository rc) async {
  final never = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  final order = [
    for (final p in rc.projects)
      if (p.usable) (p.id, (await rc.cachedOverview(project: p.id))?.fetchedAt ?? never),
  ];
  SourceException? first;
  var ok = false;
  for (final (id, _) in stableSorted(order, (a, b) => a.$2.compareTo(b.$2))) {
    try {
      await rc.fetchOverview(project: id);
      ok = true;
    } on SourceException catch (e) {
      AppLog.error('Hintergrund-Abruf eines Projekts', e);
      first ??= e;
    }
  }
  if (!ok && first != null) throw first;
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
      AppLog.error('Hintergrund-Sync planen', e);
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
