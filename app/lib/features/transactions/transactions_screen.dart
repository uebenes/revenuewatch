/// Bereich Transaktionen (revenuecat-transactions): Liste nach UTC-Kauftag
/// aus dem lokalen Index, Filter, Suche, Abdeckung. Der Sync läuft über
/// [TxSyncController]; die Liste aktualisiert sich währenddessen laufend.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/connectivity.dart';
import '../../app/settings.dart';
import '../../app/sync_policy.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/tx_dao.dart';
import '../../domain/periods.dart';
import '../../domain/transactions.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/repositories.dart';
import '../../sources/revenuecat/tx_sync.dart';
import '../common/common_widgets.dart';
import '../common/data_stand.dart';
import '../settings/connection_pages.dart';
import 'transaction_detail_page.dart';
import 'tx_sync_controller.dart';

enum TxPeriod { today, days7, days30, currentMonth, lastMonth, days90, months3, months6, months12, months24 }

/// Kauftage (UTC, inklusive) eines Listenzeitraums. „Heute“ ist eingeschlossen.
DateRange txPeriodRange(TxPeriod p, DateTime now) {
  final today = dateOnly(now);
  DateRange back(int days) => DateRange(today.subtract(Duration(days: days - 1)), today);
  return switch (p) {
    TxPeriod.today => back(1),
    TxPeriod.days7 => back(7),
    TxPeriod.days30 => back(30),
    TxPeriod.currentMonth => DateRange(DateTime.utc(today.year, today.month, 1), today),
    TxPeriod.lastMonth => periodRange(PeriodId.lastMonth, now),
    TxPeriod.days90 => back(90),
    TxPeriod.months3 => periodRange(PeriodId.months3, now),
    TxPeriod.months6 => periodRange(PeriodId.months6, now),
    TxPeriod.months12 => periodRange(PeriodId.months12, now),
    TxPeriod.months24 => periodRange(PeriodId.months24, now),
  };
}

Color txTypeColor(TxType t) => switch (t) {
  TxType.renewal => Palette.eventRenewal,
  TxType.initialPurchase => Palette.eventInitial,
  TxType.nonRenewing => Palette.eventOneTime,
  TxType.productChange => Palette.eventChange,
  TxType.refund => Palette.eventRefund,
  TxType.unknown => Palette.eventUnknown,
};

String txTypeLabel(AppLocalizations l, TxType t) => switch (t) {
  TxType.renewal => l.eventRenewal,
  TxType.initialPurchase => l.eventInitial,
  TxType.nonRenewing => l.eventOneTime,
  TxType.productChange => l.eventChange,
  TxType.refund => l.eventRefund,
  TxType.unknown => l.eventUnknown,
};

String txStatusLabel(AppLocalizations l, TxStatus s) => switch (s) {
  TxStatus.paid => l.statusPaid,
  TxStatus.refunded => l.statusRefunded,
  TxStatus.unknown => l.statusUnknown,
};

String storeLabel(AppLocalizations l, String store) => switch (store) {
  'app_store' => l.storeApple,
  'play_store' => l.storeGoogle,
  _ => store.isEmpty ? l.storeOther : store,
};

/// Plattform-Symbol; unbekannte Stores neutral (keine Vermutung).
IconData storeIcon(String store) => switch (store) {
  'app_store' => Icons.apple,
  'play_store' => Icons.android,
  _ => Icons.storefront_outlined,
};

String formatAggregate(AppLocalizations l, Formatters f, TxAggregate a, String reportCurrency) {
  // Ohne Betrag in Berichtswährung keine „0,00“ vortäuschen.
  final others = [for (final e in a.otherCurrencies.entries) f.currency(e.value, e.key)];
  if (a.reportSum == null && others.isNotEmpty) return others.join(' + ');
  return [f.currency(a.reportSum ?? 0, reportCurrency), for (final o in others) l.otherCurrencyPlus(o)].join(' ');
}

class EventBadge extends StatelessWidget {
  const EventBadge(this.type, {super.key});
  final TxType type;

