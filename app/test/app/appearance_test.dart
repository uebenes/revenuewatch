import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/core/theme.dart';
import 'package:revenuewatch/data/database.dart';

Future<void> _pump(WidgetTester t, AppDatabase db) async {
  final settings = await t.runAsync(() => SettingsStore(db).load());
  await t.pumpWidget(
    ProviderScope(
      key: UniqueKey(), // „Neustart“: neuer Container
      overrides: [databaseProvider.overrideWithValue(db), initialSettingsProvider.overrideWithValue(settings!)],
      child: const RevenueWatchApp(tabBuilder: buildTab),
    ),
  );
  await t.pumpAndSettle();
}

Brightness _brightness(WidgetTester t) => Theme.of(t.element(find.byType(Scaffold).first)).brightness;

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('Standard ist System', () {
    expect(const AppSettings().themeMode, ThemeMode.system);
  });

  testWidgets('System: Gerät wechselt in den Hellmodus ohne Neustart', (t) async {
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await _pump(t, db);
    expect(_brightness(t), Brightness.dark);
    expect(RwColors.of(t.element(find.byType(Scaffold).first)), RwColors.dark);

    t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await t.pumpAndSettle();
    expect(_brightness(t), Brightness.light);
    expect(RwColors.of(t.element(find.byType(Scaffold).first)), RwColors.light);
  });

  testWidgets('Feste Wahl Dunkel bleibt nach Neustart, unabhängig vom System', (t) async {
    t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await _pump(t, db);
    expect(_brightness(t), Brightness.light);

    final c = ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
    await t.runAsync(() => c.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark));
    await t.pumpAndSettle();
    expect(_brightness(t), Brightness.dark, reason: 'wirkt sofort');

    await _pump(t, db); // Neustart mit gespeicherten Einstellungen
    expect(_brightness(t), Brightness.dark);
    final stored = await t.runAsync(() => SettingsStore(db).load());
    expect(stored!.themeMode, ThemeMode.dark);
  });
}
