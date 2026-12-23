// Erster Start nach dem Update: Vordergrund und Hintergrundlauf öffnen und
// migrieren dieselbe Datei gleichzeitig (secure-credentials „Update einer
// bestehenden Installation“).
import 'dart:io';
import 'dart:isolate';

import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/rc_migration.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/projects_dao.dart';

import '../drift/app/generated/schema.dart';

/// Öffnet die Datei in einem eigenen Isolate zum Zeitpunkt [at] und liefert
/// die Projektliste nach der Übernahme bzw. den Fehler.
Future<String> _start(String path, int at) => Isolate.run(() async {
  final db = AppDatabase(NativeDatabase(File(path), setup: (raw) => raw.execute(lockTimeoutPragma)));
  while (DateTime.now().millisecondsSinceEpoch < at) {}
  try {
    await migrateRcConnection(db, InMemorySecretStore());
    return (await ProjectsDao(db).list()).map((p) => '${p.id}:${p.status.name}').join(',');
  } catch (e) {
    return '$e'.split('\n').first;
  } finally {
    await db.close();
  }
});

void main() {
  test('Gleichzeitiger Start von Vordergrund und Hintergrund: beide übernehmen das Projekt', () async {
    final dir = await Directory.systemTemp.createTemp('rw_race');
    addTearDown(() => dir.delete(recursive: true));
    for (var i = 0; i < 6; i++) {
      final path = '${dir.path}/$i.sqlite';
      final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(4);
      schema.rawDatabase
        ..execute(
          "INSERT INTO settings (key, value) VALUES ('rc_connection', '{\"id\":\"p1\",\"name\":\"App\",\"masked\":\"sk_…1\"}')",
        )
        ..execute("INSERT INTO settings (key, value) VALUES ('rc_status', 'connected')")
        ..execute('PRAGMA user_version = 4')
        ..execute("VACUUM INTO '${path.replaceAll(r'\', '/')}'");
      schema.rawDatabase.close();
      final at = DateTime.now().millisecondsSinceEpoch + 300;
      expect(await Future.wait([_start(path, at), _start(path, at)]), [
        'p1:connected',
        'p1:connected',
      ], reason: 'Lauf $i');
    }
  });
}
