/// RevenueCat-Kennzahlen über mehrere Projekte (design.md Entscheidungen 3
/// und 4): Cache und Abrufe bleiben je Projekt, Summen entstehen beim Lesen.
library;

import 'dart:math' as math;

import '../core/rate_limiter.dart';
import '../domain/periods.dart';
import '../domain/rc_filters.dart';
import '../domain/rc_metrics.dart';
import '../domain/rc_projects.dart';
import '../domain/rc_today.dart';
import 'rc_loader.dart';
import 'repositories.dart';

/// Repository genau eines Projekts.
abstract class RcProjectRepository implements RevenueCatRepository {
  IncludedProject get included;

  /// Index-Stand für das gemeinsame Heute-Delta.
  Future<RcTodayIndex> todayIndex();
}

class MultiProjectRevenueCatRepository implements RevenueCatRepository {
  MultiProjectRevenueCatRepository(List<RcProjectRepository> parts, {this.clock = const SystemClock()})
    : parts = {for (final p in parts) p.included.id: p};

  /// Ein einzelnes Projekt braucht keine Summe.
  static RevenueCatRepository of(List<RcProjectRepository> parts, {Clock clock = const SystemClock()}) =>
      parts.length == 1 ? parts.single : MultiProjectRevenueCatRepository(parts, clock: clock);

  final Map<String, RcProjectRepository> parts;
  final Clock clock;

  @override
  List<IncludedProject> get projects => [for (final p in parts.values) p.included];

  RcProjectRepository _part(String id) => parts[id] ?? (throw ArgumentError.value(id, 'project', 'nicht einbezogen'));

  /// Abruf ohne Projektangabe: alle Projekte mit gültigem Key.
  Future<void> _all(Future<void> Function(RcProjectRepository) job) async {
    final errors = await forEachUsableProject(this, (id) => job(_part(id)));
    if (errors.isNotEmpty) throw errors.values.first;
  }

  @override
  Future<RcOverviewSnapshot?> cachedOverview({String? project}) async {
    if (project != null) return _part(project).cachedOverview();
    final by = {for (final e in parts.entries) e.key: await e.value.cachedOverview()};
    final known = by.values.whereType<RcOverviewSnapshot>().toList();
    if (known.isEmpty) return null;
    double? sum(double? Function(RcOverviewSnapshot) f) {
      final v = known.map(f).whereType<double>();
      return v.isEmpty ? null : v.fold<double>(0, (a, b) => a + b);
    }

    return RcOverviewSnapshot(
      currency: known.first.currency,
      fetchedAt: _oldest(known.map((s) => s.fetchedAt)),
      mrr: sum((s) => s.mrr),
      activeSubscriptions: sum((s) => s.activeSubscriptions),
      activeCustomers28d: sum((s) => s.activeCustomers28d),
      byProject: by,
    );
  }

  @override
  Future<void> fetchOverview({String? project}) =>
      project != null ? _part(project).fetchOverview() : _all((p) => p.fetchOverview());

  @override
  Future<RcSeriesSnapshot?> cachedSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
    String? project,
  }) async {
    if (project != null) return _part(project).cachedSeries(metric, range, resolution, filter: filter);
    if (!rcMetricDefs[metric]!.summable) return null;
    final by = {
      for (final e in parts.entries) e.key: await e.value.cachedSeries(metric, range, resolution, filter: filter),
    };
    final known = by.values.whereType<RcSeriesSnapshot>().toList();
    if (known.isEmpty) return null;
    return RcSeriesSnapshot(
      points: sumProjectSeries({for (final e in by.entries) e.key: e.value?.points}),
      // Dieselben Perioden fehlen meist in allen Projekten: nicht mehrfach zählen.
      excluded: known.map((s) => s.excluded).reduce(math.max),
      fetchedAt: _oldest(known.map((s) => s.fetchedAt)),
      currency: known.first.currency,
      byProject: by,
    );
  }

  @override
  Future<void> fetchSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
    String? project,
  }) => project != null
      ? _part(project).fetchSeries(metric, range, resolution, filter: filter)
      : _all((p) => p.fetchSeries(metric, range, resolution, filter: filter));

  @override
  Future<RcChartFilterOptions> filterOptions(RcMetric metric, {String? project}) async =>
      project == null ? RcChartFilterOptions.empty : _part(project).filterOptions(metric);

  @override
  Future<RcTodaySnapshot?> cachedToday({String? project}) async {
    if (project != null) return _part(project).cachedToday();
    return sumToday({
      for (final e in parts.entries) e.key: await e.value.cachedToday(),
    }, delta: todayDeltaOf([for (final p in parts.values) await p.todayIndex()], clock.now().toUtc()));
  }

  @override
  Future<List<RcTodayCount>> fetchToday({String? project}) async {
    if (project != null) return _part(project).fetchToday();
    final counts = <RcTodayCount>[];
    await _all((p) async => counts.addAll(await p.fetchToday()));
    return counts;
  }
}

DateTime _oldest(Iterable<DateTime> times) => times.reduce((a, b) => a.isBefore(b) ? a : b);
