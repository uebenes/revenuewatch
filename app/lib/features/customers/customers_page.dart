/// Kunden-Seite (revenuecat-customers): Kacheln je Zustand, Filterzeile,
/// paginierte Liste und Auswertungen, alles aus dem lokalen Kundenbestand
/// (D4). Öffnet sich innerhalb des Bereichs RevenueCat (app-shell).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/connectivity.dart';
import '../../app/providers.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/customers_dao.dart';
import '../../domain/customers.dart';
import '../../domain/rc_projects.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/customers_repository.dart';
import '../common/cards.dart';
import '../common/chips.dart';
import '../common/common_widgets.dart';
import '../common/dock_padding.dart';
import '../common/formatting.dart';
import '../common/glass.dart';
import '../common/header.dart';
import '../common/info_sheet.dart';
import '../common/projects.dart';
import '../common/rw_icons.dart';
import '../transactions/transactions_screen.dart' show storeIcon, storeLabel;
import '../transactions/tx_sync_controller.dart';
import 'customer_detail_page.dart';
import 'customer_labels.dart';

/// Zeiträume der Auswertung Kündigungsgründe.
const customerReasonWindows = [Duration(days: 30), Duration(days: 90), Duration(days: 365)];

class CustomersPage extends ConsumerStatefulWidget {
  const CustomersPage({super.key});

