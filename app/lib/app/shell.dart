/// Fünf-Tab-Navigation mit Bannerslot zwischen Inhalt und Navigation
/// (app-shell, in-app-advertising).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_localizations.dart';
import 'providers.dart';
import 'settings.dart';

typedef TabBuilder = Widget Function(BuildContext context, AppArea area);

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.tabBuilder});

  /// Baut den Inhalt je Bereich (einschließlich eigener App-Leiste).
  final TabBuilder tabBuilder;

  static const areas = AppArea.values;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final area = ref.watch(settingsProvider.select((s) => s.area));
    final banner = ref.watch(bannerSlotProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final index = areas.indexOf(area);
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: index,
              children: [
                for (final a in areas)
                  // Inaktive Tabs: TickerMode aus → Chart-Markierungen werden entfernt.
                  TickerMode(
                    enabled: a == area,
                    child: KeyedSubtree(key: ValueKey('tab-${a.name}'), child: tabBuilder(context, a)),
                  ),
              ],
            ),
          ),
          // Fester Banner, scrollt nicht mit; ohne Banner entfällt der Platz.
          ?banner,
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        animationDuration: reduceMotion ? Duration.zero : null,
        onDestinationSelected: (i) => ref.read(settingsProvider.notifier).setArea(areas[i]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: l.tabCombined,
          ),
          NavigationDestination(
            icon: const Icon(Icons.autorenew_outlined),
            selectedIcon: const Icon(Icons.autorenew),
            label: l.tabRevenueCat,
          ),
          NavigationDestination(
            icon: const Icon(Icons.campaign_outlined),
            selectedIcon: const Icon(Icons.campaign),
            label: l.tabAdMob,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: l.tabTransactions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l.tabSettings,
          ),
        ],
      ),
    );
  }
}
