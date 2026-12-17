/// Vier-Tab-Navigation (app-shell „Hauptnavigation mit vier Bereichen“):
/// verschachtelter Navigator je Tab, Banner direkt über der schwebenden
/// Navigation (in-app-advertising). Detailseiten öffnen im Navigator ihres
/// Tabs; Tab-Leiste und Banner bleiben sichtbar, „Zurück“ erhält die
/// Scrollposition der darunterliegenden Seite.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../features/common/rw_icons.dart';
import '../features/transactions/tx_sync_controller.dart';
import '../l10n/generated/app_localizations.dart';
import 'providers.dart';
import 'settings.dart';

/// Ansichten, deren Öffnen die Zahler-Aktualisierung anstößt.
bool payerRefreshView(NavState n) =>
    n.area == AppArea.overview || (n.area == AppArea.revenueCat && n.rcView == RcView.overview);

typedef TabBuilder = Widget Function(BuildContext context, AppArea area);

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.tabBuilder});

  /// Baut die Startseite je Bereich (einschließlich eigener Kopfzeile).
  final TabBuilder tabBuilder;

  static const areas = AppArea.values;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _navigators = {for (final a in AppShell.areas) a: GlobalKey<NavigatorState>(debugLabel: 'nav-${a.name}')};

  @override
  void initState() {
    super.initState();
    // Übersicht bzw. RC-Übersicht geöffnet: Zahler aktualisieren, wenn älter als
    // die RevenueCat-Frischegrenze (Heute-Delta, design.md Entscheidung 5).
    // Läuft über den Mutex des Transaktions-Syncs; nie ein zweiter Lauf parallel.
    ref.listenManual(settingsProvider.select((s) => payerRefreshView(s.nav)), (_, open) {
      if (open) _refreshPayers();
    }, fireImmediately: true);
  }

  void _refreshPayers() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) unawaited(ref.read(txSyncControllerProvider.notifier).refresh());
  });

  void _select(AppArea area, AppArea current) {
    if (area == current) {
      // Erneutes Antippen: zurück zur Startseite des Bereichs.
      _navigators[area]!.currentState?.popUntil((r) => r.isFirst);
      return;
    }
    ref.read(settingsProvider.notifier).setArea(area);
  }

  @override
  Widget build(BuildContext context) {
    final area = ref.watch(settingsProvider.select((s) => s.area));
    final banner = ref.watch(bannerSlotProvider);
    final index = AppShell.areas.indexOf(area);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: index,
              children: [
                for (final a in AppShell.areas)
                  // Inaktive Tabs: TickerMode aus → Chart-Markierungen werden entfernt.
                  TickerMode(
                    enabled: a == area,
                    child: KeyedSubtree(
                      key: ValueKey('tab-${a.name}'),
                      child: NavigatorPopHandler(
                        enabled: a == area,
                        onPopWithResult: (_) => _navigators[a]!.currentState?.maybePop(),
                        child: Navigator(
                          key: _navigators[a],
                          onGenerateRoute: (settings) => MaterialPageRoute<void>(
                            settings: settings,
                            builder: (context) => widget.tabBuilder(context, a),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Fester Banner über der Navigation; ohne Banner entfällt der Platz.
          ?banner,
          FloatingNav(selected: area, onSelected: (a) => _select(a, area)),
        ],
      ),
    );
  }
}

/// Schwebende Tab-Leiste als Glaspille (Mockup v2 `.nav`).
class FloatingNav extends StatelessWidget {
  const FloatingNav({super.key, required this.selected, required this.onSelected});
  final AppArea selected;
  final ValueChanged<AppArea> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    Widget icon(IconData i, {Color? color, bool filled = false}) => Icon(i, color: color, fill: filled ? 1 : 0);
    NavigationDestination dest(IconData i, String label, Color? accent) => NavigationDestination(
      icon: icon(i, color: rw.text2),
      selectedIcon: icon(i, color: accent ?? rw.text, filled: true),
      label: label,
    );
    return Padding(
      key: const ValueKey('nav-wrap'),
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: rw.isDark ? 0.18 : 0.06),
              blurRadius: 30,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: rw.surfaceOpaque,
              border: Border.all(color: rw.border),
              borderRadius: BorderRadius.circular(30),
            ),
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: NavigationBarTheme(
                data: NavigationBarThemeData(
                  height: 68,
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  indicatorColor: rw.chip,
                  indicatorShape: const StadiumBorder(),
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  labelTextStyle: WidgetStateProperty.resolveWith(
                    (s) => TextStyle(
                      fontSize: 11,
                      fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
                      color: s.contains(WidgetState.selected) ? rw.text : rw.text2,
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: AppShell.areas.indexOf(selected),
                  animationDuration: reduceMotion ? Duration.zero : null,
                  onDestinationSelected: (i) => onSelected(AppShell.areas[i]),
                  destinations: [
                    dest(RwIcons.overview, l.tabOverview, null),
                    dest(RwIcons.revenueCat, l.tabRevenueCat, rw.rcText),
                    dest(RwIcons.adMob, l.tabAdMob, rw.adText),
                    dest(RwIcons.settings, l.tabSettings, null),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