  @override
  ConsumerState<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends ConsumerState<CustomersPage> {
  static const _pageSize = 50;
  late CustomerFilter _filter;
  CustomerSort? _sort;
  final _search = TextEditingController();
  bool _searchOpen = false;
  Timer? _debounce;
  Timer? _reloadTimer;
  StreamSubscription<void>? _changes;

  List<CustomerListItem> _items = [];
  bool _hasMore = false;
  bool _loadingMore = false;
  bool _loaded = false;
  int _count = 0;
  CustomerCounts? _counts;
  CustomerBackfill? _backfill;
  ({List<String> products, List<String> stores})? _facets;
  Duration _reasonWindow = customerReasonWindows[1];
  Map<ExpiryReason, int> _reasons = const {};
  Map<ActiveBucket, int> _active = const {};
  DateTime? _asOf;
  int _gen = 0;

  CustomersRepository? get _repo => ref.read(customersRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _filter = CustomerFilter.fromJson(ref.read(settingsProvider).nav.customers);
    // Neue Daten während des Syncs: gedrosselt neu lesen.
    ref.listenManual(txSyncControllerProvider.select((s) => s.revision), (_, _) => _scheduleReload());
    ref.listenManual(
      settingsProvider.select((s) => (projectsSignature(s.rcProjects), s.demoMode, s.reportCurrency)),
      (_, _) => reloadAfterChange(this, _open),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _reloadTimer?.cancel();
    unawaited(_changes?.cancel());
    _search.dispose();
    super.dispose();
  }

  void _scheduleReload() {
    if (_reloadTimer?.isActive ?? false) return;
    _reloadTimer = Timer(const Duration(milliseconds: 700), _reload);
  }

  Future<void> _open() async {
    final repo = _repo;
    if (repo == null) return;
    await _changes?.cancel();
    _changes = repo.changes().listen((_) => _scheduleReload());
    // Zustand zwischen zwei Abrufen: abgelaufene Kunden lokal neu einordnen.
    await repo.rederiveExpired();
    await _reload();
    final s = ref.read(settingsProvider);
    if (!mounted || repo.demo || !s.rcUsable || !ref.isOnline) return;
    // Nachladen bzw. Aktualisierung wie in den Transaktionen.
    await ref.read(txSyncControllerProvider.notifier).refresh();
  }

  Future<void> _reload() async {
    final repo = _repo;
    if (repo == null) return;
    final gen = ++_gen;
    // Ein entferntes Projekt filtert nicht mehr (auch aus dem gespeicherten Zustand).
    final projects = ref.read(includedProjectsProvider);
    if (_filter.project != null && (projects.length < 2 || !projects.any((p) => p.id == _filter.project))) {
      _filter = _filter.copyWith(project: () => null);
    }
    final project = _filter.project;
    final items = await repo.page(_filter, sort: _sort, limit: _pageSize);
    final count = await repo.count(_filter);
    final counts = await repo.counts(_filter);
    final backfill = await repo.backfill();
    final facets = await repo.facets(project: project);
    final reasons = await repo.expiryReasons(_reasonWindow, project: project);
    final active = await repo.activeDistribution(project: project);
    final asOf = repo.demo ? null : (await ref.read(transactionsRepositoryProvider)?.coverage())?.lastPayers;
    if (!mounted || gen != _gen) return;
    setState(() {
      _items = items;
      _count = count;
      _counts = counts;
      _backfill = backfill;
      _facets = facets;
      _reasons = reasons;
      _active = active;
      _asOf = asOf;
      _hasMore = items.length == _pageSize;
      _loaded = true;
    });
  }

  Future<void> _more() async {
    final repo = _repo;
    if (repo == null || _loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    final gen = _gen;
    final more = await repo.page(_filter, sort: _sort, offset: _items.length, limit: _pageSize);
    if (!mounted || gen != _gen) return;
    setState(() {
      _items = [..._items, ...more];
      _hasMore = more.length == _pageSize;
      _loadingMore = false;
    });
  }

  void _setFilter(CustomerFilter f) {
    final persist = f.toJson();
    _filter = f;
    // Wechselt der Zustandsfilter, gilt wieder die Standardsortierung.
    _sort = null;
    unawaited(_reload());
    final settings = ref.read(settingsProvider.notifier);
    if (persist.toString() != ref.read(settingsProvider).nav.customers.toString()) {
      unawaited(settings.update((s) => s.copyWith(nav: s.nav.copyWith(customers: persist))));
    }
  }

  void _toggleState(CustomerState s) => _setFilter(
    _filter.copyWith(
      state: () => _filter.state == s && _filter.endingWithin == null ? null : s,
      endingWithin: () => null,
    ),
  );

  void _toggleEndingSoon() => _setFilter(
    _filter.endingWithin != null
        ? _filter.copyWith(endingWithin: () => null)
        : _filter.copyWith(state: () => null, endingWithin: () => const Duration(days: 7)),
  );

  Future<({T? value})?> _pick<T>(String title, Map<T?, String> items, T? current) => showRwSheet<({T? value})>(
    context,
    builder: (c) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: title),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final e in items.entries)
                ListTile(
                  key: ValueKey('cust-option-${e.key is Enum ? (e.key as Enum).name : e.key ?? 'all'}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(e.value, style: TextStyle(color: c.rw.text)),
                  trailing: e.key == current ? Icon(Icons.check_rounded, color: c.rw.rcText) : null,
                  onTap: () => Navigator.of(c).pop((value: e.key)),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _chip<T>({
    required String key,
    required String name,
    required T? value,
    required Map<T?, String> items,
    required void Function(T?) onChanged,
    bool selected = false,
  }) {
    final l = AppLocalizations.of(context);
    return RwChip(
      key: ValueKey(key),
      label: value == null ? name : l.filterChipValue(name, items[value] ?? '$value'),
      selected: selected || value != null,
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
    final rw = context.rw;
    final s = ref.watch(settingsProvider);
    final repo = ref.watch(customersRepositoryProvider);
    final projects = ref.watch(includedProjectsProvider);
    final sync = ref.watch(txSyncControllerProvider);
    final backfill = _backfill;
    final loading = backfill != null && backfill.loading;
    final effectiveSort = _sort ?? _filter.defaultSort;

    final header = <Widget>[
      if (_asOf != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
          child: Text(
            l.asOf(f.dateTime(_asOf!)),
            key: const ValueKey('cust-asof'),
            style: TextStyle(fontSize: 12.5, color: rw.text3),
          ),
        ),
      if (loading) _loadingCard(l, f, backfill, sync.running),
      _tiles(l, f, loading),
      const SizedBox(height: 12),
      _filterRow(l, effectiveSort),
      if (_searchOpen || _filter.query.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: TextField(
            key: const ValueKey('cust-search'),
            controller: _search,
            autofocus: _filter.query.isEmpty,
            decoration: InputDecoration(
              prefixIcon: const Icon(RwIcons.search),
              hintText: l.customerSearchHint,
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
      if (_loaded)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
          child: Text(
            l.customersCount(f.number(_count)),
            key: const ValueKey('cust-count'),
            style: TextStyle(fontSize: 12.5, color: rw.text3),
          ),
        ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DetailHeader(title: l.customersTitle),
            ),
            Expanded(
              child: repo == null
                  ? const SizedBox.shrink()
                  : RefreshIndicator(
                      onRefresh: () async {
                        if (!repo.demo && s.rcUsable) {
                          await ref.read(txSyncControllerProvider.notifier).refresh(force: true, scan: true);
                        }
                        await repo.rederiveExpired();
                        await _reload();
                      },
                      child: ListView(
                        key: const ValueKey('cust-list'),
                        // Pull-to-Refresh auch bei kurzer Liste.
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: dockListPadding(context, top: 8),
                        children: [
                          ...header,
                          if (_loaded && _items.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Center(
                                child: Text(
                                  l.customersEmpty,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: rw.text2),
                                ),
                              ),
                            ),
                          if (_items.isNotEmpty)
                            GlassList(
                              children: [
                                for (final c in _items)
                                  _CustomerTile(
                                    item: c,
                                    reportCurrency: s.reportCurrency,
                                    sort: effectiveSort,
                                    project: projects.length < 2
                                        ? null
                                        : projects.where((p) => p.id == c.project).firstOrNull,
                                  ),
                              ],
                            ),
                          if (_hasMore)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: OutlinedButton(
                                key: const ValueKey('cust-more'),
                                onPressed: _loadingMore ? null : _more,
                                child: Text(l.loadMore),
                              ),
                            ),
                          ..._analyses(l, f, loading),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingCard(AppLocalizations l, Formatters f, CustomerBackfill b, bool running) {
    final rw = context.rw;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        key: const ValueKey('cust-loading'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StatusLine(
              icon: running ? RwIcons.sync : RwIcons.schedule,
              text: l.customersLoading(f.number(b.checked), f.number(b.total)),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: b.total == 0 ? null : b.checked / b.total,
                minHeight: 5,
                color: rw.rc,
                backgroundColor: rw.chip,
              ),
            ),
            const SizedBox(height: 6),
            Text(l.customersLoadingHint, style: TextStyle(fontSize: 12, color: rw.text2)),
          ],
        ),
      ),
    );
  }

  /// Kacheln je Zustand und „endet in 7 Tagen“. Während des Nachladens ohne
  /// Zahl, damit keine unvollständige Zahl als Endwert erscheint.
  Widget _tiles(AppLocalizations l, Formatters f, bool loading) {
    final counts = _counts;
    String? value(int? n) => loading || n == null ? null : f.number(n);
    final tiles = [
      for (final st in CustomerState.values)
        _Tile(
          key: ValueKey('cust-tile-${st.name}'),
          label: customerStateLabel(l, st),
          value: value(counts?.byState[st]),
          color: customerStateColor(context.rw, st),
          selected: _filter.state == st && _filter.endingWithin == null,
          onTap: () => _toggleState(st),
        ),
      _Tile(
        key: const ValueKey('cust-tile-ending'),
        label: l.customerEndingSoon,
        value: value(counts?.endingSoon),
        color: customerStateColor(context.rw, CustomerState.cancelled),
        selected: _filter.endingWithin != null,
        onTap: _toggleEndingSoon,
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 560 ? 4 : (largeText(context) || c.maxWidth < 330 ? 1 : 2);
        final width = (c.maxWidth - (columns - 1) * 8) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final t in tiles) SizedBox(width: width, child: t)],
        );
      },
    );
  }

  Widget _filterRow(AppLocalizations l, CustomerSort sort) {
    final facets = _facets;
    final projects = ref.watch(includedProjectsProvider);
    return FilterChipRow(
      key: const ValueKey('cust-filters'),
      bleed: 0,
      children: [
        RwChip(
          key: const ValueKey('cust-search-toggle'),
          label: '',
          icon: RwIcons.search,
          selected: _searchOpen || _filter.query.isNotEmpty,
          accent: ChipAccent.rc,
          semanticsLabel: l.customerSearchHint,
          onTap: () => setState(() => _searchOpen = !_searchOpen),
        ),
        if (projects.length > 1)
          ProjectFilterChip(
            key: const ValueKey('cust-filter-project'),
            projects: projects,
            selected: _filter.project,
            onChanged: (id) => _setFilter(_filter.copyWith(project: () => id, product: () => null)),
          ),
        _chip<CustomerState>(
          key: 'cust-filter-state',
          name: l.customerFilterState,
          value: _filter.state,
          items: {
            null: l.customerFilterAllStates,
            for (final st in CustomerState.values) st: customerStateLabel(l, st),
          },
          onChanged: (v) => _setFilter(_filter.copyWith(state: () => v, endingWithin: () => null)),
        ),
        _chip<String>(
          key: 'cust-filter-product',
          name: l.txProduct,
          value: _filter.product,
          items: {null: l.filterAllProducts, for (final p in facets?.products ?? const <String>[]) p: p},
          onChanged: (v) => _setFilter(_filter.copyWith(product: () => v)),
        ),
        _chip<String>(
          key: 'cust-filter-store',
          name: l.txStore,
          value: _filter.store,
          items: {null: l.filterAllStores, for (final st in facets?.stores ?? const <String>[]) st: storeLabel(l, st)},
          onChanged: (v) => _setFilter(_filter.copyWith(store: () => v)),
        ),
        RwChip(
          key: const ValueKey('cust-filter-trial'),
          label: l.customerTrial,
          selected: _filter.trial,
          accent: ChipAccent.rc,
          onTap: () => _setFilter(_filter.copyWith(trial: !_filter.trial)),
        ),
        _chip<CustomerSort>(
          key: 'cust-sort',
          name: l.customerSort,
          value: sort,
          selected: true,
          items: {for (final o in CustomerSort.values) o: _sortLabel(l, o)},
          onChanged: (v) {
            if (v == null) return;
            setState(() => _sort = v);
            unawaited(_reload());
          },
        ),
        if (_filter.expiryReason != null)
          RwChip(
            key: const ValueKey('cust-filter-reason'),
            label: l.customerFilterReason(expiryReasonLabel(l, _filter.expiryReason!)),
            icon: RwIcons.close,
            selected: true,
            accent: ChipAccent.rc,
            semanticsLabel: '${l.customerFilterClear}: ${expiryReasonLabel(l, _filter.expiryReason!)}',
            onTap: () => _setFilter(_filter.copyWith(expiryReason: () => null, expiredSince: () => null)),
          ),
        if (_filter.activeBucket != null)
          RwChip(
            key: const ValueKey('cust-filter-bucket'),
            label: l.customerFilterActive(activeBucketLabel(l, _filter.activeBucket!)),
            icon: RwIcons.close,
            selected: true,
            accent: ChipAccent.rc,
            semanticsLabel: '${l.customerFilterClear}: ${activeBucketLabel(l, _filter.activeBucket!)}',
            onTap: () => _setFilter(_filter.copyWith(activeBucket: () => null)),
          ),
      ],
    );
  }

  String _sortLabel(AppLocalizations l, CustomerSort s) => switch (s) {
    CustomerSort.revenue => l.customerSortRevenue,
    CustomerSort.activeTime => l.customerSortActiveTime,
    CustomerSort.lastPurchase => l.customerSortLastPurchase,
    CustomerSort.endsAt => l.customerSortEndsAt,
  };

  String _windowLabel(AppLocalizations l, Duration d) => switch (d.inDays) {
    30 => l.customerWindow30,
    90 => l.customerWindow90,
    _ => l.customerWindow12m,
  };

  /// Auswertungen unter der Liste (D6): Kündigungsgründe je Zeitraum und
  /// Verteilung der aktiven Zeit. Ein Tipp filtert die Liste.
  List<Widget> _analyses(AppLocalizations l, Formatters f, bool loading) {
    final rw = context.rw;
    final reasonMax = _reasons.values.fold(0, (a, b) => a > b ? a : b);
    final activeMax = _active.values.fold(0, (a, b) => a > b ? a : b);
    final reasonColors = {
      ExpiryReason.voluntary: rw.rc,
      ExpiryReason.billingError: rw.downText,
      ExpiryReason.unknown: rw.text3,
    };
    return [
      SectionLabel(l.customersReasonsTitle, uppercase: false),
      GlassCard(
        key: const ValueKey('cust-reasons'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InlineSegments<Duration>(
              values: customerReasonWindows,
              labels: [for (final w in customerReasonWindows) _windowLabel(l, w)],
              selected: _reasonWindow,
              onChanged: (w) {
                setState(() => _reasonWindow = w);
                unawaited(_reload());
              },
            ),
            const SizedBox(height: 8),
            for (final r in ExpiryReason.values)
              _Bar(
                key: ValueKey('cust-reason-${r.name}'),
                label: expiryReasonLabel(l, r),
                value: _reasons[r] ?? 0,
                max: reasonMax,
                color: reasonColors[r]!,
                hideValue: loading,
                formatted: f.number(_reasons[r] ?? 0),
                selected: _filter.expiryReason == r,
                onTap: () => _setFilter(
                  _filter.copyWith(
                    state: () => null,
                    endingWithin: () => null,
                    expiryReason: () => _filter.expiryReason == r ? null : r,
                    expiredSince: () => ref.read(clockProvider).now().toUtc().subtract(_reasonWindow),
                  ),
                ),
              ),
          ],
        ),
      ),
      SectionLabel(l.customersActiveTitle, uppercase: false),
      GlassCard(
        key: const ValueKey('cust-active'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final b in ActiveBucket.values)
              _Bar(
                key: ValueKey('cust-bucket-${b.name}'),
                label: activeBucketLabel(l, b),
                value: _active[b] ?? 0,
                max: activeMax,
                color: rw.rc,
                hideValue: loading,
                formatted: f.number(_active[b] ?? 0),
                selected: _filter.activeBucket == b,
                onTap: () => _setFilter(_filter.copyWith(activeBucket: () => _filter.activeBucket == b ? null : b)),
              ),
          ],
        ),
      ),
    ];
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String label;

  /// null: noch nicht bekannt (Nachladen).
  final String? value;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    return Semantics(
      button: true,
      selected: selected,
      label: l.customerTileSemantics(label, value ?? l.loading),
      excludeSemantics: true,
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        radius: 16,
        color: selected ? rw.rcSoft : null,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: rw.text2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                value ?? '–',
                key: const ValueKey('cust-tile-value'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: rw.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.color,
    required this.formatted,
    required this.selected,
    required this.onTap,
    this.hideValue = false,
  });
  final String label;
  final int value;
  final int max;
  final Color color;
  final String formatted;
  final bool selected;
  final bool hideValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    final shown = hideValue ? '–' : formatted;
    return Semantics(
      button: true,
      selected: selected,
      label: l.customerTileSemantics(label, hideValue ? l.loading : formatted),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? rw.rcSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(label, style: TextStyle(fontSize: 13.5, color: rw.text)),
                  ),
                  Text(
                    shown,
                    key: const ValueKey('cust-bar-value'),
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: rw.text),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: hideValue || max == 0 ? 0 : value / max,
                  minHeight: 6,
                  color: color,
                  backgroundColor: rw.chip,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.item, required this.reportCurrency, required this.sort, this.project});
  final CustomerListItem item;
  final String reportCurrency;
  final CustomerSort sort;

