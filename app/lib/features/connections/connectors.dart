/// Verbinden, Prüfen und Trennen der Datenquellen (revenuecat-connection,
/// admob-connection). Reine Logik ohne UI; die Dialoge rufen diese Klassen.
library;

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/rc_migration.dart' show rcKeyMigrationSetting;
import '../../app/sync_status.dart';
import '../../app/settings.dart';
import '../../core/errors.dart';
import '../../core/log.dart';
import '../../core/project_icons.dart';
import '../../core/secret_store.dart';
import '../../data/customers_dao.dart';
import '../../data/database.dart';
import '../../data/projects_dao.dart';
import '../../domain/connection_state.dart';
import '../../sources/admob/admob_auth.dart';
import '../../sources/admob/admob_client.dart';
import '../../sources/admob/admob_sync.dart';
import '../../sources/revenuecat/audience.dart';
import '../../sources/revenuecat/rc_client.dart';
import '../transactions/tx_sync_controller.dart';

// ---------------------------------------------------------------------------
// RevenueCat
// ---------------------------------------------------------------------------

enum RcCheckError { empty, publicSdkKey, developerKey, format, invalid, noProjects, otherProject, network }

class RcCheckResult {
  const RcCheckResult.ok(this.projects) : error = null;
  const RcCheckResult.error(this.error) : projects = const [];
  final List<RcProject> projects;
  final RcCheckError? error;
}

/// Name und Icon-Adresse eines Projekts höchstens so oft abrufen.
const rcListingMaxAge = Duration(hours: 24);

class RcConnector {
  RcConnector(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);
  SecretStore get _secrets => ref.read(secretStoreProvider);
  SettingsController get _settings => ref.read(settingsProvider.notifier);
  ProjectIconStore get _icons => ref.read(projectIconStoreProvider);
  List<IncludedProject> get _projects => ref.read(settingsProvider).rcProjects;

  bool isIncluded(String projectId) => _projects.any((p) => p.id == projectId);

  /// Formatprüfung, danach lesender Abruf der zugänglichen Projekte.
  /// [replaceFor]: Der Key soll den Key dieses Projekts ersetzen und muss
  /// daher zu ihm gehören.
  Future<RcCheckResult> check(String rawKey, {String? replaceFor}) async {
    final key = rawKey.trim();
    switch (checkRevenueCatKeyFormat(key)) {
      case KeyFormatProblem.empty:
        return const RcCheckResult.error(RcCheckError.empty);
      case KeyFormatProblem.publicSdkKey:
        return const RcCheckResult.error(RcCheckError.publicSdkKey);
      case KeyFormatProblem.developerKey:
        return const RcCheckResult.error(RcCheckError.developerKey);
      case KeyFormatProblem.notSecret:
        return const RcCheckResult.error(RcCheckError.format);
      case null:
    }
    try {
      final projects = await ref.read(networkClientFactoryProvider).revenueCat(apiKey: key).listProjects();
      if (projects.isEmpty) return const RcCheckResult.error(RcCheckError.noProjects);
      if (replaceFor != null) {
        final own = projects.where((p) => p.id == replaceFor).toList();
        return own.isEmpty ? const RcCheckResult.error(RcCheckError.otherProject) : RcCheckResult.ok(own);
      }
      return RcCheckResult.ok(projects);
    } on SourceException catch (e) {
      AppLog.error('RevenueCat-Key prüfen', e);
      return RcCheckResult.error(e.isAuthorization ? RcCheckError.invalid : RcCheckError.network);
    }
  }

