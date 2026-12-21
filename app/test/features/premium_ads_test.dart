import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/connectivity.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/features/ads/ads.dart';
import 'package:revenuewatch/features/premium/premium.dart';

import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';

class FakePurchases implements PurchasesGateway {
  bool premium = false;
  bool offline = false;
  PurchaseOutcome buyOutcome = PurchaseOutcome.purchased;
  final _changes = StreamController<bool>.broadcast();
  int configures = 0;

  void emit(bool v) {
    premium = v;
    _changes.add(v);
  }

  @override
  bool get available => true;
  @override
  Future<void> configure() async => configures++;
  @override
  Future<bool> fetchPremium() async {
    if (offline) throw StateError('offline');
    return premium;
  }

  @override
  Stream<bool> get changes => _changes.stream;
  @override
  Future<PremiumProduct?> product() async => const PremiumProduct(priceString: '€4.99');
  @override
  Future<PurchaseOutcome> buy() async {
    if (buyOutcome == PurchaseOutcome.purchased) premium = true;
    return buyOutcome;
  }

  @override
  Future<PurchaseOutcome> restore() async => premium ? PurchaseOutcome.purchased : PurchaseOutcome.nothingToRestore;
}

class FakeAds implements AdsPlatform {
  @override
  bool configured = true;
  int consents = 0;
  int inits = 0;
  int loads = 0;
  bool privacyRequired = true;
  int privacyShown = 0;
  bool consent = true;

  /// Anzahl der nächsten Abrufe ohne Anzeige („No fill“).
  int noFill = 0;

  @override
  Future<bool> gatherConsent() async {
    consents++;
    return consent;
  }

  @override
  Future<void> initialize() async => inits++;
  @override
  Future<bool> privacyOptionsRequired() async => privacyRequired;
  @override
  Future<void> showPrivacyOptions() async => privacyShown++;
  @override
  Future<LoadedBanner?> loadBanner(int width) async {
    loads++;
    if (noFill > 0) {
      noFill--;
      return null;
    }
    return LoadedBanner(
      widget: const SizedBox(key: ValueKey('fake-ad'), height: 50, width: 320),
      height: 50,
      dispose: () {},
    );
  }
}

