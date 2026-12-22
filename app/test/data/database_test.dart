import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('Einstellungen speichern, lesen, beobachten', () async {
    expect(await db.getSetting('locale'), isNull);
    final updates = db.watchSetting('locale').take(2).toList();
    await db.setSetting('locale', 'de');
    expect(await db.getSetting('locale'), 'de');
    expect(await updates, [null, 'de']);
  });

  test('AdMob-Upsert ersetzt statt zu addieren, NULL bleibt NULL', () async {
    AdmobDailyCompanion row(int micros) => AdmobDailyCompanion.insert(
      publisher: 'pub-1',
      appId: 'ca-app-pub-1~1',
      platform: 'ANDROID',
      date: '2026-08-01',
      earningsMicros: Value(micros),
      currency: 'EUR',
      impressions: const Value(null),
      fetchedAt: 1,
    );
    await db.into(db.admobDaily).insertOnConflictUpdate(row(100));
    await db.into(db.admobDaily).insertOnConflictUpdate(row(250));
    final rows = await db.select(db.admobDaily).get();
    expect(rows, hasLength(1));
    expect(rows.single.earningsMicros, 250);
    expect(rows.single.impressions, isNull);
  });

  test('RevenueCat-Punkte: unbekannte Werte sind NULL', () async {
    await db
        .into(db.rcChartPoints)
        .insert(
          RcChartPointsCompanion.insert(
            project: 'p',
            chart: 'gross',
            resolution: 'day',
            currency: 'EUR',
            date: '2026-08-01',
            fetchedAt: 1,
          ),
        );
    expect((await db.select(db.rcChartPoints).getSingle()).value, isNull);
  });

  test('Abgebrochene Transaktion lässt keinen Teilstand zurück', () async {
    await db.setSetting('x', '1');
    await expectLater(
      db.transaction(() async {
        await db.setSetting('x', '2');
        throw StateError('Abbruch');
      }),
      throwsStateError,
    );
    expect(await db.getSetting('x'), '1');
  });

  test('clearRevenueCat und clearAdMob lassen Einstellungen stehen', () async {
    await db.setSetting('net_model', '{}');
    await db
        .into(db.admobApps)
        .insert(AdmobAppsCompanion.insert(publisher: 'p', appId: 'a', name: 'A', platform: 'IOS'));
    await db.clearAdMob();
    await db.clearRevenueCat();
    expect(await db.select(db.admobApps).get(), isEmpty);
    expect(await db.getSetting('net_model'), '{}');
  });

  test('Schema-Export der aktuellen Version entspricht den Tabellen', () {
    final schema = jsonDecode(
      File('drift_schemas/app/drift_schema_v${db.schemaVersion}.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final entities = (schema['entities']! as List).cast<Map<String, Object?>>();
    final names = entities.map((e) => (e['data']! as Map)['name']).toSet();
    expect(names, containsAll(db.allTables.map((t) => t.actualTableName)));
    expect(db.schemaVersion, 4);
  });
}
