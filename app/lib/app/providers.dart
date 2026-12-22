/// Zentrale Provider (design.md D1/D2). Der Demo-Modus tauscht alle
/// Repository-Provider auf Demo-Implementierungen; echte Clients werden dann
/// nie erzeugt.
library;

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/rate_limiter.dart';
import '../core/secret_store.dart';
import '../data/database.dart';
import '../domain/net_model.dart';
import '../repositories/customers_repository.dart';
import '../repositories/demo_repositories.dart';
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

/// Dem RevenueCat-Key fehlt die Audiences-Berechtigung (zuletzt geprüft mit
/// HTTP 403); im Demo-Modus nie (audience-based-payer-sync 7.2/8.1).
final rcAudienceForbiddenProvider = FutureProvider.autoDispose<bool>((ref) async {
  final s = ref.watch(settingsProvider);
  final rc = s.rc;
  if (s.demoMode || rc == null || s.rcStatus == SourceStatus.none) return false;
  final db = ref.watch(databaseProvider);
  final row = await (db.select(db.rcAudienceState)..where((t) => t.project.equals(rc.projectId))).getSingleOrNull();
  return row?.result == 'forbidden';
});

/// Platz für den Werbebanner zwischen Inhalt und Navigation (in-app-advertising).
/// `null` → der Platz entfällt.
final bannerSlotProvider = Provider<Widget?>((ref) => null);

final netModelProvider = Provider<NetModel>((ref) => ref.watch(settingsProvider.select((s) => s.netModel)));

final demoDataProvider = Provider<DemoData>(
  (ref) => generateDemoData(appVersion: ref.watch(appVersionProvider), now: ref.read(clockProvider).now()),
);

/// Gemeinsamer RevenueCat-Client je Installation (Key aus dem sicheren Speicher).
final _rcClientProvider = FutureProvider<RevenueCatClient>((ref) async {
  final rc = ref.watch(settingsProvider.select((s) => s.rc));
  final key = await ref.read(secretStoreProvider).read(SecretKey.revenueCatKey);
  if (rc == null || key == null) throw StateError('RevenueCat nicht verbunden');
  return ref.read(networkClientFactoryProvider).revenueCat(apiKey: key, projectId: rc.projectId);
});

final revenueCatRepositoryProvider = Provider<RevenueCatRepository?>((ref) {
  if (ref.watch(demoModeProvider)) {
    final clock = ref.read(clockProvider);
    return DemoRevenueCatRepository(ref.watch(demoDataProvider), now: clock.now);
  }
  final s = ref.watch(settingsProvider);
  if (s.rc == null || s.rcStatus == SourceStatus.none) return null;
  return RealRevenueCatRepository(
    db: ref.watch(databaseProvider),
    project: s.rc!.projectId,
    currency: s.reportCurrency,
    client: () => ref.read(_rcClientProvider.future),
    clock: ref.read(clockProvider),
  );
});

final transactionsRepositoryProvider = Provider<TransactionsRepository?>((ref) {
  if (ref.watch(demoModeProvider)) return DemoTransactionsRepository(ref.watch(demoDataProvider));
  final s = ref.watch(settingsProvider);
  if (s.rc == null || s.rcStatus == SourceStatus.none) return null;
  final db = ref.watch(databaseProvider);
  return RealTransactionsRepository(
    db: db,
    project: s.rc!.projectId,
    syncFactory: () async => TxSync(
      db: db,
      client: await ref.read(_rcClientProvider.future),
      project: s.rc!.projectId,
      reportCurrency: s.reportCurrency,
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
  final s = ref.watch(settingsProvider);
  if (s.rc == null || s.rcStatus == SourceStatus.none) return null;
  return CustomersRepository.real(
    db: ref.watch(databaseProvider),
    project: s.rc!.projectId,
    reportCurrency: s.reportCurrency,
    now: clock.now,
  );
});

/// Öffnet einen Link im externen Browser (in Tests ersetzbar).
final urlLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

final adMobRepositoryProvider = Provider<AdMobRepository?>((ref) {
  if (ref.watch(demoModeProvider)) return DemoAdMobRepository(ref.watch(demoDataProvider));
  final s = ref.watch(settingsProvider);
  if (s.adMob == null || s.adMobStatus == SourceStatus.none) return null;
  final db = ref.watch(databaseProvider);
  final publisher = s.adMob!.publisherId;
  return RealAdMobRepository(
    db: db,
    publisherId: publisher,
    sync: () async => AdMobSync(
      db: db,
      client: ref
          .read(networkClientFactoryProvider)
          .adMob(
            adMobTokenProvider(ref.read(adMobAuthProvider)),
            onTokenRejected: adMobTokenRejected(ref.read(adMobAuthProvider)),
          ),
      publisherId: publisher,
      currency: s.reportCurrency,
      clock: ref.read(clockProvider),
    ),
  );
});