void main() {
  late AppDatabase db;
  late FakePurchases purchases;
  late FakeAds ads;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    purchases = FakePurchases();
    ads = FakeAds();
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
    await t.pumpAndSettle();
  }

  Future<ProviderContainer> pump(
    WidgetTester t, {
    bool premium = false,
    bool onboardingDone = true,
    FakeConnectivity? net,
    AppArea area = AppArea.settings,
  }) async {
    await t.binding.setSurfaceSize(const Size(420, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(DateTime.utc(2026, 8, 15, 12))),
          purchasesGatewayProvider.overrideWithValue(purchases),
          adsPlatformProvider.overrideWithValue(ads),
          bannerSlotProvider.overrideWith(adBannerSlot),
          connectivitySourceProvider.overrideWithValue(net ?? FakeConnectivity()),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              nav: NavState(area: area),
              premiumCached: premium,
              onboardingDone: onboardingDone,
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab, onboarding: true),
      ),
    );
    await settle(t);
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  final banner = find.byKey(const ValueKey('ad-banner'));

  test('Premium-Ermittlung offline: zuletzt bekannter Status gilt', () {
    expect(resolvePremium(cached: true), isTrue);
    expect(resolvePremium(cached: false), isFalse);
    expect(resolvePremium(cached: true, fromSdk: false), isFalse); // z. B. Erstattung
    expect(resolvePremium(cached: false, fromSdk: true), isTrue);
  });

  testWidgets('Start offline: Premium bleibt aus dem Cache, Werbung bleibt aus', (t) async {
    purchases.offline = true;
    final c = await pump(t, premium: true);
    expect(c.read(premiumProvider), isTrue);
    expect(purchases.configures, 1);
    expect(banner, findsNothing);
    expect(ads.consents + ads.inits, 0);
  });

  testWidgets('Free: Einwilligung vor dem SDK-Start, Banner ohne Kauf-Hinweis', (t) async {
    await pump(t);
    expect(ads.consents, 1);
    expect(ads.inits, 1);
    expect(banner, findsOneWidget);
    expect(find.byKey(const ValueKey('fake-ad')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-ad-privacy')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('settings-ad-privacy')));
    expect(ads.privacyShown, 1);

    // „Werbung entfernen“ nur in den Einstellungen, nicht am Banner.
    expect(find.descendant(of: banner, matching: find.byType(TextButton)), findsNothing);

    // Kaufseite: ohne Werbung, Preis aus dem Store.
    await t.tap(find.byKey(const ValueKey('settings-premium')));
    await settle(t);
    expect(banner, findsNothing);
    expect(find.text('Buy for €4.99'), findsOneWidget);
  });

  testWidgets('Kauf entfernt den Banner sofort und wird gecacht', (t) async {
    final c = await pump(t);
    expect(banner, findsOneWidget);
    await t.tap(find.byKey(const ValueKey('settings-premium')));
    await settle(t);
    await t.tap(find.byKey(const ValueKey('premium-buy')));
    await settle(t);
    expect(find.text('Thank you! Premium is active.'), findsOneWidget);
    expect(find.byKey(const ValueKey('premium-active')), findsOneWidget);
    await t.pageBack();
    await settle(t);
    expect(banner, findsNothing);
    expect(find.byKey(const ValueKey('ad-slot-empty')), findsNothing); // kein Platz
    expect(c.read(settingsProvider).premiumCached, isTrue);
    final stored = await t.runAsync(() => SettingsStore(db).load());
    expect(stored!.premiumCached, isTrue);
  });

  testWidgets('CustomerInfo-Listener: Kauf auf anderem Weg entfernt den Banner', (t) async {
    await pump(t);
    expect(banner, findsOneWidget);
    purchases.emit(true);
    await settle(t);
    expect(banner, findsNothing);
    expect(find.byKey(const ValueKey('settings-premium')), findsOneWidget);
    expect(find.text('Premium active – thank you!'), findsOneWidget);
  });

  testWidgets('Abbruch und Ausstehend werden behandelt', (t) async {
    await pump(t);
    await t.tap(find.byKey(const ValueKey('settings-premium')));
    await settle(t);
    purchases.buyOutcome = PurchaseOutcome.cancelled;
    await t.tap(find.byKey(const ValueKey('premium-buy')));
    await settle(t);
    expect(find.byType(SnackBar), findsNothing);
    purchases.buyOutcome = PurchaseOutcome.pending;
    await t.tap(find.byKey(const ValueKey('premium-buy')));
    await settle(t);
    expect(find.byKey(const ValueKey('premium-pending')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('premium-restore')));
    await settle(t);
    expect(find.text('No purchase found'), findsOneWidget);
  });

  testWidgets('Ohne Anzeige (No fill): erneuter Versuch nach 60 Sekunden', (t) async {
    ads.noFill = 1;
    await pump(t);
    expect(ads.loads, 1);
    expect(banner, findsNothing);
    await t.pump(const Duration(seconds: 59));
    expect(ads.loads, 1);
    await t.pump(const Duration(seconds: 1));
    await settle(t);
    expect(ads.loads, 2);
    expect(banner, findsOneWidget);
    expect(ads.consents, 1); // Einwilligung nur einmal je Sitzung
    expect(ads.inits, 1);
  });

  testWidgets('Erneute Versuche mit wachsendem Abstand', (t) async {
    ads.noFill = 3;
    await pump(t);
    expect(ads.loads, 1);
    await t.pump(const Duration(seconds: 60));
    await settle(t);
    expect(ads.loads, 2);
    // Zweiter Abstand 120 s (nicht mehr 60 s).
    await t.pump(const Duration(seconds: 100));
    await settle(t);
    expect(ads.loads, 2);
    await t.pump(const Duration(seconds: 25));
    await settle(t);
    expect(ads.loads, 3);
    await t.pump(const Duration(seconds: 200));
    await settle(t);
    expect(ads.loads, 3);
    await t.pump(const Duration(seconds: 45));
    await settle(t);
    expect(ads.loads, 4);
    expect(banner, findsOneWidget);
  });

  testWidgets('Zurück im Vordergrund ohne Banner: sofort neu laden', (t) async {
    ads.noFill = 1;
    await pump(t);
    expect(ads.loads, 1);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(t);
    expect(ads.loads, 2);
    expect(banner, findsOneWidget);
    // Der geplante Versuch entfällt, ein Banner ist da.
    await t.pump(const Duration(minutes: 5));
    await settle(t);
    expect(ads.loads, 2);
  });

  testWidgets('Ohne Einwilligung: keine Werbeanfrage, auch nicht später', (t) async {
    ads.consent = false;
    await pump(t);
    expect(ads.consents, 1);
    expect(ads.inits, 0);
    expect(ads.loads, 0);
    await t.pump(const Duration(minutes: 10));
    await settle(t);
    expect(ads.loads, 0);
    expect(banner, findsNothing);
  });

  testWidgets('Premium: kein SDK-Start, keine Einwilligung, kein Banner', (t) async {
    purchases.premium = true;
    await pump(t, premium: true);
    expect(ads.consents, 0);
    expect(ads.inits, 0);
    expect(banner, findsNothing);
    expect(find.byKey(const ValueKey('settings-ad-privacy')), findsNothing);
  });

  testWidgets('Offline: kein Platz für Werbung; online wird geladen', (t) async {
    final net = FakeConnectivity(online: false);
    await pump(t, net: net);
    expect(find.byType(AdBannerSlot), findsNothing);
    expect(ads.inits, 0);
    net.set(true);
    await settle(t);
    expect(banner, findsOneWidget);
  });

  testWidgets('Ohne Banner-Unit (Release ohne Konfiguration): keine Einwilligung, kein SDK', (t) async {
    ads.configured = false;
    await pump(t);
    expect(ads.consents + ads.inits, 0);
    expect(find.byType(AdBannerSlot), findsNothing);
    expect(find.byKey(const ValueKey('settings-ad-privacy')), findsNothing);
  });

  testWidgets('Onboarding: keine Werbung, keine Einwilligung', (t) async {
    await pump(t, onboardingDone: false);
    expect(find.byKey(const ValueKey('onb-welcome')), findsOneWidget);
    expect(ads.consents, 0);
    expect(find.byType(AdBannerSlot), findsNothing);
  });
}
