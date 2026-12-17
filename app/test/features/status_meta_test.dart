// Zustände im neuen Layout (redesign-v2 Task 3.6, design.md Entscheidung 11).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/connectivity.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/features/common/status_meta.dart';

import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';
import '../helpers/themed.dart';

final _now = DateTime(2026, 12, 9, 14, 30);

void main() {
  Future<void> pumpMeta(WidgetTester t, List<SourceMeta> sources, {bool online = true, Brightness? b}) async {
    await t.pumpWidget(
      themed(
        MetaStatusLine(sources: sources),
        brightness: b ?? Brightness.dark,
        overrides: [
          clockProvider.overrideWithValue(FakeClock(_now)),
          connectivitySourceProvider.overrideWithValue(FakeConnectivity(online: online)),
        ],
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('frisch: grüner Punkt und „Aktualisiert HH:MM“', (t) async {
    await pumpMeta(t, [SourceMeta(state: MetaState.fresh, asOf: DateTime(2026, 12, 9, 14, 2))]);
    expect(find.byKey(const ValueKey('meta-fresh')), findsOneWidget);
    expect(find.text('Aktualisiert 14:02'), findsOneWidget);
  });

  testWidgets('frisch, aber von einem früheren Tag: Datum und Uhrzeit', (t) async {
    await pumpMeta(t, [SourceMeta(state: MetaState.fresh, asOf: DateTime(2026, 12, 7, 9, 5))]);
    expect(find.textContaining('Aktualisiert 7. Dez. 2026'), findsOneWidget);
  });

  testWidgets('veraltet: Warnsymbol und „Veraltet · Stand …“', (t) async {
    await pumpMeta(t, [SourceMeta(state: MetaState.stale, asOf: DateTime(2026, 12, 9, 9, 12))]);
    expect(find.byKey(const ValueKey('meta-stale')), findsOneWidget);
    expect(find.text('Veraltet · Stand 09:12'), findsOneWidget);
  });

  testWidgets('Fehler: Fehlerklasse und Wiederholen', (t) async {
    var retried = 0;
    await pumpMeta(t, [SourceMeta(state: MetaState.error, errorKind: ErrorKind.rateLimit, onRetry: () => retried++)]);
    expect(find.byKey(const ValueKey('meta-error')), findsOneWidget);
    expect(find.text('Erneut versuchen'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('meta-retry')));
    expect(retried, 1);
    // Wiederholen ist mindestens 44 dp hoch.
    expect(t.getSize(find.byKey(const ValueKey('meta-retry'))).height, greaterThanOrEqualTo(44));
  });

  testWidgets('offline: „Offline · Stand …“ statt Fehler, ohne Wiederholen', (t) async {
    await pumpMeta(t, [
      SourceMeta(state: MetaState.error, asOf: DateTime(2026, 12, 9, 8, 0), onRetry: () {}),
    ], online: false);
    expect(find.byKey(const ValueKey('meta-offline')), findsOneWidget);
    expect(find.text('Offline · Stand 08:00'), findsOneWidget);
    expect(find.byKey(const ValueKey('meta-retry')), findsNothing);
  });

  testWidgets('offline ohne bisherigen Abruf', (t) async {
    await pumpMeta(t, [const SourceMeta(state: MetaState.fresh)], online: false);
    expect(find.byKey(const ValueKey('meta-offline')), findsOneWidget);
  });

  testWidgets('lädt: Fortschritt und „Wird aktualisiert …“', (t) async {
    await t.pumpWidget(
      themed(
        const MetaStatusLine(sources: [SourceMeta(state: MetaState.loading)]),
        overrides: [
          clockProvider.overrideWithValue(FakeClock(_now)),
          connectivitySourceProvider.overrideWithValue(FakeConnectivity()),
        ],
      ),
    );
    await t.pump();
    expect(find.byKey(const ValueKey('meta-loading')), findsOneWidget);
    expect(find.text('Wird aktualisiert …'), findsOneWidget);
  });

  testWidgets('Übersicht: Status je Quelle mit Quellnamen', (t) async {
    await pumpMeta(t, [
      SourceMeta(source: DataSource.revenueCat, state: MetaState.fresh, asOf: DateTime(2026, 12, 9, 14, 2)),
      SourceMeta(source: DataSource.adMob, state: MetaState.error, errorKind: ErrorKind.network, onRetry: () {}),
    ]);
    expect(find.byKey(const ValueKey('meta-fresh-revenueCat')), findsOneWidget);
    expect(find.byKey(const ValueKey('meta-error-adMob')), findsOneWidget);
    expect(find.byKey(const ValueKey('meta-retry-adMob')), findsOneWidget);
    expect(find.text('RevenueCat'), findsOneWidget);
    expect(find.text('AdMob'), findsOneWidget);
  });

  testWidgets('Backfill-Karte: Prozent und unbestimmter erster Abruf', (t) async {
    await t.pumpWidget(themed(const BackfillCard(percent: 42)));
    expect(find.text('Historie wird geladen … 42 %'), findsOneWidget);
    expect(t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, closeTo(0.42, 1e-9));
    await t.pumpWidget(themed(const BackfillCard()));
    await t.pump();
    expect(t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, isNull);
    expect(find.byKey(const ValueKey('backfill-card')), findsOneWidget);
  });

  for (final source in [DataSource.revenueCat, DataSource.adMob, null]) {
    testWidgets('nicht verbunden (${source?.name ?? 'alle'}): Karte mit Verbinden', (t) async {
      var taps = 0;
      await t.pumpWidget(themed(NotConnectedCard(source: source, onConnect: () => taps++)));
      expect(find.byKey(ValueKey('not-connected-${source?.name ?? 'all'}')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('not-connected-connect')));
      expect(taps, 1);
    });
  }

  testWidgets('nicht verbunden kompakt (Übersicht): eine Zeile mit Verbinden', (t) async {
    var taps = 0;
    await t.pumpWidget(themed(NotConnectedCard(source: DataSource.adMob, compact: true, onConnect: () => taps++)));
    expect(find.text('AdMob nicht verbunden'), findsOneWidget);
    await t.tap(find.text('Verbinden'));
    expect(taps, 1);
  });

  for (final b in Brightness.values) {
    testWidgets('Golden Zustände ${b.name}', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        themed(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MetaStatusLine(
                sources: [
                  SourceMeta(source: DataSource.revenueCat, state: MetaState.fresh, asOf: DateTime(2026, 12, 9, 14, 2)),
                  SourceMeta(source: DataSource.adMob, state: MetaState.stale, asOf: DateTime(2026, 12, 9, 9, 12)),
                ],
              ),
              const SizedBox(height: 8),
              MetaStatusLine(
                sources: [SourceMeta(state: MetaState.error, errorKind: ErrorKind.server, onRetry: () {})],
              ),
              const SizedBox(height: 12),
              const BackfillCard(percent: 60),
              const SizedBox(height: 12),
              NotConnectedCard(source: DataSource.adMob, compact: true, onConnect: () {}),
              const SizedBox(height: 12),
              NotConnectedCard(source: DataSource.revenueCat, onConnect: () {}),
            ],
          ),
          brightness: b,
          overrides: [
            clockProvider.overrideWithValue(FakeClock(_now)),
            connectivitySourceProvider.overrideWithValue(FakeConnectivity()),
          ],
        ),
      );
      await t.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/states_${b.name}.png'));
    });
  }
}
