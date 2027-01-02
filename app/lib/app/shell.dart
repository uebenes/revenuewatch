/// Vier-Tab-Navigation (app-shell „Hauptnavigation mit vier Bereichen“):
/// verschachtelter Navigator je Tab, Banner direkt über der schwebenden
/// Navigation (in-app-advertising). Banner und Navigation liegen als Dock über
/// dem Inhalt: Der Inhalt reicht bis zum unteren Rand und scrollt unter der
/// halbtransparenten Navigation weiter; die Dock-Höhe kommt als unteres
/// `MediaQuery.padding` beim Inhalt an (siehe `dockPadding`).
/// Detailseiten öffnen im Navigator ihres Tabs; Tab-Leiste und Banner bleiben
/// sichtbar, „Zurück“ erhält die Scrollposition der darunterliegenden Seite.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../features/common/glass.dart';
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

  /// Gemessene Höhe von Banner + Navigation (inkl. unterem Systemabstand).
  double _dock = 0;

  void _dockSize(Size size) {
    if (size.height == _dock) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && size.height != _dock) setState(() => _dock = size.height);
    });
  }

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
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Inhalt bis zum unteren Rand; das Dock kommt als unterer Abstand an.
          Positioned.fill(
            child: MediaQuery(
              data: mq.copyWith(
                padding: mq.padding.copyWith(bottom: math.max(_dock, mq.padding.bottom)),
                viewPadding: mq.viewPadding.copyWith(bottom: math.max(_dock, mq.viewPadding.bottom)),
              ),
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
          ),
          // Dock: fester Banner über der schwebenden Navigation; ohne Banner
          // entfällt sein Platz. Neben der Navigationspille gehen Taps an den
          // Inhalt durch.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _SizeReporter(
              key: const ValueKey('shell-dock'),
              onSize: _dockSize,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?banner,
                  FloatingNav(selected: area, onSelected: (a) => _select(a, area)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Meldet die Größe seines Kindes nach jedem Layout.
class _SizeReporter extends SingleChildRenderObjectWidget {
  const _SizeReporter({super.key, required this.onSize, super.child});
  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSizeReporter(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderSizeReporter renderObject) => renderObject.onSize = onSize;
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this.onSize);
  ValueChanged<Size> onSize;

  @override
  void performLayout() {
    super.performLayout();
    onSize(size);
  }
}

/// Glas der Navigation ohne Brechung zeichnen (Ausweg, falls die Linse auf
/// Geräten ruckelt oder falsch aussieht).
const navLiteGlass = false;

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
    // Kompakt: so breit wie die Beschriftungen, mittig statt randvoll.
    const labelStyle = TextStyle(fontSize: 11, fontWeight: FontWeight.w600);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = [l.tabOverview, l.tabRevenueCat, l.tabAdMob, l.tabSettings];
    final widest = labels
        .map(
          (s) => (TextPainter(
            text: TextSpan(text: s, style: labelStyle),
            textDirection: Directionality.of(context),
            textScaler: scaler,
            maxLines: 1,
          )..layout()).width,
        )
        .reduce(math.max);
    // + 2 × 15 px Luft links und rechts.
    final navWidth = math.max(72.0, widest + 20) * labels.length + 2 + 30;
    final bar = MediaQuery.removePadding(
      context: context,
      // Oberen und unteren Systemabstand entfernen: Die NavigationBar legt
      // sonst über ihr SafeArea den Statusleistenabstand oben drauf.
      removeTop: true,
      removeBottom: true,
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 58,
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
    );
    Widget glass(BuildContext context, BoxConstraints box) {
      // Klarer Glasrand nur, soweit neben den Beschriftungen Platz ist;
      // vergrößerte Schrift reicht unten bis an die Kante.
      final side = (((box.maxWidth - 2) / labels.length - widest) / 2).clamp(0.0, 9.0);
      return GlassLens(
        radius: 22,
        tint: rw.navEdge,
        coreTint: rw.navCore,
        coreInsets: EdgeInsets.symmetric(horizontal: side, vertical: scaler.scale(11) > 11 ? 0 : 3),
        lite: navLiteGlass,
        child: bar,
      );
    }

    return Padding(
      key: const ValueKey('nav-wrap'),
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottom > 0 ? bottom : 12),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: navWidth),
          child: DecoratedBox(
            key: const ValueKey('nav-pill'),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: rw.isDark ? 0.18 : 0.06),
                  blurRadius: 30,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: LayoutBuilder(builder: glass),
          ),
        ),
      ),
    );
  }
}
