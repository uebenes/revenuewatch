import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'app/settings.dart';
import 'app/tabs.dart';
import 'data/database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.open();
  final settings = await SettingsStore(db).load();
  runApp(
    ProviderScope(
      // Keine automatischen Wiederholungen: Fehler werden als Datenstand angezeigt.
      retry: (_, _) => null,
      overrides: [databaseProvider.overrideWithValue(db), initialSettingsProvider.overrideWithValue(settings)],
      child: const RevenueWatchApp(tabBuilder: buildTab),
    ),
  );
}
