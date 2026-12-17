import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/core/locale.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/l10n/generated/app_localizations.dart';

import '../helpers/fake_http.dart';

void main() {
  for (final loc in supportedAppLocales) {
    final tag = localeTag(loc);
    testWidgets('App startet in $tag (Demo, alle Bereiche)', (t) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await t.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(FakeClock(DateTime.utc(2026, 8, 15, 12))),
            initialSettingsProvider.overrideWithValue(AppSettings(localeTag: tag, demoMode: true)),
          ],
          child: const RevenueWatchApp(tabBuilder: buildTab),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await t.pumpAndSettle();
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      }
      final ctx = t.element(find.byType(NavigationBar));
      final l = AppLocalizations.of(ctx);
      expect(Localizations.localeOf(ctx).languageCode, loc.languageCode);
      expect(find.text(l.tabSettings), findsWidgets);
      expect(find.text(l.demoBadge), findsWidgets);
      for (final nav in const [
        NavState(area: AppArea.revenueCat),
        NavState(area: AppArea.revenueCat, rcView: RcView.transactions),
        NavState(area: AppArea.adMob),
        NavState(area: AppArea.settings),
      ]) {
        await ProviderScope.containerOf(ctx).read(settingsProvider.notifier).setNav((_) => nav);
        await t.pumpAndSettle();
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await t.pumpAndSettle();
      }
      // Überläufe und andere Fehler lassen den Test von selbst fehlschlagen.
    });
  }
}
