/// Zentrale Provider (design.md D1/D2). Der Demo-Modus tauscht alle
/// Repository-Provider auf Demo-Implementierungen; echte Clients werden dann
/// nie erzeugt.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/errors.dart';
import '../core/project_icons.dart';
import '../core/rate_limiter.dart';
import '../core/secret_store.dart';
import '../data/database.dart';
import '../data/projects_dao.dart';
import '../domain/net_model.dart';
import '../domain/rc_projects.dart';
import '../repositories/customers_repository.dart';
import '../repositories/demo_repositories.dart';
import '../repositories/multi_project_repository.dart';
import '../repositories/real_repositories.dart';
import '../repositories/repositories.dart';
import '../sources/admob/admob_auth.dart';
import '../sources/admob/admob_client.dart';
import '../sources/admob/admob_sync.dart';
import '../sources/demo/demo_generator.dart';
import '../sources/revenuecat/rc_client.dart';
import '../sources/revenuecat/tx_sync.dart';
import 'settings.dart';

final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('in main überschrieben'));
final secretStoreProvider = Provider<SecretStore>((ref) => PlatformSecretStore());
final clockProvider = Provider<Clock>((ref) => const SystemClock());
final appVersionProvider = Provider<String>(
  (ref) => const String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0'),
);
final initialSettingsProvider = Provider<AppSettings>((ref) => const AppSettings());

/// Erzeugt Netzwerk-Clients. In Tests überschreibbar (zählt Instanzen).
class NetworkClientFactory {
  const NetworkClientFactory();
  RevenueCatClient revenueCat({required String apiKey, String? projectId}) =>
      RevenueCatClient(apiKey: apiKey, projectId: projectId);
  AdMobClient adMob(TokenProvider token, {TokenRejected? onTokenRejected}) =>
      AdMobClient(token: token, onTokenRejected: onTokenRejected);
}

final networkClientFactoryProvider = Provider<NetworkClientFactory>((ref) => const NetworkClientFactory());

final adMobAuthProvider = Provider<AdMobAuth>(
  (ref) => GoogleAdMobAuth(clientId: _define(_iosClientId), serverClientId: _define(_serverClientId)),
);

// Aus `.secrets/app.json` per `--dart-define-from-file` (siehe ./do, docs/SETUP.md).
const _iosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
const _serverClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
String? _define(String v) => v.isEmpty ? null : v;

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialSettingsProvider);

  Future<void> update(AppSettings Function(AppSettings) change) async {
    state = change(state);
    await SettingsStore(ref.read(databaseProvider)).save(state);
  }

  /// Ändert die einbezogenen Projekte und speichert die Unterschiede. Daten
  /// entfernter Projekte löscht der Aufrufer (`ProjectsDao.remove`).
  Future<void> updateProjects(List<IncludedProject> Function(List<IncludedProject>) change) async {
    final before = {for (final p in state.rcProjects) p.id: p};
    final next = sortedProjects(change(state.rcProjects));
    state = state.copyWith(rcProjects: next);
    final db = ref.read(databaseProvider);
    final dao = ProjectsDao(db);
    await db.transaction(() async {
      for (final p in next) {
        if (before.remove(p.id) != p) await dao.upsert(p);
      }
      for (final id in before.keys) {
        await (db.delete(db.rcProjects)..where((t) => t.id.equals(id))).go();
      }
    });
  }

  /// Ändert ein einbezogenes Projekt; ohne Wirkung, wenn es entfernt wurde.
  Future<void> updateProject(String id, IncludedProject Function(IncludedProject) change) =>
      updateProjects((list) => [for (final p in list) p.id == id ? change(p) : p]);

  Future<void> setNetModel(NetModel m) => update((s) => s.copyWith(netModel: m));

  Future<void> setThemeMode(ThemeMode mode) => update((s) => s.copyWith(themeMode: mode));

  Future<void> setArea(AppArea area) => update((s) => s.copyWith(area: area));

  Future<void> setNav(NavState Function(NavState) change) => update((s) => s.copyWith(nav: change(s.nav)));

  Future<void> setRcDetail(RcDetailSelection d) => setNav((n) => n.copyWith(rcDetail: d));

  Future<void> setAdAnalysis(AdAnalysisSelection a) => setNav((n) => n.copyWith(adAnalysis: a));
}

