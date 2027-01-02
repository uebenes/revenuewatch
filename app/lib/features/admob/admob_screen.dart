/// Bereich AdMob (admob-reporting): alle Werte lokal aus gespeicherten
/// Tageswerten der ausgewählten Apps; Kennzahl-/Auflösungswechsel ohne API.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/sync_status.dart';
import '../../app/connectivity.dart';
import '../../app/sync_policy.dart';
import '../../app/settings.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../domain/periods.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/repositories.dart';
import '../../sources/admob/admob_sync.dart';
import '../common/common_widgets.dart';
import '../common/header.dart';
import '../common/rw_icons.dart';
import '../connections/connectors.dart';
import '../settings/connection_pages.dart';
import '../rating/rating_service.dart';
import 'admob_analysis.dart';
import 'admob_overview.dart';
import '../common/dock_padding.dart';

/// Fortschritt des Backfills in Prozent (rückwärts ab heute bis [oldestReportDay]).
int backfillPercent(AdMobSnapshot s, DateTime today) {
  if (s.backfillDone) return 100;
  final cursor = s.backfillCursor;
  if (cursor == null) return 0;
  final total = monthsBetween(oldestReportDay(today), today);
  final months = monthsBetween(cursor, today).clamp(0, total);
  return (months * 100 / total).round();
}

class AdMobScreen extends ConsumerStatefulWidget {
  const AdMobScreen({super.key});

  @override
  ConsumerState<AdMobScreen> createState() => _AdMobScreenState();
}

class _AdMobScreenState extends ConsumerState<AdMobScreen> {
  AdMobSnapshot? _snap;
  bool _backfilling = false;
  ProviderSubscription<Object?>? _sub;
  ProviderSubscription<Object?>? _dataSub;

