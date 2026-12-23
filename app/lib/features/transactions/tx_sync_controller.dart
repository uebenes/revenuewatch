/// Steuert den Transaktions-Sync im Vordergrund unabhängig vom sichtbaren
/// Bereich: erst die bekannten Zahler (schnell, mit Fortschritt), danach die
/// Vervollständigung der Historie, die weiterläuft, während der Nutzer die App
/// bedient. Wechselt die App in den Hintergrund, pausiert der Sync am nächsten
/// Checkpoint; dort übernimmt der Hintergrund-Task (background_sync.dart).
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/connectivity.dart';
import '../../app/providers.dart';
import '../../app/sync_policy.dart';
import '../../app/sync_status.dart';
import '../../core/errors.dart';
import '../../core/log.dart';
import '../../app/settings.dart' show SourceStatus;
import '../../repositories/repositories.dart';
import '../../sources/revenuecat/tx_sync.dart';
import '../connections/connectors.dart';
import '../rating/rating_service.dart';

class TxSyncState {
  const TxSyncState({this.running = false, this.progress, this.revision = 0});
  final bool running;
  final TxSyncProgress? progress;

  /// Erhöht sich, sobald neue Daten in der DB liegen können (Liste neu lesen).
  final int revision;

  TxSyncPhase? get phase => running ? progress?.phase : null;

  TxSyncState copyWith({bool? running, TxSyncProgress? Function()? progress, bool bump = false}) => TxSyncState(
    running: running ?? this.running,
    progress: progress == null ? this.progress : progress(),
    revision: bump ? revision + 1 : revision,
  );
}

class TxSyncController extends Notifier<TxSyncState> {
  CancelToken? _cancel;
  Future<void>? _active;
  Completer<void>? _payersDone;
  bool _payersRunning = false;

  /// Angeforderter Durchlauf der Vervollständigung für alle Projekte
  /// (Pull-to-Refresh) bzw. für einzelne (fehlende Käufe von heute); gilt für
  /// den nächsten Vervollständigungs-Schritt.
  bool _scanRequested = false;
  final Set<String> _scanProjects = {};

  /// Höchste Zahl heutiger Transaktionen laut RevenueCat, für die schon ein
  /// Durchlauf angestoßen wurde (je Projekt und UTC-Tag), damit eine dauerhafte
  /// Differenz (z. B. Web-Käufe, die der Index nicht führt) nicht ständig neu
  /// auslöst.
  final Map<String, ({String day, int count})> _reconciled = {};

  /// Laufender Sync, null im Leerlauf.
  Future<void>? get active => _active;

  @override
  TxSyncState build() {
    final life = AppLifecycleListener(onHide: pause, onResume: () => unawaited(refresh()));
    ref.onDispose(() {
      life.dispose();
      _cancel?.cancel();
    });
    // Projekte, Keys oder Währung geändert: laufenden Sync beenden; der
    // Bereich startet danach neu. Wird nur der Key eines Projekts ungültig,
    // läuft der Sync der übrigen weiter.
    ref.listen(
      settingsProvider.select(
        (s) => (
          s.rcUsable,
          s.demoMode,
          [for (final p in s.rcProjects) '${p.id}|${p.maskedKey}|${p.status == SourceStatus.historical}'].join('\n'),
          s.reportCurrency,
        ),
      ),
      (_, _) => pause(),
    );
    ref.listen(onlineProvider, (prev, next) {
      if (next.value == false) pause();
      if (prev?.value == false && next.value == true) unawaited(refresh());
    });
    return const TxSyncState();
  }

  bool get _allowed {
    final s = ref.read(settingsProvider);
    return s.rcUsable && !s.demoMode && ref.isOnline && ref.read(transactionsRepositoryProvider) != null;
  }

  /// Pausiert einen laufenden Sync am nächsten Checkpoint.
  void pause() => _cancel?.cancel();

  /// Aktualisiert die Zahler, wenn sie veraltet sind ([force]: immer), und
  /// setzt danach die Vervollständigung fort. [scan]: Vervollständigung
  /// unabhängig vom Intervall durchlaufen, damit neue Käufer erscheinen.
  /// Die Future endet, sobald die Zahler aktuell sind – nicht erst nach der
  /// Vervollständigung.
  /// [projects] beschränkt Zahler und angeforderten Durchlauf auf diese Projekte.
  Future<void> refresh({bool force = false, bool scan = false, Set<String>? projects}) async {
    if (!_allowed) return;
    if (scan) {
      if (projects == null) {
        _scanRequested = true;
      } else {
        _scanProjects.addAll(projects);
      }
    }
    final repo = ref.read(transactionsRepositoryProvider)!;
    final cov = await repo.coverage();
    final payersDue = force || isStale(cov.lastPayers, ref.read(clockProvider).now(), rcFreshness);
    if (_active != null) {
      if (!payersDue || _payersRunning) return _payersDone?.future;
      // Vervollständigung läuft: unterbrechen und die Zahler vorziehen.
      pause();
      await _active;
      if (!_allowed) return;
    }
    final done = _payersDone = Completer<void>();
    final run = _active = _run(payersDue, projects);
    unawaited(run.whenComplete(() => _active = null));
    return done.future;
  }

  /// Abgleich mit der Echtzeit-Chart: Meldet RevenueCat für ein Projekt heute
  /// mehr Transaktionen als der Index führt, fehlt ein Kauf – meist von einem
  /// neuen Käufer, den nur die Vervollständigung findet. Dann dieses Projekt
  /// sofort aktualisieren, höchstens einmal je neuem Höchststand.
  Future<void> reconcileToday(List<RcTodayCount> counts) async {
    final due = <String>{};
    for (final c in counts) {
      final api = c.api;
      if (api == null || api <= c.index) continue;
      final key = c.day.toIso8601String().substring(0, 10);
      final last = _reconciled[c.project];
      if (last != null && last.day == key && last.count >= api) continue;
      _reconciled[c.project] = (day: key, count: api);
      due.add(c.project);
    }
    if (due.isEmpty) return;
    final single = ref.read(settingsProvider).rcProjects.length <= 1;
    await refresh(force: true, scan: true, projects: single ? null : due);
  }

