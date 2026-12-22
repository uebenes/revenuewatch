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
import 'package:revenuewatch/sources/admob/admob_auth.dart';

import '../fixtures/admob_reports.dart';
import '../helpers/fake_http.dart';
import '../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late InMemorySecretStore secrets;
  late FakeAuth auth;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    secrets = InMemorySecretStore();
    auth = FakeAuth();
  });
  tearDown(() => db.close());

  Future<ProviderContainer> pump(WidgetTester t, [AppSettings initial = const AppSettings()]) async {
    await t.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          secretStoreProvider.overrideWithValue(secrets),
          networkClientFactoryProvider.overrideWithValue(FakeFactory(http)),
          adMobAuthProvider.overrideWithValue(auth),
          clockProvider.overrideWithValue(FakeClock()),
          initialSettingsProvider.overrideWithValue(initial.copyWith(area: AppArea.settings)),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await t.pumpAndSettle();
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  /// Tippen mit echter Asynchronität (Datenbank, HTTP-Fakes).
  Future<void> tapAndWait(WidgetTester t, Finder f) async {
    await t.tap(f);
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pumpAndSettle();
    }
  }

  group('RevenueCat verbinden', () {
    testWidgets('Anleitung sichtbar, SDK-Key mit Erklärung abgewiesen', (t) async {
      await pump(t);
      await tapAndWait(t, find.byKey(const ValueKey('settings-rc')));
      expect(find.textContaining('secret key (API v2)'), findsWidgets);
      await t.enterText(find.byKey(const ValueKey('rc-key-field')), 'appl_abcdefghijk');
      await tapAndWait(t, find.byKey(const ValueKey('rc-check')));
      expect(find.textContaining('public SDK key'), findsOneWidget);
      expect(http.requests, isEmpty);
    });

    testWidgets('Mehrere Projekte: Auswahl, Speichern, Status in den Einstellungen', (t) async {
      http.path(
        '/projects',
        const FakeReply(200, {
          'items': [
            {'id': 'p1', 'name': 'Eins'},
            {'id': 'p2', 'name': 'Zwei'},
          ],
        }),
      );
      final c = await pump(t);
      await tapAndWait(t, find.byKey(const ValueKey('settings-rc')));
      await t.enterText(find.byKey(const ValueKey('rc-key-field')), 'sk_abcdefghijklmnop');
      await tapAndWait(t, find.byKey(const ValueKey('rc-check')));
      expect(find.text('Choose project'), findsOneWidget);
      // Ohne Auswahl kein Speichern.
      expect(t.widget<FilledButton>(find.byKey(const ValueKey('rc-save'))).onPressed, isNull);
      await tapAndWait(t, find.byKey(const ValueKey('rc-project-p2')));
      await tapAndWait(t, find.byKey(const ValueKey('rc-save')));
      expect(c.read(settingsProvider).rc!.projectId, 'p2');
      expect(secrets.values[SecretKey.revenueCatKey], 'sk_abcdefghijklmnop');
      expect(find.textContaining('Connected · Zwei'), findsOneWidget);
    });

    testWidgets('Key ohne Audiences-Berechtigung: gespeichert, Hinweis im Dialog und in den Einstellungen', (t) async {
      http.path(
        '/projects',
        const FakeReply(200, {
          'items': [
            {'id': 'p1', 'name': 'Eins'},
          ],
        }),
      );
      http.path('/audiences/actions/preview', const FakeReply(403));
      final c = await pump(t);
      await tapAndWait(t, find.byKey(const ValueKey('settings-rc')));
      await t.enterText(find.byKey(const ValueKey('rc-key-field')), 'sk_abcdefghijklmnop');
      await tapAndWait(t, find.byKey(const ValueKey('rc-check')));
      await tapAndWait(t, find.byKey(const ValueKey('rc-save')));
      final dialog = find.byKey(const ValueKey('rc-audience-dialog'));
      expect(dialog, findsOneWidget);
      expect(find.descendant(of: dialog, matching: find.text('Connected to Eins')), findsOneWidget);
      expect(find.descendant(of: dialog, matching: find.textContaining('read access to Audiences')), findsOneWidget);
      expect(secrets.values[SecretKey.revenueCatKey], 'sk_abcdefghijklmnop');
      expect(c.read(settingsProvider).rc!.projectId, 'p1');
      await tapAndWait(t, find.descendant(of: dialog, matching: find.byType(FilledButton)));
      expect(dialog, findsNothing);
      // Einstellungen → RevenueCat zeigt denselben Hinweis.
      await tapAndWait(t, find.byKey(const ValueKey('settings-rc')));
      expect(find.byKey(const ValueKey('rc-audience-hint')), findsOneWidget);
    });

    testWidgets('Key mit Audiences-Berechtigung: kein Hinweis', (t) async {
      http.path(
        '/projects',
        const FakeReply(200, {
          'items': [
            {'id': 'p1', 'name': 'Eins'},
          ],
        }),
      );
      http.path(
        '/audiences/actions/preview',
        const FakeReply(200, {
          'stats': {'total_customers': 0, 'is_approximate': false},
          'customer_sample': <Object>[],
        }),
      );
      await pump(t);
      await tapAndWait(t, find.byKey(const ValueKey('settings-rc')));
      await t.enterText(find.byKey(const ValueKey('rc-key-field')), 'sk_abcdefghijklmnop');
      await tapAndWait(t, find.byKey(const ValueKey('rc-check')));
      await tapAndWait(t, find.byKey(const ValueKey('rc-save')));
      expect(find.byKey(const ValueKey('rc-audience-dialog')), findsNothing);
      await tapAndWait(t, find.byKey(const ValueKey('settings-rc')));
      expect(find.byKey(const ValueKey('rc-audience-hint')), findsNothing);
    });

    testWidgets('Trennen mit „Daten behalten“ → historischer Stand', (t) async {
      secrets.values[SecretKey.revenueCatKey] = 'sk_abcdefghijklmnop';
      final c = await pump(
        t,
        const AppSettings(
          rc: RcConnection(projectId: 'p', projectName: 'P', maskedKey: 'sk_…mnop'),
          rcStatus: SourceStatus.connected,
        ),
      );
      await tapAndWait(t, find.byKey(const ValueKey('settings-rc')));
      expect(find.text('sk_…mnop'), findsOneWidget);
      await tapAndWait(t, find.byKey(const ValueKey('rc-disconnect')));
      await tapAndWait(t, find.byKey(const ValueKey('disconnect-keep')));
      expect(c.read(settingsProvider).rcStatus, SourceStatus.historical);
      expect(secrets.values, isEmpty);
    });
  });

  group('AdMob verbinden', () {
    void routes() {
      http.path(
        '/v1/accounts/pub-1/apps',
        const FakeReply(200, {
          'apps': [
            {
              'appId': androidApp,
              'platform': 'ANDROID',
              'linkedAppInfo': {'displayName': 'Alpha'},
            },
            {
              'appId': iosApp,
              'platform': 'IOS',
              'linkedAppInfo': {'displayName': 'Beta'},
            },
          ],
        }),
      );
      http.handler = (o) => o.uri.path.contains('networkReport')
          ? FakeReply(200, reportJson([reportRow('20260815', androidApp, 'ANDROID', name: 'Alpha')]))
          : null;
      http.on(
        (u) => u.path == '/v1/accounts',
        const FakeReply(200, {
          'account': [
            {'publisherId': 'pub-1', 'currencyCode': 'EUR', 'reportingTimeZone': 'Europe/Berlin'},
          ],
        }),
      );
    }

    testWidgets('Abbruch zeigt keinen Fehler, sondern wieder „Anmelden“', (t) async {
      auth.outcome = AuthOutcome.cancelled;
      final c = await pump(t);
      await tapAndWait(t, find.byKey(const ValueKey('settings-admob')));
      await tapAndWait(t, find.byKey(const ValueKey('admob-sign-in')));
      expect(find.byKey(const ValueKey('admob-sign-in')), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(c.read(settingsProvider).adMobStatus, SourceStatus.none);
    });

    testWidgets('Abgewählter Scope wird erklärt', (t) async {
      auth.outcome = AuthOutcome.scopeDenied;
      await pump(t);
      await tapAndWait(t, find.byKey(const ValueKey('settings-admob')));
      await tapAndWait(t, find.byKey(const ValueKey('admob-sign-in')));
      expect(find.textContaining('Access to AdMob reports is required'), findsOneWidget);
    });

    testWidgets('Konto bestätigen, Apps wählen (mind. eine), verbunden', (t) async {
      routes();
      final c = await pump(t);
      await tapAndWait(t, find.byKey(const ValueKey('settings-admob')));
      await tapAndWait(t, find.byKey(const ValueKey('admob-sign-in')));
      expect(find.textContaining('pub-1 · EUR · Europe/Berlin'), findsOneWidget);
      await tapAndWait(t, find.byKey(const ValueKey('admob-confirm-account')));
      // Standard: alle ausgewählt.
      expect(t.widget<CheckboxListTile>(find.byKey(const ValueKey('admob-app-$androidApp'))).value, isTrue);
      expect(t.widget<CheckboxListTile>(find.byKey(const ValueKey('admob-app-$iosApp'))).value, isTrue);
      await tapAndWait(t, find.byKey(const ValueKey('admob-app-$androidApp')));
      await tapAndWait(t, find.byKey(const ValueKey('admob-app-$iosApp')));
      expect(find.text('Select at least one app'), findsOneWidget);
      expect(t.widget<FilledButton>(find.byKey(const ValueKey('admob-complete'))).onPressed, isNull);
      await tapAndWait(t, find.byKey(const ValueKey('admob-app-$iosApp')));
      await tapAndWait(t, find.byKey(const ValueKey('admob-complete')));
      expect(c.read(settingsProvider).adMobStatus, SourceStatus.connected);
      final apps = await t.runAsync(() => db.select(db.admobApps).get());
      expect({for (final a in apps!) a.appId: a.selected}, {androidApp: false, iosApp: true});
    });
  });

  testWidgets('AdMob-Einstellungen: Angaben, neue App, Auswahl ändern', (t) async {
    await t.runAsync(() async {
      await db
          .into(db.admobApps)
          .insert(AdmobAppsCompanion.insert(publisher: 'pub-1', appId: androidApp, name: 'Alpha', platform: 'Android'));
      await db
          .into(db.admobApps)
          .insert(
            AdmobAppsCompanion.insert(
              publisher: 'pub-1',
              appId: iosApp,
              name: 'Beta',
              platform: 'iOS',
              selected: const Value(false),
              acknowledged: const Value(false),
            ),
          );
      await db
          .into(db.admobSyncState)
          .insert(
            AdmobSyncStateCompanion.insert(
              publisher: 'pub-1',
              timezone: const Value('Europe/Berlin'),
              currency: const Value('EUR'),
              lastOk: Value(DateTime.utc(2026, 8, 15, 11, 59).millisecondsSinceEpoch),
              backfillDone: const Value(true),
              lastCompleteDay: const Value('2026-08-14'),
            ),
          );
    });
    await pump(
      t,
      const AppSettings(
        adMob: AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: 'Europe/Berlin'),
        adMobStatus: SourceStatus.connected,
      ),
    );
    await tapAndWait(t, find.byKey(const ValueKey('settings-admob')));
    for (final text in ['pub-1', 'Europe/Berlin', 'EUR', '1 of 2 apps', 'Aug 14, 2026']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('New'), findsOneWidget);
    expect(find.byKey(const ValueKey('admob-reconnect')), findsOneWidget);
    expect(find.byKey(const ValueKey('admob-disconnect')), findsOneWidget);
    await tapAndWait(t, find.byKey(const ValueKey('admob-app-$iosApp')));
    await tapAndWait(t, find.byKey(const ValueKey('admob-save-apps')));
    final apps = await t.runAsync(() => db.select(db.admobApps).get());
    expect(apps!.every((a) => a.selected && a.acknowledged), isTrue);
    expect(find.text('2 of 2 apps'), findsOneWidget);
    expect(http.requests, isEmpty); // Auswahländerung ohne API-Aufruf
  });
}
