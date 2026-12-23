import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/project_icons.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/projects_dao.dart';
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
  late Directory iconDir;

  ProviderContainer container([AppSettings initial = const AppSettings()]) {
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        secretStoreProvider.overrideWithValue(secrets),
        networkClientFactoryProvider.overrideWithValue(factory),
        adMobAuthProvider.overrideWithValue(auth),
        clockProvider.overrideWithValue(FakeClock()),
        projectIconStoreProvider.overrideWithValue(
          ProjectIconStore(directory: () async => iconDir, dio: fakeDio(http)),
        ),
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
    iconDir = Directory.systemTemp.createTempSync('rw_icons');
  });
  tearDown(() async {
    await db.close();
    iconDir.deleteSync(recursive: true);
  });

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
      expect(secrets.values[const SecretKey.revenueCat('proj2')], 'sk_abcdefghijklmnop');
      final s = c.read(settingsProvider);
      expect(s.rcProjects.single.id, 'proj2');
      expect(s.rcProjects.single.maskedKey, 'sk_…mnop');
      expect(s.rcStatus, SourceStatus.connected);
      // Persistiert, Key nie in der DB.
      final rows = await db.select(db.settings).get();
      expect(rows.any((r) => r.value.contains('sk_abcdefghijklmnop')), isFalse);
      expect((await SettingsStore(db).load()).rcProjects.single.id, 'proj2');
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
        expect(secrets.values[const SecretKey.revenueCat('proj1')], 'sk_abcdefghijklmnop');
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

    group('Mehrere Projekte', () {
      const a = IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…aaaa');
      const b = IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…bbbb');
      const c3 = IncludedProject(id: 'c', name: 'Gamma', maskedKey: 'sk_…cccc');

      Future<void> seed(String id) async {
        await db.into(db.rcOverview).insert(RcOverviewCompanion.insert(project: id, currency: 'EUR', fetchedAt: 1));
        await _seedCustomer(db, id);
        await ProjectsDao(db).upsert({'a': a, 'b': b, 'c': c3}[id]!);
        secrets.values[SecretKey.revenueCat(id)] = 'sk_key_of_$id';
      }

      Future<Set<String>> dataOf() async => {
        for (final r in await db.select(db.rcOverview).get()) r.project,
        for (final r in await db.select(db.rcCustomers).get()) r.project,
        for (final r in await db.select(db.rcSubscriptions).get()) r.project,
        for (final r in await db.select(db.rcLifecycleEvents).get()) r.project,
      };

      List<String> ids(ProviderContainer c) => [for (final p in c.read(settingsProvider).rcProjects) p.id];

      void listing(List<Map<String, Object?>> items) => http.path('/projects', FakeReply(200, {'items': items}));

      test('Zweites Projekt hinzufügen: Key und Daten des ersten bleiben', () async {
        final c = container(const AppSettings(rcProjects: [b]));
        await seed('b');
        await c.read(rcConnectorProvider).save('sk_abcdefghijklmnop', const RcProject('a', 'alpha'));
        expect(ids(c), ['a', 'b']);
        expect(secrets.values[const SecretKey.revenueCat('a')], 'sk_abcdefghijklmnop');
        expect(secrets.values[const SecretKey.revenueCat('b')], 'sk_key_of_b');
        expect(await dataOf(), {'b'});
        expect((await SettingsStore(db).load()).rcProjects.map((p) => p.id), ['a', 'b']);
      });

      test('Bereits verbundenes Projekt hinzufügen: Key ersetzt, Projekt einmal, Daten bleiben', () async {
        final c = container(const AppSettings(rcProjects: [a, b]));
        await seed('a');
        await c.read(rcConnectorProvider).save('sk_abcdefghijklmnop', const RcProject('a', 'Alpha'));
        expect(ids(c), ['a', 'b']);
        expect(c.read(settingsProvider).rcProjects.first.maskedKey, 'sk_…mnop');
        expect(secrets.values[const SecretKey.revenueCat('a')], 'sk_abcdefghijklmnop');
        expect(await dataOf(), {'a'});
      });

      test('Developer-Key wird ohne Netzwerk mit eigener Erklärung abgewiesen', () async {
        final r = await container().read(rcConnectorProvider).check('dk_abcdefghijklmnop');
        expect(r.error, RcCheckError.developerKey);
        expect(http.requests, isEmpty);
      });

      test('Key eines anderen Projekts beim Ersetzen: nichts gespeichert', () async {
        listing([
          {'id': 'b', 'name': 'Beta'},
        ]);
        final c = container(const AppSettings(rcProjects: [a]));
        await seed('a');
        final r = await c.read(rcConnectorProvider).check('sk_abcdefghijklmnop', replaceFor: 'a');
        expect(r.error, RcCheckError.otherProject);
        expect(secrets.values, {const SecretKey.revenueCat('a'): 'sk_key_of_a'});
        expect(ids(c), ['a']);
      });

      test('Ungültiger Key danach ersetzt: wieder verbunden, neuer Key in Gebrauch, Daten bleiben', () async {
        listing([
          {'id': 'b', 'name': 'Beta'},
        ]);
        final c = container(AppSettings(rcProjects: [a, b.copyWith(status: SourceStatus.reauthRequired)]));
        await seed('a');
        await seed('b');
        await c.read(rcClientProvider('b').future);
        final rc = c.read(rcConnectorProvider);
        final r = await rc.check('sk_abcdefghijklmnop', replaceFor: 'b');
        expect(r.projects.single.id, 'b');
        await rc.save('sk_abcdefghijklmnop', r.projects.single);
        expect(c.read(settingsProvider).rcProjects.map((p) => p.status), everyElement(SourceStatus.connected));
        expect(await dataOf(), {'a', 'b'});
        factory.rcKeys.clear();
        await c.read(rcClientProvider('b').future);
        expect(factory.rcKeys, ['sk_abcdefghijklmnop']);
      });

      test('Jeder Client verwendet den Key seines Projekts', () async {
        final c = container(const AppSettings(rcProjects: [a, b]));
        await seed('a');
        await seed('b');
        final ca = await c.read(rcClientProvider('a').future);
        final cb = await c.read(rcClientProvider('b').future);
        expect((ca.projectId, cb.projectId), ('a', 'b'));
        expect(factory.rcKeys, ['sk_key_of_a', 'sk_key_of_b']);
      });

      test('Fehlt der Key im Speicher, scheitert nur der Abruf; der Status bleibt', () async {
        final c = container(const AppSettings(rcProjects: [a, b]));
        await expectLater(
          c.read(rcClientProvider('a').future),
          throwsA(isA<SourceException>().having((e) => e.isAuthorization, 'auth', isFalse)),
        );
        expect(c.read(settingsProvider).rcProjects.first.status, SourceStatus.connected);
      });

      test('Eines von drei Projekten entfernen: nur dessen Key, Icon und Daten', () async {
        final c = container(const AppSettings(rcProjects: [a, b, c3]));
        for (final id in ['a', 'b', 'c']) {
          await seed(id);
        }
        const url = 'https://icons.example/b.png';
        final icons = c.read(projectIconStoreProvider);
        final file = File('${iconDir.path}/b~x')..writeAsStringSync('x');
        final other = File('${iconDir.path}/a~x')..writeAsStringSync('x');
        expect(await icons.cached('b', url), isNull);
        await c.read(rcConnectorProvider).removeProject('b');
        expect(ids(c), ['a', 'c']);
        expect(secrets.values.keys, {const SecretKey.revenueCat('a'), const SecretKey.revenueCat('c')});
        expect(await dataOf(), {'a', 'c'});
        expect((file.existsSync(), other.existsSync()), (false, true));
        expect((await SettingsStore(db).load()).rcProjects.map((p) => p.id), ['a', 'c']);
      });

      test('Trennen mit Behalten, danach eines wieder verbinden', () async {
        final c = container(const AppSettings(rcProjects: [a, b]));
        await seed('a');
        await seed('b');
        final rc = c.read(rcConnectorProvider);
        await rc.disconnect(keepData: true);
        expect(secrets.values, isEmpty);
        expect(c.read(settingsProvider).rcStatus, SourceStatus.historical);
        expect(await dataOf(), {'a', 'b'});
        await rc.save('sk_abcdefghijklmnop', const RcProject('a', 'Alpha'));
        expect(c.read(settingsProvider).rcProjects.map((p) => p.status), [
          SourceStatus.connected,
          SourceStatus.historical,
        ]);
        expect(await dataOf(), {'a', 'b'});
      });

      test('Trennen mit Löschen entfernt Keys und Daten aller Projekte', () async {
        final c = container(const AppSettings(rcProjects: [a, b]));
        await seed('a');
        await seed('b');
        await c.read(rcConnectorProvider).disconnect(keepData: false);
        expect(secrets.values, isEmpty);
        expect(ids(c), isEmpty);
        expect(await dataOf(), isEmpty);
      });

      test('Ein Key wird widerrufen: nur dieses Projekt „Key ungültig“', () async {
        final c = container(const AppSettings(rcProjects: [a, b]));
        await c.read(rcConnectorProvider).markRejected({
          'b': const SourceException(ErrorKind.auth, source: DataSource.revenueCat, status: 401),
          'a': const SourceException(ErrorKind.server, source: DataSource.revenueCat, status: 500),
        });
        final s = c.read(settingsProvider);
        expect(s.rcProjects.map((p) => p.status), [SourceStatus.connected, SourceStatus.reauthRequired]);
        expect(s.rcStatus, SourceStatus.connected);
        expect((await SettingsStore(db).load()).rcProjects.last.status, SourceStatus.reauthRequired);
      });

      test('Projekt umbenannt: täglicher Abruf übernimmt Namen, kein zweiter am selben Tag', () async {
        listing([
          {'id': 'a', 'name': 'Omega', 'icon_url': null},
        ]);
        final c = container(const AppSettings(rcProjects: [a]));
        await seed('a');
        final rc = c.read(rcConnectorProvider);
        await rc.refreshListings();
        expect(c.read(settingsProvider).rcProjects.single.name, 'Omega');
        final n = http.requests.length;
        expect(n, 1);
        await rc.refreshListings();
        expect(http.requests.length, n);
      });

      test('Projektliste ohne das Projekt: „Key ungültig“, Daten bleiben', () async {
        listing([
          {'id': 'x', 'name': 'Fremd'},
        ]);
        final c = container(const AppSettings(rcProjects: [a]));
        await seed('a');
        await c.read(rcConnectorProvider).refreshListings();
        expect(c.read(settingsProvider).rcProjects.single.status, SourceStatus.reauthRequired);
        expect(await dataOf(), {'a'});
      });
    });

    test('Trennen: behalten → historisch, löschen → alles weg', () async {
      final c = container(
        const AppSettings(
          rcProjects: [IncludedProject(id: 'p', name: 'P', maskedKey: 'sk_…1111', status: SourceStatus.connected)],
        ),
      );
      secrets.values[const SecretKey.revenueCat('p')] = 'sk_abcdefghijklmnop';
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
      expect(c.read(settingsProvider).rcProjects, isEmpty);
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
