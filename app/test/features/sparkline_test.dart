// Sparkline ohne Gesten, Lücken als Unterbrechung (redesign-v2 Task 7.2).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/theme.dart';
import 'package:revenuewatch/features/charts/sparkline.dart';
import 'package:revenuewatch/features/common/cards.dart';
import 'package:revenuewatch/features/common/rw_icons.dart';

import '../helpers/themed.dart';

void main() {
  final values = <double?>[3, 4, 3.5, 5, 6, null, null, 5.5, 7, 6.5, 8, 9, 8.5, null, 10];

  for (final b in Brightness.values) {
    testWidgets('Golden Kennzahlkarte mit Sparkline (${b.name})', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 420));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        themed(
          brightness: b,
          Builder(
            builder: (context) => Column(
              children: [
                KpiCard(
                  icon: RwIcons.mrr,
                  title: 'MRR',
                  window: 'aktuell',
                  value: '1.470,13 €',
                  sparkline: Sparkline(values: values, color: context.rw.rc),
                  onTap: () {},
                ),
                KpiCard(
                  icon: RwIcons.churn,
                  title: 'Churn-Rate',
                  window: 'Letzter Monat',
                  value: '4,2 %',
                  sparkline: Sparkline(values: const [5, 4.8, null, 4.5, 4.2], color: context.rw.rc),
                ),
                SizedBox(
                  height: 46,
                  width: 132,
                  child: Sparkline(values: const [null, 2, null], color: context.rw.rc),
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sparkline_${b.name}.png'));
    });
  }

  testWidgets('Long-Press auf die Sparkline erzeugt keine Markierung und keine Semantik', (t) async {
    await t.pumpWidget(
      themed(
        SizedBox(
          height: 46,
          width: 132,
          child: Sparkline(values: values, color: Colors.purple),
        ),
      ),
    );
    final handle = t.ensureSemantics();
    final g = await t.startGesture(t.getCenter(find.byType(Sparkline)));
    await t.pump(const Duration(milliseconds: 600));
    await g.up();
    await t.pump();
    expect(find.byKey(const ValueKey('chart-readout')), findsNothing);
    expect(find.bySemanticsLabel(RegExp('.')).evaluate().where((e) => e.widget is Sparkline), isEmpty);
    handle.dispose();
  });

  test('Painter: Lücken trennen Abschnitte (kein Repaint ohne Änderung)', () {
    final p = SparklinePainter(values, Colors.red);
    expect(p.shouldRepaint(SparklinePainter(values, Colors.red)), isFalse);
    expect(p.shouldRepaint(SparklinePainter(const [1, 2], Colors.red)), isTrue);
  });
}
