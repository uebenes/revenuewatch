/// Übernahme einer Installation mit genau einem RevenueCat-Projekt in die
/// Projektliste (multi-project-revenuecat, secure-credentials „Update einer
/// bestehenden Installation“). Läuft bei jedem Start im Vordergrund und im
/// Hintergrund; jeder Schritt ist wiederholbar.
library;

import 'dart:convert';

import '../core/log.dart';
import '../core/secret_store.dart';
import '../data/database.dart';
import '../data/projects_dao.dart';
import '../domain/rc_projects.dart';

/// Projekt-ID, deren Key noch aus dem alten Eintrag umziehen muss.
const rcKeyMigrationSetting = 'rc_key_migration';

Future<void> migrateRcConnection(AppDatabase db, SecretStore secrets) async {
  await _migrateConnection(db);
  await _migrateKey(db, secrets);
}

/// `rc_connection` und `rc_status` → Projekteintrag, in einer Transaktion.
Future<void> _migrateConnection(AppDatabase db) async {
  if (await db.getSetting('rc_connection') == null && await db.getSetting('rc_status') == null) return;
  await db.transaction(() => _moveConnection(db));
}

Future<void> _moveConnection(AppDatabase db) async {
  // Zuerst schreiben: So hält die Transaktion die Schreibsperre von Anfang an,
  // und ein gleichzeitiger zweiter Lauf wartet, statt beim Wechsel vom Lesen
  // zum Schreiben abzubrechen.
  await db.customStatement("UPDATE settings SET value = value WHERE key = 'rc_connection'");
  final raw = await db.getSetting('rc_connection');
  final status = SourceStatus.values.asNameMap()[await db.getSetting('rc_status')] ?? SourceStatus.none;
  if (raw != null) {
    Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      json = null;
    }
    if (json is Map && json['id'] is String && status != SourceStatus.none) {
      final id = json['id'] as String;
      final dao = ProjectsDao(db);
      if (!(await dao.list()).any((p) => p.id == id)) {
        await dao.upsert(
          IncludedProject(id: id, name: '${json['name'] ?? id}', maskedKey: '${json['masked'] ?? ''}', status: status),
        );
      }
      await db.setSetting(rcKeyMigrationSetting, id);
    }
    await db.deleteSetting('rc_connection');
  }
  await db.deleteSetting('rc_status');
}

/// Zieht den Key in den Eintrag des Projekts um; der alte Eintrag wird erst
/// gelöscht, wenn der neue geschrieben ist. Ein nicht lesbarer Speicher
/// ändert nichts, der nächste Start versucht es erneut.
Future<void> _migrateKey(AppDatabase db, SecretStore secrets) async {
  final id = await db.getSetting(rcKeyMigrationSetting);
  if (id == null) return;
  try {
    final old = await secrets.read(SecretKey.legacyRevenueCatKey);
    if (old != null) {
      final target = SecretKey.revenueCat(id);
      final included = (await ProjectsDao(db).list()).any((p) => p.id == id);
      // Ein inzwischen neu eingegebener Key hat Vorrang.
      if (included && await secrets.read(target) == null) await secrets.write(target, old);
      await secrets.delete(SecretKey.legacyRevenueCatKey);
    }
  } catch (e) {
    AppLog.error('RevenueCat-Key umziehen', e);
    return;
  }
  await db.deleteSetting(rcKeyMigrationSetting);
}

/// Löscht verwaiste Zugangsdaten einer früheren Installation (iOS-Keychain).
/// Fehlt der Marker, aber es gibt schon Einstellungen, ist es eine bestehende
/// Installation einer älteren Version: Dann wird nur der Marker gesetzt.
Future<void> purgeSecretsOfPreviousInstall(AppDatabase db, SecretStore secrets) async {
  const marker = 'install_marker';
  String newMarker() => DateTime.now().toUtc().microsecondsSinceEpoch.toString();
  if (await db.getSetting(marker) != null) return;
  final existing = (await db.select(db.settings).get()).isNotEmpty || (await ProjectsDao(db).list()).isNotEmpty;
  if (existing) {
    await db.setSetting(marker, newMarker());
    return;
  }
  try {
    await purgeOrphanedSecrets(
      store: secrets,
      readMarker: () => db.getSetting(marker),
      writeMarker: (m) => db.setSetting(marker, m),
      newMarker: newMarker,
    );
  } catch (e) {
    AppLog.error('Verwaiste Zugangsdaten löschen', e);
  }
}
