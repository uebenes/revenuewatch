/// App-Einstellungen, persistiert in der Tabelle `settings`.
library;

import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;

import '../data/database.dart';
import '../domain/net_model.dart';
import '../domain/periods.dart';

/// Hauptbereiche (app-shell „Hauptnavigation mit vier Bereichen“).
enum AppArea { overview, revenueCat, adMob, settings }

/// Unteransichten von RevenueCat bzw. AdMob.
enum RcView { overview, transactions }

enum AdView { overview, analysis }

/// Basis der RevenueCat-Detailseite Umsatz.
enum RcBasis { gross, net }

/// Plattformfilter der AdMob-Analyse.
enum AdPlatformFilter { all, android, ios }

/// Bei 7 und 30 Tagen ist die Monatsauflösung nicht wählbar → Tag.
Resolution allowedResolution(PeriodId p, Resolution r) =>
    r == Resolution.month && (p == PeriodId.days7 || p == PeriodId.days30) ? Resolution.day : r;

T? _byName<T extends Enum>(List<T> values, Object? name) => name is String ? values.asNameMap()[name] : null;

/// Gemeinsame Einstellungen aller RevenueCat-Detailseiten. Filter werden
/// bewusst nicht gespeichert.
class RcDetailSelection {
  const RcDetailSelection({
    this.period = PeriodId.days30,
    this.resolution = Resolution.day,
    this.basis = RcBasis.gross,
    this.compare = true,
  });

  final PeriodId period;
  final Resolution resolution;
  final RcBasis basis;

  /// Vorperioden-Linie anzeigen.
  final bool compare;

  RcDetailSelection copyWith({PeriodId? period, Resolution? resolution, RcBasis? basis, bool? compare}) {
    final p = period ?? this.period;
    return RcDetailSelection(
      period: p,
      resolution: allowedResolution(p, resolution ?? this.resolution),
      basis: basis ?? this.basis,
      compare: compare ?? this.compare,
    );
  }

  Map<String, Object?> toJson() => {
    'period': period.name,
    'resolution': resolution.name,
    'basis': basis.name,
    'compare': compare,
  };

