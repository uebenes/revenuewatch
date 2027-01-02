import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/net_model.dart';
import 'package:revenuewatch/features/common/glass_switch.dart';
import 'package:revenuewatch/features/lock/app_lock.dart';

import '../helpers/fake_http.dart';
import '../helpers/fakes.dart';

class FakeDeviceAuth implements DeviceAuth {
  bool supported = true;
  bool result = true;
  int calls = 0;
  @override
  Future<bool> isSupported() async => supported;
  @override
  Future<bool> authenticate(String reason) async {
    calls++;
    return result;
  }
}

void main() {
  late AppDatabase db;
  late InMemorySecretStore secrets;
  late FakeDeviceAuth deviceAuth;
  late FakeAuth googleAuth;
  late FakeClock clock;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    secrets = InMemorySecretStore();
    deviceAuth = FakeDeviceAuth();
    googleAuth = FakeAuth();
    clock = FakeClock(DateTime.utc(2026, 8, 15, 12));
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 3; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    await t.pumpAndSettle();
  }

  Future<ProviderContainer> pump(WidgetTester t, [AppSettings initial = const AppSettings()]) async {
    await t.binding.setSurfaceSize(const Size(420, 2000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          secretStoreProvider.overrideWithValue(secrets),
          deviceAuthProvider.overrideWithValue(deviceAuth),
          adMobAuthProvider.overrideWithValue(googleAuth),
          clockProvider.overrideWithValue(clock),
          networkClientFactoryProvider.overrideWithValue(FakeFactory(FakeAdapter())),
          initialSettingsProvider.overrideWithValue(initial.copyWith(area: AppArea.settings)),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  testWidgets('Netto-Modell: Validierung, Komma, sofortige Wirkung und Persistenz', (t) async {
    final c = await pump(t);
    await t.tap(find.byKey(const ValueKey('settings-net-model')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('net-vat')), '120');
    await t.tap(find.byKey(const ValueKey('net-save')));
    await t.pumpAndSettle();
    expect(find.text('Enter a value between 0 and 100'), findsOneWidget);
    expect(c.read(netModelProvider), NetModel.defaults);
    await t.enterText(find.byKey(const ValueKey('net-vat')), '7,7');
    await t.enterText(find.byKey(const ValueKey('net-fee')), '30');
    await t.tap(find.byKey(const ValueKey('net-save')));
    await settle(t);
    expect(c.read(netModelProvider), const NetModel(vatPercent: 7.7, storeFeePercent: 30));
    expect(find.text('Model · VAT 7.7 % · store fee 30 %'), findsOneWidget);
    final stored = await t.runAsync(() => SettingsStore(db).load());
    expect(stored!.netModel.vatPercent, 7.7);
  });

  testWidgets('Umsatz in der Übersicht: Standard Brutto, Umschalten wirkt sofort und bleibt gespeichert', (t) async {
    final c = await pump(t);
    expect(c.read(settingsProvider).overviewBasis, RcBasis.gross);
    final tile = find.byKey(const ValueKey('settings-overview-basis'));
    expect(find.descendant(of: tile, matching: find.text('Revenue in the overview')), findsOneWidget);
    // Direkt über dem Netto-Modell.
    expect(t.getBottomLeft(tile).dy, closeTo(t.getTopLeft(find.byKey(const ValueKey('settings-net-model'))).dy, 2));
    await t.tap(find.byKey(const ValueKey('overview-basis')));
    await t.pumpAndSettle();
    await t.tap(find.text('Net (model)').last);
    await settle(t);
    expect(c.read(settingsProvider).overviewBasis, RcBasis.net);
    final stored = await t.runAsync(() => SettingsStore(db).load());
    expect(stored!.overviewBasis, RcBasis.net);
  });

  testWidgets('Sprache manuell wählen, zurück auf Systemsprache', (t) async {
    final c = await pump(t);
    await t.tap(find.byKey(const ValueKey('settings-language')).last);
    await t.tap(find.text('System language'));
    await t.pumpAndSettle();
    await t.tap(find.text('Deutsch').last);
    await settle(t);
    expect(c.read(settingsProvider).localeTag, 'de');
    expect(find.text('Einstellungen'), findsWidgets);
    await t.tap(find.text('Deutsch'));
    await t.pumpAndSettle();
    await t.tap(find.text('Systemsprache').last);
    await settle(t);
    expect(c.read(settingsProvider).localeTag, isNull);
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('App-Sperre nur nach Authentifizierung; Sperre nach > 5 min Hintergrund', (t) async {
    final h = t.ensureSemantics();
    final c = await pump(t);
    final tile = find.byKey(const ValueKey('settings-app-lock'));
    final lockSwitch = find.descendant(of: tile, matching: find.byType(GlassSwitch));
    // Griff links (Aus) oder rechts (An) der Mitte.
    bool shownOn() =>
        t.getCenter(find.descendant(of: tile, matching: find.byKey(const ValueKey('switch-thumb')))).dx >
        t.getCenter(lockSwitch).dx;
    Matcher state(bool on) => isSemantics(label: 'App lock', hasToggledState: true, isToggled: on, hasTapAction: true);
    // Ein einziger Knoten mit Beschriftung und Zustand: genau eine Ansage.
    expect(find.semantics.byLabel(RegExp('App lock')), findsOne);
    expect(t.getSemantics(tile), state(false));
    deviceAuth.result = false;
    await t.tap(lockSwitch);
    await settle(t);
    expect(deviceAuth.calls, 1);
    expect(c.read(settingsProvider).appLock, isFalse);
    expect(shownOn(), isFalse);
    expect(t.getSemantics(tile), state(false));
    deviceAuth.result = true;
    await t.tap(tile);
    await settle(t);
    expect(c.read(settingsProvider).appLock, isTrue);
    expect(shownOn(), isTrue);
    expect(t.getSemantics(tile), state(true));
    h.dispose();

    // Kurz im Hintergrund: Vorschau verdeckt, danach keine Sperre.
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(find.byKey(const ValueKey('privacy-cover')), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.advance(const Duration(minutes: 2));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(find.byKey(const ValueKey('privacy-cover')), findsNothing);
    expect(find.byKey(const ValueKey('lock-screen')), findsNothing);

    // Länger als 5 Minuten: gesperrt, Entsperren fehlgeschlagen → bleibt gesperrt.
    deviceAuth.result = false;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.advance(const Duration(minutes: 6));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(t);
    expect(find.byKey(const ValueKey('lock-screen')), findsOneWidget);
    expect(find.text('Settings', skipOffstage: true), findsNothing);
    deviceAuth.result = true;
    await t.tap(find.text('Unlock'));
    await settle(t);
    expect(find.byKey(const ValueKey('lock-screen')), findsNothing);
  });

  test('Sperrregel', () {
    final now = DateTime.utc(2026, 1, 1, 12);
    expect(
      shouldLockOnResume(enabled: true, backgroundedAt: now.subtract(const Duration(minutes: 5)), now: now),
      isFalse,
    );
    expect(
      shouldLockOnResume(enabled: true, backgroundedAt: now.subtract(const Duration(minutes: 6)), now: now),
      isTrue,
    );
    expect(
      shouldLockOnResume(enabled: false, backgroundedAt: now.subtract(const Duration(hours: 1)), now: now),
      isFalse,
    );
  });

  testWidgets('Demo starten/beenden lässt echte Daten und Key unverändert', (t) async {
    secrets.values[const SecretKey.revenueCat('p')] = 'sk_realKey12345678';
    await t.runAsync(
      () => db
          .into(db.rcOverview)
          .insert(RcOverviewCompanion.insert(project: 'p', currency: 'EUR', mrr: const Value(42), fetchedAt: 1)),
    );
    final c = await pump(
      t,
      const AppSettings(
        rcProjects: [IncludedProject(id: 'p', name: 'P', maskedKey: 'sk_…5678', status: SourceStatus.historical)],
      ),
    );
    Future<List<RcOverviewData>> rows() async => (await t.runAsync(() => db.select(db.rcOverview).get()))!;
    final before = await rows();
    await t.tap(find.byKey(const ValueKey('settings-demo')));
    await settle(t);
    expect(c.read(demoModeProvider), isTrue);
    expect(find.byKey(const ValueKey('demo-badge')), findsWidgets);
    // In jedem Bereich gekennzeichnet.
    for (final tab in ['Overview', 'RevenueCat', 'AdMob', 'Settings']) {
      await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
      await settle(t);
      expect(find.byKey(const ValueKey('demo-badge')).hitTestable(), findsOneWidget, reason: tab);
    }
    await t.tap(find.byKey(const ValueKey('settings-demo')));
    await settle(t);
    expect(c.read(demoModeProvider), isFalse);
    expect(find.byKey(const ValueKey('demo-badge')), findsNothing);
    final after = await rows();
    expect(after.map((r) => (r.project, r.mrr, r.fetchedAt)), before.map((r) => (r.project, r.mrr, r.fetchedAt)));
    expect(await t.runAsync(() => db.select(db.rcChartPoints).get()), isEmpty); // keine Demodaten im Cache
    expect(secrets.values[const SecretKey.revenueCat('p')], 'sk_realKey12345678');
  });

  testWidgets('Alle Daten löschen: Cache, Keys, Google abgemeldet; Premium bleibt', (t) async {
    secrets.values[const SecretKey.revenueCat('p')] = 'sk_realKey12345678';
    await t.runAsync(
      () => db.into(db.rcOverview).insert(RcOverviewCompanion.insert(project: 'p', currency: 'EUR', fetchedAt: 1)),
    );
    final c = await pump(
      t,
      const AppSettings(
        rcProjects: [IncludedProject(id: 'p', name: 'P', maskedKey: 'sk_…5678', status: SourceStatus.connected)],
        adMob: AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: 'UTC'),
        adMobStatus: SourceStatus.historical,
        premiumCached: true,
        onboardingDone: true,
      ),
    );
    await t.tap(find.byKey(const ValueKey('settings-delete-all')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('delete-all-confirm')));
    await settle(t);
    expect(secrets.values, isEmpty);
    expect(googleAuth.disconnects, 1);
    expect(await t.runAsync(() => db.select(db.rcOverview).get()), isEmpty);
    final s = c.read(settingsProvider);
    expect(s.rcProjects, isEmpty);
    expect(s.onboardingDone, isFalse);
    expect(s.premiumCached, isTrue);
  });
}