  @override
  Widget build(BuildContext context) {
    final c = txTypeColor(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.withValues(alpha: 0.5)),
      ),
      child: Text(
        txTypeLabel(AppLocalizations.of(context), type),
        style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  static const _pageSize = 50;
  TxPeriod _period = TxPeriod.days30;
  TxFilter _filter = const TxFilter();
  final _search = TextEditingController();
  Timer? _debounce;

  List<TxRow> _rows = [];
  Map<String, TxAggregate> _days = {};
  TxAggregate? _total;
  TxFacets? _facets;
  TxCoverage? _coverage;
  bool _hasMore = false;
  bool _loadingMore = false;
  final _latest = LatestOnly();

  Timer? _reloadTimer;
  ProviderSubscription<Object?>? _sub;
  ProviderSubscription<Object?>? _areaSub;

  @override
  void initState() {
    super.initState();
    ref.listenManual(onlineProvider, (prev, next) {
      if (prev?.value == false && next.value == true) _open();
    });
    _sub = ref.listenManual(
      settingsProvider.select((s) => (s.rcStatus, s.demoMode, s.rc?.projectId, s.reportCurrency)),
      (_, _) => _open(),
    );
    // Neue Daten während des Syncs: Liste gedrosselt neu lesen.
    ref.listenManual(txSyncControllerProvider.select((s) => s.revision), (_, _) {
      if (_reloadTimer?.isActive ?? false) return;
      _reloadTimer = Timer(const Duration(milliseconds: 700), _reload);
    });
    // Sync erst, wenn der Bereich sichtbar wird (IndexedStack baut alle Tabs).
    _areaSub = ref.listenManual(settingsProvider.select((s) => s.area), (_, area) {
      if (area == AppArea.transactions) _open();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void dispose() {
    _sub?.close();
    _areaSub?.close();
    _debounce?.cancel();
    _reloadTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  TransactionsRepository? get _repo => ref.read(transactionsRepositoryProvider);

  TxFilter _effectiveFilter() {
    final r = txPeriodRange(_period, ref.read(clockProvider).now());
    return _filter.copyWith(start: isoDate(r.start), end: isoDate(r.end));
  }

  Future<void> _open() async {
    await _reload();
    final repo = _repo;
    final s = ref.read(settingsProvider);
    if (repo == null || !s.rcUsable || s.demoMode || s.area != AppArea.transactions || !mounted) return;
    if (!ref.isOnline) return;
    // Zahler, wenn älter als die RevenueCat-Frischegrenze; danach Vervollständigung.
    await ref.read(txSyncControllerProvider.notifier).refresh();
  }

  /// Liest Liste, Tagessummen, Gesamtsumme und Abdeckung neu aus der DB.
  Future<void> _reload() async {
    final repo = _repo;
    if (repo == null) return;
    final gen = _latest.begin();
    final f = _effectiveFilter();
    final rows = await repo.page(f, limit: _pageSize);
    final days = await repo.dayGroups(f);
    final total = await repo.total(f);
    final facets = await repo.facets();
    final coverage = await repo.coverage();
    if (!mounted || !_latest.isCurrent(gen)) return;
    setState(() {
      _rows = rows;
      _days = {for (final d in days) d.date: d.aggregate};
      _total = total;
      _facets = facets;
      _coverage = coverage;
      _hasMore = rows.length == _pageSize;
    });
  }

  Future<void> _more() async {
    final repo = _repo;
    if (repo == null || _loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    final gen = _latest.current;
    final more = await repo.page(_effectiveFilter(), offset: _rows.length, limit: _pageSize);
    if (!mounted || !_latest.isCurrent(gen)) return;
    setState(() {
      _rows = [..._rows, ...more];
      _hasMore = more.length == _pageSize;
      _loadingMore = false;
    });
  }

  void _setFilter(TxFilter f) {
    _filter = f;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final s = ref.watch(settingsProvider);
    final currency = s.reportCurrency;
    final cov = _coverage;
    final facets = _facets;

    final header = <Widget>[
      if (s.rcStatus == SourceStatus.reauthRequired)
        StatusLine(
          icon: Icons.key_off,
          color: Palette.peach,
          text: l.rcReauth,
          action: TextButton(onPressed: () => openRcConnect(context), child: Text(l.reconnect)),
        ),
      if (s.rcStatus == SourceStatus.historical) StatusLine(icon: Icons.history, text: l.historicalBadge),
      if (!s.demoMode) DataStandLine(cov?.lastPayers),
      _coverageCard(l, f, cov, s),
      const SizedBox(height: 12),
      TextField(
        key: const ValueKey('tx-search'),
        controller: _search,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: l.searchHint,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        onChanged: (q) {
          _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 300), () => _setFilter(_filter.copyWith(query: q.trim())));
        },
      ),
      const SizedBox(height: 8),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final p in TxPeriod.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  key: ValueKey('tx-period-${p.name}'),
                  label: Text(_periodLabel(l, p)),
                  selected: p == _period,
                  onSelected: (_) {
                    _period = p;
                    _reload();
                  },
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          _dropdown<String?>(
            key: 'tx-store',
            value: _filter.store,
            items: {
              null: l.filterAllStores,
              for (final st in facets?.stores ?? const <String>[]) st: storeLabel(l, st),
            },
            onChanged: (v) => _setFilter(_filter.copyWith(store: () => v)),
          ),
          _dropdown<TxType?>(
            key: 'tx-type',
            value: _filter.type,
            items: {null: l.filterAllTypes, for (final t in TxType.values) t: txTypeLabel(l, t)},
            onChanged: (v) => _setFilter(_filter.copyWith(type: () => v)),
          ),
          _dropdown<String?>(
            key: 'tx-country',
            value: _filter.country,
            items: {null: l.filterAllCountries, for (final c in facets?.countries ?? const <String>[]) c: c},
            onChanged: (v) => _setFilter(_filter.copyWith(country: () => v)),
          ),
        ],
      ),
      if (_total != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            l.totalHeader(_total!.count, formatAggregate(l, f, _total!, currency)),
            key: const ValueKey('tx-total'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
    ];

    // Zeilen mit Tagesüberschriften (neueste zuerst).
    final items = <Widget>[];
    String? day;
    for (final r in _rows) {
      if (r.date != day) {
        day = r.date;
        final agg = _days[day];
        items.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
            child: Semantics(
              header: true,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      f.date(parseIsoDate(day)),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Palette.mint),
                    ),
                  ),
                  if (agg != null)
                    Flexible(
                      child: Text(
                        l.dayHeader(agg.count, formatAggregate(l, f, agg, currency)),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.muted),
                        textAlign: TextAlign.end,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      items.add(_TxTile(row: r, formatters: f));
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(txSyncControllerProvider.notifier).refresh(force: true);
        await _reload();
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ...header,
          if (_rows.isEmpty && _total != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(l.noTransactions, textAlign: TextAlign.center)),
            ),
          ...items,
          if (_hasMore)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OutlinedButton(
                key: const ValueKey('tx-more'),
                onPressed: _loadingMore ? null : _more,
                child: Text(l.loadMore),
              ),
            ),
        ],
      ),
    );
  }

