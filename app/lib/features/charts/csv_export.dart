/// CSV-Export der angezeigten Kurve (revenue-charts).
///
/// Spalten: date, metric, value, unit, resolution, basis. Fehlende Werte sind
/// leer, nie 0. Demo-Exporte tragen „DEMO“ in Dateiname und Inhalt.
/// Keine Keys, Tokens oder Kennungen der Quellen.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/periods.dart';

class CsvRow {
  const CsvRow(this.date, this.value, {this.provisional = false});
  final DateTime date;
  final double? value;
  final bool provisional;
}

String _cell(String s) => s.contains(RegExp(r'[",\n;]')) ? '"${s.replaceAll('"', '""')}"' : s;

String _number(double v) {
  final s = v.toStringAsFixed(6);
  return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
}

/// Baut die CSV (UTF-8 mit BOM für Tabellenprogramme).
String buildCsv({
  required List<CsvRow> rows,
  required String metricId,
  required String unit,
  required Resolution resolution,
  required String basis,
  required bool demo,
}) {
  final b = StringBuffer('﻿');
  if (demo) b.writeln('# DEMO – synthetic data');
  b.writeln('date,metric,value,unit,resolution,basis,provisional');
  for (final r in rows) {
    b.writeln(
      [
        isoDate(r.date),
        metricId,
        r.value == null ? '' : _number(r.value!),
        unit,
        resolution.name,
        _cell(demo ? 'DEMO; $basis' : basis),
        r.provisional ? 'true' : '',
      ].join(','),
    );
  }
  return b.toString();
}

/// Eine Zeile der Übersicht: Tag mit RevenueCat-, AdMob- und Gesamtwert.
class OverviewCsvRow {
  const OverviewCsvRow(this.date, {this.rc, this.ad, this.total, this.incomplete = false});
  final DateTime date;
  final double? rc;
  final double? ad;
  final double? total;
  final bool incomplete;
}

/// CSV der Übersicht (combined-overview): je Tag drei Zeilen mit Kennzahl
/// revenuecat | admob | total; Basis [rcBasis] (brutto bzw. Netto-Modell mit
/// Prozentsätzen) + geschätzte AdMob-Einnahmen.
/// Unvollständige Summen sind als vorläufig markiert; Werte fehlender
/// Quellen bleiben leer.
String buildOverviewCsv({
  required List<OverviewCsvRow> rows,
  required String currency,
  required bool includeRc,
  required bool includeAd,
  required bool demo,
  String rcBasis = 'gross',
}) {
  final b = StringBuffer('\uFEFF');
  if (demo) b.writeln('# DEMO – synthetic data');
  b.writeln('date,metric,value,unit,resolution,basis,provisional');
  void line(DateTime d, String metric, double? v, String basis, bool provisional) => b.writeln(
    [
      isoDate(d),
      metric,
      v == null ? '' : _number(v),
      currency,
      Resolution.day.name,
      _cell(demo ? 'DEMO; $basis' : basis),
      provisional ? 'true' : '',
    ].join(','),
  );
  for (final r in rows) {
    if (includeRc) line(r.date, 'revenuecat', r.rc, rcBasis, false);
    if (includeAd) line(r.date, 'admob', r.ad, 'admob_estimated', false);
    line(r.date, 'total', r.total, '$rcBasis+admob_estimated', r.incomplete);
  }
  return b.toString();
}

String csvFileName({required String area, required String metricId, required DateRange range, required bool demo}) =>
    '${demo ? 'DEMO_' : ''}revenuewatch_${area}_${metricId}_${isoDate(range.start)}_${isoDate(range.end)}.csv';

/// Teilt die CSV über den System-Teilen-Dialog.
Future<void> shareCsv(BuildContext context, {required String fileName, required String csv}) async {
  final box = context.findRenderObject() as RenderBox?;
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(Uint8List.fromList(utf8.encode(csv)), flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'text/csv', name: fileName)],
      subject: fileName,
      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ),
  );
}
