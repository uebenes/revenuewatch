/// „Alle lokalen Daten löschen“ (local-cache): leert die Datenbank, entfernt
/// alle Zugangsdaten und setzt das Onboarding zurück. Der Premium-Status
/// bleibt erhalten, weil er beim Store liegt.
library;

import '../data/database.dart';
import 'log.dart';
import 'secret_store.dart';

/// Einstellungen, die das Zurücksetzen überleben.
const _keepOnReset = {'premium_cached'};

class ResetService {
  ResetService({required this.db, required this.secrets, this.signOuts = const []});

  final AppDatabase db;
  final SecretStore secrets;

  /// Zusätzliche Abmeldungen (z. B. Google `signOut`). Fehler hier dürfen
  /// das lokale Löschen nicht verhindern.
  final List<Future<void> Function()> signOuts;

  Future<void> resetAll() async {
    final kept = <String, String>{};
    for (final key in _keepOnReset) {
      final v = await db.getSetting(key);
      if (v != null) kept[key] = v;
    }
    await db.transaction(() async {
      await db.wipeAll();
      for (final e in kept.entries) {
        await db.setSetting(e.key, e.value);
      }
      // Neuer Marker, damit der nächste Start den Speicher nicht als verwaist sieht.
      await db.setSetting('install_marker', DateTime.now().toUtc().microsecondsSinceEpoch.toString());
    });
    await secrets.deleteAll();
    for (final signOut in signOuts) {
      try {
        await signOut();
      } catch (e) {
        AppLog.error('Abmelden beim Zurücksetzen', e);
      }
    }
  }
}

/// Onboarding gilt als abgeschlossen, wenn dieser Schlüssel existiert.
const onboardingDoneKey = 'onboarding_done';
