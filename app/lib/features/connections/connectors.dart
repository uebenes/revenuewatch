/// Verbinden, Prüfen und Trennen der Datenquellen (revenuecat-connection,
/// admob-connection). Reine Logik ohne UI; die Dialoge rufen diese Klassen.
library;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/sync_status.dart';
import '../../app/settings.dart';
import '../../core/errors.dart';
import '../../core/log.dart';
import '../../core/secret_store.dart';
import '../../data/customers_dao.dart';
import '../../data/database.dart';
import '../../domain/connection_state.dart';
import '../../sources/admob/admob_auth.dart';
import '../../sources/admob/admob_client.dart';
import '../../sources/admob/admob_sync.dart';
import '../../sources/revenuecat/audience.dart';
import '../../sources/revenuecat/rc_client.dart';

// ---------------------------------------------------------------------------
// RevenueCat
// ---------------------------------------------------------------------------

enum RcCheckError { empty, publicSdkKey, format, invalid, noProjects, network }

class RcCheckResult {
  const RcCheckResult.ok(this.projects) : error = null;
  const RcCheckResult.error(this.error) : projects = const [];
  final List<RcProject> projects;
  final RcCheckError? error;
}

class RcConnector {
  RcConnector(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);
  SecretStore get _secrets => ref.read(secretStoreProvider);
  SettingsController get _settings => ref.read(settingsProvider.notifier);

  /// Formatprüfung, danach lesender Abruf der zugänglichen Projekte.
  Future<RcCheckResult> check(String rawKey) async {
    final key = rawKey.trim();
    switch (checkRevenueCatKeyFormat(key)) {
      case KeyFormatProblem.empty:
        return const RcCheckResult.error(RcCheckError.empty);
      case KeyFormatProblem.publicSdkKey:
        return const RcCheckResult.error(RcCheckError.publicSdkKey);
      case KeyFormatProblem.notSecret:
        return const RcCheckResult.error(RcCheckError.format);
      case null:
    }
    try {
      final projects = await ref.read(networkClientFactoryProvider).revenueCat(apiKey: key).listProjects();
      if (projects.isEmpty) return const RcCheckResult.error(RcCheckError.noProjects);
      return RcCheckResult.ok(projects);
    } on SourceException catch (e) {
      AppLog.error('RevenueCat-Key prüfen', e);
      return RcCheckResult.error(e.isAuthorization ? RcCheckError.invalid : RcCheckError.network);
    }
  }

  /// true, wenn das Speichern Daten eines anderen Projekts verwirft.
  bool switchesProject(RcProject project) {
    final current = ref.read(settingsProvider).rc;
    return current != null &&
        current.projectId != project.id &&
        ref.read(settingsProvider).rcStatus != SourceStatus.none;
  }

  /// Speichert den (bereits geprüften) Key sicher und verbindet das Projekt.
  /// Prüft danach lesend die Audience-Abfrage (revenuecat-connection) und
  /// liefert true, wenn dem Key die Audiences-Berechtigung fehlt; der Key ist
  /// dann trotzdem gespeichert.
  Future<bool> save(String rawKey, RcProject project) async {
    final key = rawKey.trim();
    final current = ref.read(settingsProvider).rc;
    if (current != null && current.projectId != project.id) {
      // Projektwechsel: Daten nie vermischen.
      await _db.clearRevenueCat();
    }
    await _secrets.write(SecretKey.revenueCatKey, key);
    await _settings.update(
      (s) => s.copyWith(
        demoMode: false,
        rc: () => RcConnection(projectId: project.id, projectName: project.name, maskedKey: maskKey(key)),
        rcStatus: SourceStatus.connected,
      ),
    );
    return (await _probeAudience(key, project.id)) == 'forbidden';
  }

  /// Ergebnis der Prüfung, gespeichert für die Vervollständigung (D5); null
  /// bei vorübergehenden Fehlern (dann prüft der nächste Sync selbst).
  Future<String?> _probeAudience(String key, String projectId) async {
    final client = ref.read(networkClientFactoryProvider).revenueCat(apiKey: key, projectId: projectId);
    final now = ref.read(clockProvider).now().toUtc();
    final String result;
    try {
      result = await client.probeAudience(now);
    } on SourceException catch (e) {
      AppLog.error('Audience-Abfrage prüfen', e);
      return null;
    }
    await _db
        .into(_db.rcAudienceState)
        .insertOnConflictUpdate(
          RcAudienceStateCompanion.insert(
            project: projectId,
            checkedAt: now.millisecondsSinceEpoch,
            result: result,
            keyFingerprint: Value(client.keyFingerprint),
          ),
        );
    ref.invalidate(rcAudienceForbiddenProvider);
    return result;
  }

