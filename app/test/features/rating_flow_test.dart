import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/rating.dart';
import 'package:revenuewatch/features/rating/rating_service.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

class FakeReviewClient implements ReviewClient {
  int requests = 0;
  int listings = 0;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<void> requestReview() async => requests++;
  @override
  Future<void> openStoreListing() async => listings++;
}

void main() {
  final now = DateTime.utc(2026, 8, 15, 12);
  late AppDatabase db;
  late FakeReviewClient review;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    review = FakeReviewClient();
  });
  tearDown(() => db.close());

  RatingState ready() => RatingState(
    firstSeen: now.subtract(const Duration(days: 30)),
    sessionDays: {for (var i = 1; i <= 6; i++) '2026-08-0$i'},
    realFetchOk: true,
  );

  Future<void> seed(RatingState s) => db.setSetting('rating_state', s.toJson());
  Future<RatingState> stored() async => RatingState.fromJson(await db.getSetting('rating_state'));

  group('RatingService', () {
    ProviderContainer container({bool demo = false}) {
      final c = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          reviewClientProvider.overrideWithValue(review),
          initialSettingsProvider.overrideWithValue(AppSettings(demoMode: demo)),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('positiver Moment fragt an und zählt; zweiter Moment nicht (120 Tage)', () async {
      await seed(ready());
      final r = container().read(ratingServiceProvider);
      expect(await r.positiveMoment(), isTrue);
      expect(review.requests, 1);
      expect((await stored()).requests, [now]);
      expect(await r.positiveMoment(), isFalse);
      expect(review.requests, 1);
    });

    test('Fehler in der Sitzung unterdrückt, neue Sitzung setzt zurück', () async {
      await seed(ready());
      final r = container().read(ratingServiceProvider)..sessionError();
      expect(await r.positiveMoment(), isFalse);
      await r.sessionStarted();
      expect(await r.positiveMoment(), isTrue);
    });

    test('Demo-Modus: kein Dialog, kein „echter Abruf“', () async {
      await seed(ready().copyWith(realFetchOk: false));
      final r = container(demo: true).read(ratingServiceProvider);
      await r.realFetchSucceeded();
      expect((await stored()).realFetchOk, isFalse);
      await seed(ready());
      expect(await r.positiveMoment(), isFalse);
      expect(review.requests, 0);
    });
  });

  test('Feedback-Mail enthält nur Version, Plattform, Sprache', () {
    final uri = feedbackMailUri(
      to: 'support@example.org',
      subject: 'RevenueWatch feedback',
      appVersion: '1.2.3',
      platform: 'android 14',
      language: 'de',
    );
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'support@example.org');
    final body = Uri.decodeComponent(uri.query);
    expect(body, contains('RevenueWatch 1.2.3'));
    expect(body, contains('android 14'));
    expect(body, contains('\nde'));
  });

  Future<ProviderContainer> pumpRc(WidgetTester t, FakeRcRepo repo, {AppArea area = AppArea.revenueCat}) async {
    await t.binding.setSurfaceSize(const Size(420, 1400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          revenueCatRepositoryProvider.overrideWithValue(repo),
          transactionsRepositoryProvider.overrideWithValue(IdleTxRepo()),
          reviewClientProvider.overrideWithValue(review),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              nav: NavState(area: area),
              rc: const RcConnection(projectId: 'p', projectName: 'P', maskedKey: 'sk_…1'),
              rcStatus: SourceStatus.connected,
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    for (var i = 0; i < 3; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  testWidgets('Kein Dialog beim Start; nach Pull-to-Refresh mit neuen Daten schon', (t) async {
    await t.runAsync(() => seed(ready()));
    await pumpRc(t, FakeRcRepo(now));
    expect(review.requests, 0); // Start ist kein positiver Moment
    await t.fling(find.byType(Scrollable).first, const Offset(0, 400), 1000);
    for (var i = 0; i < 4; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    expect(review.requests, 1);
  });

  testWidgets('Fehlgeschlagener Abruf: kein Dialog in dieser Sitzung', (t) async {
    await t.runAsync(() => seed(ready()));
    final repo = FakeRcRepo(now)..failSeries = true;
    await pumpRc(t, repo);
    await t.fling(find.byType(Scrollable).first, const Offset(0, 400), 1000);
    for (var i = 0; i < 4; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    expect(review.requests, 0);
  });

  testWidgets('„App bewerten“ öffnet die Store-Seite ohne Voraussetzungen', (t) async {
    await pumpRc(t, FakeRcRepo(now), area: AppArea.settings);
    await t.scrollUntilVisible(find.byKey(const ValueKey('settings-rate')), 300);
    await t.tap(find.byKey(const ValueKey('settings-rate')));
    await t.pumpAndSettle();
    expect(review.listings, 1);
    expect(review.requests, 0);
  });
}
