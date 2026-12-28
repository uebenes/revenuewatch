/// RevenueCat-Kennzahlen über mehrere Projekte (design.md Entscheidungen 3
/// und 4): Cache und Abrufe bleiben je Projekt, Summen entstehen beim Lesen.
library;

import 'dart:math' as math;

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
}

class MultiProjectRevenueCatRepository implements RevenueCatRepository {
  MultiProjectRevenueCatRepository(List<RcProjectRepository> parts) : parts = {for (final p in parts) p.included.id: p};

  /// Ein einzelnes Projekt braucht keine Summe.
  static RevenueCatRepository of(List<RcProjectRepository> parts) =>
      parts.length == 1 ? parts.single : MultiProjectRevenueCatRepository(parts);

  final Map<String, RcProjectRepository> parts;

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
  Future<void> fetchOverview({String? project, void Function()? onQueued}) => project != null
      ? _part(project).fetchOverview(onQueued: onQueued)
      : _all((p) => p.fetchOverview(onQueued: onQueued));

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
    return _sum({
      for (final e in parts.entries) e.key: await e.value.cachedSeries(metric, range, resolution, filter: filter),
    }, range);
  }

  @override
  Future<RcSeriesSnapshot?> latestSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    String? project,
    bool settled = false,
  }) async {
    if (project != null) return _part(project).latestSeries(metric, range, resolution);
    if (!rcMetricDefs[metric]!.summable) return null;
    Future<Map<String, RcSeriesSnapshot?>> read(DateRange r) async => {
      for (final e in parts.entries) e.key: await e.value.latestSeries(metric, r, resolution),
    };
    // Projekte ohne gültigen Key werden nicht mehr abgerufen und bestimmen den
    // Zeitraum nur, wenn es keine anderen gibt.
    final usable = {
      for (final p in projects)
        if (p.usable) p.id,
    };
    List<DateRange> ranges(Map<String, RcSeriesSnapshot?> by) {
      List<DateRange> of(bool Function(String id) include) => [
        for (final e in by.entries)
          if (e.value != null && include(e.key)) e.value!.range,
      ]..sort((a, b) => a.end.compareTo(b.end));
      final own = of(usable.contains);
      return own.isEmpty ? of((_) => true) : own;
    }

    var by = await read(range);
    final latest = ranges(by);
    if (latest.isEmpty) return null;
    if (!settled || latest.last != range) {
      // Gemeinsamen Zeitraum suchen: schrittweise zum jeweils ältesten zurück.
      var common = by;
      var found = latest;
      while (found.length == latest.length && found.first != found.last) {
        common = await read(found.first);
        found = ranges(common);
      }
      if (found.length == latest.length) by = common;
    }
    final shown = ranges(by).last;
    return _sum({for (final e in by.entries) e.key: _within(e.value, shown)}, shown);
  }

  /// Beitrag eines Stands zum Zeitraum [range]; null ohne Punkt darin.
  static RcSeriesSnapshot? _within(RcSeriesSnapshot? s, DateRange range) {
    if (s == null || s.range == range) return s;
    final points = [
      for (final p in s.points)
        if (range.contains(p.date)) p,
    ];
    return points.isEmpty
        ? null
        : RcSeriesSnapshot(
            range: range,
            points: points,
            excluded: s.excluded,
            fetchedAt: s.fetchedAt,
            currency: s.currency,
          );
  }

  static RcSeriesSnapshot? _sum(Map<String, RcSeriesSnapshot?> by, DateRange range) {
    final known = by.values.whereType<RcSeriesSnapshot>().toList();
    if (known.isEmpty) return null;
    return RcSeriesSnapshot(
      range: range,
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
    return sumToday({for (final e in parts.entries) e.key: await e.value.cachedToday()});
  }

  @override
  Future<List<RcTodayCount>> fetchToday({String? project, void Function()? onQueued}) async {
    if (project != null) return _part(project).fetchToday(onQueued: onQueued);
    final counts = <RcTodayCount>[];
    await _all((p) async => counts.addAll(await p.fetchToday(onQueued: onQueued)));
    return counts;
  }
}

DateTime _oldest(Iterable<DateTime> times) => times.reduce((a, b) => a.isBefore(b) ? a : b);