  /// Unbekannte oder entfallene Werte fallen einzeln auf den Standard.
  static RcDetailSelection fromJson(Object? j) {
    if (j is! Map) return const RcDetailSelection();
    const d = RcDetailSelection();
    final period = periodFromName(j['period']) ?? d.period;
    return RcDetailSelection(
      period: period,
      resolution: allowedResolution(period, _byName(Resolution.values, j['resolution']) ?? d.resolution),
      basis: _byName(RcBasis.values, j['basis']) ?? d.basis,
      compare: j['compare'] is bool ? j['compare']! as bool : d.compare,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RcDetailSelection &&
      other.period == period &&
      other.resolution == resolution &&
      other.basis == basis &&
      other.compare == compare;

  @override
  int get hashCode => Object.hash(period, resolution, basis, compare);
}

/// Kennzahlen der AdMob-Analyse (ohne „Einnahmen Android/iOS“).
const adAnalysisMetrics = ['revenue', 'ecpm', 'impressions', 'requests', 'matchRate', 'showRate', 'ctr'];

class AdAnalysisSelection {
  const AdAnalysisSelection({
    this.metric = 'revenue',
    this.period = PeriodId.days30,
    this.resolution = Resolution.day,
    this.appId,
    this.platform = AdPlatformFilter.all,
    this.compare = true,
  });

  final String metric;
  final PeriodId period;
  final Resolution resolution;

  /// null = alle ausgewählten Apps.
  final String? appId;
  final AdPlatformFilter platform;
  final bool compare;

  AdAnalysisSelection copyWith({
    String? metric,
    PeriodId? period,
    Resolution? resolution,
    String? Function()? appId,
    AdPlatformFilter? platform,
    bool? compare,
  }) {
    final p = period ?? this.period;
    return AdAnalysisSelection(
      metric: metric ?? this.metric,
      period: p,
      resolution: allowedResolution(p, resolution ?? this.resolution),
      appId: appId == null ? this.appId : appId(),
      platform: platform ?? this.platform,
      compare: compare ?? this.compare,
    );
  }

  Map<String, Object?> toJson() => {
    'metric': metric,
    'period': period.name,
    'resolution': resolution.name,
    'appId': appId,
    'platform': platform.name,
    'compare': compare,
  };

  static AdAnalysisSelection fromJson(Object? j) {
    if (j is! Map) return const AdAnalysisSelection();
    const d = AdAnalysisSelection();
    final period = periodFromName(j['period']) ?? d.period;
    final metric = j['metric'];
    return AdAnalysisSelection(
      metric: adAnalysisMetrics.contains(metric) ? metric! as String : d.metric,
      period: period,
      resolution: allowedResolution(period, _byName(Resolution.values, j['resolution']) ?? d.resolution),
      appId: j['appId'] is String ? j['appId']! as String : null,
      platform: _byName(AdPlatformFilter.values, j['platform']) ?? d.platform,
      compare: j['compare'] is bool ? j['compare']! as bool : d.compare,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AdAnalysisSelection &&
      other.metric == metric &&
      other.period == period &&
      other.resolution == resolution &&
      other.appId == appId &&
      other.platform == platform &&
      other.compare == compare;

  @override
  int get hashCode => Object.hash(metric, period, resolution, appId, platform, compare);
}

/// Gespeicherter Navigationszustand.
class NavState {
  const NavState({
    this.area = AppArea.overview,
    this.rcView = RcView.overview,
    this.adView = AdView.overview,
    this.rcDetail = const RcDetailSelection(),
    this.adAnalysis = const AdAnalysisSelection(),
    this.customers = const {},
  });

  final AppArea area;
  final RcView rcView;
  final AdView adView;
  final RcDetailSelection rcDetail;
  final AdAnalysisSelection adAnalysis;

  /// Gespeicherte Filter der Kunden-Seite (`CustomerFilter.toJson`); die
  /// Unterseite selbst wird beim Neustart nicht wiederhergestellt.
  final Map<String, Object?> customers;

  NavState copyWith({
    AppArea? area,
    RcView? rcView,
    AdView? adView,
    RcDetailSelection? rcDetail,
    AdAnalysisSelection? adAnalysis,
    Map<String, Object?>? customers,
  }) => NavState(
    area: area ?? this.area,
    rcView: rcView ?? this.rcView,
    adView: adView ?? this.adView,
    rcDetail: rcDetail ?? this.rcDetail,
    adAnalysis: adAnalysis ?? this.adAnalysis,
    customers: customers ?? this.customers,
  );

  Map<String, Object?> toJson() => {
    'version': 2,
    'area': area.name,
    'rcView': rcView.name,
    'adView': adView.name,
    'rcDetail': rcDetail.toJson(),
    'adAnalysis': adAnalysis.toJson(),
    if (customers.isNotEmpty) 'customers': customers,
  };

  /// Liest den gespeicherten Zustand, auch im Format vor redesign-v2
  /// (`area` aus fünf Bereichen, `selections` je Bereich).
  static NavState fromJson(Object? j) {
    if (j is! Map) return const NavState();
    final rawArea = j['area'];
    var area = _byName(AppArea.values, rawArea) ?? AppArea.overview;
    var rcView = _byName(RcView.values, j['rcView']) ?? RcView.overview;
    if (rawArea == 'combined') area = AppArea.overview;
    if (rawArea == 'transactions') {
      area = AppArea.revenueCat;
      rcView = RcView.transactions;
    }
    var rcDetail = RcDetailSelection.fromJson(j['rcDetail']);
    var adAnalysis = AdAnalysisSelection.fromJson(j['adAnalysis']);
    final legacy = j['selections'];
    if (j['version'] == null && legacy is Map) {
      final rc = legacy['revenueCat'];
      if (rc is Map) {
        rcDetail = RcDetailSelection.fromJson({...rc, 'basis': rc['metric'] == 'net' ? 'net' : 'gross'});
      }
      final ad = legacy['adMob'];
      if (ad is Map) adAnalysis = AdAnalysisSelection.fromJson(ad);
    }
    return NavState(
      area: area,
      rcView: rcView,
      adView: _byName(AdView.values, j['adView']) ?? AdView.overview,
      rcDetail: rcDetail,
      adAnalysis: adAnalysis,
      customers: j['customers'] is Map ? (j['customers'] as Map).cast<String, Object?>() : const {},
    );
  }
}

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
    this.nav = const NavState(),
    this.rc,
    this.rcStatus = SourceStatus.none,
    this.adMob,
    this.adMobStatus = SourceStatus.none,
    this.premiumCached = false,
    this.themeMode = ThemeMode.system,
  });

  final NetModel netModel;

  /// null = Systemsprache.
  final String? localeTag;
  final String reportCurrency;
  final bool backgroundSync;
  final bool appLock;
  final bool demoMode;
  final bool onboardingDone;
  final NavState nav;
  AppArea get area => nav.area;

  /// Transaktionsliste sichtbar (RevenueCat-Bereich, Unteransicht Transaktionen).
  bool get transactionsVisible => nav.area == AppArea.revenueCat && nav.rcView == RcView.transactions;
  final RcConnection? rc;
  final SourceStatus rcStatus;
  final AdMobConnection? adMob;
  final SourceStatus adMobStatus;

  final bool premiumCached;

  /// Erscheinungsbild: System (Standard), Hell oder Dunkel.
  final ThemeMode themeMode;

  bool get rcUsable => demoMode || (rc != null && rcStatus == SourceStatus.connected);
  bool get adMobUsable => demoMode || (adMob != null && adMobStatus == SourceStatus.connected);

  /// Daten anzeigen (auch veraltete oder historische).
  bool get rcHasData => demoMode || rcStatus != SourceStatus.none;
  bool get adMobHasData => demoMode || adMobStatus != SourceStatus.none;

  AppSettings copyWith({
    NetModel? netModel,
    String? Function()? localeTag,
    String? reportCurrency,
    bool? backgroundSync,
    bool? appLock,
    bool? demoMode,
    bool? onboardingDone,
    AppArea? area,
    NavState? nav,
    RcConnection? Function()? rc,
    SourceStatus? rcStatus,
    AdMobConnection? Function()? adMob,
    SourceStatus? adMobStatus,
    bool? premiumCached,
    ThemeMode? themeMode,
  }) => AppSettings(
    netModel: netModel ?? this.netModel,
    localeTag: localeTag == null ? this.localeTag : localeTag(),
    reportCurrency: reportCurrency ?? this.reportCurrency,
    backgroundSync: backgroundSync ?? this.backgroundSync,
    appLock: appLock ?? this.appLock,
    demoMode: demoMode ?? this.demoMode,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    nav: (nav ?? this.nav).copyWith(area: area),
    rc: rc == null ? this.rc : rc(),
    rcStatus: rcStatus ?? this.rcStatus,
    adMob: adMob == null ? this.adMob : adMob(),
    adMobStatus: adMobStatus ?? this.adMobStatus,
    premiumCached: premiumCached ?? this.premiumCached,
    themeMode: themeMode ?? this.themeMode,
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
    final nav = NavState.fromJson(json('nav_state'));
    SourceStatus status(String k) => SourceStatus.values.asNameMap()[rows[k]] ?? SourceStatus.none;
    return AppSettings(
      netModel: net,
      localeTag: rows['locale'],
      reportCurrency: rows['report_currency'] ?? 'EUR',
      backgroundSync: rows['background_sync'] != 'false',
      appLock: rows['app_lock'] == 'true',
      demoMode: rows['demo_mode'] == 'true',
      onboardingDone: rows['onboarding_done'] != null,
      nav: nav,
      rc: RcConnection.fromJson(json('rc_connection')),
      rcStatus: status('rc_status'),
      adMob: AdMobConnection.fromJson(json('admob_connection')),
      adMobStatus: status('admob_status'),
      premiumCached: rows['premium_cached'] == 'true',
      themeMode: ThemeMode.values.asNameMap()[rows['theme_mode']] ?? ThemeMode.system,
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
    await put('nav_state', jsonEncode(s.nav.toJson()));
    await put('rc_connection', s.rc == null ? null : jsonEncode(s.rc!.toJson()));
    await put('rc_status', s.rcStatus.name);
    await put('admob_connection', s.adMob == null ? null : jsonEncode(s.adMob!.toJson()));
    await put('admob_status', s.adMobStatus.name);
    await put('combined_net', null); // vor redesign-v2: Netto-Umschalter der Gesamtsicht
    await put('premium_cached', '${s.premiumCached}');
    await put('theme_mode', s.themeMode.name);
  });
}
