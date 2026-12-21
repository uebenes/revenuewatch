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

  /// Angeforderter Durchlauf der Vervollständigung (Pull-to-Refresh,
  /// fehlende Käufe von heute); gilt für den nächsten Vervollständigungs-Schritt.
  bool _scanRequested = false;

  /// Höchste Zahl heutiger Transaktionen laut RevenueCat, für die schon ein
  /// Durchlauf angestoßen wurde (je UTC-Tag), damit eine dauerhafte Differenz
  /// (z. B. Web-Käufe, die der Index nicht führt) nicht ständig neu auslöst.
  ({String day, int count})? _reconciled;

  @override
  TxSyncState build() {
    final life = AppLifecycleListener(onHide: pause, onResume: () => unawaited(refresh()));
    ref.onDispose(() {
      life.dispose();
      _cancel?.cancel();
    });
    // Projekt, Key-Status oder Währung geändert: laufenden Sync beenden; der
    // Bereich startet danach neu.
    ref.listen(
      settingsProvider.select((s) => (s.rcStatus, s.demoMode, s.rc?.projectId, s.reportCurrency)),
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
  Future<void> refresh({bool force = false, bool scan = false}) async {
    if (!_allowed) return;
    if (scan) _scanRequested = true;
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
    final run = _active = _run(payersDue);
    unawaited(run.whenComplete(() => _active = null));
    return done.future;
  }

  /// Abgleich mit der Echtzeit-Chart: Meldet RevenueCat für heute mehr
  /// Transaktionen ([apiCount]) als der Index führt ([indexCount]), fehlt ein
  /// Kauf – meist von einem neuen Käufer, den nur die Vervollständigung findet.
  /// Dann sofort aktualisieren, höchstens einmal je neuem Höchststand.
  Future<void> reconcileToday({required DateTime day, required int? apiCount, required int indexCount}) async {
    if (apiCount == null || apiCount <= indexCount) return;
    final key = day.toIso8601String().substring(0, 10);
    final last = _reconciled;
    if (last != null && last.day == key && last.count >= apiCount) return;
    _reconciled = (day: key, count: apiCount);
    await refresh(force: true, scan: true);
  }

  Future<void> _run(bool payersDue) async {
    final repo = ref.read(transactionsRepositoryProvider)!;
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
          () => repo.sync(scan: false, cancel: cancel, onProgress: onProgress),
          (r) => r.outcome == TxSyncOutcome.failed ? (r.error?.kind ?? ErrorKind.unknown) : null,
        );
        _payersRunning = false;
        _payersDone?.complete();
        if (r.error?.isAuthorization ?? false) await ref.read(rcConnectorProvider).markReauthRequired();
        if (r.outcome == TxSyncOutcome.completed) {
          await rating.realFetchSucceeded();
        } else if (r.outcome != TxSyncOutcome.locked) {
          rating.sessionError();
        }
        if (r.outcome != TxSyncOutcome.completed) return;
      } else {
        _payersDone?.complete();
      }
      if (cancel.isCancelled || !_allowed) return;
      final wasComplete = (await repo.coverage()).complete;
      final forceScan = _scanRequested;
      _scanRequested = false;
      final r = await repo.sync(payers: false, forceScan: forceScan, cancel: cancel, onProgress: onProgress);
      // Unterbrochen: die Anforderung gilt für den nächsten Lauf weiter.
      if (forceScan && r.outcome != TxSyncOutcome.completed) _scanRequested = true;
      if (r.error?.isAuthorization ?? false) await ref.read(rcConnectorProvider).markReauthRequired();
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
