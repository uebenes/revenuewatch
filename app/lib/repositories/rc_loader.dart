/// Führt einen Ladeplan aus (domain/load_plan.dart): ruft nur veraltete
/// Reihen ab, jede Reihe mit eigenem Ergebnis (unabhängige Fehlerzustände).
library;

import '../app/sync_policy.dart';
import '../core/errors.dart';
import '../domain/load_plan.dart';
import 'repositories.dart';

class RcFetchOutcome {
  const RcFetchOutcome(this.fetch, this.snapshot, this.error);
  final RcFetch fetch;
  final RcSeriesSnapshot? snapshot;

  /// Fehler des Abrufs; der letzte Stand bleibt in [snapshot].
  final SourceException? error;
}

Future<List<RcFetchOutcome>> runRcPlan(
  RevenueCatRepository repo,
  List<RcFetch> plan, {
  required DateTime now,
  bool force = false,
  bool allowFetch = true,
  Future<void> Function(Future<void> Function() job)? wrap,
}) async {
  final out = <RcFetchOutcome>[];
  for (final f in plan) {
    var snap = await repo.cachedSeries(f.metric, f.range, f.resolution, filter: f.filter);
    SourceException? error;
    if (allowFetch && isStale(snap?.fetchedAt, now, rcFreshness, force: force)) {
      try {
        Future<void> job() => repo.fetchSeries(f.metric, f.range, f.resolution, filter: f.filter);
        await (wrap == null ? job() : wrap(job));
        snap = await repo.cachedSeries(f.metric, f.range, f.resolution, filter: f.filter);
      } on SourceException catch (e) {
        error = e;
      } catch (_) {
        // Unerwartetes Antwortformat: Fehler dieser Reihe, die übrigen laden weiter.
        error = const SourceException(ErrorKind.invalidResponse, source: DataSource.revenueCat);
      }
    }
    out.add(RcFetchOutcome(f, snap, error));
  }
  return out;
}
