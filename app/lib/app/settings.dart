/// App-Einstellungen, persistiert in der Tabelle `settings`.
library;

import 'dart:convert';

import '../data/database.dart';
import '../domain/net_model.dart';
import '../domain/periods.dart';

enum AppArea { combined, revenueCat, adMob, transactions, settings }

/// Auswahl eines Datenbereichs (Kennzahl, Zeitraum, Auflösung).
class AreaSelection {
  const AreaSelection({required this.metric, required this.period, required this.resolution});
  final String metric;
  final PeriodId period;
  final Resolution resolution;

  AreaSelection copyWith({String? metric, PeriodId? period, Resolution? resolution}) => AreaSelection(
    metric: metric ?? this.metric,
    period: period ?? this.period,
    resolution: resolution ?? this.resolution,
  );

  Map<String, Object?> toJson() => {'metric': metric, 'period': period.name, 'resolution': resolution.name};

  static AreaSelection? fromJson(Object? j) {
    if (j is! Map) return null;
    try {
      return AreaSelection(
        metric: j['metric']! as String,
        period: PeriodId.values.byName(j['period']! as String),
        resolution: Resolution.values.byName(j['resolution']! as String),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is AreaSelection && other.metric == metric && other.period == period && other.resolution == resolution;

  @override
  int get hashCode => Object.hash(metric, period, resolution);
}

const defaultSelections = <AppArea, AreaSelection>{
  AppArea.combined: AreaSelection(metric: 'gross', period: PeriodId.months6, resolution: Resolution.month),
  AppArea.revenueCat: AreaSelection(metric: 'gross', period: PeriodId.days30, resolution: Resolution.day),
  AppArea.adMob: AreaSelection(metric: 'revenue', period: PeriodId.days30, resolution: Resolution.day),
};

class RcConnection {
  const RcConnection({required this.projectId, required this.projectName, required this.maskedKey});
  final String projectId;
  final String projectName;
  final String maskedKey;

  Map<String, Object?> toJson() => {'id': projectId, 'name': projectName, 'masked': maskedKey};
  static RcConnection? fromJson(Object? j) => j is Map
      ? RcConnection(projectId: j['id'] as String, projectName: j['name'] as String, maskedKey: j['masked'] as String)
      : null;
}

class AdMobConnection {
  const AdMobConnection({required this.publisherId, required this.currency, required this.timeZone, this.email});
  final String publisherId;
  final String currency;
  final String timeZone;
  final String? email;

  Map<String, Object?> toJson() => {'pub': publisherId, 'cur': currency, 'tz': timeZone, 'email': email};
  static AdMobConnection? fromJson(Object? j) => j is Map
      ? AdMobConnection(
          publisherId: j['pub'] as String,
          currency: j['cur'] as String,
          timeZone: j['tz'] as String,
          email: j['email'] as String?,
        )
      : null;
}

/// Verbindungszustand einer Quelle.
enum SourceStatus {
  /// Weder verbunden noch historische Daten.
  none,

  /// Verbunden und nutzbar.
  connected,

  /// Zugang ungültig/widerrufen: keine automatischen Abrufe, Daten veraltet.
  reauthRequired,

  /// Getrennt, Daten als historischer Stand behalten.
  historical,
}

class AppSettings {
  const AppSettings({
    this.netModel = NetModel.defaults,
    this.localeTag,
    this.reportCurrency = 'EUR',
    this.backgroundSync = true,
    this.appLock = false,
    this.demoMode = false,
    this.onboardingDone = false,
    this.area = AppArea.combined,
    this.selections = defaultSelections,
    this.rc,
    this.rcStatus = SourceStatus.none,
    this.adMob,
    this.adMobStatus = SourceStatus.none,
    this.combinedNet = false,
    this.premiumCached = false,
  });

  final NetModel netModel;

  /// null = Systemsprache.
  final String? localeTag;
  final String reportCurrency;
  final bool backgroundSync;
  final bool appLock;
  final bool demoMode;
  final bool onboardingDone;
  final AppArea area;
  final Map<AppArea, AreaSelection> selections;
  final RcConnection? rc;
  final SourceStatus rcStatus;
  final AdMobConnection? adMob;
  final SourceStatus adMobStatus;

  /// Gesamtsicht: Abo-Anteil als Netto-Modell statt Brutto.
  final bool combinedNet;
  final bool premiumCached;

  bool get rcUsable => demoMode || (rc != null && rcStatus == SourceStatus.connected);
  bool get adMobUsable => demoMode || (adMob != null && adMobStatus == SourceStatus.connected);

  /// Daten anzeigen (auch veraltete oder historische).
  bool get rcHasData => demoMode || rcStatus != SourceStatus.none;
  bool get adMobHasData => demoMode || adMobStatus != SourceStatus.none;

  AreaSelection selection(AppArea a) => selections[a] ?? defaultSelections[a]!;

  AppSettings copyWith({
    NetModel? netModel,
    String? Function()? localeTag,
    String? reportCurrency,
    bool? backgroundSync,
    bool? appLock,
    bool? demoMode,
    bool? onboardingDone,
    AppArea? area,
    Map<AppArea, AreaSelection>? selections,
    RcConnection? Function()? rc,
    SourceStatus? rcStatus,
    AdMobConnection? Function()? adMob,
    SourceStatus? adMobStatus,
    bool? combinedNet,
    bool? premiumCached,
  }) => AppSettings(
    netModel: netModel ?? this.netModel,
    localeTag: localeTag == null ? this.localeTag : localeTag(),
    reportCurrency: reportCurrency ?? this.reportCurrency,
    backgroundSync: backgroundSync ?? this.backgroundSync,
    appLock: appLock ?? this.appLock,
    demoMode: demoMode ?? this.demoMode,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    area: area ?? this.area,
    selections: selections ?? this.selections,
    rc: rc == null ? this.rc : rc(),
    rcStatus: rcStatus ?? this.rcStatus,
    adMob: adMob == null ? this.adMob : adMob(),
    adMobStatus: adMobStatus ?? this.adMobStatus,
    combinedNet: combinedNet ?? this.combinedNet,
    premiumCached: premiumCached ?? this.premiumCached,
  );
}

/// Lesen/Schreiben der Einstellungen in der DB.
class SettingsStore {
  SettingsStore(this.db);
  final AppDatabase db;

  Future<AppSettings> load() async {
    final rows = {for (final r in await db.select(db.settings).get()) r.key: r.value};
    Object? json(String k) {
      final v = rows[k];
      if (v == null) return null;
      try {
        return jsonDecode(v);
      } catch (_) {
        return null;
      }
    }

    NetModel net = NetModel.defaults;
    final nm = json('net_model');
    if (nm is Map) {
      try {
        net = NetModel.validated(vatPercent: nm['vat'] as num, storeFeePercent: nm['fee'] as num);
      } catch (_) {}
    }
    final nav = json('nav_state');
    final selections = Map<AppArea, AreaSelection>.of(defaultSelections);
    var area = AppArea.combined;
    if (nav is Map) {
      area = AppArea.values.asNameMap()[nav['area']] ?? AppArea.combined;
      final sel = nav['selections'];
      if (sel is Map) {
        for (final e in sel.entries) {
          final a = AppArea.values.asNameMap()[e.key];
          final s = AreaSelection.fromJson(e.value);
          if (a != null && s != null) selections[a] = s;
        }
      }
    }
    SourceStatus status(String k) => SourceStatus.values.asNameMap()[rows[k]] ?? SourceStatus.none;
    return AppSettings(
      netModel: net,
      localeTag: rows['locale'],
      reportCurrency: rows['report_currency'] ?? 'EUR',
      backgroundSync: rows['background_sync'] != 'false',
      appLock: rows['app_lock'] == 'true',
      demoMode: rows['demo_mode'] == 'true',
      onboardingDone: rows['onboarding_done'] != null,
      area: area,
      selections: selections,
      rc: RcConnection.fromJson(json('rc_connection')),
      rcStatus: status('rc_status'),
      adMob: AdMobConnection.fromJson(json('admob_connection')),
      adMobStatus: status('admob_status'),
      combinedNet: rows['combined_net'] == 'true',
      premiumCached: rows['premium_cached'] == 'true',
    );
  }

  Future<void> save(AppSettings s) => db.transaction(() async {
    Future<void> put(String k, String? v) => v == null ? db.deleteSetting(k) : db.setSetting(k, v);
    await put('net_model', jsonEncode({'vat': s.netModel.vatPercent, 'fee': s.netModel.storeFeePercent}));
    await put('locale', s.localeTag);
    await put('report_currency', s.reportCurrency);
    await put('background_sync', '${s.backgroundSync}');
    await put('app_lock', '${s.appLock}');
    await put('demo_mode', '${s.demoMode}');
    await put('onboarding_done', s.onboardingDone ? '1' : null);
    await put(
      'nav_state',
      jsonEncode({
        'area': s.area.name,
        'selections': {for (final e in s.selections.entries) e.key.name: e.value.toJson()},
      }),
    );
    await put('rc_connection', s.rc == null ? null : jsonEncode(s.rc!.toJson()));
    await put('rc_status', s.rcStatus.name);
    await put('admob_connection', s.adMob == null ? null : jsonEncode(s.adMob!.toJson()));
    await put('admob_status', s.adMobStatus.name);
    await put('combined_net', '${s.combinedNet}');
    await put('premium_cached', '${s.premiumCached}');
  });
}
