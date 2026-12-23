/// Einbezogene RevenueCat-Projekte in der lokalen Datenbank.
library;

import 'package:drift/drift.dart';

import '../domain/rc_projects.dart';
import 'database.dart';

class ProjectsDao {
  ProjectsDao(this.db);
  final AppDatabase db;

  static IncludedProject _fromRow(RcProjectRow r) => IncludedProject(
    id: r.id,
    name: r.name,
    maskedKey: r.maskedKey,
    status: SourceStatus.values.asNameMap()[r.status] ?? SourceStatus.historical,
    iconUrl: r.iconUrl,
    iconUrlLarge: r.iconUrlLarge,
    lastListedAt: r.lastListedAt == null ? null : DateTime.fromMillisecondsSinceEpoch(r.lastListedAt!, isUtc: true),
  );

  /// Alle Projekte in der Anzeigereihenfolge.
  Future<List<IncludedProject>> list() async => sortedProjects((await db.select(db.rcProjects).get()).map(_fromRow));

  /// Fügt das Projekt hinzu oder ersetzt seinen Eintrag (Daten bleiben).
  Future<void> upsert(IncludedProject p) => db
      .into(db.rcProjects)
      .insertOnConflictUpdate(
        RcProjectsCompanion.insert(
          id: p.id,
          name: p.name,
          iconUrl: Value(p.iconUrl),
          iconUrlLarge: Value(p.iconUrlLarge),
          maskedKey: p.maskedKey,
          status: p.status.name,
          lastListedAt: Value(p.lastListedAt?.millisecondsSinceEpoch),
        ),
      );

  /// Name und Icon aus der Projektliste übernehmen.
  Future<void> updateListing(
    String id, {
    required String name,
    required String? iconUrl,
    required String? iconUrlLarge,
    required DateTime at,
  }) => (db.update(db.rcProjects)..where((t) => t.id.equals(id))).write(
    RcProjectsCompanion(
      name: Value(name),
      iconUrl: Value(iconUrl),
      iconUrlLarge: Value(iconUrlLarge),
      lastListedAt: Value(at.millisecondsSinceEpoch),
    ),
  );

  Future<void> setStatus(String id, SourceStatus status) =>
      (db.update(db.rcProjects)..where((t) => t.id.equals(id))).write(RcProjectsCompanion(status: Value(status.name)));

  /// Löscht das Projekt samt seinen Zeilen in allen RevenueCat-Tabellen.
  Future<void> remove(String id) => db.transaction(() async {
    await db.clearRevenueCat(project: id);
    await (db.delete(db.rcProjects)..where((t) => t.id.equals(id))).go();
  });
}
