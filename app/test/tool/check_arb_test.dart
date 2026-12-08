import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_arb.dart';

void main() {
  late Directory dir;

  void writeAll(Map<String, Object?> Function(String locale) content) {
    for (final l in expectedLocales) {
      File('${dir.path}/app_$l.arb').writeAsStringSync(jsonEncode(content(l)));
    }
  }

  setUp(() => dir = Directory.systemTemp.createTempSync('arb'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('vollständige Dateien bestehen', () {
    writeAll((l) => {'hello': 'Hi $l {name}', '@hello': {}});
    expect(checkArbDirectory(dir), isEmpty);
  });

  test('absichtlich fehlender Schlüssel schlägt fehl', () {
    writeAll((l) => {'hello': 'Hi {name}', if (l != 'ja') 'bye': 'Bye'});
    expect(checkArbDirectory(dir), contains('ja: Schlüssel fehlt: bye'));
  });

  test('abweichender Platzhalter schlägt fehl', () {
    writeAll((l) => {'hello': l == 'de' ? 'Hallo {nme}' : 'Hi {name}'});
    expect(checkArbDirectory(dir).single, startsWith('de: Platzhalter weichen ab in hello'));
  });

  test('fehlende Sprachdatei schlägt fehl', () {
    writeAll((l) => {'hello': 'Hi'});
    File('${dir.path}/app_ko.arb').deleteSync();
    expect(checkArbDirectory(dir), contains('Datei fehlt: app_ko.arb'));
  });

  test('abweichende Basissprachen-Kopie schlägt fehl', () {
    writeAll((l) => {'hello': 'Hi $l'});
    File('${dir.path}/app_pt.arb').writeAsStringSync(jsonEncode({'@@locale': 'pt', 'hello': 'Olá'}));
    expect(checkArbDirectory(dir), contains('app_pt.arb weicht von app_pt_BR.arb ab'));
  });

  test('echte ARB-Dateien der App sind vollständig', () {
    expect(checkArbDirectory(Directory('lib/l10n')), isEmpty);
  });
}
