// Prüft alle ARB-Dateien gegen die Referenz app_en.arb: fehlende oder
// überzählige Schlüssel sowie abweichende Platzhalter lassen den Build
// fehlschlagen. Aufruf: dart run tool/check_arb.dart [arb-verzeichnis]
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// gen-l10n verlangt zu pt_BR/zh_Hans eine Basissprache; sie ist eine Kopie.
const baseLocaleCopies = [('pt', 'pt_BR'), ('zh', 'zh_Hans')];

const expectedLocales = ['en', 'de', 'fr', 'es', 'pt_BR', 'it', 'nl', 'pl', 'tr', 'ja', 'ko', 'zh_Hans'];

final _placeholder = RegExp(r'\{([A-Za-z_][A-Za-z0-9_]*)[,}]');

/// Liefert die Liste der Fehler; leer bedeutet in Ordnung.
List<String> checkArbDirectory(Directory dir) {
  final errors = <String>[];
  Map<String, Object?> load(String locale) {
    final f = File('${dir.path}/app_$locale.arb');
    if (!f.existsSync()) {
      errors.add('Datei fehlt: app_$locale.arb');
      return {};
    }
    return (jsonDecode(f.readAsStringSync()) as Map).cast<String, Object?>();
  }

  final reference = load('en');
  final keys = reference.keys.where((k) => !k.startsWith('@')).toSet();
  Set<String> placeholders(String text) => _placeholder.allMatches(text).map((m) => m.group(1)!).toSet();

  for (final locale in expectedLocales.skip(1)) {
    final other = load(locale);
    if (other.isEmpty) continue;
    final otherKeys = other.keys.where((k) => !k.startsWith('@')).toSet();
    for (final missing in keys.difference(otherKeys)) {
      errors.add('$locale: Schlüssel fehlt: $missing');
    }
    for (final extra in otherKeys.difference(keys)) {
      errors.add('$locale: Schlüssel nicht in en: $extra');
    }
    for (final k in keys.intersection(otherKeys)) {
      final a = placeholders(reference[k]! as String);
      final b = placeholders(other[k]! as String);
      if (a.length != b.length || !a.containsAll(b)) {
        errors.add('$locale: Platzhalter weichen ab in $k: $a ≠ $b');
      }
      if ((other[k]! as String).trim().isEmpty) errors.add('$locale: leerer Text in $k');
    }
  }

  // Basissprachen für gen-l10n sind Kopien der Regionalsprache (LOCALIZATION.md).
  for (final (base, region) in baseLocaleCopies) {
    final f = File('${dir.path}/app_$base.arb');
    if (!f.existsSync()) continue;
    final a = (jsonDecode(f.readAsStringSync()) as Map)..remove('@@locale');
    final b = load(region)..remove('@@locale');
    if (jsonEncode(a) != jsonEncode(b)) errors.add('app_$base.arb weicht von app_$region.arb ab');
  }
  return errors;
}

void main(List<String> args) {
  final dir = Directory(args.isEmpty ? 'lib/l10n' : args.first);
  final errors = checkArbDirectory(dir);
  if (errors.isEmpty) {
    print('ARB-Prüfung: ${expectedLocales.length} Sprachen vollständig.');
    return;
  }
  for (final e in errors) {
    stderr.writeln(e);
  }
  stderr.writeln('ARB-Prüfung fehlgeschlagen: ${errors.length} Befunde.');
  exitCode = 1;
}