  String _periodLabel(AppLocalizations l, TxPeriod p) => switch (p) {
    TxPeriod.today => l.filterToday,
    TxPeriod.days7 => l.filter7,
    TxPeriod.days30 => l.filter30,
    TxPeriod.currentMonth => l.filterCurrentMonth,
    TxPeriod.lastMonth => l.periodLastMonth,
    TxPeriod.days90 => l.periodDays90,
    TxPeriod.months3 => l.periodMonths(3),
    TxPeriod.months6 => l.periodMonths(6),
    TxPeriod.months12 => l.periodMonths(12),
    TxPeriod.months24 => l.periodMonths(24),
  };

  Widget _dropdown<T>({
    required String key,
    required T value,
    required Map<T, String> items,
    required ValueChanged<T> onChanged,
  }) => LayoutBuilder(
    // So breit wie der längste Eintrag, höchstens so breit wie der Bildschirm;
    // lange Übersetzungen werden gekürzt statt überzulaufen.
    builder: (context, c) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: c.maxWidth),
      child: IntrinsicWidth(
        child: DropdownButton<T>(
          key: ValueKey(key),
          isExpanded: true,
          value: items.containsKey(value) ? value : null,
          items: [
            for (final e in items.entries)
              DropdownMenuItem<T>(
                value: e.key,
                child: Text(e.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => onChanged(v as T),
        ),
      ),
    ),
  );

  Widget _coverageCard(AppLocalizations l, Formatters f, TxCoverage? cov, AppSettings s) {
    final sync = ref.watch(txSyncControllerProvider);
    final p = sync.progress;
    final online = ref.watch(onlineProvider).value ?? true;
    final active = s.rcUsable && !s.demoMode && online;
    final scanning = sync.phase == TxSyncPhase.scan;
    final checked = scanning ? p!.done : (cov?.scanChecked ?? 0);
    return GlassCard(
      key: const ValueKey('tx-coverage'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cov != null && cov.complete && cov.lastComplete != null && !(cov.scanPending || scanning))
            StatusLine(
              icon: Icons.verified,
              color: Palette.mint,
              text: l.txCoverageComplete(f.dateTime(cov.lastComplete!)),
            )
          else if (active && (scanning || (cov?.scanPending ?? false)) && checked > 0)
            StatusLine(
              key: const ValueKey('tx-scan'),
              icon: scanning ? Icons.sync : Icons.pause_circle_outline,
              text: l.txScanProgress(f.number(checked)),
            )
          else
            StatusLine(icon: Icons.history_toggle_off, color: Palette.warning, text: l.txCoveragePartial),
          if (sync.phase == TxSyncPhase.payers) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(key: const ValueKey('tx-progress'), value: p?.fraction),
            const SizedBox(height: 4),
            Text(
              p == null || p.total == 0 ? l.syncRunning : l.txPayersProgress(p.done, p.total),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _TxTile extends StatelessWidget {
  const _TxTile({required this.row, required this.formatters});
  final TxRow row;
  final Formatters formatters;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final amount = row.amount == null || row.currency == null
        ? l.unknownValue
        : formatters.currency(row.amount!, row.currency!);
    final sub = [
      storeLabel(l, row.store),
      if (row.country != null) row.country!,
      txStatusLabel(l, row.status),
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        key: ValueKey('tx-${row.publicId}'),
        leading: Icon(storeIcon(row.store), semanticLabel: storeLabel(l, row.store)),
        title: Row(
          children: [
            Expanded(child: Text(row.product, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            Text(
              amount,
              style: t.titleSmall?.copyWith(
                decoration: row.status == TxStatus.refunded ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              EventBadge(row.type),
              Text(sub, style: t.bodySmall?.copyWith(color: Palette.muted)),
            ],
          ),
        ),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => TransactionDetailPage(publicId: row.publicId))),
      ),
    );
  }
}
