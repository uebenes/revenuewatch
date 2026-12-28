/// Bereich Transaktionen (revenuecat-transactions): Liste nach UTC-Kauftag
/// aus dem lokalen Index, Filter, Suche, Abdeckung. Der Sync läuft über
/// [TxSyncController]; die Liste aktualisiert sich währenddessen laufend.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../app/connectivity.dart';
import '../../app/settings.dart';
import '../../app/sync_policy.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/tx_dao.dart';
import '../../domain/periods.dart';
import '../../domain/rc_projects.dart';
import '../../domain/transactions.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/repositories.dart';
import '../../sources/revenuecat/tx_sync.dart';
import '../common/common_widgets.dart';
import '../common/cards.dart';
import '../common/chips.dart';
import '../common/info_sheet.dart';
import '../settings/connection_pages.dart';
import 'transaction_detail_page.dart';
import 'tx_sync_controller.dart';
import '../common/glass.dart';
import '../common/projects.dart';
import '../common/rw_icons.dart';
import '../common/dock_padding.dart';

enum TxPeriod { today, days7, days30, days90, currentMonth, lastMonth, months12, months24 }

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
    TxPeriod.months12 => periodRange(PeriodId.months12, now),
    TxPeriod.months24 => periodRange(PeriodId.months24, now),
  };
}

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
  Widget build(BuildContext context) => EventPill(type: type, label: txTypeLabel(AppLocalizations.of(context), type));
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
  bool _searchOpen = false;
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
      settingsProvider.select((s) => (projectsSignature(s.rcProjects), s.demoMode, s.reportCurrency)),
      (_, _) => reloadAfterChange(this, _open),
    );
    // Neue Daten während des Syncs: Liste gedrosselt neu lesen.
    ref.listenManual(txSyncControllerProvider.select((s) => s.revision), (_, _) {
      if (_reloadTimer?.isActive ?? false) return;
      _reloadTimer = Timer(const Duration(milliseconds: 700), _reload);
    });
    // Sync erst, wenn der Bereich sichtbar wird (IndexedStack baut alle Tabs).
    _areaSub = ref.listenManual(settingsProvider.select((s) => s.transactionsVisible), (_, visible) {
      if (visible == true) _open();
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
    final projects = ref.read(includedProjectsProvider);
    // Ein entferntes Projekt filtert nicht mehr.
    if (_filter.project != null && (projects.length < 2 || !projects.any((p) => p.id == _filter.project))) {
      _filter = _filter.copyWith(project: () => null);
    }
    return _filter.copyWith(start: isoDate(r.start), end: isoDate(r.end));
  }

  Future<void> _open() async {
    await _reload();
    final repo = _repo;
    final s = ref.read(settingsProvider);
    if (repo == null || !s.rcUsable || s.demoMode || !s.transactionsVisible || !mounted) return;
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
    final facets = await repo.facets(project: f.project);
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

  /// Auswahl-Sheet für einen Filter; liefert `(value: …)` oder null bei Abbruch.
  Future<({T? value})?> _pick<T>(String title, Map<T?, String> items, T? current) => showRwSheet<({T? value})>(
    context,
    builder: (c) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: title),
        for (final e in items.entries)
          ListTile(
            key: ValueKey('tx-option-${e.key is Enum ? (e.key as Enum).name : e.key ?? 'all'}'),
            contentPadding: EdgeInsets.zero,
            title: Text(e.value, style: TextStyle(color: c.rw.text)),
            trailing: e.key == current ? Icon(Icons.check_rounded, color: c.rw.rcText) : null,
            onTap: () => Navigator.of(c).pop((value: e.key)),
          ),
      ],
    ),
  );

  Widget _filterChip<T>({
    required String key,
    required String name,
    required T? value,
    required Map<T?, String> items,
    required void Function(T?) onChanged,
  }) {
    final l = AppLocalizations.of(context);
    return RwChip(
      key: ValueKey(key),
      label: value == null ? name : l.filterChipValue(name, items[value] ?? '$value'),
      selected: value != null,
      accent: ChipAccent.rc,
      dropdown: true,
      onTap: () async {
        final r = await _pick<T>(name, items, value);
        if (r != null && r.value != value) onChanged(r.value);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final s = ref.watch(settingsProvider);
    final rw = context.rw;
    final currency = s.reportCurrency;
    final cov = _coverage;
    final facets = _facets;
    final projects = ref.watch(includedProjectsProvider);
    final now = ref.read(clockProvider).now();

    final filters = FilterChipRow(
      key: const ValueKey('tx-filters'),
      bleed: 0,
      children: [
        RwChip(
          key: const ValueKey('tx-search-toggle'),
          label: '',
          icon: RwIcons.search,
          selected: _searchOpen || _filter.query.isNotEmpty,
          accent: ChipAccent.rc,
          semanticsLabel: l.searchHint,
          onTap: () => setState(() => _searchOpen = !_searchOpen),
        ),
        if (projects.length > 1)
          ProjectFilterChip(
            key: const ValueKey('tx-filter-project'),
            projects: projects,
            selected: _filter.project,
            // Produkte gehören zu einem Projekt.
            onChanged: (id) => _setFilter(_filter.copyWith(project: () => id, product: () => null)),
          ),
        RwChip(
          key: const ValueKey('tx-filter-period'),
          label: _periodLabel(l, _period),
          selected: true,
          accent: ChipAccent.rc,
          dropdown: true,
          onTap: () async {
            final r = await _pick<TxPeriod>(l.periodLabel, {
              for (final p in TxPeriod.values) p: _periodLabel(l, p),
            }, _period);
            if (r?.value != null && r!.value != _period) {
              _period = r.value!;
              unawaited(_reload());
            }
          },
        ),
        _filterChip<TxStatus>(
          key: 'tx-filter-status',
          name: l.txFilterStatus,
          value: _filter.status,
          items: {null: l.filterAllStatuses, for (final st in TxStatus.values) st: txStatusLabel(l, st)},
          onChanged: (v) => _setFilter(_filter.copyWith(status: () => v)),
        ),
        _filterChip<TxType>(
          key: 'tx-filter-type',
          name: l.txType,
          value: _filter.type,
          items: {null: l.filterAllTypes, for (final t in TxType.values) t: txTypeLabel(l, t)},
          onChanged: (v) => _setFilter(_filter.copyWith(type: () => v)),
        ),
        _filterChip<String>(
          key: 'tx-filter-store',
          name: l.txStore,
          value: _filter.store,
          items: {null: l.filterAllStores, for (final st in facets?.stores ?? const <String>[]) st: storeLabel(l, st)},
          onChanged: (v) => _setFilter(_filter.copyWith(store: () => v)),
        ),
        _filterChip<String>(
          key: 'tx-filter-country',
          name: l.txCountry,
          value: _filter.country,
          items: {
            null: l.filterAllCountries,
            for (final c in facets?.countries ?? const <String>[]) c: '${flagEmoji(c)} $c'.trim(),
          },
          onChanged: (v) => _setFilter(_filter.copyWith(country: () => v)),
        ),
        _filterChip<String>(
          key: 'tx-filter-product',
          name: l.txProduct,
          value: _filter.product,
          items: {null: l.filterAllProducts, for (final p in facets?.products ?? const <String>[]) p: p},
          onChanged: (v) => _setFilter(_filter.copyWith(product: () => v)),
        ),
      ],
    );

    final header = <Widget>[
      const ProjectStatusLines(),
      filters,
      if (_searchOpen || _filter.query.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: TextField(
            key: const ValueKey('tx-search'),
            controller: _search,
            autofocus: _filter.query.isEmpty,
            decoration: InputDecoration(
              prefixIcon: const Icon(RwIcons.search),
              hintText: l.searchHint,
              isDense: true,
              filled: true,
              fillColor: rw.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            onChanged: (q) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 300), () => _setFilter(_filter.copyWith(query: q.trim())));
            },
          ),
        ),
      if (_total != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Text(
            l.totalHeader(_total!.count, formatAggregate(l, f, _total!, currency)),
            key: const ValueKey('tx-total'),
            style: TextStyle(fontSize: 12.5, color: rw.text3),
          ),
        ),
      ?_coverageCard(l, f, cov, s),
    ];

    // Tagesgruppen (neueste zuerst) mit Anzahl und Summe aller gefilterten Zeilen.
    final items = <Widget>[];
    final today = isoDate(dateOnly(now));
    final yesterday = isoDate(dateOnly(now).subtract(const Duration(days: 1)));
    var group = <TxRow>[];
    void flush() {
      if (group.isEmpty) return;
      final day = group.first.date;
      final agg = _days[day];
      final title = day == today
          ? l.cardToday
          : day == yesterday
          ? l.cardYesterday
          : DateFormat.MMMMd(f.locale).format(parseIsoDate(day));
      items.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
          child: Semantics(
            header: true,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    key: ValueKey('tx-day-$day'),
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: rw.text),
                  ),
                ),
                if (agg != null)
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        l.dayHeader(agg.count, formatAggregate(l, f, agg, currency)),
                        style: TextStyle(fontSize: 12.5, color: rw.text2),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      items.add(
        GlassList(
          children: [
            for (final r in group)
              _TxTile(
                row: r,
                formatters: f,
                now: now,
                project: projects.length < 2 ? null : projects.where((p) => p.id == r.project).firstOrNull,
              ),
          ],
        ),
      );
      group = [];
    }

    for (final r in _rows) {
      if (group.isNotEmpty && group.first.date != r.date) flush();
      group.add(r);
    }
    flush();

    return RefreshIndicator(
      onRefresh: () async {
        // Auch die Vervollständigung: nur sie findet Käufe neuer Kunden.
        await ref.read(txSyncControllerProvider.notifier).refresh(force: true, scan: true);
        await _reload();
      },
      child: ListView(
        padding: dockListPadding(context),
        children: [
          ...header,
          if (_rows.isEmpty && _total != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  l.noTransactions,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: rw.text2),
                ),
              ),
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
    TxPeriod.months12 => l.periodMonths(12),
    TxPeriod.months24 => l.periodMonths(24),
  };

  /// Abdeckungskarte oberhalb der ersten Tagesgruppe (design.md
  /// Entscheidung 11): nur solange der Index nicht vollständig geprüft ist,
  /// die Vervollständigung oder die Zahler-Aktualisierung läuft.
  Widget? _coverageCard(AppLocalizations l, Formatters f, TxCoverage? cov, AppSettings s) {
    final sync = ref.watch(txSyncControllerProvider);
    final p = sync.progress;
    final online = ref.watch(onlineProvider).value ?? true;
    final active = s.rcUsable && !s.demoMode && online;
    final scanning = sync.phase == TxSyncPhase.scan;
    final today = sync.phase == TxSyncPhase.today;
    final payers = today || sync.phase == TxSyncPhase.payers;
    final complete = cov != null && cov.complete && !(cov.scanPending || scanning);
    final multi = cov != null && cov.projects.isNotEmpty;
    // Noch in Prüfung: nur Projekte mit gültigem Key; die übrigen nennt der
    // Kopf als „Key ungültig“ bzw. historischen Stand.
    final pending = {
      for (final c in cov?.projects ?? const <({String project, TxCoverage coverage})>[])
        if (s.rcProjects.any((x) => x.id == c.project && x.usable) && (!c.coverage.complete || c.coverage.scanPending))
          c.project,
    };
    final settled = multi && pending.isEmpty && !scanning;
    final currentProject = !multi || p?.project == null ? '' : ' · ${projectNames(s.rcProjects, [p!.project!])}';
    if (s.demoMode || (settled && !payers) || (complete && !payers) || cov == null && !payers) return null;
    final checked = scanning ? p!.done : (cov?.scanChecked ?? 0);
    final countsPayers = scanning ? p!.countsPayers : (cov?.countsPayers ?? false);
    final rw = context.rw;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: GlassCard(
        key: const ValueKey('tx-coverage'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (complete && cov.lastComplete != null)
              StatusLine(
                icon: RwIcons.shield,
                color: rw.upText,
                text: l.txCoverageComplete(f.dateTime(cov.lastComplete!)),
              )
            else if (active && (scanning || (cov?.scanPending ?? false)) && checked > 0)
              StatusLine(
                key: const ValueKey('tx-scan'),
                icon: RwIcons.sync,
                text:
                    '${countsPayers ? l.txScanProgressPayers(f.number(checked)) : l.txScanProgress(f.number(checked))}'
                    '$currentProject',
              )
            else if (!settled)
              StatusLine(icon: RwIcons.schedule, color: rw.text2, text: l.txCoveragePartial),
            if (multi && pending.isNotEmpty)
              StatusLine(
                key: const ValueKey('tx-pending-projects'),
                icon: RwIcons.schedule,
                color: rw.text2,
                text: l.txProjectsPending(projectNames(s.rcProjects, pending)),
              ),
            if (cov?.audienceForbidden ?? false) ...[
              const SizedBox(height: 8),
              StatusLine(
                key: const ValueKey('tx-audience-hint'),
                icon: Icons.info_outline,
                color: rw.text2,
                text: l.txAudienceHint,
              ),
            ],
            if (payers) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  key: const ValueKey('tx-progress'),
                  value: p?.fraction,
                  minHeight: 5,
                  color: rw.rc,
                  backgroundColor: rw.chip,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${switch (p) {
                  _ when today => l.txTodayProgress,
                  null || TxSyncProgress(total: 0) => l.syncRunning,
                  _ => l.txPayersProgress(p.done, p.total),
                }}$currentProject',
                style: TextStyle(fontSize: 12, color: rw.text2),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Flagge aus dem ISO-Ländercode (Regionalindikatoren); leer bei ungültigem Code.
String flagEmoji(String? code) {
  if (code == null || !RegExp(r'^[A-Za-z]{2}$').hasMatch(code)) return '';
  final up = code.toUpperCase();
  return String.fromCharCodes(up.codeUnits.map((c) => 0x1F1E6 + c - 65));
}

/// Kaufzeitpunkt relativ zu [now]: „vor 5 Min“, „vor 3 Std“, „vor 2 Tagen“.
String relativeTime(AppLocalizations l, DateTime at, DateTime now) {
  final m = (now.difference(at).inSeconds / 60).round();
  if (m < 60) return l.relMinutes(m < 1 ? 1 : m);
  final h = (m / 60).round();
  if (h < 24) return l.relHours(h);
  return l.relDays((h / 24).round());
}

class _TxTile extends StatelessWidget {
  const _TxTile({required this.row, required this.formatters, required this.now, this.project});
  final TxRow row;
  final Formatters formatters;
  final DateTime now;

  /// Nur bei mehreren Projekten gesetzt.
  final IncludedProject? project;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    final amount = row.amount == null || row.currency == null
        ? l.unknownValue
        : formatters.currency(row.amount!, row.currency!);
    final refunded = row.status == TxStatus.refunded;
    final time = relativeTime(l, row.purchasedAt, now);
    final store = storeLabel(l, row.store);
    final flag = flagEmoji(row.country);
    final stacked = largeText(context);
    final amountText = Text(
      amount,
      key: const ValueKey('tx-amount'),
      style: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: refunded ? rw.text3 : rw.text,
        decoration: refunded ? TextDecoration.lineThrough : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return Semantics(
      button: true,
      label: [
        l.txRowSemantics(
          row.product,
          amount,
          txStatusLabel(l, row.status),
          txTypeLabel(l, row.type),
          store,
          row.country ?? l.unknownValue,
          time,
        ),
        if (project != null) '${l.project}: ${project!.name}',
      ].join(', '),
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('tx-${row.publicId}'),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TransactionDetailPage(publicId: row.publicId, project: row.project),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    RowSymbol(store: storeIcon(row.store), project: project),
                    if (flag.isNotEmpty)
                      Positioned(
                        right: -3,
                        bottom: -3,
                        child: Text(flag, key: const ValueKey('tx-flag'), style: const TextStyle(fontSize: 14)),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.product,
                      maxLines: stacked ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: rw.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$time · $store',
                      key: const ValueKey('tx-subtitle'),
                      maxLines: stacked ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: rw.text3),
                    ),
                    // Große Schrift: Betrag und Ereignis unter dem Produkt.
                    if (stacked) ...[
                      const SizedBox(height: 4),
                      amountText,
                      const SizedBox(height: 4),
                      EventBadge(row.type),
                    ],
                  ],
                ),
              ),
              if (stacked)
                Icon(RwIcons.chevronRight, size: 18, color: rw.text3)
              else ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        amountText,
                        Icon(RwIcons.chevronRight, size: 18, color: rw.text3),
                      ],
                    ),
                    const SizedBox(height: 4),
                    EventBadge(row.type),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
