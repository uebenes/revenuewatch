/// RevenueCat-Übersicht (revenuecat-overview „Kennzahlkarten der Übersicht“):
/// sieben Kennzahlkarten mit Wert, Bezugsfenster, Delta und Sparkline. Jede
/// Karte lädt und scheitert unabhängig; Antippen öffnet die Detailseite.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/connectivity.dart';
import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/sync_policy.dart';
import '../../app/sync_status.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../domain/load_plan.dart';
import '../../domain/metrics.dart';
import '../../domain/rc_kpis.dart';
import '../../domain/rc_metrics.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/rc_loader.dart';
import '../../repositories/repositories.dart';
import '../charts/sparkline.dart';
import '../common/cards.dart';
import '../common/delta_text.dart';
import '../common/labels.dart';
import '../common/rw_icons.dart';
import '../connections/connectors.dart';
import '../customers/customers_page.dart';
import '../settings/connection_pages.dart';
import 'rc_detail_page.dart';
import 'rc_fetch.dart';
import '../common/dock_padding.dart';

class RevenueCatScreen extends ConsumerStatefulWidget {
  const RevenueCatScreen({super.key});

  @override
  ConsumerState<RevenueCatScreen> createState() => _RevenueCatScreenState();
}

class _RevenueCatScreenState extends ConsumerState<RevenueCatScreen> {
  final _out = <RcMetric, RcFetchOutcome>{};
  final _loading = <RcMetric>{};
  RcOverviewSnapshot? _overview;

  @override
  void initState() {
    super.initState();
    ref.listenManual(onlineProvider, (prev, next) {
      if (prev?.value == false && next.value == true) _load();
    });
    ref.listenManual(settingsProvider.select((s) => (s.reportCurrency, s.rcStatus, s.demoMode)), (_, _) => _load());
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool force = false, Set<RcMetric>? only}) async {
    final repo = ref.read(revenueCatRepositoryProvider);
    if (repo == null || !mounted) return;
    final now = ref.read(clockProvider).now();
    final plan = [
      for (final f in kpiPlan(now))
        if (only == null || only.contains(f.metric)) f,
    ];
    void apply(List<RcFetchOutcome> out) {
      if (!mounted) return;
      setState(() {
        for (final o in out) {
          _out[o.fetch.metric] = o;
        }
      });
    }

    final overview = await repo.cachedOverview();
    if (!mounted) return;
    setState(() {
      _overview = overview;
      _loading.addAll(plan.map((f) => f.metric));
    });
    final s = ref.read(settingsProvider);
    final out = await loadRcPlan(ref, plan, force: force, onCached: apply);
    // Werte der RevenueCat-Übersicht (MRR, Abos, Aktive Kunden aktuell).
    if (only == null && s.rcUsable && ref.isOnline && isStale(_overview?.fetchedAt, now, rcFreshness, force: force)) {
      try {
        final tracker = ref.read(syncStatusProvider.notifier);
        await (s.demoMode ? repo.fetchOverview() : tracker.track(DataSource.revenueCat, repo.fetchOverview));
      } on SourceException catch (e) {
        if (e.isAuthorization && !s.demoMode) await ref.read(rcConnectorProvider).markReauthRequired();
      } catch (_) {}
    }
    final o2 = await repo.cachedOverview();
    if (!mounted) return;
    apply(out);
    setState(() {
      _overview = o2 ?? _overview;
      _loading.removeAll(plan.map((f) => f.metric));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final s = ref.watch(settingsProvider);
    final now = ref.read(clockProvider).now();
    final o = _overview;
    final overviewValues = RcOverviewValues(
      mrr: o?.mrr,
      activeSubscriptions: o?.activeSubscriptions,
      activeCustomers28d: o?.activeCustomers28d,
    );
    final series = {for (final e in _out.entries) e.key: e.value.snapshot?.points};
    final currency = _out[RcMetric.gross]?.snapshot?.currency ?? o?.currency ?? s.reportCurrency;

    Widget card(RcKpi k) {
      final metric = kpiMetric(k);
      final def = rcMetricDefs[metric]!;
      final fig = kpiFigure(k, series: series, today: now, overview: overviewValues);
      final outcome = _out[metric];
      final err = outcome?.error;
      final window = switch (kpiWindow(k)) {
        KpiWindow.current => l.kpiCurrent,
        KpiWindow.last28 => l.windowLast28,
        KpiWindow.lastMonth => l.periodLastMonth,
        KpiWindow.arpu30 => l.windowArpu30,
      };
      final hasData = outcome?.snapshot != null || (fig.value != null && k == RcKpi.activeCustomers);
      return KpiCard(
        key: ValueKey('kpi-${k.name}'),
        icon: kpiIconFor(metric),
        title: l.rcMetric(metric),
        window: window,
        value: fig.value == null && !hasData ? null : f.metric(fig.value, def.unit, currencyCode: currency),
        delta: fig.delta == null
            ? null
            : DeltaText(
                current: fig.value!,
                previous: fig.previous!,
                unit: def.unit == MetricUnit.currency ? DeltaUnit.currency : DeltaUnit.count,
                currency: currency,
                fontSize: 12.5,
              ),
        sparkline: fig.spark.any((v) => v != null) ? Sparkline(values: fig.spark, color: rw.rc) : null,
        loading: _loading.contains(metric),
        error: err == null ? null : l.kpiLoadError,
        onRetry: () => _load(force: true, only: {metric}),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RcDetailPage(metric: metric))),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView(
        key: const ValueKey('rc-kpis'),
        padding: dockListPadding(context),
        children: [
          // Einstieg in die Kundensicht (revenuecat-overview), auch während des Nachladens.
          const Align(alignment: Alignment.centerRight, child: CustomersButton()),
          const SizedBox(height: 8),
          if (s.rcStatus == SourceStatus.reauthRequired)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextButton.icon(
                onPressed: () => openRcConnect(context),
                icon: Icon(RwIcons.linkOff, color: rw.downText),
                label: Text(l.rcReauth),
              ),
            ),
          for (final k in RcKpi.values) card(k),
        ],
      ),
    );
  }
}

/// Kompakter Button „Kunden“ (Symbol und Text, Quellfarbe Violett,
/// Trefferfläche mindestens 44×44); öffnet die Kunden-Seite im Bereich.
class CustomersButton extends StatelessWidget {
  const CustomersButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    return TextButton.icon(
      key: const ValueKey('rc-customers'),
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        foregroundColor: rw.rcText,
        backgroundColor: rw.rcSoft,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CustomersPage())),
      icon: const Icon(RwIcons.activeCustomers, size: 20),
      label: Text(l.customersOpen, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}
