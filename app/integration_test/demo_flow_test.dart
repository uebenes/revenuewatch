/// Integrationstest im Demo-Modus (Task 17.1): läuft auf Emulator/Simulator
/// ohne Netzwerkzugangsdaten.
///   `flutter test integration_test -d emulator-5554`
/// Achtung: deinstalliert die App danach (lokale Verbindungen gehen verloren).
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/features/charts/revenue_chart.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // System-Teilen-Dialog abfangen: Dateipfad merken statt Dialog öffnen.
  final shared = <String>[];
  setUp(() {
    shared.clear();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/share'), (
      call,
    ) async {
      final args = (call.arguments as Map).cast<String, Object?>();
      shared.addAll(((args['paths'] ?? args['files'] ?? const []) as List).cast<String>());
      return 'dev.fluttercommunity.plus/share/unavailable';
    });
  });

  Future<void> settle(WidgetTester t) async {
    await t.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 20));
  }

  Future<void> tab(WidgetTester t, String label) async {
    await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await settle(t);
  }

  testWidgets('Demo: Onboarding, alle Bereiche, Kennzahl, Long-Press, Export, Sprache', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(const AppSettings()),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab, onboarding: true),
      ),
    );
    await settle(t);

    // Onboarding → Demo
    await t.tap(find.byKey(const ValueKey('onb-demo')));
    await settle(t);
    expect(find.byKey(const ValueKey('demo-badge')), findsWidgets);

    // Alle Bereiche zeigen Demo-Daten
    for (final label in ['RevenueCat', 'AdMob', 'Transactions', 'Total']) {
      await tab(t, label);
      expect(find.byKey(const ValueKey('demo-badge')), findsWidgets, reason: label);
    }

    // Kennzahl wechseln (RevenueCat → MRR)
    await tab(t, 'RevenueCat');
    final area = find.byKey(const ValueKey('tab-revenueCat'));
    await t.tap(find.descendant(of: area, matching: find.byKey(const ValueKey('metric-select'))));
    await settle(t);
    await t.tap(find.text('MRR').last);
    await settle(t);
    final chart = find.descendant(of: area, matching: find.byType(RevenueChart));
    await t.scrollUntilVisible(chart, 300, scrollable: find.descendant(of: area, matching: find.byType(Scrollable)).first);
    await settle(t);

    // Long-Press zeigt den Ablesewert
    final gesture = await t.startGesture(t.getCenter(chart));
    await t.pump(const Duration(milliseconds: 700));
    await t.pump();
    expect(find.byKey(const ValueKey('chart-readout')), findsOneWidget);
    await gesture.up();
    await settle(t);

    // Export: DEMO-Datei mit Kennzeichnung
    final export = find.descendant(of: area, matching: find.byKey(const ValueKey('export-csv')));
    await t.scrollUntilVisible(export, 200, scrollable: find.descendant(of: area, matching: find.byType(Scrollable)).first);
    await t.tap(export);
    await settle(t);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await settle(t);
    expect(shared, hasLength(1));
    expect(shared.single, contains('DEMO_revenuewatch_revenuecat'));
    final csv = await t.runAsync(() => File(shared.single).readAsString());
    expect(csv, contains('DEMO'));

    // Sprache wechseln → Deutsch
    await tab(t, 'Settings');
    final settingsArea = find.byKey(const ValueKey('tab-settings'));
    final lang = find.descendant(of: settingsArea, matching: find.byKey(const ValueKey('settings-language')));
    await t.scrollUntilVisible(lang, 200, scrollable: find.descendant(of: settingsArea, matching: find.byType(Scrollable)).first);
    await t.tap(find.descendant(of: lang, matching: find.byType(DropdownButton<String?>)));
    await settle(t);
    await t.tap(find.text('Deutsch').last);
    await settle(t);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Gesamt')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Einstellungen')), findsOneWidget);
  });
}
