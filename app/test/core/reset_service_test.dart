import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/project_icons.dart';
import 'package:revenuewatch/core/reset_service.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/projects_dao.dart';
import 'package:revenuewatch/domain/rc_projects.dart';

import '../helpers/fake_icons.dart';

void main() {
  test('Alle lokalen Daten löschen: DB leer, Secrets weg, Onboarding zurückgesetzt, Premium bleibt', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final secrets = InMemorySecretStore()..values[const SecretKey.revenueCat('p')] = 'sk_test1234567890';
    var signedOut = false;

    await db.setSetting(onboardingDoneKey, '1');
    await db.setSetting('net_model', '{"vat":19,"fee":15}');
    await db.setSetting('premium_cached', 'true');
    await db
        .into(db.admobDaily)
        .insert(
          AdmobDailyCompanion.insert(
            publisher: 'p',
            appId: 'a',
            platform: 'IOS',
            date: '2026-08-01',
            currency: 'EUR',
            fetchedAt: 1,
          ),
        );
    await db.into(db.rcOverview).insert(RcOverviewCompanion.insert(project: 'p', currency: 'EUR', fetchedAt: 1));
    await db
        .into(db.rcCustomers)
        .insert(
          RcCustomersCompanion.insert(
            project: 'p',
            appUserId: 'kunde',
            customerRef: 'c',
            state: 'active',
            checkedAt: 1,
          ),
        );
    await db
        .into(db.rcSubscriptions)
        .insert(
          RcSubscriptionsCompanion.insert(
            project: 'p',
            id: 's',
            appUserId: 'kunde',
            productId: 'x',
            store: 'app_store',
            status: 'active',
            startsAt: 1,
            snapshotAt: 1,
          ),
        );

    await ResetService(
      db: db,
      secrets: secrets,
      signOuts: [() async => signedOut = true, () async => throw StateError('offline')],
    ).resetAll();

    expect(await db.select(db.admobDaily).get(), isEmpty);
    expect(await db.select(db.rcOverview).get(), isEmpty);
    expect(await db.select(db.rcCustomers).get(), isEmpty);
    expect(await db.select(db.rcSubscriptions).get(), isEmpty);
    expect(await db.getSetting(onboardingDoneKey), isNull);
    expect(await db.getSetting('net_model'), isNull);
    expect(await db.getSetting('premium_cached'), 'true');
    expect(await db.getSetting('install_marker'), isNotNull);
    expect(secrets.values, isEmpty);
    expect(signedOut, isTrue);
  });

  test('Alle lokalen Daten löschen: Projekte, Keys aller Projekte und Icons', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final dir = Directory.systemTemp.createTempSync('rw_icons');
    addTearDown(() => dir.deleteSync(recursive: true));
    final http = FakeIconAdapter()..image('https://i.example/a.png');
    final icons = ProjectIconStore(
      directory: () async => dir,
      dio: ProjectIconStore.createIconDio()..httpClientAdapter = http,
    );
    final secrets = InMemorySecretStore();
    for (final id in ['a', 'b']) {
      await ProjectsDao(db).upsert(IncludedProject(id: id, name: id));
      await secrets.write(SecretKey.revenueCat(id), 'sk_$id');
      await icons.ensure(id, ['https://i.example/a.png']);
    }
    expect(dir.listSync(), hasLength(2));
    await ResetService(db: db, secrets: secrets, icons: icons).resetAll();
    expect(await ProjectsDao(db).list(), isEmpty);
    expect(secrets.values, isEmpty);
    expect(dir.listSync(), isEmpty);
  });
}