  /// Speichert den (bereits geprüften) Key sicher und bezieht [project] ein.
  /// Ist es schon einbezogen, wird nur sein Key ersetzt; Daten bleiben, auch
  /// die der anderen Projekte. Prüft danach lesend die Audience-Abfrage
  /// (revenuecat-connection) und liefert true, wenn dem Key die
  /// Audiences-Berechtigung fehlt; der Key ist dann trotzdem gespeichert.
  Future<bool> save(String rawKey, RcProject project) async {
    final key = rawKey.trim();
    await _secrets.write(SecretKey.revenueCat(project.id), key);
    if (ref.read(settingsProvider).demoMode) await _settings.update((s) => s.copyWith(demoMode: false));
    final included = IncludedProject(
      id: project.id,
      name: project.name,
      maskedKey: maskKey(key),
      status: SourceStatus.connected,
      iconUrl: project.iconUrl,
      iconUrlLarge: project.iconUrlLarge,
      lastListedAt: ref.read(clockProvider).now().toUtc(),
    );
    await _settings.updateProjects(
      (list) => [
        for (final p in list)
          if (p.id != project.id) p,
        included,
      ],
    );
    // Auch bei gleicher Maskierung den neuen Key verwenden.
    ref.invalidate(rcClientProvider(project.id));
    unawaited(loadIcon(included));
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

  // ---- Name und Icon ----

  /// Lädt fehlende Icons eines Projekts; Fehler führen zum Platzhalter.
  Future<void> loadIcon(IncludedProject p) async {
    final urls = [p.iconUrl, p.iconUrlLarge];
    if (!await _icons.ensure(p.id, urls) || !ref.mounted) return;
    for (final url in urls.whereType<String>()) {
      ref.invalidate(projectIconProvider((id: p.id, url: url)));
    }
  }

  static IncludedProject previewOf(RcProject p) =>
      IncludedProject(id: p.id, name: p.name, iconUrl: p.iconUrl, iconUrlLarge: p.iconUrlLarge);

  /// Icons der Projekte eines geprüften, noch nicht gespeicherten Keys.
  void previewIcons(List<RcProject> projects) {
    for (final p in projects) {
      unawaited(loadIcon(previewOf(p)));
    }
  }

  /// Verwirft Vorschau-Icons von Projekten, die nicht hinzugefügt wurden.
  Future<void> discardPreview(List<RcProject> projects) async {
    for (final p in projects) {
      if (!isIncluded(p.id)) await _icons.delete(p.id);
    }
  }

  final Set<String> _iconsTried = {};
  Future<void>? _listing;

  /// Übernimmt Name und Icon-Adresse jedes Projekts höchstens einmal täglich,
  /// je Projekt mit dessen Key. Fehlt das Projekt in der Liste, ist der Key
  /// nicht mehr gültig dafür. Fehler bleiben folgenlos (nächster Abruf).
  Future<void> refreshListings() => _listing ??= _refreshListings()
      .catchError((Object e) => AppLog.error('Projektdaten abrufen', e))
      .whenComplete(() => _listing = null);

  Future<void> _refreshListings() async {
    final now = ref.read(clockProvider).now().toUtc();
    await Future.wait([
      for (final p in _projects)
        if (p.usable) _refreshListing(p, now),
    ]);
    if (!ref.mounted) return;
    for (final p in _projects) {
      // Je Start ein Versuch pro Adresse, z. B. nach einem Abruf im Hintergrund.
      final missing = [p.iconUrl, p.iconUrlLarge].whereType<String>().any((u) => _iconsTried.add('${p.id} $u'));
      if (missing) unawaited(loadIcon(p));
    }
  }

  Future<void> _refreshListing(IncludedProject p, DateTime now) async {
    final last = p.lastListedAt;
    if (last != null && now.difference(last) < rcListingMaxAge) return;
    try {
      if (ref.read(rcClientProvider(p.id)).hasError) ref.invalidate(rcClientProvider(p.id));
      final list = await (await ref.read(rcClientProvider(p.id).future)).listProjects();
      if (!ref.mounted) return;
      final own = list.where((x) => x.id == p.id).firstOrNull;
      if (own == null) {
        await markReauthRequired(p.id);
        return;
      }
      await _settings.updateProject(
        p.id,
        (x) => x.copyWith(
          name: own.name,
          iconUrl: () => own.iconUrl,
          iconUrlLarge: () => own.iconUrlLarge,
          lastListedAt: now,
        ),
      );
    } on SourceException catch (e) {
      AppLog.error('Projektdaten abrufen', e);
      if (e.isAuthorization) await markReauthRequired(p.id);
    }
  }

  // ---- Entfernen und Trennen ----

  /// Key eines noch nicht umgezogenen Projekts (Update) mitlöschen.
  Future<void> _dropLegacyKey(String? project) async {
    final pending = await _db.getSetting(rcKeyMigrationSetting);
    if (pending == null || project != null && pending != project) return;
    await _secrets.delete(SecretKey.legacyRevenueCatKey);
    await _db.deleteSetting(rcKeyMigrationSetting);
  }

  /// Entfernt ein Projekt mit Key, Icon und allen Daten; die übrigen Projekte
  /// bleiben unverändert.
  Future<void> removeProject(String id) async {
    await _secrets.delete(SecretKey.revenueCat(id));
    await _dropLegacyKey(id);
    // Zuerst aus der Liste: beendet laufende Abrufe und blendet Daten aus.
    await _settings.updateProjects(
      (list) => [
        for (final p in list)
          if (p.id != id) p,
      ],
    );
    ref.invalidate(rcClientProvider(id));
    await ProjectsDao(_db).remove(id);
    await _icons.delete(id);
    await _afterSync(() async {
      if (!isIncluded(id)) await _db.clearRevenueCat(project: id);
    });
  }

  /// Ein gerade auslaufender Sync kann noch einen Block schreiben: danach
  /// erneut löschen.
  Future<void> _afterSync(Future<void> Function() job) async {
    final active = ref.read(txSyncControllerProvider.notifier).active;
    if (active == null) return;
    await active;
    await job();
  }

  /// Trennen: Keys aller Projekte löschen; Daten behalten (historisch) oder löschen.
  Future<void> disconnect({required bool keepData}) async {
    final ids = [for (final p in _projects) p.id];
    for (final id in ids) {
      await _secrets.delete(SecretKey.revenueCat(id));
    }
    await _dropLegacyKey(null);
    if (keepData) {
      await _settings.updateProjects((list) => [for (final p in list) p.copyWith(status: SourceStatus.historical)]);
    } else {
      await _settings.updateProjects((_) => const []);
      await _db.clearRevenueCat();
      for (final id in ids) {
        await _icons.delete(id);
      }
      await ref.read(syncStatusProvider.notifier).clear(DataSource.revenueCat);
      await _afterSync(() async {
        if (_projects.isEmpty) await _db.clearRevenueCat();
      });
    }
    for (final id in ids) {
      ref.invalidate(rcClientProvider(id));
    }
  }

  /// Key eines Projekts abgelehnt (401/403 bei einem Abruf): keine
  /// automatischen Abrufe mehr für dieses Projekt.
  Future<void> markReauthRequired(String project) =>
      _settings.updateProject(project, (p) => p.copyWith(status: nextStatus(p.status, ConnectionEvent.authRevoked)));

  /// Kennzeichnet alle Projekte mit Autorisierungsfehler.
  Future<void> markRejected(Map<String, SourceException> errors) async {
    for (final e in errors.entries) {
      if (e.value.isAuthorization) await markReauthRequired(e.key);
    }
  }

  /// Berichtswährung ändern: gecachte Kennzahlen verwerfen (sie würden sonst
  /// in der falschen Währung angezeigt).
  Future<void> setReportCurrency(String currency) async {
    final c = currency.toUpperCase();
    if (c == ref.read(settingsProvider).reportCurrency) return;
    await _db.clearRevenueCatCharts();
    await _settings.update((s) => s.copyWith(reportCurrency: c));
    final ids = [for (final p in _projects) p.id];
    if (ids.isNotEmpty) await CustomersDao.forProjects(_db, ids, reportCurrency: c).refreshRevenue();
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