/// Zähler für lokale Datenänderungen (z. B. App-Auswahl), damit Bereiche
/// ihren Stand neu aus der DB lesen.
class DataVersion extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final dataVersionProvider = NotifierProvider<DataVersion, int>(DataVersion.new);

/// Fortschritt des AdMob-Backfills in Prozent; null = läuft nicht.
/// Wird vom AdMob-Bereich gesetzt und in „Gesamt“ angezeigt.
class BackfillProgress extends Notifier<int?> {
  @override
  int? build() => null;
  void set(int? percent) => state = percent;
}

final backfillProgressProvider = NotifierProvider<BackfillProgress, int?>(BackfillProgress.new);

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

final demoModeProvider = Provider<bool>((ref) => ref.watch(settingsProvider.select((s) => s.demoMode)));

/// Einbezogene RevenueCat-Projekte der Anzeige (im Demo-Modus die
/// Demo-Projekte), in fester Reihenfolge.
final includedProjectsProvider = Provider<List<IncludedProject>>((ref) {
  if (ref.watch(demoModeProvider)) return [for (final p in ref.watch(demoDataProvider).projects) p.included];
  return ref.watch(settingsProvider.select((s) => s.rcProjects));
});

/// Projekte, deren Key die Audiences-Berechtigung fehlt (zuletzt geprüft mit
/// HTTP 403); im Demo-Modus nie (audience-based-payer-sync 7.2/8.1).
final rcAudienceForbiddenProvider = FutureProvider.autoDispose<List<IncludedProject>>((ref) async {
  if (ref.watch(demoModeProvider)) return const [];
  final projects = ref.watch(settingsProvider.select((s) => s.rcProjects));
  if (projects.isEmpty) return const [];
  final db = ref.watch(databaseProvider);
  final rows = await (db.select(db.rcAudienceState)..where((t) => t.result.equals('forbidden'))).get();
  final ids = {for (final r in rows) r.project};
  return [
    for (final p in projects)
      if (p.usable && ids.contains(p.id)) p,
  ];
});

final projectIconStoreProvider = Provider<ProjectIconStore>(
  (ref) =>
      ProjectIconStore(directory: () async => Directory('${(await getApplicationSupportDirectory()).path}/rc_icons')),
);

/// Gespeichertes Icon eines Projekts; null → Platzhalter.
final projectIconProvider = FutureProvider.autoDispose.family<File?, ({String id, String url})>((ref, key) async {
  try {
    return await ref.watch(projectIconStoreProvider).cached(key.id, key.url);
  } catch (_) {
    return null; // Verzeichnis nicht verfügbar: Platzhalter
  }
});

/// Platz für den Werbebanner zwischen Inhalt und Navigation (in-app-advertising).
/// `null` → der Platz entfällt.
final bannerSlotProvider = Provider<Widget?>((ref) => null);

final netModelProvider = Provider<NetModel>((ref) => ref.watch(settingsProvider.select((s) => s.netModel)));

final demoDataProvider = Provider<DemoData>(
  (ref) => generateDemoData(appVersion: ref.watch(appVersionProvider), now: ref.read(clockProvider).now()),
);

/// RevenueCat-Client je Projekt mit dessen Key aus dem sicheren Speicher.
/// Nach dem Ersetzen eines Keys neu erzeugt.
final rcClientProvider = FutureProvider.family<RevenueCatClient, String>((ref, project) async {
  ref.watch(
    settingsProvider.select((s) => s.rcProjects.where((p) => p.id == project).map((p) => p.maskedKey).firstOrNull),
  );
  String? key;
  try {
    key = await ref.read(secretStoreProvider).read(SecretKey.revenueCat(project));
  } catch (_) {
    key = null; // z. B. Speicher noch gesperrt: Der Status ändert sich nicht.
  }
  if (key == null) throw const SourceException(ErrorKind.unknown, source: DataSource.revenueCat);
  return ref.read(networkClientFactoryProvider).revenueCat(apiKey: key, projectId: project);
  // Keine automatische Wiederholung: Der Aufrufer behandelt den Fehler.
}, retry: (_, _) => null);

/// Liest den Client frisch: Ein fehlgeschlagener Zugriff auf den Speicher
/// darf nicht bis zum Neustart nachwirken.
Future<RevenueCatClient> _rcClient(Ref ref, String project) {
  if (ref.read(rcClientProvider(project)).hasError) ref.invalidate(rcClientProvider(project));
  return ref.read(rcClientProvider(project).future);
}

