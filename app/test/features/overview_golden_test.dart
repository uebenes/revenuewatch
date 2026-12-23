// Goldens der Übersicht und des Heute-Sheets im Demo-Modus, hell und dunkel.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';

import '../helpers/fake_http.dart';
import '../helpers/overview_harness.dart';

void main() {
  for (final b in Brightness.values) {
    testWidgets('Golden Übersicht und Heute-Sheet ${b.name}', (t) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await t.binding.setSurfaceSize(const Size(400, 1500));
      addTearDown(() => t.binding.setSurfaceSize(null));
      t.platformDispatcher.platformBrightnessTestValue = b;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            // Mittags UTC: Der Kalendertag ist in jeder Zeitzone des Testrechners gleich.
            clockProvider.overrideWithValue(FakeClock(DateTime.utc(2026, 12, 9, 12))),
            initialSettingsProvider.overrideWithValue(const AppSettings(demoMode: true, localeTag: 'de')),
          ],
          child: const RevenueWatchApp(tabBuilder: buildTab),
        ),
      );
      await settleOverview(t);
      await t.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/overview_${b.name}.png'));
      await t.tap(find.byKey(const ValueKey('today-card')));
      await settleOverview(t);
      await t.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/overview_sheet_${b.name}.png'));
    });
  }
}
