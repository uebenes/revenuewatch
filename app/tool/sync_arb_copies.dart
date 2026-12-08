// Schreibt die Basissprachen-Kopien app_pt.arb und app_zh.arb aus
// app_pt_BR.arb bzw. app_zh_Hans.arb (gen-l10n verlangt eine Basissprache).
// Aufruf nach jeder Änderung an pt_BR/zh_Hans: dart run tool/sync_arb_copies.dart
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'check_arb.dart';

void main(List<String> args) {
  final dir = args.isEmpty ? 'lib/l10n' : args.first;
  for (final (base, region) in baseLocaleCopies) {
    final source = (jsonDecode(File('$dir/app_$region.arb').readAsStringSync()) as Map).cast<String, Object?>();
    final copy = {'@@locale': base, ...source..remove('@@locale')};
    File('$dir/app_$base.arb').writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(copy)}\n');
    print('app_$base.arb aus app_$region.arb geschrieben');
  }
}
