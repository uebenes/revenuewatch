import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/features/common/cards.dart';
import 'package:revenuewatch/features/common/chips.dart';
import 'package:revenuewatch/features/common/delta_text.dart';
import 'package:revenuewatch/features/common/glass.dart';
import 'package:revenuewatch/features/common/glass_switch.dart';
import 'package:revenuewatch/features/common/header.dart';
import 'package:revenuewatch/features/common/info_sheet.dart';
import 'package:revenuewatch/core/theme.dart';

import '../helpers/themed.dart';

Widget _sample() => Builder(
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LargeTitleHeader(
        title: 'Übersicht',
        actions: [RoundGlassButton(icon: Icons.ios_share, tooltip: 'Teilen', onPressed: () {})],
        meta: const Text('Aktualisiert 14:02'),
      ),
      SegmentTabs<int>(
        values: const [0, 1],
        labels: const ['Übersicht', 'Transaktionen'],
        selected: 0,
        onChanged: (_) {},
      ),
      Row(
        children: [
          GlassSwitch(value: false, onChanged: (_) {}),
          GlassSwitch(value: true, onChanged: (_) {}),
        ],
      ),
      const SectionLabel('Zeiträume'),
      const PeriodCard(
        title: 'Letzter Monat',
        value: '1.000,00 €',
        compareText: 'ggü. vorletztem Monat',
        delta: DeltaText(current: 1000, previous: 800),
        split: CardSplit(rc: 800, ad: 200, rcText: '800,00 €', adText: '200,00 €'),
      ),
      const PeriodCard(
        title: 'Dieses Jahr',
        value: '9.876,00 €',
        compareText: 'ggü. gleichem Zeitraum Vorjahr',
        note: 'Vergleich nicht verfügbar',
      ),
      const KpiCard(
        icon: Icons.payments,
        title: 'Umsatz',
        window: 'Letzte 28 Tage',
        value: '1.200,00 €',
        delta: DeltaText(current: 1200, previous: 1000),
        sparkline: Placeholder(),
      ),
      FilterChipRow(
        children: [
          const RwChip(label: '30 Tage', selected: true, dropdown: true),
          RwChip(label: 'Status', dropdown: true, onTap: () {}),
          RwChip(label: '7T', accent: ChipAccent.rc, selected: true, onTap: () {}),
          RwChip(label: 'eCPM', accent: ChipAccent.ad, selected: true, onTap: () {}),
        ],
      ),
      const SizedBox(height: 8),
      InlineSegments<String>(
        values: const ['d', 'w', 'm'],
        labels: const ['Tag', 'Woche', 'Monat'],
        selected: 'd',
        onChanged: (_) {},
        enabled: (v) => v != 'm',
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        children: [
          for (final t in TxType.values)
            Builder(
              builder: (context) {
                final e = context.rw;
                return Text(t.name, style: TextStyle(color: e.text));
              },
            ),
        ],
      ),
    ],
  ),
);

