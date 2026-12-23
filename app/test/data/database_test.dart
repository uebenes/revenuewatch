import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/projects_dao.dart';
import 'package:revenuewatch/domain/rc_projects.dart';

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
    expect(db.schemaVersion, 5);
  });

  group('Einbezogene Projekte', () {
    late ProjectsDao dao;
    setUp(() => dao = ProjectsDao(db));

    test('Reihenfolge der Projekte: Name ohne Groß-/Kleinschreibung, dann ID', () async {
      for (final (id, name) in [('3', 'beta'), ('2', 'Alpha'), ('1', 'alpha'), ('0', 'Zeta')]) {
        await dao.upsert(IncludedProject(id: id, name: name));
      }
      expect((await dao.list()).map((p) => p.id), ['1', '2', '3', '0']);
    });

    test('Projekt umbenannt: Name, Icon und Reihenfolge neu, Key-Anzeige und Status bleiben', () async {
      final at = DateTime.utc(2026, 8, 15, 12);
      await dao.upsert(
        const IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1', status: SourceStatus.reauthRequired),
      );
      await dao.upsert(const IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2'));
      await dao.updateListing('a', name: 'Omega', iconUrl: 'https://i/a', iconUrlLarge: null, at: at);
      final list = await dao.list();
      expect(list.map((p) => p.id), ['b', 'a']);
      expect(
        list.last,
        IncludedProject(
          id: 'a',
          name: 'Omega',
          maskedKey: 'sk_…1',
          status: SourceStatus.reauthRequired,
          iconUrl: 'https://i/a',
          lastListedAt: at,
        ),
      );
      await dao.setStatus('a', SourceStatus.connected);
      expect((await dao.list()).last.status, SourceStatus.connected);
    });

    test('Eines von drei Projekten entfernen: nur dessen Zeilen in allen RevenueCat-Tabellen', () async {
      // Je Tabelle mit Projektspalte eine Zeile; Pflichtspalten mit Dummy-Werten.
      final tables = <String>[];
      for (final t in db.allTables) {
        final columns = await db.customSelect("PRAGMA table_info('${t.actualTableName}')").get();
        if (!columns.any((c) => c.read<String>('name') == 'project')) continue;
        tables.add(t.actualTableName);
        final needed = columns.where(
          (c) =>
              c.read<String>('name') != 'row_id' && // automatisch vergeben
              (c.read<int>('pk') > 0 || (c.read<int>('notnull') == 1 && c.data['dflt_value'] == null)),
        );
        for (final p in ['a', 'b', 'c']) {
          final values = needed.map(
            (c) => c.read<String>('name') == 'project' ? "'$p'" : (c.read<String>('type') == 'TEXT' ? "'x'" : '1'),
          );
          await db.customStatement(
            'INSERT INTO ${t.actualTableName} (${needed.map((c) => c.read<String>('name')).join(', ')}) '
            'VALUES (${values.join(', ')})',
          );
        }
      }
      expect(tables.length, greaterThanOrEqualTo(10));
      for (final p in ['a', 'b', 'c']) {
        await dao.upsert(IncludedProject(id: p, name: p));
      }
      await dao.remove('b');
      for (final t in tables) {
        final rows = await db.customSelect('SELECT project FROM $t ORDER BY project').get();
        expect(rows.map((r) => r.read<String>('project')), ['a', 'c'], reason: t);
      }
      expect((await dao.list()).map((p) => p.id), ['a', 'c']);
    });
  });
}
