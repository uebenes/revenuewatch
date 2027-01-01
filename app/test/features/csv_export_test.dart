import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/features/revenuecat/rc_detail_page.dart';
import 'package:revenuewatch/domain/rc_filters.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/domain/net_model.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/features/charts/csv_export.dart';

void main() {
  test('CSV: Spalten, leere Zelle für unbekannt, Netto-Basis mit Prozentsätzen', () {
    final csv = buildCsv(
      rows: [
        CsvRow(DateTime.utc(2026, 7, 1), 85),
        CsvRow(DateTime.utc(2026, 7, 2), null),
        CsvRow(DateTime.utc(2026, 7, 3), 12.345678, provisional: true),
      ],
      metricId: 'net',
      unit: 'EUR',
      resolution: Resolution.day,
      basis: 'Net model: VAT 19 %, store fee 15 %',
      demo: false,
    );
    final lines = csv.replaceFirst('﻿', '').trim().split('\n');
    expect(lines.first, 'date,metric,value,unit,resolution,basis,provisional');
    expect(lines[1], '2026-07-01,net,85,EUR,day,"Net model: VAT 19 %, store fee 15 %",');
    expect(lines[2], startsWith('2026-07-02,net,,EUR'));
    expect(lines[3], contains('12.345678'));
    expect(lines[3], endsWith(',true'));
    expect(csv, isNot(contains('DEMO')));
  });

  test('Berechnungsbasis nennt Netto-Prozentsätze, Projekt und Filter', () {
    const model = NetModel(vatPercent: 19, storeFeePercent: 15);
    String basis({RcMetric metric = RcMetric.gross, String? project, RcFilterSelection filter = RcFilterSelection.none}) =>
        rcCsvBasis(metric: metric, model: model, filter: filter, project: project);
    expect(basis(), 'revenuecat');
    expect(basis(metric: RcMetric.net), 'net_model vat=19% store_fee=15%');
    expect(basis(project: 'all'), 'revenuecat; filter project=all');
    expect(
      basis(project: 'proj1', filter: RcFilterSelection.none.withValue(RcFilterDimension.country, 'DE')),
      'revenuecat; filter project=proj1 country=DE',
    );
  });

  test('Demo-Export: Dateiname und Inhalt mit DEMO', () {
    final range = DateRange(DateTime.utc(2026, 7, 1), DateTime.utc(2026, 7, 31));
    final name = csvFileName(area: 'admob', metricId: 'ecpm', range: range, demo: true);
    expect(name, 'DEMO_revenuewatch_admob_ecpm_2026-07-01_2026-07-31.csv');
    final csv = buildCsv(
      rows: [CsvRow(DateTime.utc(2026, 7, 1), 1)],
      metricId: 'ecpm',
      unit: 'EUR',
      resolution: Resolution.month,
      basis: 'AdMob',
      demo: true,
    );
    expect(csv, contains('# DEMO'));
    expect(csv, contains('DEMO; AdMob'));
  });
}
