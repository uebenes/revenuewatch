import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/theme.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/features/common/rw_icons.dart';

import '../helpers/themed.dart';

void main() {
  test('Ereignisfarben unterscheiden sich von den Quellfarben', () {
    for (final c in [RwColors.dark, RwColors.light]) {
      for (final t in TxType.values) {
        final e = eventColor(c, t);
        expect(e.fill, isNot(anyOf(c.rc, c.ad)), reason: t.name);
      }
      expect({for (final t in TxType.values) eventColor(c, t).fill}.length, TxType.values.length);
    }
  });

  test('jeder Typ hat ein eigenes Symbol', () {
    expect({for (final t in TxType.values) eventIcon(t)}.length, TxType.values.length);
  });

  for (final b in Brightness.values) {
    testWidgets('Golden Ereignis-Pills ${b.name}', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 140));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        themed(
          brightness: b,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final type in TxType.values) EventPill(type: type, label: type.name)],
          ),
        ),
      );
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_pills_${b.name}.png'));
    });
  }
}