  /// Trennen: Key löschen; Daten behalten (historisch) oder löschen.
  Future<void> disconnect({required bool keepData}) async {
    await _secrets.delete(SecretKey.revenueCatKey);
    if (keepData) {
      await _settings.update((s) => s.copyWith(rcStatus: SourceStatus.historical));
    } else {
      await _db.clearRevenueCat();
      await ref.read(syncStatusProvider.notifier).clear(DataSource.revenueCat);
      await _settings.update((s) => s.copyWith(rc: () => null, rcStatus: SourceStatus.none));
    }
  }

  /// Key abgelehnt (401/403 bei einem Abruf): keine automatischen Abrufe mehr.
  Future<void> markReauthRequired() =>
      _settings.update((s) => s.copyWith(rcStatus: nextStatus(s.rcStatus, ConnectionEvent.authRevoked)));

  /// Berichtswährung ändern: gecachte Kennzahlen verwerfen (sie würden sonst
  /// in der falschen Währung angezeigt).
  Future<void> setReportCurrency(String currency) async {
    final c = currency.toUpperCase();
    if (c == ref.read(settingsProvider).reportCurrency) return;
    await _db.clearRevenueCatCharts();
    await _settings.update((s) => s.copyWith(reportCurrency: c));
    final project = ref.read(settingsProvider).rc?.projectId;
    if (project != null) await CustomersDao(_db, project, reportCurrency: c).refreshRevenue();
  }
}

final rcConnectorProvider = Provider<RcConnector>(RcConnector.new);

// ---------------------------------------------------------------------------
// AdMob
// ---------------------------------------------------------------------------

enum AdMobConnectError { notConfigured, cancelled, scopeDenied, failed, noAccount, permissionMissing, network, noApps }

/// Ergebnis eines Verbindungsschritts.
class AdMobStep<T> {
  const AdMobStep.ok(T this.value) : error = null;
  const AdMobStep.error(this.error) : value = null;
  final T? value;
  final AdMobConnectError? error;
  bool get ok => error == null;
}

AdMobConnectError _errorFor(SourceException e) => switch (e.kind) {
  ErrorKind.auth || ErrorKind.forbidden => AdMobConnectError.permissionMissing,
  ErrorKind.network || ErrorKind.server || ErrorKind.rateLimit => AdMobConnectError.network,
  _ => AdMobConnectError.failed,
};

class AdMobConnector {
  AdMobConnector(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);
  AdMobAuth get _auth => ref.read(adMobAuthProvider);
  SettingsController get _settings => ref.read(settingsProvider.notifier);
  AdMobClient _client() => ref
      .read(networkClientFactoryProvider)
      .adMob(adMobTokenProvider(_auth), onTokenRejected: adMobTokenRejected(_auth));

  /// Schritt 1: Google-Anmeldung und Konten abrufen.
  Future<AdMobStep<List<PublisherAccount>>> signInAndListAccounts() async {
    final outcome = await _auth.connect();
    switch (outcome) {
      case AuthOutcome.cancelled:
        return const AdMobStep.error(AdMobConnectError.cancelled);
      case AuthOutcome.scopeDenied:
        return const AdMobStep.error(AdMobConnectError.scopeDenied);
      case AuthOutcome.failed:
        return const AdMobStep.error(AdMobConnectError.failed);
      case AuthOutcome.notConfigured:
        return const AdMobStep.error(AdMobConnectError.notConfigured);
      case AuthOutcome.authorized:
    }
    try {
      final accounts = await _client().listAccounts();
      if (accounts.isEmpty) return const AdMobStep.error(AdMobConnectError.noAccount);
      return AdMobStep.ok(accounts);
    } on SourceException catch (e) {
      AppLog.error('AdMob-Konten abrufen', e);
      return AdMobStep.error(_errorFor(e));
    }
  }

  /// true, wenn das Konto ein anderes als das bisher verbundene ist.
  bool switchesAccount(PublisherAccount account) {
    final s = ref.read(settingsProvider);
    return s.adMob != null && s.adMobStatus != SourceStatus.none && s.adMob!.publisherId != account.publisherId;
  }

