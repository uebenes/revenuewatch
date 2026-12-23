import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/repositories/multi_project_repository.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/admob/admob_client.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

class CountingFactory extends NetworkClientFactory {
  int created = 0;
  @override
  RevenueCatClient revenueCat({required String apiKey, String? projectId}) {
    created++;
    return super.revenueCat(apiKey: apiKey, projectId: projectId);
  }

  @override
  AdMobClient adMob(TokenProvider token, {TokenRejected? onTokenRejected}) {
    created++;
    return super.adMob(token, onTokenRejected: onTokenRejected);
  }
}

void main() {
  test('Demo-Modus: kein Netzwerk-Client, auch bei verbundenen Quellen', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final factory = CountingFactory();
    final secrets = InMemorySecretStore()..values[const SecretKey.revenueCat('p')] = 'sk_realKey12345678';
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        secretStoreProvider.overrideWithValue(secrets),
        networkClientFactoryProvider.overrideWithValue(factory),
        initialSettingsProvider.overrideWithValue(
          const AppSettings(
            demoMode: true,
            rcProjects: [IncludedProject(id: 'p', name: 'P', maskedKey: 'sk_…5678', status: SourceStatus.connected)],
            adMob: AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: 'UTC'),
            adMobStatus: SourceStatus.connected,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final rc = container.read(revenueCatRepositoryProvider)!;
    final ads = container.read(adMobRepositoryProvider)!;
    final tx = container.read(transactionsRepositoryProvider)!;
    expect(rc, isA<MultiProjectRevenueCatRepository>());
    final range = periodRange(PeriodId.days30, DateTime.now());
    await rc.fetchSeries(RcMetric.mrr, range, Resolution.day);
    await rc.fetchOverview();
    expect((await rc.cachedSeries(RcMetric.mrr, range, Resolution.day))!.points, isNotEmpty);
    await ads.refresh();
    expect((await ads.snapshot()).days, isNotEmpty);
    expect(await tx.page(const TxFilter()), isNotEmpty);
    expect(factory.created, 0);
    // Echter Key unverändert.
    expect(secrets.values[const SecretKey.revenueCat('p')], 'sk_realKey12345678');

    // Nach Demo-Ende: echte Repositories.
    await container.read(settingsProvider.notifier).update((s) => s.copyWith(demoMode: false));
    expect(container.read(revenueCatRepositoryProvider), isA<RealRevenueCatRepository>());
    expect(factory.created, 0);
  });

  test('Ohne Verbindung und ohne Demo: keine Repositories', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
    addTearDown(container.dispose);
    expect(container.read(revenueCatRepositoryProvider), isNull);
    expect(container.read(adMobRepositoryProvider), isNull);
    expect(container.read(transactionsRepositoryProvider), isNull);
  });
}
