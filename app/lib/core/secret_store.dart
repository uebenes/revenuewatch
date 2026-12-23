/// Ablage sensibler Zugangsdaten im plattformsicheren Speicher (design.md D4).
///
/// iOS: Keychain mit `first_unlock_this_device` (kein Backup, keine Migration,
/// Hintergrund-Sync möglich). Android: Keystore-gestützte Verschlüsselung;
/// Backup ist im Manifest ausgeschlossen.
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Name eines Eintrags im sicheren Speicher.
class SecretKey {
  const SecretKey._(this.name);

  /// Secret-Key eines RevenueCat-Projekts, je Projekt ein eigener Eintrag.
  const SecretKey.revenueCat(String projectId) : this._('revenueCatKey.$projectId');

  /// Eintrag der Versionen mit genau einem Projekt; nur noch für den Umzug.
  static const legacyRevenueCatKey = SecretKey._('revenueCatKey');

  final String name;

  @override
  bool operator ==(Object other) => other is SecretKey && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

/// Abstraktion für Tests.
abstract class SecretStore {
  Future<String?> read(SecretKey key);
  Future<void> write(SecretKey key, String value);
  Future<void> delete(SecretKey key);
  Future<void> deleteAll();
}

class PlatformSecretStore implements SecretStore {
  PlatformSecretStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
            aOptions: AndroidOptions(),
          );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(SecretKey key) => _storage.read(key: key.name);

  @override
  Future<void> write(SecretKey key, String value) => _storage.write(key: key.name, value: value);

  @override
  Future<void> delete(SecretKey key) => _storage.delete(key: key.name);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}

class InMemorySecretStore implements SecretStore {
  final Map<SecretKey, String> values = {};

  @override
  Future<String?> read(SecretKey key) async => values[key];

  @override
  Future<void> write(SecretKey key, String value) async => values[key] = value;

  @override
  Future<void> delete(SecretKey key) async => values.remove(key);

  @override
  Future<void> deleteAll() async => values.clear();
}

/// Maskiert einen Key: Präfix und letzte vier Zeichen („sk_…a1b2“).
String maskKey(String key) {
  if (key.length <= 8) return '…';
  final underscore = key.indexOf('_');
  final prefix = underscore > 0 && underscore <= 5 ? key.substring(0, underscore + 1) : '';
  return '$prefix…${key.substring(key.length - 4)}';
}

/// Prüft den `install_marker` in der Datenbank. Fehlt er, stammt der sichere
/// Speicher ggf. aus einer früheren Installation (iOS-Keychain überlebt die
/// Deinstallation): Dann werden alle Einträge gelöscht und der Marker gesetzt.
///
/// Gibt true zurück, wenn verwaiste Einträge gelöscht wurden.
Future<bool> purgeOrphanedSecrets({
  required SecretStore store,
  required Future<String?> Function() readMarker,
  required Future<void> Function(String) writeMarker,
  required String Function() newMarker,
}) async {
  final marker = await readMarker();
  if (marker != null) return false;
  await store.deleteAll();
  await writeMarker(newMarker());
  return true;
}
