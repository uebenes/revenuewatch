/// Zuordnung Bereich → Bildschirm.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/common/common_widgets.dart';
import '../l10n/generated/app_localizations.dart';
import 'providers.dart';
import 'settings.dart';

Widget buildTab(BuildContext context, AppArea area) => AreaTab(area: area);

/// Rahmen je Bereich: App-Leiste (mit DEMO) und „nicht verbunden“-Zustand.
class AreaTab extends ConsumerWidget {
  const AreaTab({super.key, required this.area});
  final AppArea area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    void openSettings() => ref.read(settingsProvider.notifier).setArea(AppArea.settings);
    final Widget body = switch (area) {
      AppArea.revenueCat ||
      AppArea.transactions when !s.rcHasData => NotConnectedView(source: 'RevenueCat', onConnect: openSettings),
      AppArea.adMob when !s.adMobHasData => NotConnectedView(source: 'AdMob', onConnect: openSettings),
      AppArea.combined when !s.rcHasData && !s.adMobHasData => NotConnectedView(
        source: 'RevenueCat / AdMob',
        onConnect: openSettings,
      ),
      _ => const SizedBox.shrink(),
    };
    return Scaffold(
      appBar: RwAppBar(title: area == AppArea.settings ? l.tabSettings : null),
      body: body,
    );
  }
}
