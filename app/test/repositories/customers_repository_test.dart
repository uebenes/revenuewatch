// Abruf der Nutzungsdaten (customer-detail-unified-timeline Task 1.6).
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/repositories/customers_repository.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../fixtures/rc_customer.dart';
import '../helpers/customer_fakes.dart';
import '../helpers/fake_http.dart';

final now = DateTime.utc(2027, 1, 1, 12);
const id = r'$RCAnonymousID:x1';

class _Factory extends NetworkClientFactory {
  _Factory(this.http, this.clock);
  final FakeAdapter http;
  final FakeClock clock;
  final List<(String, String?)> created = [];

  @override
  RevenueCatClient revenueCat({required String apiKey, String? projectId}) {
    created.add((apiKey, projectId));
    return RevenueCatClient(apiKey: apiKey, projectId: projectId, dio: fakeDio(http), clock: clock);
  }
}

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeClock clock;
  late _Factory factory;
  late InMemorySecretStore secrets;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    clock = FakeClock(now);
    factory = _Factory(http, clock);
    secrets = InMemorySecretStore();
    await secrets.write(const SecretKey.revenueCat('proj'), 'sk_x1234567890');
    await putCustomer(
      CustomersDao(db, 'proj', reportCurrency: 'EUR'),
      TxDao(db, 'proj'),
      id,
      subs: [customerSub('s', start: now.subtract(const Duration(days: 30)))],
      rows: [customerTx(id, 't', at: now.subtract(const Duration(days: 30)), subscriptionId: 's')],
      now: now,
    );
  });
  tearDown(() => db.close());

  CustomersRepository repo({bool demo = false}) {
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        secretStoreProvider.overrideWithValue(secrets),
        networkClientFactoryProvider.overrideWithValue(factory),
        initialSettingsProvider.overrideWithValue(
          AppSettings(
            demoMode: demo,
            rcProjects: const [IncludedProject(id: 'proj', name: 'P', maskedKey: 'sk_…1')],
          ),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c.read(customersRepositoryProvider)!;
  }

  Matcher fails(ErrorKind kind) => throwsA(isA<SourceException>().having((e) => e.kind, 'kind', kind));

  test('Erfolg: genau eine Anfrage ohne Attribute, mit dem Key des Projekts; gespeichert mit Stand', () async {
    http.on((_) => true, FakeReply(200, rcCustomer(lastSeen: DateTime.utc(2026, 12, 30, 18, 42))));
    final r = repo();
    await r.refreshUsage('proj', id);
    expect(factory.created, [('sk_x1234567890', 'proj')]);
    expect(
      http.requests.single.uri.toString(),
      'https://api.revenuecat.com/v2/projects/proj/customers/%24RCAnonymousID%3Ax1',
    );
    final d = (await r.detail('proj', id))!;
    expect(d.usage!.lastSeenAt, DateTime.utc(2026, 12, 30, 18, 42));
    expect(d.usage!.platformLabel, 'iOS 27.2.1');
    expect(d.usageFetchedAt, now);
    // Datenminimierung: nichts aus den übrigen Feldern in der Datenbank.
    final stored = (await db.select(db.rcCustomerUsage).get()).single.toString();
    expect(stored, isNot(contains(fixtureCustomerEmail)));
    expect(stored, isNot(contains('exp-fixture')));
  });

  for (final (name, reply, kind) in [
    ('Serverfehler', const FakeReply(503), errorKindForStatus(503)),
    ('404', const FakeReply(404), errorKindForStatus(404)),
  ]) {
    test('$name: Fehler, alter Stand bleibt', () async {
      final r = repo();
      http.on((_) => true, FakeReply(200, rcCustomer(lastSeen: now)));
      await r.refreshUsage('proj', id);
      http.on((_) => true, reply);
      clock.advance(const Duration(days: 1));
      await expectLater(r.refreshUsage('proj', id), fails(kind));
      final d = (await r.detail('proj', id))!;
      expect(d.usage!.appVersion, '2.2.8');
      expect(d.usageFetchedAt, now);
    });
  }

  test('Netzwerkfehler: Fehler, alter Stand bleibt', () async {
    final r = repo();
    http.on((_) => true, FakeReply(200, rcCustomer(lastSeen: now)));
    await r.refreshUsage('proj', id);
    http.hold = (_) => Future.error(Exception('offline'));
    await expectLater(r.refreshUsage('proj', id), fails(ErrorKind.network));
    expect((await r.detail('proj', id))!.usage!.appVersion, '2.2.8');
  });

  test('ohne Key: kein Client, keine Anfrage', () async {
    await secrets.delete(const SecretKey.revenueCat('proj'));
    final r = repo();
    await expectLater(r.refreshUsage('proj', id), fails(ErrorKind.unknown));
    expect(factory.created, isEmpty);
    expect(http.requests, isEmpty);
    expect((await r.detail('proj', id))!.usage, isNull);
  });

  test('Demo: kein Client, Nutzungsdaten aus dem Generator', () async {
    final r = repo(demo: true);
    await r.refreshUsage('demo-tracker', 'demo_user_006');
    expect(factory.created, isEmpty);
    expect(http.requests, isEmpty);
    expect((await r.detail('demo-tracker', 'demo_user_006'))!.usage!.lastSeenAt, isNotNull);
  });
}
