import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/periods.dart';

void main() {
  test('alt „combined“ → Übersicht', () {
    final n = NavState.fromJson({'area': 'combined', 'selections': <String, Object?>{}});
    expect(n.area, AppArea.overview);
    expect(n.rcView, RcView.overview);
  });

  test('alt „transactions“ → RevenueCat mit Unteransicht Transaktionen', () {
    final n = NavState.fromJson({'area': 'transactions'});
    expect(n.area, AppArea.revenueCat);
    expect(n.rcView, RcView.transactions);
  });

  test('alte Bereichsauswahl: months3/months6 → 30 Tage, Basis aus Kennzahl', () {
    final n = NavState.fromJson({
      'area': 'revenueCat',
      'selections': {
        'revenueCat': {'metric': 'net', 'period': 'months6', 'resolution': 'month'},
        'adMob': {'metric': 'ecpm', 'period': 'months3', 'resolution': 'week'},
        'combined': {'metric': 'gross', 'period': 'months6', 'resolution': 'month'},
      },
    });
    expect(n.area, AppArea.revenueCat);
    expect(n.rcDetail.period, PeriodId.days30);
    // Monatsauflösung bei 30 Tagen nicht wählbar → Tag.
    expect(n.rcDetail.resolution, Resolution.day);
    expect(n.rcDetail.basis, RcBasis.net);
    expect(n.adAnalysis.metric, 'ecpm');
    expect(n.adAnalysis.period, PeriodId.days30);
    expect(n.adAnalysis.resolution, Resolution.week);
  });

  test('erhaltene Werte bleiben, MRR-Kennzahl → Basis Brutto', () {
    final n = NavState.fromJson({
      'area': 'adMob',
      'selections': {
        'revenueCat': {'metric': 'mrr', 'period': 'months12', 'resolution': 'month'},
        'adMob': {'metric': 'androidRevenue', 'period': 'lastMonth', 'resolution': 'day'},
      },
    });
    expect(n.area, AppArea.adMob);
    expect(n.rcDetail, const RcDetailSelection(period: PeriodId.months12, resolution: Resolution.month));
    // Kennzahl der Analyse nicht mehr vorhanden → Einnahmen.
    expect(n.adAnalysis.metric, 'revenue');
    expect(n.adAnalysis.period, PeriodId.lastMonth);
  });

  test('unbekannte Werte und kaputte Strukturen → Standard je Feld', () {
    expect(NavState.fromJson(null).area, AppArea.overview);
    expect(NavState.fromJson('kaputt').area, AppArea.overview);
    final n = NavState.fromJson({
      'version': 2,
      'area': 'quatsch',
      'rcView': 7,
      'adView': 'analysis',
      'rcDetail': {'period': 'decade', 'resolution': 'hour', 'basis': 'x', 'compare': 'ja'},
      'adAnalysis': {'metric': 'clicks', 'period': 'days7', 'resolution': 'month', 'platform': 'ios', 'appId': 3},
    });
    expect(n.area, AppArea.overview);
    expect(n.rcView, RcView.overview);
    expect(n.adView, AdView.analysis);
    expect(n.rcDetail, const RcDetailSelection());
    expect(n.adAnalysis.metric, 'revenue');
    expect(n.adAnalysis.period, PeriodId.days7);
    expect(n.adAnalysis.resolution, Resolution.day);
    expect(n.adAnalysis.platform, AdPlatformFilter.ios);
    expect(n.adAnalysis.appId, isNull);
  });

  test('neues Format: Hin- und Rückweg', () {
    const n = NavState(
      area: AppArea.adMob,
      rcView: RcView.transactions,
      adView: AdView.analysis,
      rcDetail: RcDetailSelection(
        period: PeriodId.days90,
        resolution: Resolution.week,
        basis: RcBasis.net,
        compare: false,
      ),
      adAnalysis: AdAnalysisSelection(
        metric: 'ctr',
        period: PeriodId.months24,
        resolution: Resolution.month,
        appId: 'a1',
      ),
    );
    final back = NavState.fromJson(jsonDecode(jsonEncode(n.toJson())));
    expect(back.area, n.area);
    expect(back.rcView, n.rcView);
    expect(back.adView, n.adView);
    expect(back.rcDetail, n.rcDetail);
    expect(back.adAnalysis, n.adAnalysis);
  });

  test('Speicher: alter nav_state-Eintrag wird migriert und im neuen Format gespeichert', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = SettingsStore(db);
    await store.save(const AppSettings());
    await db.setSetting(
      'nav_state',
      jsonEncode({
        'area': 'transactions',
        'selections': {
          'revenueCat': {'metric': 'gross', 'period': 'months3', 'resolution': 'week'},
        },
      }),
    );
    final s = await store.load();
    expect(s.area, AppArea.revenueCat);
    expect(s.nav.rcView, RcView.transactions);
    expect(s.nav.rcDetail.period, PeriodId.days30);
    expect(s.nav.rcDetail.resolution, Resolution.week);
    await store.save(s);
    final again = await store.load();
    expect(again.nav.rcView, RcView.transactions);
    expect(again.nav.rcDetail.resolution, Resolution.week);
  });

  test('Umsatzbasis der Übersicht: Standard Brutto, gespeichert, unbekannter Wert → Brutto', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = SettingsStore(db);
    expect((await store.load()).overviewBasis, RcBasis.gross);
    await store.save(const AppSettings(overviewBasis: RcBasis.net));
    expect((await store.load()).overviewBasis, RcBasis.net);
    await db.setSetting('overview_basis', 'irgendwas');
    expect((await store.load()).overviewBasis, RcBasis.gross);
  });
}
