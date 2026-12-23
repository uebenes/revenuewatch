/// Zuordnung Bereich → Bildschirm.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/admob/admob_screen.dart';
import '../core/errors.dart';
import '../features/common/header.dart';
import '../features/common/status_meta.dart';
import '../features/overview/overview_screen.dart';
import '../features/revenuecat/revenuecat_screen.dart';
import '../features/settings/connection_pages.dart';
import '../features/settings/settings_screen.dart';
import '../features/transactions/transactions_screen.dart';
import '../l10n/generated/app_localizations.dart';
import 'providers.dart';
import 'sync_policy.dart';
import 'sync_status.dart';
import 'settings.dart';

Widget buildTab(BuildContext context, AppArea area) => AreaTab(area: area);

Widget _notConnected(DataSource? source, VoidCallback onConnect) => Builder(
  builder: (context) => Padding(
    // Mittig im sichtbaren Bereich oberhalb des Docks.
    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: NotConnectedCard(source: source, onConnect: onConnect),
      ),
    ),
  ),
);

/// Rahmen je Bereich: großer Titel mit Aktionen und DEMO-Badge,
/// „nicht verbunden“-Zustand.
class AreaTab extends ConsumerWidget {
  const AreaTab({super.key, required this.area});
  final AppArea area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    void openSettings() => ref.read(settingsProvider.notifier).setArea(AppArea.settings);
    final Widget body = switch (area) {
      AppArea.revenueCat when !s.rcHasData => _notConnected(DataSource.revenueCat, openSettings),
      AppArea.adMob when !s.adMobHasData => _notConnected(DataSource.adMob, openSettings),
      AppArea.overview when !s.rcHasData && !s.adMobHasData => _notConnected(null, openSettings),
      AppArea.settings => const SettingsScreen(),
      AppArea.revenueCat => const _RcArea(),
      AppArea.adMob => const AdMobScreen(),
      AppArea.overview => const OverviewScreen(),
    };
    final title = switch (area) {
      AppArea.overview => l.tabOverview,
      AppArea.revenueCat => l.tabRevenueCat,
      AppArea.adMob => l.tabAdMob,
      AppArea.settings => l.tabSettings,
    };
    // „tune“ öffnet die Verbindungsseite der Quelle im Navigator des Tabs
    // (design.md Entscheidung 12).
    final actions = <Widget>[
      if (area == AppArea.revenueCat && s.rcProjects.isNotEmpty)
        TuneButton(
          key: const ValueKey('tune-revenueCat'),
          tooltip: l.rcSettingsTitle,
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RcSettingsPage())),
        ),
      if (area == AppArea.adMob && s.adMob != null)
        TuneButton(
          key: const ValueKey('tune-adMob'),
          tooltip: l.admobSettingsTitle,
          onPressed: () =>
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AdMobSettingsPage())),
        ),
    ];
    // Die Übersicht trägt ihren Kopf selbst (Teilen, Meta-Zeile je Quelle) und
    // scrollt ihn mit.
    if (body is OverviewScreen) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(bottom: false, child: body),
      );
    }
    final source = switch (area) {
      AppArea.revenueCat when s.rcHasData => DataSource.revenueCat,
      AppArea.adMob when s.adMobHasData => DataSource.adMob,
      _ => null,
    };
    final meta = source == null ? null : MetaStatusLine(sources: [sourceMeta(ref, source)]);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LargeTitleHeader(title: title, actions: actions, meta: meta),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// Status einer Quelle für die Meta-Zeile aus dem Sync-Status (Demo: aktuell).
SourceMeta sourceMeta(WidgetRef ref, DataSource source) {
  final now = ref.watch(clockProvider).now();
  if (ref.watch(demoModeProvider)) return SourceMeta(state: MetaState.fresh, asOf: now);
  final sync = ref.watch(syncStatusProvider)[source] ?? const SourceSync();
  final freshness = source == DataSource.revenueCat ? rcFreshness : adMobFreshness;
  final state = sync.isRunning
      ? MetaState.loading
      : sync.failedLast
      ? MetaState.error
      : isStale(sync.lastOk, now, freshness)
      ? MetaState.stale
      : MetaState.fresh;
  return SourceMeta(state: state, asOf: sync.lastOk, errorKind: sync.lastError);
}

/// RevenueCat-Bereich mit Unteransichten Übersicht/Transaktionen.
class _RcArea extends ConsumerWidget {
  const _RcArea();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(settingsProvider.select((s) => s.nav.rcView));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SegmentTabs<RcView>(
            values: RcView.values,
            labels: [l.tabRevenueCat, l.tabTransactions],
            selected: view,
            onChanged: (v) => ref.read(settingsProvider.notifier).setNav((n) => n.copyWith(rcView: v)),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: view.index,
            children: [
              TickerMode(enabled: view == RcView.overview, child: const RevenueCatScreen()),
              TickerMode(enabled: view == RcView.transactions, child: const TransactionsScreen()),
            ],
          ),
        ),
      ],
    );
  }
}
