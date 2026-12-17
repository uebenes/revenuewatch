/// Integrationstest im Demo-Modus (Task 17.1, neue Navigation redesign-v2 Task 10.1): läuft auf Emulator/Simulator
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
import 'package:revenuewatch/features/revenuecat/rc_detail_page.dart';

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
    await t.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 20),
    );
  }

  Future<void> tab(WidgetTester t, String label) async {
    await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await settle(t);
  }

  testWidgets('Demo: Übersicht → RC-Karte → Detail mit Filter → Transaktionen → AdMob-Sheet → Analyse', (t) async {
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
    Finder down(Finder within) => find
        .descendant(
          of: within,
          matching: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down),
        )
        .first;
    // Element in die Mitte holen (nicht unter Navigation oder Kopf).
    Future<void> reveal(Finder f, Finder within, {double delta = 200}) async {
      await t.scrollUntilVisible(f, delta, scrollable: down(within));
      await t.runAsync(() async {});
      await Scrollable.ensureVisible(t.element(f), alignment: 0.4);
      await settle(t);
    }

    // Onboarding → Demo
    await t.tap(find.byKey(const ValueKey('onb-demo')));
    await settle(t);
    expect(find.byKey(const ValueKey('demo-badge')), findsWidgets);

    // Übersicht: Heute-Karte, Zeitraumkarten, gestapelte Balken
    expect(find.byKey(const ValueKey('today-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-yesterday')), findsOneWidget);

    // RevenueCat: Kennzahlkarte Umsatz → Detailseite
    await tab(t, 'RevenueCat');
    final rcArea = find.byKey(const ValueKey('tab-revenueCat'));
    await t.tap(find.descendant(of: rcArea, matching: find.byKey(const ValueKey('kpi-gross'))));
    await settle(t);
    expect(find.byType(RcDetailPage), findsOneWidget);
    final detail = find.byType(RcDetailPage);

    // Long-Press auf der Kurve zeigt den Ablesewert mit Vorperiode
    final chart = find.descendant(of: detail, matching: find.byKey(const ValueKey('detail-chart')));
    final gesture = await t.startGesture(t.getCenter(chart));
    await t.pump(const Duration(milliseconds: 700));
    await t.pump();
    expect(find.byKey(const ValueKey('chart-readout')), findsOneWidget);
    await gesture.up();
    await settle(t);

    // Filter Store → App Store (lokal, nur auf der Detailseite)
    final storeChip = find.descendant(of: detail, matching: find.byKey(const ValueKey('filter-store')));
    await reveal(storeChip, detail, delta: 200);
    await t.tap(storeChip);
    await settle(t);
    await t.tap(find.byKey(const ValueKey('filter-option-app_store')));
    await settle(t);
    expect(find.textContaining('App Store'), findsWidgets);

    // Export: DEMO-Datei mit Kennzeichnung und Filterangabe
    await reveal(
      find.descendant(of: detail, matching: find.byKey(const ValueKey('share-button'))),
      detail,
      delta: -300,
    );
    await t.tap(find.descendant(of: detail, matching: find.byKey(const ValueKey('share-button'))));
    await settle(t);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await settle(t);
    expect(shared, hasLength(1));
    expect(shared.single, contains('DEMO_revenuewatch_revenuecat'));
    final csv = await t.runAsync(() => File(shared.single).readAsString());
    expect(csv, contains('DEMO'));
    expect(csv, contains('store=app_store'));

    // Zurück, Transaktionen: Zeile öffnen
    Navigator.of(t.element(detail)).pop();
    await settle(t);
    await t.tap(find.descendant(of: rcArea, matching: find.byKey(const ValueKey('segment-1'))));
    await settle(t);
    final firstTx = find.descendant(
      of: rcArea,
      matching: find.byWidgetPredicate(
        (w) => w is InkWell && w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('tx-'),
      ),
    );
    expect(firstTx, findsWidgets);
    await t.tap(firstTx.first);
    await settle(t);
    expect(find.byKey(const ValueKey('tx-detail-head')), findsOneWidget);
    Navigator.of(t.element(find.byKey(const ValueKey('tx-detail-head')))).pop();
    await settle(t);

    // AdMob: Zeitraumkarte → Detail-Sheet mit CPC und App-Aufteilung
    await tab(t, 'AdMob');
    final adArea = find.byKey(const ValueKey('tab-adMob'));
    final yesterday = find.descendant(of: adArea, matching: find.byKey(const ValueKey('ad-period-yesterday')));
    await reveal(yesterday, adArea, delta: 200);
    await t.tap(yesterday);
    await settle(t);
    expect(find.byKey(const ValueKey('ad-sheet')), findsOneWidget);
    expect(find.byKey(const ValueKey('ad-stat-cpc')), findsOneWidget);
    await t.tapAt(const Offset(20, 40)); // Sheet schließen
    await settle(t);

    // Analyse: Kennzahl eCPM, Plattform iOS
    await t.tap(find.descendant(of: adArea, matching: find.byKey(const ValueKey('segment-1'))));
    await settle(t);
    await t.tap(find.descendant(of: adArea, matching: find.byKey(const ValueKey('ad-metric-ecpm'))));
    await settle(t);
    expect(find.byKey(const ValueKey('ad-head')), findsOneWidget);
    final ios = find.descendant(of: adArea, matching: find.byKey(const ValueKey('inline-AdPlatformFilter.ios')));
    await reveal(ios, adArea, delta: 200);
    await t.tap(ios);
    await settle(t);

    // Sprache wechseln → Deutsch
    await tab(t, 'Settings');
    final settingsArea = find.byKey(const ValueKey('tab-settings'));
    final lang = find.descendant(of: settingsArea, matching: find.byKey(const ValueKey('settings-language')));
    await reveal(lang, settingsArea, delta: 200);
    await t.tap(find.descendant(of: lang, matching: find.byType(DropdownButton<String?>)));
    await settle(t);
    await t.tap(find.text('Deutsch').last);
    await settle(t);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Übersicht')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Einstellungen')), findsOneWidget);
  });
}