  /// Eine Phase für alle ([projects] null) oder nacheinander für einzelne Projekte.
  Future<TxSyncResult> _phase(
    TransactionsRepository repo,
    Set<String>? projects, {
    required bool payers,
    bool forceScan = false,
    required CancelToken cancel,
    required void Function(TxSyncProgress) onProgress,
  }) async {
    if (projects == null) {
      return repo.sync(payers: payers, scan: !payers, forceScan: forceScan, cancel: cancel, onProgress: onProgress);
    }
    final errors = <String, SourceException>{};
    var completed = false;
    for (final id in projects) {
      final r = await repo.sync(
        payers: payers,
        scan: !payers,
        forceScan: forceScan,
        cancel: cancel,
        onProgress: onProgress,
        project: id,
      );
      errors.addAll(r.errors);
      if (r.outcome == TxSyncOutcome.completed) {
        completed = true;
      } else if (r.outcome != TxSyncOutcome.failed || r.error?.kind == ErrorKind.network) {
        return r;
      }
    }
    return TxSyncResult(
      completed || errors.isEmpty ? TxSyncOutcome.completed : TxSyncOutcome.failed,
      error: completed ? null : errors.values.firstOrNull,
      errors: errors,
    );
  }

  /// Autorisierungsfehler betreffen nur ihr Projekt.
  Future<void> _markRejected(TxSyncResult r) async {
    var errors = r.errors;
    if (errors.isEmpty && r.error != null) {
      final projects = ref.read(settingsProvider).rcProjects;
      if (projects.length == 1) errors = {projects.single.id: r.error!};
    }
    await ref.read(rcConnectorProvider).markRejected(errors);
  }

  Future<void> _run(bool payersDue, Set<String>? projects) async {
    var repo = ref.read(transactionsRepositoryProvider)!;
    final cancel = _cancel = CancelToken();
    final status = ref.read(syncStatusProvider.notifier);
    final rating = ref.read(ratingServiceProvider);
    void onProgress(TxSyncProgress p) => state = state.copyWith(progress: () => p, bump: true);
    state = state.copyWith(running: true, progress: () => null);
    try {
      if (payersDue) {
        _payersRunning = true;
        final r = await status.trackResult(
          DataSource.revenueCat,
          () => _phase(repo, projects, payers: true, cancel: cancel, onProgress: onProgress),
          (r) => r.outcome == TxSyncOutcome.failed
              ? (r.error?.kind ?? ErrorKind.unknown)
              : r.errors.values.firstOrNull?.kind,
        );
        _payersRunning = false;
        _payersDone?.complete();
        await _markRejected(r);
        if (r.outcome == TxSyncOutcome.completed && r.errors.isEmpty) {
          await rating.realFetchSucceeded();
        } else if (r.outcome != TxSyncOutcome.locked) {
          rating.sessionError();
        }
        if (r.outcome != TxSyncOutcome.completed) return;
      } else {
        _payersDone?.complete();
      }
      if (cancel.isCancelled || !_allowed) return;
      // Projekte mit gerade abgelehntem Key auslassen.
      repo = ref.read(transactionsRepositoryProvider)!;
      final wasComplete = (await repo.coverage()).complete;
      final forceScan = _scanRequested;
      final requested = forceScan ? <String>{} : {..._scanProjects};
      _scanRequested = false;
      _scanProjects.clear();
      var r = requested.isEmpty
          ? null
          : await _phase(repo, requested, payers: false, forceScan: true, cancel: cancel, onProgress: onProgress);
      if (r != null) await _markRejected(r);
      if (r == null || r.outcome == TxSyncOutcome.completed || r.outcome == TxSyncOutcome.failed) {
        final done = r;
        r = await repo.sync(payers: false, forceScan: forceScan, cancel: cancel, onProgress: onProgress);
        await _markRejected(r);
        // Angeforderte Projekte sind bereits durchlaufen.
        if (done?.outcome != TxSyncOutcome.failed) requested.clear();
      }
      // Unterbrochen: die Anforderung gilt für den nächsten Lauf weiter.
      if (forceScan && r.outcome != TxSyncOutcome.completed) _scanRequested = true;
      if (r.outcome != TxSyncOutcome.completed) _scanProjects.addAll(requested);
      if (r.outcome == TxSyncOutcome.failed) AppLog.error('Vervollständigung', r.error?.kind.name ?? 'unknown');
      // Die erste vollständig geprüfte Historie ist ein positiver Moment –
      // aber nur, wenn die Liste gerade sichtbar ist.
      if (r.outcome == TxSyncOutcome.completed &&
          !wasComplete &&
          ref.read(settingsProvider).transactionsVisible &&
          (await repo.coverage()).complete) {
        await rating.positiveMoment();
      }
    } catch (e) {
      // Provider während des Laufs verworfen (App beendet): nichts zu melden.
      if (ref.mounted) AppLog.error('Transaktions-Sync', e);
    } finally {
      _payersRunning = false;
      if (!(_payersDone?.isCompleted ?? true)) _payersDone!.complete();
      if (identical(_cancel, cancel)) _cancel = null;
      if (ref.mounted) state = state.copyWith(running: false, progress: () => null, bump: true);
    }
  }
}

final txSyncControllerProvider = NotifierProvider<TxSyncController, TxSyncState>(TxSyncController.new);