  @override
  void initState() {
    super.initState();
    ref.listenManual(onlineProvider, (prev, next) {
      if (prev?.value == false && next.value == true) _load();
    });
    _sub = ref.listenManual(
      settingsProvider.select((s) => (s.adMobStatus, s.demoMode, s.adMob?.publisherId, s.reportCurrency)),
      (_, _) => reloadAfterChange(this, _load),
    );
    _dataSub = ref.listenManual(dataVersionProvider, (_, _) => _read());
    // Auch nach einer Aktualisierung durch die Übersicht: neu lesen und fehlende
    // Tage nachladen. Der beim Start wiederhergestellte Stand zählt nicht.
    ref.listenManual(syncStatusProvider.select((s) => s[DataSource.adMob]), (prev, next) {
      if (next != null && next.isRunning && next.lastOk != null && next.lastOk != prev?.lastOk) _afterSync();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _sub?.close();
    _dataSub?.close();
    super.dispose();
  }

  Future<void> _read() async {
    final repo = ref.read(adMobRepositoryProvider);
    if (repo == null) return;
    final s = await repo.snapshot();
    if (mounted) setState(() => _snap = s);
  }

  Future<void> _afterSync() async {
    if (_backfilling) return;
    await _read();
    if (mounted) await _backfill(refreshed: true);
  }

  Future<void> _load({bool force = false}) async {
    final repo = ref.read(adMobRepositoryProvider);
    if (repo == null || !mounted) return;
    await _read();
    final settings = ref.read(settingsProvider);
    if (!settings.adMobUsable || settings.demoMode || !mounted) return;
    if (!ref.isOnline) return; // offline: Cache zeigen, später nachholen
    final last = _snap?.lastOk;
    final now = ref.read(clockProvider).now();
    var refreshed = false;
    if (isStale(last, now, adMobFreshness, force: force || (_snap?.currencyOutdated ?? false))) {
      final rating = ref.read(ratingServiceProvider);
      try {
        await ref.read(syncStatusProvider.notifier).track(DataSource.adMob, repo.refresh);
        refreshed = true;
        await rating.realFetchSucceeded();
        if (force) await rating.positiveMoment();
      } on SourceException catch (e) {
        rating.sessionError();
        if (e.isAuthorization) await ref.read(adMobConnectorProvider).markReauthRequired();
      } catch (_) {
        rating.sessionError();
      }
      if (!mounted) return;
      await _read();
    }
    await _backfill(refreshed: refreshed);
  }

  /// Lädt fehlende Tage und die Historie schrittweise nach (neueste zuerst);
  /// setzt bei erneutem Öffnen am gespeicherten Cursor fort. Lücken einer
  /// fertigen Historie nur nach einer Aktualisierung ([refreshed]).
  Future<void> _backfill({bool refreshed = false}) async {
    final snap = _snap;
    if (_backfilling || snap == null) return;
    if (snap.backfillDone && !(refreshed && snap.hasGaps)) return;
    _backfilling = true;
    try {
      while (mounted &&
          ref.read(settingsProvider).adMobUsable &&
          !ref.read(settingsProvider).demoMode &&
          ref.isOnline) {
        // Je Schritt neu: Nach einem Wechsel der Berichtswährung ist es ein anderes.
        final repo = ref.read(adMobRepositoryProvider);
        if (repo == null) break;
        _publishProgress();
        final gap = _snap?.hasGaps ?? false;
        final more = await ref.read(syncStatusProvider.notifier).track(DataSource.adMob, repo.backfillStep);
        await _read();
        // Ohne Fortschrittsbalken erfährt die Übersicht nur so von den Tagen.
        if (gap && mounted) ref.read(dataVersionProvider.notifier).bump();
        if (!more) break;
      }
    } on SourceException catch (e) {
      if (e.isAuthorization) await ref.read(adMobConnectorProvider).markReauthRequired();
    } catch (_) {
      // Fehlerklasse ist im Sync-Zustand gespeichert und wird angezeigt.
    } finally {
      _backfilling = false;
      if (mounted) await _read();
      if (mounted) ref.read(backfillProgressProvider.notifier).set(null);
    }
  }

  void _publishProgress() {
    final snap = _snap;
    if (snap == null || snap.backfillDone || snap.hasGaps) return; // Balken nur für die Historie
    final today = todayInZone(
      snap.timeZone ?? ref.read(settingsProvider).adMob?.timeZone,
      ref.read(clockProvider).now(),
    );
    ref.read(backfillProgressProvider.notifier).set(backfillPercent(snap, today));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final rw = context.rw;
    final view = s.nav.adView;
    final snap = _snap;
    final now = ref.read(clockProvider).now();
    // „Heute“ ist der Kontotag (Reporting-Zeitzone).
    final today = todayInZone(snap?.timeZone ?? s.adMob?.timeZone, now);
    final currency = snap?.currency ?? s.reportCurrency;

    final tabs = Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: SegmentTabs<AdView>(
        values: AdView.values,
        labels: [l.tabOverview, l.tabAnalysis],
        selected: view,
        onChanged: (v) => ref.read(settingsProvider.notifier).setNav((n) => n.copyWith(adView: v)),
      ),
    );
    if (snap == null) return Column(children: [tabs, const Spacer()]);

    final leading = <Widget>[
      if (s.adMobStatus == SourceStatus.reauthRequired)
        StatusLine(
          icon: RwIcons.linkOff,
          color: rw.downText,
          text: l.admobReauth,
          action: TextButton(onPressed: () => openAdMobConnect(context), child: Text(l.reconnect)),
        ),
      if (s.adMobStatus == SourceStatus.historical) StatusLine(icon: RwIcons.schedule, text: l.historicalBadge),
      if (snap.stale && snap.lastError != null)
        StatusLine(
          icon: RwIcons.offline,
          color: rw.text2,
          text: '${l.staleHint} · ${errorKindText(l, snap.lastError!)}',
        ),
      if (snap.hasUnacknowledgedApps && !s.demoMode)
        StatusLine(
          icon: RwIcons.info,
          color: rw.adText,
          text: l.newAppsHint,
          action: TextButton(
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const AdMobSettingsPage()))
                    .then((_) => _read()),
            child: Text(l.includedApps),
          ),
        ),
      if (!snap.backfillDone && !s.demoMode)
        StatusLine(
          key: const ValueKey('backfill-progress'),
          icon: RwIcons.sync,
          text: l.backfillProgress(backfillPercent(snap, today)),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: Text(
          l.appsIncluded(snap.selectedCount, snap.apps.length),
          key: const ValueKey('ad-apps-included'),
          style: TextStyle(fontSize: 12.5, color: rw.text3),
        ),
      ),
    ];
    final footer = <Widget>[
      const SizedBox(height: 14),
      if (snap.timeZone != null) StatusLine(icon: RwIcons.schedule, text: l.admobTimezone(snap.timeZone!)),
      StatusLine(icon: RwIcons.info, text: l.admobDelay),
      if (snap.currencyMismatch) StatusLine(icon: RwIcons.currency, text: l.currencyMismatch(currency)),
    ];

    final body = view == AdView.overview
        ? ListView(
            key: const ValueKey('ad-overview'),
            padding: dockListPadding(context),
            children: [
              ...adOverviewChildren(context, snap: snap, today: today, currency: currency, leading: leading),
              ...footer,
            ],
          )
        : AdAnalysisView(snap: snap, today: today, currency: currency, leading: leading, footer: footer);

    return Column(
      children: [
        tabs,
        Expanded(
          child: RefreshIndicator(onRefresh: () => _load(force: true), child: body),
        ),
      ],
    );
  }
}
