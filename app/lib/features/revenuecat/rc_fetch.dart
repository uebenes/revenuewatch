/// RevenueCat-Abrufe der neuen Seiten: Ladeplan mit Sync-Status,
/// Reauth-Markierung bei Autorisierungsfehlern und Bewertungs-Signalen.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/connectivity.dart';
import '../../app/providers.dart';
import '../../app/sync_status.dart';
import '../../core/errors.dart';
import '../../domain/load_plan.dart';
import '../../repositories/rc_loader.dart';
import '../connections/connectors.dart';
import '../rating/rating_service.dart';

/// Liest [plan] aus dem Cache und ruft veraltete Reihen ab, sofern die
/// Verbindung nutzbar und das Gerät online ist. [onCached] erhält zuerst den
/// Cache-Stand (sofortige Anzeige), [onResult] danach jede abgerufene Reihe,
/// sobald sie fertig ist. [after]: Abrufe erst nach dieser Future beginnen.
/// [fallback] siehe [runRcPlan].
Future<List<RcFetchOutcome>> loadRcPlan(
  WidgetRef ref,
  List<RcFetch> plan, {
  bool force = false,
  bool fallback = false,
  Future<void>? after,
  void Function(List<RcFetchOutcome>)? onCached,
  void Function(RcFetchOutcome)? onResult,
}) async {
  final repo = ref.read(revenueCatRepositoryProvider);
  if (repo == null) return const [];
  final s = ref.read(settingsProvider);
  final now = ref.read(clockProvider).now();
  final cached = await runRcPlan(repo, plan, now: now, allowFetch: false, fallback: fallback);
  onCached?.call(cached);
  if (!s.rcUsable || !ref.isOnline || !await planIsStale(repo, plan, now: now, force: force)) return cached;
  await after;
  final tracker = ref.read(syncStatusProvider.notifier);
  Future<List<RcFetchOutcome>> run() => 
      runRcPlan(repo, plan, now: now, force: force, fallback: fallback, onResult: onResult);
  // Ein Plan = ein protokollierter Abruf; Fehler einzelner Reihen bleiben je
  // Reihe erhalten (unabhängige Karten), der erste wird protokolliert.
  late List<RcFetchOutcome> out;
  if (s.demoMode || plan.isEmpty) {
    out = await run();
  } else {
    try {
      await tracker.track(DataSource.revenueCat, () async {
        out = await run();
        final first = out.map((o) => o.error).whereType<SourceException>().firstOrNull;
        // Fehler einzelner Projekte nennt die Ansicht mit Projektname.
        if (first != null) throw first;
      });
    } on SourceException {
      // bereits je Reihe in [out]
    }
  }
  final errors = [for (final o in out) ...o.errors.values];
  if (!s.demoMode) {
    final connector = ref.read(rcConnectorProvider);
    for (final o in out) {
      await connector.markRejected(o.errors);
    }
    unawaited(connector.refreshListings());
    final rating = ref.read(ratingServiceProvider);
    final fetched = out.any((o) => o.snapshot?.fetchedAt != null && !o.snapshot!.fetchedAt.isBefore(now));
    if (errors.isNotEmpty) {
      rating.sessionError();
    } else if (fetched) {
      await rating.realFetchSucceeded();
      if (force) unawaited(rating.positiveMoment());
    }
  }
  return out;
}
