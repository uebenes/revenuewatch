/// Gemeinsamer Aufbau der Übersichts-Tests: ganze App mit Fake-Repositories.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/connectivity.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/net_model.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/repositories/repositories.dart';

import 'fake_connectivity.dart';
import 'fake_http.dart';
import 'fake_repos.dart';

/// AdMob: [earnings] je Tag von [from] bis [to], sofern [override] nichts anderes nennt.
Map<DateTime, AdCounts> adDaysOf({
  required DateTime to,
  DateTime? from,
  double earnings = 1,
  Map<DateTime, double> override = const {},
}) => {
  for (final d in daysIn(DateRange(from ?? DateTime.utc(2025, 1, 1), to)))
    d: AdCounts(
      earningsMicros: ((override[d] ?? earnings) * 1000000).round(),
      impressions: 500,
      requests: 1000,
      matched: 800,
      clicks: 10,
    ),
};

/// Feste Zahl von Frames statt `pumpAndSettle`: Während ein Abruf zurückgehalten
/// wird, läuft die Ladeanzeige endlos.
Future<void> settleOverview(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 60));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
  }
  await t.pump(const Duration(milliseconds: 60));
}

Future<ProviderContainer> pumpOverview(
  WidgetTester t, {
  required AppDatabase db,
  required FakeClock clock,
  RevenueCatRepository? rc,
  FakeAdRepo? ad,
  TransactionsRepository? tx,
  FakeConnectivity? connectivity,
  NavState nav = const NavState(),
  RcBasis basis = RcBasis.gross,
  NetModel netModel = NetModel.defaults,
  Size size = const Size(420, 2600),
  bool settle = true,
}) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        connectivitySourceProvider.overrideWithValue(connectivity ?? FakeConnectivity()),
        revenueCatRepositoryProvider.overrideWithValue(rc),
        adMobRepositoryProvider.overrideWithValue(ad),
        transactionsRepositoryProvider.overrideWithValue(tx ?? IdleTxRepo()),
        initialSettingsProvider.overrideWithValue(
          AppSettings(
            nav: nav,
            overviewBasis: basis,
            netModel: netModel,
            rcProjects: rc?.projects ?? const [],
            adMob: ad == null
                ? null
                : AdMobConnection(publisherId: 'pub-1', currency: ad.currency, timeZone: ad.timeZone),
            adMobStatus: ad == null ? SourceStatus.none : SourceStatus.connected,
          ),
        ),
      ],
      child: const RevenueWatchApp(tabBuilder: buildTab),
    ),
  );
  if (settle) await settleOverview(t);
  return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
}

Finder inKey(String key, Finder f) => find.descendant(of: find.byKey(ValueKey(key)), matching: f);

/// Text des Widgets mit [key], optional innerhalb von [within].
String textOf(WidgetTester t, String key, {String? within}) {
  final f = find.byKey(ValueKey(key));
  return t.widget<Text>(within == null ? f : inKey(within, f)).data!;
}
