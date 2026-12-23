/// Führt einen Ladeplan aus (domain/load_plan.dart): ruft nur veraltete
/// Reihen ab, jede Reihe mit eigenem Ergebnis (unabhängige Fehlerzustände).
/// „Alle Projekte“ wird in einen Abruf je Projekt aufgelöst; die Projekte
/// laden parallel, innerhalb eines Projekts gilt die Reihenfolge des Plans.
library;

import '../app/sync_policy.dart';
import '../core/errors.dart';
import '../domain/load_plan.dart';
import '../domain/rc_metrics.dart';
import '../domain/rc_projects.dart';
import 'repositories.dart';

class RcFetchOutcome {
  const RcFetchOutcome(this.fetch, this.snapshot, this.error, {this.errors = const {}});
  final RcFetch fetch;
  final RcSeriesSnapshot? snapshot;

  /// Fehler des Abrufs, wenn er für kein Projekt gelang; der letzte Stand
  /// bleibt in [snapshot].
  final SourceException? error;

  /// Fehler je Projekt-ID, auch wenn andere Projekte erfolgreich waren.
  final Map<String, SourceException> errors;
}

SourceException _asSourceException(Object e) => e is SourceException
    ? e
    // Unerwartetes Antwortformat: Fehler dieses Abrufs, die übrigen laufen weiter.
    : const SourceException(ErrorKind.invalidResponse, source: DataSource.revenueCat);

/// Projekte, deren Werte [f] braucht. Nicht summierbare Kennzahlen gibt es
/// nur je Projekt.
List<IncludedProject> fetchTargets(RevenueCatRepository repo, RcFetch f) {
  if (f.project != null) return repo.projects.where((p) => p.id == f.project).toList();
  if (repo.projects.length > 1 && !rcMetricDefs[f.metric]!.summable) return const [];
  return repo.projects;
}

Future<List<RcFetchOutcome>> runRcPlan(
  RevenueCatRepository repo,
  List<RcFetch> plan, {
  required DateTime now,
  bool force = false,
  bool allowFetch = true,
}) async {
  Future<RcSeriesSnapshot?> cached(RcFetch f, String? project) =>
      repo.cachedSeries(f.metric, f.range, f.resolution, filter: f.filter, project: project);
  final errors = [for (final _ in plan) <String, SourceException>{}];
  final fetched = [for (final _ in plan) <String>{}];
  if (allowFetch) {
    await Future.wait([
      for (final p in repo.projects)
        if (p.usable)
          () async {
            for (final (i, f) in plan.indexed) {
              if (!fetchTargets(repo, f).any((t) => t.id == p.id)) continue;
              final snap = await cached(f, p.id);
              if (!isStale(snap?.fetchedAt, now, rcFreshness, force: force)) continue;
              fetched[i].add(p.id);
              try {
                await repo.fetchSeries(f.metric, f.range, f.resolution, filter: f.filter, project: p.id);
              } catch (e) {
                errors[i][p.id] = _asSourceException(e);
              }
            }
          }(),
    ]);
  }
  return [
    for (final (i, f) in plan.indexed)
      RcFetchOutcome(
        f,
        await cached(f, f.project),
        errors[i].isNotEmpty && errors[i].length == fetched[i].length && fetched[i].length == _usable(repo, f)
            ? errors[i].values.first
            : null,
        errors: errors[i],
      ),
  ];
}

/// Muss mindestens eine Reihe des Plans für ein Projekt mit gültigem Key neu
/// geladen werden?
Future<bool> planIsStale(
  RevenueCatRepository repo,
  List<RcFetch> plan, {
  required DateTime now,
  bool force = false,
}) async {
  for (final f in plan) {
    for (final p in fetchTargets(repo, f)) {
      if (!p.usable) continue;
      final snap = force
          ? null
          : await repo.cachedSeries(f.metric, f.range, f.resolution, filter: f.filter, project: p.id);
      if (isStale(snap?.fetchedAt, now, rcFreshness, force: force)) return true;
    }
  }
  return false;
}

int _usable(RevenueCatRepository repo, RcFetch f) => fetchTargets(repo, f).where((p) => p.usable).length;

/// Ruft [fetch] für jedes Projekt mit gültigem Key auf, dessen Stand
/// ([fetchedAt]) älter als [freshness] ist oder fehlt; ein neues Projekt lädt so
/// auch dann, wenn die übrigen frisch sind. Liefert die Fehler je Projekt-ID.
Future<({Set<String> fetched, Map<String, SourceException> errors})> refreshStaleProjects(
  RevenueCatRepository repo, {
  required DateTime now,
  required Future<DateTime?> Function(String project) fetchedAt,
  required Future<void> Function(String project) fetch,
  Duration freshness = rcFreshness,
  bool force = false,
}) async {
  final fetched = <String>{};
  final errors = await forEachUsableProject(repo, (id) async {
    if (!isStale(await fetchedAt(id), now, freshness, force: force)) return;
    fetched.add(id);
    await fetch(id);
  });
  return (fetched: fetched, errors: errors);
}

/// Führt [job] für alle Projekte mit gültigem Key parallel aus und sammelt
/// die Fehler je Projekt-ID.
Future<Map<String, SourceException>> forEachUsableProject(
  RevenueCatRepository repo,
  Future<void> Function(String project) job,
) async {
  final errors = <String, SourceException>{};
  await Future.wait([
    for (final p in repo.projects)
      if (p.usable)
        () async {
          try {
            await job(p.id);
          } catch (e) {
            errors[p.id] = _asSourceException(e);
          }
        }(),
  ]);
  return errors;
}
