import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/shell.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/features/onboarding/onboarding.dart';

import '../helpers/fake_http.dart';
import '../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late InMemorySecretStore secrets;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    secrets = InMemorySecretStore();
  });
  tearDown(() => db.close());

  Future<void> wait(WidgetTester t) async {
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pumpAndSettle();
    }
  }

  /// Startet die App wie main.dart: Einstellungen aus der Datenbank, Onboarding an.
  Future<ProviderContainer> start(WidgetTester t) async {
    await t.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final settings = (await t.runAsync(() => SettingsStore(db).load()))!;
    await t.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          databaseProvider.overrideWithValue(db),
          secretStoreProvider.overrideWithValue(secrets),
          networkClientFactoryProvider.overrideWithValue(FakeFactory(http)),
          adMobAuthProvider.overrideWithValue(FakeAuth()),
          clockProvider.overrideWithValue(FakeClock(DateTime.utc(2026, 8, 15, 12))),
          initialSettingsProvider.overrideWithValue(settings),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab, onboarding: true),
      ),
    );
    await wait(t);
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  /// Übersicht ist ausgewählt und sichtbar.
  void expectOverview(WidgetTester t) {
    expect(t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
    expect(find.byKey(const ValueKey('tab-overview')).hitTestable(), findsOneWidget);
  }

  Future<void> tap(WidgetTester t, String key) async {
    await t.tap(find.byKey(ValueKey(key)));
    await wait(t);
  }

  testWidgets('Pfad Demo: Willkommen → Demo → Übersicht; zweiter Start ohne Onboarding', (t) async {
    await start(t);
    expect(find.byKey(const ValueKey('onb-welcome')), findsOneWidget);
    expect(find.text('No backend of our own – your data stays on your device.'), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
    await tap(t, 'onb-demo');
    expect(find.byType(AppShell), findsOneWidget);
    expectOverview(t);
    expect(find.byKey(const ValueKey('demo-badge')), findsWidgets);
    expect(http.requests, isEmpty); // Demo ohne Netzwerk

    await start(t); // Neustart
    expect(find.byType(OnboardingFlow), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('Pfad Verbinden: beide überspringen → Hinweis; RevenueCat verbinden → Übersicht', (t) async {
    http.path(
      '/projects',
      const FakeReply(200, {
        'items': [
          {'id': 'p1', 'name': 'Eins'},
        ],
      }),
    );
    final c = await start(t);
    await tap(t, 'onb-connect');
    await tap(t, 'onb-skip'); // RevenueCat
    await tap(t, 'onb-skip'); // AdMob
    expect(find.byKey(const ValueKey('onb-need-one')), findsOneWidget);
    expect(c.read(settingsProvider).onboardingDone, isFalse);

    await tap(t, 'onb-restart');
    await tap(t, 'onb-rc-connect');
    await t.enterText(find.byKey(const ValueKey('rc-key-field')), 'sk_abcdefghijklmnop');
    await tap(t, 'rc-check');
    if (find.byKey(const ValueKey('rc-project-p1')).evaluate().isNotEmpty) await tap(t, 'rc-project-p1');
    await tap(t, 'rc-save');
    expect(find.text('Connected to Eins'), findsOneWidget);
    expect(find.byKey(const ValueKey('rc-add-another')), findsOneWidget);
    await tap(t, 'rc-done');
    expect(find.byKey(const ValueKey('onb-admob')), findsOneWidget);
    // Erster Abruf hängt, bis wir ihn freigeben.
    final gate = Completer<void>();
    http.hold = (o) => o.uri.path.contains('/charts') ? gate.future : null;
    await t.tap(find.byKey(const ValueKey('onb-skip')));
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(AppShell), findsOneWidget);
    // Übersicht zeigt den Fortschritt des ersten Abrufs statt leerer Kurven.
    expect(find.byKey(const ValueKey('backfill-card')), findsOneWidget);
    expect(find.text('Loading your data for the first time …'), findsOneWidget);
    gate.complete();
    await wait(t);
    expect(find.byKey(const ValueKey('backfill-card')), findsNothing);
    final s = c.read(settingsProvider);
    expect(s.onboardingDone, isTrue);
    expect(s.area, AppArea.overview);
    expectOverview(t);
    expect(s.rcProjects.single.id, 'p1');
    expect((await t.runAsync(() => SettingsStore(db).load()))!.onboardingDone, isTrue);
  });

  testWidgets('Weiteres Projekt im Onboarding', (t) async {
    void listing(String id, String name) => http.path(
      '/projects',
      FakeReply(200, {
        'items': [
          {'id': id, 'name': name},
        ],
      }),
    );
    listing('p1', 'Eins');
    final c = await start(t);
    await tap(t, 'onb-connect');
    await tap(t, 'onb-rc-connect');
    await t.enterText(find.byKey(const ValueKey('rc-key-field')), 'sk_abcdefghijklmnop');
    await tap(t, 'rc-check');
    await tap(t, 'rc-save');
    await tap(t, 'rc-add-another');
    listing('p2', 'Zwei');
    await t.enterText(find.byKey(const ValueKey('rc-key-field')), 'sk_qrstuvwxyzabcdef');
    await tap(t, 'rc-check');
    await tap(t, 'rc-save');
    expect(find.text('Connected to Zwei'), findsOneWidget);
    await tap(t, 'rc-done');
    expect(find.byKey(const ValueKey('onb-admob')), findsOneWidget);
    expect(c.read(settingsProvider).rcProjects.map((p) => p.id), ['p1', 'p2']);
    expect(secrets.values.keys, unorderedEquals(const [SecretKey.revenueCat('p1'), SecretKey.revenueCat('p2')]));
  });

  test('Onboarding nur ohne Abschluss und ohne bestehende Verbindung', () {
    expect(needsOnboarding(const AppSettings()), isTrue);
    expect(needsOnboarding(const AppSettings(onboardingDone: true)), isFalse);
    expect(
      needsOnboarding(
        const AppSettings(
          rcProjects: [IncludedProject(id: 'p', name: 'P', maskedKey: 'k')],
        ),
      ),
      isFalse,
    );
  });

  testWidgets('Onboarding nach „Alle Daten löschen“ aus den Einstellungen endet in der Übersicht', (t) async {
    await t.runAsync(() => SettingsStore(db).save(const AppSettings(nav: NavState(area: AppArea.settings))));
    final c = await start(t);
    expect(find.byKey(const ValueKey('onb-welcome')), findsOneWidget);
    await tap(t, 'onb-demo');
    expect(c.read(settingsProvider).area, AppArea.overview);
    expectOverview(t);
  });
}
