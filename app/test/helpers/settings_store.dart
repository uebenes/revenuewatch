import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/projects_dao.dart';

/// Speichert Einstellungen samt einbezogenen Projekten (wie nach dem Verbinden).
Future<void> saveWithProjects(AppDatabase db, AppSettings s) async {
  await SettingsStore(db).save(s);
  for (final p in s.rcProjects) {
    await ProjectsDao(db).upsert(p);
  }
}
