import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/database.dart';

void main() {
  test('Neuinstallation: verwaister Key wird gelöscht, Marker gesetzt', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = InMemorySecretStore()..values[SecretKey.revenueCatKey] = 'sk_leftoverFromOldInstall';

    final purged = await purgeOrphanedSecrets(
      store: store,
      readMarker: () => db.getSetting('install_marker'),
      writeMarker: (m) => db.setSetting('install_marker', m),
      newMarker: () => 'marker-1',
    );
    expect(purged, isTrue);
    expect(await store.read(SecretKey.revenueCatKey), isNull);
    expect(await db.getSetting('install_marker'), 'marker-1');

    // Zweiter Start: Key bleibt erhalten.
    await store.write(SecretKey.revenueCatKey, 'sk_current');
    final again = await purgeOrphanedSecrets(
      store: store,
      readMarker: () => db.getSetting('install_marker'),
      writeMarker: (m) => db.setSetting('install_marker', m),
      newMarker: () => 'marker-2',
    );
    expect(again, isFalse);
    expect(await store.read(SecretKey.revenueCatKey), 'sk_current');
    expect(await db.getSetting('install_marker'), 'marker-1');
  });

  test('Maskierung zeigt nur Präfix und letzte vier Zeichen', () {
    expect(maskKey('sk_abcdefghijklmnopa1b2'), 'sk_…a1b2');
    expect(maskKey('abcdefghijklmnop'), '…mnop');
    expect(maskKey('short'), '…');
  });
}
