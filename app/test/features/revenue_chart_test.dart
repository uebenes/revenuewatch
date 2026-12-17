import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/theme.dart';
import 'package:revenuewatch/features/charts/revenue_chart.dart';

final _labels = ChartLabels(
  metric: 'Revenue',
  formatValue: (v) => '€${v.toStringAsFixed(2)}',
  formatAxis: (v) => v.toStringAsFixed(0),
  formatDate: (d) => '${d.month}/${d.day}',
  provisional: 'provisional',
  incomplete: 'incomplete',
  unknown: 'unknown',
  summary: 'Revenue, 8/1 to 8/7. Minimum €10.00, maximum €40.00, latest €40.00.',
  primaryName: 'Subs',
  secondaryName: 'Ads',
);

/// Punkte 0..6, Index 3 und 4 fehlen (Lücke), 6 vorläufig.
final _points = [
  for (var i = 0; i < 7; i++)
    ChartPoint(DateTime.utc(2026, 8, 1 + i), i == 3 || i == 4 ? null : 10.0 + i * 5, provisional: i == 6),
];

Widget _host(Widget chart, {bool inList = false}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: buildTheme(Brightness.dark),
  builder: (context, child) => GlassBackground(child: child!),
  home: Scaffold(
    body: inList
        ? ListView(
            children: [
              const SizedBox(height: 50),
              Padding(padding: const EdgeInsets.all(16), child: chart),
              const SizedBox(height: 1200),
            ],
          )
        : Center(
            child: SizedBox(
              width: 360,
              child: Padding(padding: const EdgeInsets.all(16), child: chart),
            ),
          ),
  ),
);

RevenueChartState _state(WidgetTester t) => t.state<RevenueChartState>(find.byType(RevenueChart));

Offset _pointOffset(WidgetTester t, int index, int count) {
  final box = t.getRect(find.byKey(const ValueKey('revenue-chart')));
  final geo = ChartGeometry(count, box.size);
  return Offset(box.left + geo.x(index), box.center.dy);
}

void main() {
  testWidgets('Long-Press zeigt Markierung mit Datum/Wert, Loslassen entfernt sie', (t) async {
    await t.pumpWidget(_host(RevenueChart(points: _points, labels: _labels)));
    final g = await t.startGesture(_pointOffset(t, 1, 7));
    await t.pump(const Duration(milliseconds: 500));
    expect(_state(t).selectedIndex, 1);
    expect(find.text('8/2 · €15.00'), findsOneWidget);
    await g.up();
    await t.pump();
    expect(_state(t).selectedIndex, isNull);
    expect(find.byKey(const ValueKey('chart-readout')), findsNothing);
  });

  testWidgets('Drag über Lücke springt zum nächsten echten Punkt', (t) async {
    await t.pumpWidget(_host(RevenueChart(points: _points, labels: _labels)));
    final g = await t.startGesture(_pointOffset(t, 2, 7));
    await t.pump(const Duration(milliseconds: 500));
    expect(_state(t).selectedIndex, 2);
    // Über Index 3 (Lücke, näher an 2) → bleibt 2
    await g.moveTo(_pointOffset(t, 3, 7) + const Offset(-1, 0));
    await t.pump();
    expect(_state(t).selectedIndex, 2);
    // Über Index 4 (Lücke, näher an 5) → 5
    await g.moveTo(_pointOffset(t, 4, 7) + const Offset(1, 0));
    await t.pump();
    expect(_state(t).selectedIndex, 5);
    // Vorläufiger Punkt wird benannt.
    await g.moveTo(_pointOffset(t, 6, 7));
    await t.pump();
    expect(find.textContaining('provisional'), findsOneWidget);
    await g.up();
  });

  testWidgets('Kurzes Tippen löst nichts aus', (t) async {
    await t.pumpWidget(_host(RevenueChart(points: _points, labels: _labels)));
    await t.tapAt(_pointOffset(t, 1, 7));
    await t.pump(const Duration(milliseconds: 600));
    expect(_state(t).selectedIndex, isNull);
  });

  testWidgets('Vertikales Scrollen in ListView gewinnt vor der Aktivierung', (t) async {
    await t.pumpWidget(_host(RevenueChart(points: _points, labels: _labels), inList: true));
    final start = _pointOffset(t, 1, 7);
    final g = await t.startGesture(start);
    await t.pump(const Duration(milliseconds: 50));
    await g.moveBy(const Offset(0, -40));
    await t.pump(const Duration(milliseconds: 50));
    await g.moveBy(const Offset(0, -60));
    await t.pump(const Duration(milliseconds: 500));
    expect(_state(t).selectedIndex, isNull);
    await g.up();
    await t.pumpAndSettle();
    final scrolled = t.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
    expect(scrolled, greaterThan(0));
  });

  testWidgets('Semantik: Zusammenfassung und Punktnavigation', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_host(RevenueChart(points: _points, labels: _labels)));
    final labels = <String>[];
    void walk(SemanticsNode n) {
      if (n.label.isNotEmpty) labels.add(n.label);
      n.visitChildren((c) {
        walk(c);
        return true;
      });
    }

    walk(t.getSemantics(find.byType(RevenueChart)));
    expect(labels.any((l) => l.contains('Minimum €10.00, maximum €40.00')), isTrue);
    expect(labels, contains('8/1: €10.00'));
    expect(labels, contains('8/7: €40.00, provisional'));
    // Lückenpunkte haben keinen Knoten.
    expect(labels.where((l) => l.startsWith('8/4')), isEmpty);
    expect(labels.where((l) => RegExp(r'^8/\d+:').hasMatch(l)), hasLength(5));
    handle.dispose();
  });

  testWidgets('Gestapelt: Summe nur bei beiden Anteilen', (t) async {
    final stacked = [
      ChartPoint(DateTime.utc(2026, 8, 1), 10, secondary: 5),
      ChartPoint(DateTime.utc(2026, 8, 2), 12, secondary: null),
      ChartPoint(DateTime.utc(2026, 8, 3), 14, secondary: 6, provisional: true),
    ];
    await t.pumpWidget(_host(RevenueChart(points: stacked, labels: _labels, stacked: true)));
    final g = await t.startGesture(_pointOffset(t, 1, 3));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('8/2 · unknown · Subs €12.00 · Ads unknown · incomplete'), findsOneWidget);
    await g.up();
    expect(chartStats(stacked, stacked: true).last, 20);
  });

  group('Golden', () {
    testWidgets('Linie mit Lücke und vorläufigem Punkt', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 320));
      await t.pumpWidget(_host(RevenueChart(points: _points, labels: _labels)));
      await expectLater(find.byType(RevenueChart), matchesGoldenFile('goldens/chart_line_gap.png'));
    });

    testWidgets('Gestapelte Flächen mit unvollständigem Punkt', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 320));
      final stacked = [
        for (var i = 0; i < 8; i++)
          ChartPoint(
            DateTime.utc(2026, 1 + i, 1),
            100.0 + i * 12,
            secondary: i == 5 ? null : 30.0 + i * 3,
            provisional: i == 7,
          ),
      ];
      await t.pumpWidget(_host(RevenueChart(points: stacked, labels: _labels, stacked: true)));
      await expectLater(find.byType(RevenueChart), matchesGoldenFile('goldens/chart_stacked.png'));
    });
  });
}
