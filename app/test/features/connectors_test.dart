import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/features/connections/connectors.dart';
import 'package:revenuewatch/sources/admob/admob_auth.dart';
import 'package:revenuewatch/sources/admob/admob_client.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../fixtures/admob_reports.dart';
import '../helpers/fake_http.dart';
import '../helpers/fakes.dart';

const _account = PublisherAccount(publisherId: 'pub-1', currencyCode: 'EUR', reportingTimeZone: 'Europe/Berlin');

FakeReply _accounts(List<String> ids) => FakeReply(200, {
  'account': [
    for (final id in ids) {'publisherId': id, 'currencyCode': 'EUR', 'reportingTimeZone': 'Europe/Berlin'},
  ],
});

FakeReply _apps() => const FakeReply(200, {
  'apps': [
    {
      'appId': androidApp,
      'platform': 'ANDROID',
      'linkedAppInfo': {'displayName': 'Alpha'},
    },
    {
      'appId': iosApp,
      'platform': 'IOS',
      'manualAppInfo': {'displayName': 'Beta'},
    },
  ],
});

/// Ein Kunde im Kundenbestand von [project].
Future<void> _seedCustomer(AppDatabase db, String project) async {
  final now = DateTime.utc(2026, 12, 22);
  final sub = CustomerSubscription(
    id: 's1',
    productId: 'premium',
    store: 'app_store',
    status: 'active',
    startsAt: now.subtract(const Duration(days: 30)),
  );
  final events = [LifecycleEvent(type: LifecycleType.cancellation, at: now, subscriptionId: 's1')];
  await CustomersDao(db, project, reportCurrency: 'EUR').replaceCustomer(
    'kunde',
    subscriptions: [sub],
    events: events,
    derived: deriveCustomer(subscriptions: [sub], events: events, hasPurchases: true, now: now),
    now: now,
  );
}

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeFactory factory;
  late InMemorySecretStore secrets;
  late FakeAuth auth;

  ProviderContainer container([AppSettings initial = const AppSettings()]) {
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        secretStoreProvider.overrideWithValue(secrets),
        networkClientFactoryProvider.overrideWithValue(factory),
        adMobAuthProvider.overrideWithValue(auth),
        clockProvider.overrideWithValue(FakeClock()),
        initialSettingsProvider.overrideWithValue(initial),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    factory = FakeFactory(http);
    secrets = InMemorySecretStore();
    auth = FakeAuth();
  });
  tearDown(() => db.close());

  group('RevenueCat', () {
    test('SDK-Key und falsches Format werden ohne Netzwerk abgewiesen', () async {
      final c = container();
      final rc = c.read(rcConnectorProvider);
      expect((await rc.check('')).error, RcCheckError.empty);
      expect((await rc.check('appl_abcdefghijkl')).error, RcCheckError.publicSdkKey);
      expect((await rc.check('goog_abcdefghijkl')).error, RcCheckError.publicSdkKey);
      expect((await rc.check('hello world key')).error, RcCheckError.format);
      expect(http.requests, isEmpty);
    });

    test('401 → ungültig, nichts gespeichert', () async {
      http.path('/projects', const FakeReply(401));
      final c = container();
      final r = await c.read(rcConnectorProvider).check('sk_abcdefghijklmnop');
      expect(r.error, RcCheckError.invalid);
      expect(secrets.values, isEmpty);
      expect(c.read(settingsProvider).rcStatus, SourceStatus.none);
    });

    test('Kein Projekt zugänglich', () async {
      http.path('/projects', const FakeReply(200, {'items': <Object>[]}));
      final r = await container().read(rcConnectorProvider).check('sk_abcdefghijklmnop');
      expect(r.error, RcCheckError.noProjects);
    });

    test('Gültiger Key: Projekte, Speichern im sicheren Speicher, maskiert in den Einstellungen', () async {
      http.path(
        '/projects',
        const FakeReply(200, {
          'items': [
            {'id': 'proj1', 'name': 'Eins'},
            {'id': 'proj2', 'name': 'Zwei'},
          ],
        }),
      );
      final c = container();
      final rc = c.read(rcConnectorProvider);
      final r = await rc.check('  sk_abcdefghijklmnop  ');
      expect(r.projects.map((p) => p.name), ['Eins', 'Zwei']);
      await rc.save('  sk_abcdefghijklmnop  ', r.projects[1]);
      expect(secrets.values[SecretKey.revenueCatKey], 'sk_abcdefghijklmnop');
      final s = c.read(settingsProvider);
      expect(s.rc!.projectId, 'proj2');
      expect(s.rc!.maskedKey, 'sk_…mnop');
      expect(s.rcStatus, SourceStatus.connected);
      // Persistiert, Key nie in der DB.
      final rows = await db.select(db.settings).get();
      expect(rows.any((r) => r.value.contains('sk_abcdefghijklmnop')), isFalse);
      expect((await SettingsStore(db).load()).rc!.projectId, 'proj2');
    });

    group('Hinweis auf fehlende Audiences-Berechtigung', () {
      void projects() => http.path(
        '/projects',
        const FakeReply(200, {
          'items': [
            {'id': 'proj1', 'name': 'Eins'},
          ],
        }),
      );

      test('Key ohne Audiences-Berechtigung: gespeichert, Hinweis, Rückfall vorgemerkt', () async {
        projects();
        http.path('/audiences/actions/preview', const FakeReply(403, {'type': 'authorization_error'}));
        final c = container();
        final rc = c.read(rcConnectorProvider);
        final r = await rc.check('sk_abcdefghijklmnop');
        expect(await rc.save('sk_abcdefghijklmnop', r.projects.single), isTrue);
        expect(secrets.values[SecretKey.revenueCatKey], 'sk_abcdefghijklmnop');
        expect(c.read(settingsProvider).rcStatus, SourceStatus.connected);
        final state = (await db.select(db.rcAudienceState).get()).single;
        expect(state.project, 'proj1');
        expect(state.result, 'forbidden');
        expect(state.keyFingerprint, isNotNull);
        expect(state.keyFingerprint, isNot(contains('abcdefgh')));
        final req = http.requests.lastWhere((q) => q.uri.path.contains('/audiences/'));
        expect(req.method, 'POST');
        expect(req.uri.path, '/v2/projects/proj1/audiences/actions/preview');
      });

      test('Key mit Audiences-Berechtigung: kein Hinweis', () async {
        projects();
        http.path(
          '/audiences/actions/preview',
          const FakeReply(200, {
            'stats': {'total_customers': 0, 'is_approximate': false},
            'customer_sample': <Object>[],
          }),
        );
        final c = container();
        final rc = c.read(rcConnectorProvider);
        expect(await rc.save('sk_abcdefghijklmnop', const RcProject('proj1', 'Eins')), isFalse);
        expect((await db.select(db.rcAudienceState).get()).single.result, 'available');
      });

      test('Netzwerkfehler bei der Prüfung: gespeichert, kein Hinweis, nichts vorgemerkt', () async {
        projects();
        http.path('/audiences/actions/preview', const FakeReply(503));
        final c = container();
        expect(
          await c.read(rcConnectorProvider).save('sk_abcdefghijklmnop', const RcProject('proj1', 'Eins')),
          isFalse,
        );
        expect(await db.select(db.rcAudienceState).get(), isEmpty);
        expect(c.read(settingsProvider).rcStatus, SourceStatus.connected);
      });
    });

    test('Projektwechsel verwirft alte Daten, gleiches Projekt behält sie', () async {
      final c = container(
        const AppSettings(
          rc: RcConnection(projectId: 'old', projectName: 'Alt', maskedKey: 'sk_…1111'),
          rcStatus: SourceStatus.connected,
        ),
      );
      Future<void> seed() async {
        await db
            .into(db.rcOverview)
            .insertOnConflictUpdate(RcOverviewCompanion.insert(project: 'old', currency: 'EUR', fetchedAt: 1));
        await _seedCustomer(db, 'old');
      }

      await seed();
      final rc = c.read(rcConnectorProvider);
      expect(rc.switchesProject(const RcProject('old', 'Alt')), isFalse);
      await rc.save('sk_abcdefghijklmnop', const RcProject('old', 'Alt'));
      expect(await db.select(db.rcOverview).get(), hasLength(1));
      expect(await db.select(db.rcCustomers).get(), hasLength(1));
      expect(rc.switchesProject(const RcProject('new', 'Neu')), isTrue);
      await rc.save('sk_abcdefghijklmnop', const RcProject('new', 'Neu'));
      expect(await db.select(db.rcOverview).get(), isEmpty);
      // Kunden-Seite zeigt keine Kunden des alten Projekts mehr.
      expect(await db.select(db.rcCustomers).get(), isEmpty);
      expect(await db.select(db.rcSubscriptions).get(), isEmpty);
      expect(await db.select(db.rcLifecycleEvents).get(), isEmpty);
    });

    test('Trennen: behalten → historisch, löschen → alles weg', () async {
      final c = container(
        const AppSettings(
          rc: RcConnection(projectId: 'p', projectName: 'P', maskedKey: 'sk_…1111'),
          rcStatus: SourceStatus.connected,
        ),
      );
      secrets.values[SecretKey.revenueCatKey] = 'sk_abcdefghijklmnop';
      await db.into(db.rcOverview).insert(RcOverviewCompanion.insert(project: 'p', currency: 'EUR', fetchedAt: 1));
      await _seedCustomer(db, 'p');
      final rc = c.read(rcConnectorProvider);
      await rc.disconnect(keepData: true);
      expect(await db.select(db.rcCustomers).get(), hasLength(1));
      expect(await db.select(db.rcSubscriptions).get(), hasLength(1));
      expect(secrets.values, isEmpty);
      expect(c.read(settingsProvider).rcStatus, SourceStatus.historical);
      expect(c.read(settingsProvider).rcHasData, isTrue);
      expect(await db.select(db.rcOverview).get(), hasLength(1));
      await rc.disconnect(keepData: false);
      expect(c.read(settingsProvider).rc, isNull);
      expect(c.read(settingsProvider).rcStatus, SourceStatus.none);
      expect(await db.select(db.rcOverview).get(), isEmpty);
      expect(await db.select(db.rcCustomers).get(), isEmpty);
      expect(await db.select(db.rcSubscriptions).get(), isEmpty);
      expect(await db.select(db.rcLifecycleEvents).get(), isEmpty);
    });

    test('Berichtswährung ändern verwirft gecachte Kennzahlen', () async {
      final c = container();
      await db.into(db.rcOverview).insert(RcOverviewCompanion.insert(project: 'p', currency: 'EUR', fetchedAt: 1));
      await c.read(rcConnectorProvider).setReportCurrency('usd');
      expect(c.read(settingsProvider).reportCurrency, 'USD');
      expect(await db.select(db.rcOverview).get(), isEmpty);
    });
  });

  group('AdMob', () {
    void routes({int reportStatus = 200}) {
      http.path('/v1/accounts/pub-1/apps', _apps());
      http.handler = (o) {
        if (!o.uri.path.contains('networkReport')) return null;
        if (reportStatus != 200) return FakeReply(reportStatus);
        return FakeReply(200, reportJson([reportRow('20260815', androidApp, 'ANDROID', name: 'Alpha')]));
      };
      http.on((u) => u.path == '/v1/accounts', _accounts(['pub-1']));
    }

    test('Abbruch und abgewählter Scope: keine Verbindung, kein Abruf', () async {
      final c = container();
      auth.outcome = AuthOutcome.cancelled;
      expect((await c.read(adMobConnectorProvider).signInAndListAccounts()).error, AdMobConnectError.cancelled);
      auth.outcome = AuthOutcome.scopeDenied;
      expect((await c.read(adMobConnectorProvider).signInAndListAccounts()).error, AdMobConnectError.scopeDenied);
      expect(http.requests, isEmpty);
      expect(c.read(settingsProvider).adMobStatus, SourceStatus.none);
    });

    test('Kein Konto', () async {
      http.on((u) => u.path == '/v1/accounts', _accounts([]));
      final c = container();
      expect((await c.read(adMobConnectorProvider).signInAndListAccounts()).error, AdMobConnectError.noAccount);
      expect(c.read(settingsProvider).adMob, isNull);
    });

    test('Erfolg: Konto, Apps, Teilauswahl, erster Bericht → verbunden', () async {
      routes();
      final c = container();
      final con = c.read(adMobConnectorProvider);
      final accounts = await con.signInAndListAccounts();
      expect(accounts.value!.single.publisherId, 'pub-1');
      final apps = await con.listApps(accounts.value!.single);
      expect(apps.value!.map((a) => (a.name, a.platform)), [('Alpha', 'Android'), ('Beta', 'iOS')]);
      final done = await con.complete(account: _account, apps: apps.value!, selected: {androidApp});
      expect(done.ok, isTrue);
      final s = c.read(settingsProvider);
      expect(s.adMobStatus, SourceStatus.connected);
      expect(s.adMob!.timeZone, 'Europe/Berlin');
      final stored = await db.select(db.admobApps).get();
      expect({for (final a in stored) a.appId: a.selected}, {androidApp: true, iosApp: false});
      expect(stored.every((a) => a.acknowledged), isTrue);
      final state = await db.select(db.admobSyncState).getSingle();
      expect(state.timezone, 'Europe/Berlin');
      expect(state.lastOk, isNotNull);
      expect(await db.select(db.admobDaily).get(), isNotEmpty);
    });

    test('403 beim ersten Bericht: nicht verbunden', () async {
      routes(reportStatus: 403);
      final c = container();
      final con = c.read(adMobConnectorProvider);
      final apps = await con.listApps(_account);
      final r = await con.complete(account: _account, apps: apps.value!, selected: {androidApp, iosApp});
      expect(r.error, AdMobConnectError.permissionMissing);
      expect(c.read(settingsProvider).adMobStatus, SourceStatus.none);
      expect(c.read(settingsProvider).adMob, isNull);
    });

    test('Keine App ausgewählt ist nicht zulässig', () async {
      routes();
      final c = container();
      final con = c.read(adMobConnectorProvider);
      final apps = await con.listApps(_account);
      expect(() => con.complete(account: _account, apps: apps.value!, selected: {}), throwsArgumentError);
    });

    test('Kontowechsel: Warnung und Verwerfen der alten Daten', () async {
      routes();
      final c = container(
        const AppSettings(
          adMob: AdMobConnection(publisherId: 'pub-9', currency: 'USD', timeZone: 'UTC'),
          adMobStatus: SourceStatus.connected,
        ),
      );
      await db
          .into(db.admobApps)
          .insert(AdmobAppsCompanion.insert(publisher: 'pub-9', appId: 'x', name: 'Alt', platform: 'Android'));
      final con = c.read(adMobConnectorProvider);
      expect(con.switchesAccount(_account), isTrue);
      final apps = await con.listApps(_account);
      await con.complete(account: _account, apps: apps.value!, selected: {androidApp});
      final stored = await db.select(db.admobApps).get();
      expect(stored.map((a) => a.publisher).toSet(), {'pub-1'});
      expect(c.read(settingsProvider).adMob!.publisherId, 'pub-1');
    });

    test('Trennen offline: lokal getrennt, Widerruf nicht bestätigt', () async {
      final c = container(
        const AppSettings(
          adMob: AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: 'UTC'),
          adMobStatus: SourceStatus.connected,
        ),
      );
      auth.revokeOk = false;
      final revoked = await c.read(adMobConnectorProvider).disconnect(keepData: false);
      expect(revoked, isFalse);
      expect(auth.disconnects, 1);
      expect(c.read(settingsProvider).adMobStatus, SourceStatus.none);
    });
  });
}