  /// Nur bei mehreren Projekten gesetzt.
  final IncludedProject? project;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final r = item.row;
    final state = item.state;
    var stateText = customerStateDetail(
      l,
      state,
      reason: expiryReasonFromCode(r.expiryReason),
      trial: r.trial,
      billingWithAccess: r.billingWithAccess,
    );
    final ends = item.endsAt;
    if (state == CustomerState.cancelled && ends != null) stateText = '$stateText · ${l.customerUntil(f.date(ends))}';
    final product = r.product ?? '–';
    final store = storeLabel(l, r.store ?? '');
    final revenue = customerRevenueLabel(l, f, item.revenue, reportCurrency);
    final time = activeTimeLabel(l, r.activeDays);
    final stacked = largeText(context);
    final trailing = Column(
      crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          revenue,
          key: const ValueKey('cust-revenue'),
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: rw.text),
        ),
        const SizedBox(height: 2),
        Text(time, style: TextStyle(fontSize: 12, color: rw.text3)),
      ],
    );
    return Semantics(
      button: true,
      label: [
        l.customerRowSemantics(r.appUserId, stateText, product, store, time, revenue),
        if (project != null) '${l.project}: ${project!.name}',
      ].join(', '),
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('cust-${r.appUserId}'),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CustomerDetailPage(project: item.project, appUserId: r.appUserId),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            children: [
              RowSymbol(store: storeIcon(r.store ?? ''), project: project),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.appUserId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: rw.text),
                    ),
                    const SizedBox(height: 2),
                    CustomerStateLabel(stateText, state, maxLines: stacked ? 3 : 1),
                    const SizedBox(height: 2),
                    Text(
                      '$product · $store',
                      maxLines: stacked ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: rw.text3),
                    ),
                    if (stacked) ...[const SizedBox(height: 4), trailing],
                  ],
                ),
              ),
              if (!stacked) ...[const SizedBox(width: 8), trailing],
              Icon(RwIcons.chevronRight, size: 18, color: rw.text3),
            ],
          ),
        ),
      ),
    );
  }
}
