import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'app/rc_migration.dart';
import 'app/settings.dart';
import 'app/tabs.dart';
import 'background/background_sync.dart';
import 'core/secret_store.dart';
import 'data/database.dart';
import 'features/ads/ads.dart';
import 'features/common/glass.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureGlass();
  final db = AppDatabase.open();
  final secrets = PlatformSecretStore();
  await purgeSecretsOfPreviousInstall(db, secrets);
  await migrateRcConnection(db, secrets);
  final settings = await SettingsStore(db).load();
  const scheduler = BackgroundScheduler();
  await scheduler.initialize();
  await scheduler.apply(enabled: settings.backgroundSync);
  runApp(
    ProviderScope(
      // Keine automatischen Wiederholungen: Fehler werden als Datenstand angezeigt.
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        secretStoreProvider.overrideWithValue(secrets),
        initialSettingsProvider.overrideWithValue(settings),
        backgroundSchedulerProvider.overrideWithValue(scheduler),
        adsPlatformProvider.overrideWithValue(GoogleAdsPlatform()),
        bannerSlotProvider.overrideWith(adBannerSlot),
      ],
      child: const RevenueWatchApp(tabBuilder: buildTab, onboarding: true),
    ),
  );
}
