import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/rc_migration.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/database.dart';

void main() {
  test('Neuinstallation: verwaister Key wird gelöscht, Marker gesetzt', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = InMemorySecretStore()..values[const SecretKey.revenueCat('p')] = 'sk_leftoverFromOldInstall';

    final purged = await purgeOrphanedSecrets(
      store: store,
      readMarker: () => db.getSetting('install_marker'),
      writeMarker: (m) => db.setSetting('install_marker', m),
      newMarker: () => 'marker-1',
    );
    expect(purged, isTrue);
    expect(await store.read(const SecretKey.revenueCat('p')), isNull);
    expect(await db.getSetting('install_marker'), 'marker-1');

    // Zweiter Start: Key bleibt erhalten.
    await store.write(const SecretKey.revenueCat('p'), 'sk_current');
    final again = await purgeOrphanedSecrets(
      store: store,
      readMarker: () => db.getSetting('install_marker'),
      writeMarker: (m) => db.setSetting('install_marker', m),
      newMarker: () => 'marker-2',
    );
    expect(again, isFalse);
    expect(await store.read(const SecretKey.revenueCat('p')), 'sk_current');
    expect(await db.getSetting('install_marker'), 'marker-1');
  });

  test('Zwei Projekte nebeneinander; ein Projekt entfernen löscht nur dessen Key', () async {
    final store = InMemorySecretStore();
    await store.write(const SecretKey.revenueCat('a'), 'sk_a');
    await store.write(const SecretKey.revenueCat('b'), 'sk_b');
    expect(const SecretKey.revenueCat('a').name, 'revenueCatKey.a');
    expect(await store.read(const SecretKey.revenueCat('a')), 'sk_a');
    expect(await store.read(const SecretKey.revenueCat('b')), 'sk_b');
    await store.delete(const SecretKey.revenueCat('a'));
    expect(await store.read(const SecretKey.revenueCat('a')), isNull);
    expect(await store.read(const SecretKey.revenueCat('b')), 'sk_b');
  });

  test('Neuinstallation unter iOS: Keys aller Projekte werden gelöscht', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = InMemorySecretStore();
    await store.write(const SecretKey.revenueCat('a'), 'sk_a');
    await store.write(const SecretKey.revenueCat('b'), 'sk_b');
    await purgeSecretsOfPreviousInstall(db, store);
    expect(store.values, isEmpty);
    expect(await db.getSetting('install_marker'), isNotNull);
    await store.write(const SecretKey.revenueCat('a'), 'sk_a2');
    await purgeSecretsOfPreviousInstall(db, store);
    expect(store.values, hasLength(1));
  });

  test('Update einer Installation ohne Marker: Keys bleiben', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.setSetting('onboarding_done', '1');
    final store = InMemorySecretStore();
    await store.write(const SecretKey.revenueCat('a'), 'sk_a');
    await purgeSecretsOfPreviousInstall(db, store);
    expect(store.values, hasLength(1));
    expect(await db.getSetting('install_marker'), isNotNull);
  });

  test('Maskierung zeigt nur Präfix und letzte vier Zeichen', () {
    expect(maskKey('sk_abcdefghijklmnopa1b2'), 'sk_…a1b2');
    expect(maskKey('abcdefghijklmnop'), '…mnop');
    expect(maskKey('short'), '…');
  });
}