final revenueCatRepositoryProvider = Provider<RevenueCatRepository?>((ref) {
  final clock = ref.read(clockProvider);
  if (ref.watch(demoModeProvider)) {
    return MultiProjectRevenueCatRepository.of([
      for (final p in ref.watch(demoDataProvider).projects)
        DemoRevenueCatRepository(p, now: clock.now, included: p.included),
    ]);
  }
  final projects = ref.watch(settingsProvider.select((s) => s.rcProjects));
  final currency = ref.watch(settingsProvider.select((s) => s.reportCurrency));
  if (projects.isEmpty) return null;
  return MultiProjectRevenueCatRepository.of([
    for (final p in projects)
      RealRevenueCatRepository(
        db: ref.watch(databaseProvider),
        project: p.id,
        included: p,
        currency: currency,
        client: () => _rcClient(ref, p.id),
        clock: clock,
      ),
  ]);
});

final transactionsRepositoryProvider = Provider<TransactionsRepository?>((ref) {
  if (ref.watch(demoModeProvider)) return DemoTransactionsRepository(ref.watch(demoDataProvider));
  final projects = ref.watch(settingsProvider.select((s) => s.rcProjects));
  final currency = ref.watch(settingsProvider.select((s) => s.reportCurrency));
  if (projects.isEmpty) return null;
  final db = ref.watch(databaseProvider);
  return RealTransactionsRepository(
    db: db,
    projects: projects,
    syncFactory: (project) async => TxSync(
      db: db,
      client: await _rcClient(ref, project),
      project: project,
      reportCurrency: currency,
      owner: 'app-${identityHashCode(ref)}',
      clock: ref.read(clockProvider),
    ),
  );
});

/// Kundensicht (customer-lifecycle-view); null ohne RevenueCat-Daten.
final customersRepositoryProvider = Provider<CustomersRepository?>((ref) {
  final clock = ref.read(clockProvider);
  if (ref.watch(demoModeProvider)) {
    final repo = CustomersRepository.demo(ref.watch(demoDataProvider), now: clock.now);
    ref.onDispose(repo.dispose);
    return repo;
  }
  final projects = ref.watch(settingsProvider.select((s) => s.rcProjects));
  final currency = ref.watch(settingsProvider.select((s) => s.reportCurrency));
  if (projects.isEmpty) return null;
  return CustomersRepository.real(
    db: ref.watch(databaseProvider),
    projects: projects,
    reportCurrency: currency,
    now: clock.now,
    client: (project) => _rcClient(ref, project),
  );
});

/// Öffnet einen Link im externen Browser (in Tests ersetzbar).
final urlLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

final adMobRepositoryProvider = Provider<AdMobRepository?>((ref) {
  final clock = ref.read(clockProvider);
  if (ref.watch(demoModeProvider)) return DemoAdMobRepository(ref.watch(demoDataProvider), now: clock.now);
  // Nur die benötigten Einstellungen: Ein neues Repository (z. B. bei jedem
  // Bereichswechsel) würde einen laufenden Abruf nicht mehr teilen.
  final (publisher, currency) = ref.watch(
    settingsProvider.select(
      (s) => (s.adMobStatus == SourceStatus.none ? null : s.adMob?.publisherId, s.reportCurrency),
    ),
  );
  if (publisher == null) return null;
  final db = ref.watch(databaseProvider);
  return RealAdMobRepository(
    db: db,
    publisherId: publisher,
    currency: currency,
    clock: clock,
    sync: () async => AdMobSync(
      db: db,
      client: ref
          .read(networkClientFactoryProvider)
          .adMob(
            adMobTokenProvider(ref.read(adMobAuthProvider)),
            onTokenRejected: adMobTokenRejected(ref.read(adMobAuthProvider)),
          ),
      publisherId: publisher,
      currency: currency,
      clock: clock,
    ),
  );
});

/// Führt [reload] nach einer Änderung der Einstellungen aus, sobald auch die
/// davon abhängigen Provider neu sind: Während der Benachrichtigung selbst
/// liefert `ref.read` noch das Repository mit den bisherigen Projekten.
void reloadAfterChange(State state, void Function() reload) => scheduleMicrotask(() {
  if (state.mounted) reload();
});