  /// Schritt 2: Apps des Kontos.
  Future<AdMobStep<List<AdMobAppInfo>>> listApps(PublisherAccount account) async {
    try {
      final apps = await _client().listApps(account.publisherId);
      if (apps.isEmpty) return const AdMobStep.error(AdMobConnectError.noApps);
      return AdMobStep.ok(apps);
    } on SourceException catch (e) {
      AppLog.error('AdMob-Apps abrufen', e);
      return AdMobStep.error(_errorFor(e));
    }
  }

  /// Schritt 3: Auswahl speichern und ersten Bericht abrufen; erst danach
  /// gilt AdMob als verbunden.
  Future<AdMobStep<void>> complete({
    required PublisherAccount account,
    required List<AdMobAppInfo> apps,
    required Set<String> selected,
  }) async {
    if (selected.isEmpty) throw ArgumentError('Mindestens eine App auswählen');
    final pub = account.publisherId;
    final previous = ref.read(settingsProvider).adMob;
    if (previous != null && previous.publisherId != pub) {
      await _db.clearAdMob(); // Kontowechsel bestätigt: nie mischen
    }
    await _db.transaction(() async {
      final existing = {
        for (final a in await (_db.select(_db.admobApps)..where((t) => t.publisher.equals(pub))).get()) a.appId,
      };
      for (final a in apps) {
        final companion = AdmobAppsCompanion(
          publisher: Value(pub),
          appId: Value(a.appId),
          name: Value(a.name),
          platform: Value(a.platform),
          selected: Value(selected.contains(a.appId)),
          acknowledged: const Value(true),
        );
        if (existing.contains(a.appId)) {
          await (_db.update(
            _db.admobApps,
          )..where((t) => t.publisher.equals(pub) & t.appId.equals(a.appId))).write(companion);
        } else {
          await _db.into(_db.admobApps).insert(companion);
        }
      }
      await _db.setSetting('admob_apps_initialized:$pub', '1');
      if (selected.length != apps.length) await _db.setSetting('admob_selection_custom:$pub', '1');
      final state = await (_db.select(_db.admobSyncState)..where((t) => t.publisher.equals(pub))).getSingleOrNull();
      final tz = AdmobSyncStateCompanion(timezone: Value(account.reportingTimeZone));
      if (state == null) {
        await _db.into(_db.admobSyncState).insert(tz.copyWith(publisher: Value(pub)));
      } else {
        await (_db.update(_db.admobSyncState)..where((t) => t.publisher.equals(pub))).write(tz);
      }
    });
    try {
      await AdMobSync(
        db: _db,
        client: _client(),
        publisherId: pub,
        currency: ref.read(settingsProvider).reportCurrency,
        clock: ref.read(clockProvider),
      ).refreshRecent();
    } on SourceException catch (e) {
      AppLog.error('Erster AdMob-Bericht', e);
      return AdMobStep.error(_errorFor(e));
    }
    await _settings.update(
      (s) => s.copyWith(
        demoMode: false,
        adMob: () =>
            AdMobConnection(publisherId: pub, currency: account.currencyCode, timeZone: account.reportingTimeZone),
        adMobStatus: SourceStatus.connected,
      ),
    );
    return const AdMobStep.ok(null);
  }

  /// Autorisierung ungültig/widerrufen: Abrufe stoppen, Daten bleiben.
  Future<void> markReauthRequired() =>
      _settings.update((s) => s.copyWith(adMobStatus: nextStatus(s.adMobStatus, ConnectionEvent.authRevoked)));

  /// Trennen mit Widerruf bei Google. Liefert false, wenn der Widerruf nicht
  /// bestätigt wurde (lokal ist trotzdem getrennt).
  Future<bool> disconnect({required bool keepData}) async {
    final revoked = await _auth.disconnect();
    if (keepData) {
      await _settings.update((s) => s.copyWith(adMobStatus: SourceStatus.historical));
    } else {
      await _db.clearAdMob();
      await ref.read(syncStatusProvider.notifier).clear(DataSource.adMob);
      await _settings.update((s) => s.copyWith(adMob: () => null, adMobStatus: SourceStatus.none));
    }
    return revoked;
  }
}

final adMobConnectorProvider = Provider<AdMobConnector>(AdMobConnector.new);
