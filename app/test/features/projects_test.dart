// Projekt-Avatar und Farbpalette (multi-project-revenuecat 4.2).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/core/project_icons.dart';
import 'package:revenuewatch/core/theme.dart';
import 'package:revenuewatch/domain/rc_projects.dart';
import 'package:revenuewatch/features/common/projects.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_icons.dart';

const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('rw_icons'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<FakeAdapter> pump(WidgetTester t, IncludedProject p) async {
    final http = FakeAdapter();
    final store = ProjectIconStore(directory: () async => dir, dio: fakeDio(http));
    await t.pumpWidget(
      ProviderScope(
        overrides: [projectIconStoreProvider.overrideWithValue(store)],
        child: MaterialApp(
          home: Center(child: ProjectAvatar(p, size: 40)),
        ),
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump();
    return http;
  }

  testWidgets('Projekt ohne Icon: Initialen auf fester Farbe, Name für Screenreader', (t) async {
    final handle = t.ensureSemantics();
    await pump(t, const IncludedProject(id: 'a', name: 'habit tracker pro'));
    expect(find.text('HT'), findsOneWidget);
    expect(find.bySemanticsLabel('habit tracker pro'), findsOneWidget);
    expect(projectColor('a'), projectColor('a'));
    handle.dispose();
  });

  testWidgets('Offline: gespeichertes Icon ohne Abruf, sonst Platzhalter', (t) async {
    const url = 'https://i.example/a.png';
    const p = IncludedProject(id: 'a', name: 'Alpha', iconUrl: url);
    var http = await pump(t, p);
    expect(find.byKey(const ValueKey('project-initials')), findsOneWidget);
    expect(http.requests, isEmpty);
    await t.pumpWidget(const SizedBox());
    // Icon wie nach einem erfolgreichen Abruf ablegen.
    await t.runAsync(() async {
      final loader = FakeIconAdapter()..image(url, base64Decode(_png));
      final dio = ProjectIconStore.createIconDio()..httpClientAdapter = loader;
      expect(await ProjectIconStore(directory: () async => dir, dio: dio).ensure('a', [url]), isTrue);
    });
    http = await pump(t, p);
    expect(find.byKey(const ValueKey('project-icon')), findsOneWidget);
    expect(find.byKey(const ValueKey('project-initials')), findsNothing);
    expect(http.requests, isEmpty);
  });

  test('Palette enthält keine Quell- oder Ereignisfarbe und trägt weiße Schrift', () {
    final reserved = <int>{};
    for (final c in [RwColors.dark, RwColors.light]) {
      reserved.addAll(<Color>[
        c.rc,
        c.rcText,
        c.ad,
        c.adText,
        c.up,
        c.upText,
        c.down,
        c.downText,
        c.evGreen.fill,
        c.evGreen.text,
        c.evBlue.fill,
        c.evBlue.text,
        c.evCyan.fill,
        c.evCyan.text,
        c.evPink.fill,
        c.evPink.text,
        c.evRed.fill,
        c.evRed.text,
        c.evGray.fill,
        c.evGray.text,
      ].map((x) => x.toARGB32()));
    }
    for (final c in projectPalette) {
      expect(reserved, isNot(contains(c.toARGB32())));
      expect(1.05 / (c.computeLuminance() + 0.05), greaterThanOrEqualTo(4.5));
    }
  });
}
