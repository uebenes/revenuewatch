import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/domain/rc_projects.dart';

void main() {
  IncludedProject p(String id, SourceStatus status, {String? name}) =>
      IncludedProject(id: id, name: name ?? id, status: status);

  test('Status der Quelle: verbunden vor Key ungültig vor historisch', () {
    const c = SourceStatus.connected;
    const r = SourceStatus.reauthRequired;
    const h = SourceStatus.historical;
    for (final (states, expected) in [
      (<SourceStatus>[], SourceStatus.none),
      ([h], h),
      ([h, r], r),
      ([r, h, c], c),
      ([r, r], r),
    ]) {
      final projects = [for (final (i, s) in states.indexed) p('$i', s)];
      expect(deriveRcStatus(projects), expected);
      expect(AppSettings(rcProjects: projects).rcStatus, expected);
    }
  });

  test('Erstes einbezogenes Projekt: Name ohne Groß-/Kleinschreibung, dann ID', () {
    const c = SourceStatus.connected;
    final sorted = sortedProjects([p('3', c, name: 'beta'), p('2', c, name: 'Alpha'), p('1', c, name: 'alpha')]);
    expect(sorted.map((x) => x.id), ['1', '2', '3']);
  });
}
