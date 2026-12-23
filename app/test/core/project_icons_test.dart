// Projekt-Icons laden und speichern (multi-project-revenuecat 4.1).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/project_icons.dart';

import '../helpers/fake_icons.dart';

void main() {
  late Directory dir;
  late FakeIconAdapter http;
  late ProjectIconStore store;
  const url = 'https://app.example/icon?id=1';

  setUp(() {
    dir = Directory.systemTemp.createTempSync('rw_icons');
    http = FakeIconAdapter();
    store = ProjectIconStore(directory: () async => dir, dio: ProjectIconStore.createIconDio()..httpClientAdapter = http);
  });
  tearDown(() {
    for (final r in http.requests) {
      expect(r.headers.keys.map((k) => k.toLowerCase()), isNot(contains('authorization')));
      expect(r.uri.scheme, 'https');
    }
    dir.deleteSync(recursive: true);
  });

  test('Erstladen speichert, unveränderte Adresse braucht keinen Abruf', () async {
    http.image(url);
    expect(await store.cached('p', url), isNull);
    expect(await store.ensure('p', [url, null]), isTrue);
    expect((await store.cached('p', url))!.readAsBytesSync(), [1, 2, 3]);
    expect(await store.ensure('p', [url]), isFalse);
    expect(http.requests, hasLength(1));
  });

  test('Geänderte Adresse: neu laden, altes Icon entfernen', () async {
    const next = 'https://app.example/icon?id=2';
    http
      ..image(url)
      ..image(next, [9]);
    await store.ensure('p', [url]);
    expect(await store.ensure('p', [next]), isTrue);
    expect((await store.cached('p', next))!.readAsBytesSync(), [9]);
    expect(await store.cached('p', url), isNull);
    expect(dir.listSync(), hasLength(1));
  });

  test('Weiterleitung auf einen anderen https-Host', () async {
    http
      ..redirect(url, 'https://cdn.example/a.png')
      ..image('https://cdn.example/a.png');
    expect(await store.ensure('p', [url]), isTrue);
    expect(http.requests.map((r) => r.uri.host), ['app.example', 'cdn.example']);
  });

  test('Weiterleitung auf http wird abgelehnt', () async {
    http.redirect(url, 'http://cdn.example/a.png');
    expect(await store.ensure('p', [url]), isFalse);
    expect(http.requests, hasLength(1));
    expect(await store.cached('p', url), isNull);
  });

  test('Höchstens fünf Weiterleitungen', () async {
    http.redirect(url, url);
    expect(await store.ensure('p', [url]), isFalse);
    expect(http.requests, hasLength(ProjectIconStore.maxRedirects + 1));
  });

  test('Fehler sind unkritisch, das vorhandene Icon bleibt', () async {
    http.image(url);
    await store.ensure('p', [url]);
    http.offline = true;
    expect(await store.ensure('p', ['https://app.example/neu']), isFalse);
    expect(await store.cached('p', url), isNotNull);
    http.offline = false;
    expect(await store.ensure('q', ['https://app.example/fehlt']), isFalse);
    expect(await store.ensure('q', ['http://app.example/unsicher']), isFalse);
  });

  test('Löschen je Projekt und insgesamt', () async {
    http.image(url);
    for (final p in ['p', 'p2', 'q']) {
      await store.ensure(p, [url]);
    }
    await store.delete('p');
    expect(await store.cached('p', url), isNull);
    expect(await store.cached('p2', url), isNotNull);
    await store.deleteAll();
    expect(dir.listSync(), isEmpty);
  });
}