void main() {
  group('DeltaText', () {
    testWidgets('Anstieg: Pfeil + Text in Anstiegsfarbe, Semantik nennt Richtung', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(themed(const DeltaText(current: 120, previous: 100)));
      final text = t.widget<Text>(find.byKey(const ValueKey('delta')));
      expect(text.data, '▲ 20,00 € (20 %)');
      expect(text.style!.color, t.element(find.byType(DeltaText)).rw.upText);
      expect(find.bySemanticsLabel(RegExp('^Anstieg um 20,00')), findsOneWidget);
      h.dispose();
    });

    testWidgets('unter 0,5 %: unverändert in neutraler Farbe', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(themed(const DeltaText(current: 100.3, previous: 100)));
      final text = t.widget<Text>(find.byKey(const ValueKey('delta')));
      expect(text.data, startsWith('•'));
      expect(text.style!.color, t.element(find.byType(DeltaText)).rw.text3);
      expect(find.bySemanticsLabel(RegExp('^Unverändert')), findsOneWidget);
      h.dispose();
    });

    testWidgets('Nenner 0 → „–“', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(themed(const DeltaText(current: 50, previous: 0)));
      expect(t.widget<Text>(find.byKey(const ValueKey('delta'))).data, '–');
      expect(find.bySemanticsLabel('Kein Vergleichswert'), findsOneWidget);
      h.dispose();
    });

    testWidgets('nur Prozent', (t) async {
      await t.pumpWidget(themed(const DeltaText(current: 60, previous: 50, unit: DeltaUnit.percentOnly)));
      expect(t.widget<Text>(find.byKey(const ValueKey('delta'))).data, '▲ 20 %');
    });
  });

  testWidgets('GlassCard: deckend bei reduzierter Bewegung', (t) async {
    await t.pumpWidget(themed(const GlassCard(child: Text('x'))));
    final glass = t.widget<Material>(find.byKey(const ValueKey('glass-card'))).color!;
    expect(glass.a, lessThan(1));
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpWidget(themed(const GlassCard(child: Text('x'))));
    await t.pump();
    final opaque = t.widget<Material>(find.byKey(const ValueKey('glass-card'))).color!;
    expect(opaque.a, 1);
  });

  group('GlassLens', () {
    const lens = GlassLens(radius: 20, tint: Color(0x80FFFFFF), child: SizedBox(width: 40, height: 40));
    LiquidGlassStyle style(WidgetTester t) => t.widget<LiquidGlassLens>(find.byType(LiquidGlassLens)).style;

    testWidgets('„Bewegung reduzieren“: deckend, ohne Weichzeichnung und ohne Linse', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await t.pumpWidget(themed(lens, scroll: false));
      expect(find.byType(LiquidGlassLens), findsNothing);
      expect(find.byType(LiquidGlassLite), findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);
      final box = t.widget<DecoratedBox>(
        find.descendant(of: find.byType(GlassLens), matching: find.byType(DecoratedBox)),
      );
      expect((box.decoration as BoxDecoration).color!.a, 1);
    });

    testWidgets('in einer Liste: Lite Glass', (t) async {
      await t.pumpWidget(themed(lens));
      expect(find.ancestor(of: find.byType(GlassLens), matching: find.byType(ListView)), findsOneWidget);
      expect(style(t).liteGlass, isTrue);
      expect(find.byType(LiquidGlassLite), findsOneWidget);
    });

    testWidgets('außerhalb einer Liste: Linse mit Brechung, außer Lite Glass ist erzwungen', (t) async {
      await t.pumpWidget(themed(lens, scroll: false));
      expect(style(t).liteGlass, isFalse);
      expect(style(t).refractionIndex, greaterThan(1));
      await t.pumpWidget(
        themed(const GlassLens(radius: 20, tint: Color(0x80FFFFFF), lite: true, child: SizedBox()), scroll: false),
      );
      expect(style(t).liteGlass, isTrue);
    });
  });

  testWidgets('DEMO-Badge steht im Demo-Modus ganz rechts', (t) async {
    await t.pumpWidget(
      themed(
        demo: true,
        LargeTitleHeader(
          title: 'RevenueCat',
          actions: [RoundGlassButton(icon: Icons.tune, tooltip: 'tune', onPressed: () {})],
        ),
      ),
    );
    final badge = t.getTopLeft(find.byKey(const ValueKey('demo-badge'))).dx;
    final action = t.getTopLeft(find.byType(RoundGlassButton)).dx;
    expect(badge, greaterThan(action));
  });

  testWidgets('SplitBar: Verhältnis 80 zu 20 mit Semantik', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(themed(const SizedBox(width: 300, child: SplitBar(rc: 800, ad: 200))));
    final parts = t.widgetList<Expanded>(
      find.descendant(of: find.byKey(const ValueKey('split-bar')), matching: find.byType(Expanded)),
    );
    expect(parts.map((e) => e.flex), [800, 200]);
    expect(find.bySemanticsLabel('RevenueCat 80 %, AdMob 20 %'), findsOneWidget);
    h.dispose();
  });

  testWidgets('Info-Sheet öffnet mit Titel und Text', (t) async {
    await t.pumpWidget(
      themed(
        Builder(
          builder: (c) => TextButton(
            onPressed: () => showInfoSheet(c, title: 'Hinweis', paragraphs: const ['Gemischte Basis']),
            child: const Text('i'),
          ),
        ),
      ),
    );
    await t.tap(find.text('i'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('info-sheet')), findsOneWidget);
    expect(find.text('Gemischte Basis'), findsOneWidget);
  });

  testWidgets('PeriodCard: große Schrift stapelt statt abzuschneiden', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.binding.setSurfaceSize(const Size(360, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      themed(
        const PeriodCard(
          title: 'Letzte 7 Tage',
          value: '12.345,67 €',
          compareText: 'ggü. 7 Tagen davor',
          delta: DeltaText(current: 12345.67, previous: 10000),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final value = t.getBottomLeft(find.byKey(const ValueKey('period-value')));
    final delta = t.getTopLeft(find.byKey(const ValueKey('delta')));
    expect(delta.dy, greaterThanOrEqualTo(value.dy - 1));
  });

  for (final b in Brightness.values) {
    testWidgets('Golden Bausteine ${b.name}', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 980));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(themed(_sample(), brightness: b, demo: true));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/blocks_${b.name}.png'));
    });
  }
}
