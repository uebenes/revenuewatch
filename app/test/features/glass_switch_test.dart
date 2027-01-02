import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:revenuewatch/features/common/glass_switch.dart';

import '../helpers/themed.dart';

/// Aufrufer, der Änderungen übernimmt oder (wie eine abgebrochene
/// App-Sperre) ablehnt.
class _Host extends StatefulWidget {
  const _Host({required this.changes, this.accept = true, this.tile = false});
  final List<bool> changes;
  final bool accept;
  final bool tile;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  bool value = false;

  void _change(bool v) {
    widget.changes.add(v);
    if (widget.accept) setState(() => value = v);
  }

  @override
  Widget build(BuildContext context) => widget.tile
      ? GlassSwitchTile(leading: const Icon(Icons.lock), title: const Text('Sperre'), value: value, onChanged: _change)
      : Align(
          alignment: Alignment.centerRight,
          child: GlassSwitch(value: value, onChanged: _change, semanticLabel: 'Vergleich'),
        );
}

void main() {
  final sw = find.byType(GlassSwitch);
  double thumb(WidgetTester t) => t.getCenter(find.byKey(const ValueKey('switch-thumb'))).dx - t.getCenter(sw).dx;
  final lens = find.byKey(const ValueKey('switch-lens'));

  testWidgets('Tipp: genau eine Änderung, Griff gleitet hinüber, leichte Haptik', (t) async {
    final haptics = <Object?>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final changes = <bool>[];
    await t.pumpWidget(themed(_Host(changes: changes)));
    expect(thumb(t), lessThan(0));
    expect(lens, findsNothing);
    await t.tap(sw);
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    expect(lens, findsOneWidget, reason: 'Glas auch bei kurzem Tipp');
    await t.pumpAndSettle();
    expect(changes, [true]);
    expect(haptics, ['HapticFeedbackType.lightImpact']);
    expect(thumb(t), greaterThan(0));
    expect(lens, findsNothing);
  });

  testWidgets('langes Halten: Glas bleibt, Änderung erst beim Loslassen', (t) async {
    final changes = <bool>[];
    await t.pumpWidget(themed(_Host(changes: changes)));
    final g = await t.startGesture(t.getCenter(sw));
    await t.pump(kLongPressTimeout);
    await t.pump(const Duration(seconds: 1));
    expect(lens, findsOneWidget);
    expect(changes, isEmpty);
    await g.up();
    await t.pump();
    expect(lens, findsOneWidget);
    await t.pumpAndSettle();
    expect(changes, [true]);
  });

  testWidgets('Ziehen: Griff folgt dem Finger, eine Änderung beim Loslassen', (t) async {
    final changes = <bool>[];
    await t.pumpWidget(themed(_Host(changes: changes)));
    final start = thumb(t);
    final g = await t.startGesture(t.getCenter(sw));
    await g.moveBy(const Offset(19, 0));
    await t.pump();
    expect(thumb(t), greaterThan(start));
    await g.moveBy(const Offset(20, 0));
    await t.pump(const Duration(milliseconds: 200));
    expect(lens, findsOneWidget);
    expect(changes, isEmpty);
    await g.up();
    await t.pumpAndSettle();
    expect(changes, [true]);
    expect(thumb(t), closeTo(-start, 0.1));
  });

  for (final drag in [false, true]) {
    testWidgets('abgelehnte Änderung (${drag ? 'Ziehen' : 'Tipp'}): Griff steht wieder auf Aus', (t) async {
      final changes = <bool>[];
      await t.pumpWidget(themed(_Host(changes: changes, accept: false)));
      final start = thumb(t);
      drag ? await t.drag(sw, const Offset(40, 0)) : await t.tap(sw);
      await t.pumpAndSettle();
      expect(changes, [true]);
      expect(thumb(t), closeTo(start, 0.1));
    });
  }

  testWidgets('Hin- und Zurückziehen löst nichts aus', (t) async {
    final changes = <bool>[];
    await t.pumpWidget(themed(_Host(changes: changes)));
    final start = thumb(t);
    final g = await t.startGesture(t.getCenter(sw));
    await g.moveBy(const Offset(40, 0));
    await t.pump();
    expect(thumb(t), greaterThan(0));
    await g.moveBy(const Offset(-40, 0));
    await t.pump();
    await g.up();
    await t.pumpAndSettle();
    expect(changes, isEmpty);
    expect(thumb(t), closeTo(start, 0.1));
  });

  testWidgets('senkrechtes Wischen ab dem Schalter scrollt die Liste ohne Umschalten', (t) async {
    final changes = <bool>[];
    await t.pumpWidget(
      themed(
        Column(
          children: [
            const SizedBox(height: 300),
            _Host(changes: changes),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    final before = t.getCenter(sw).dy;
    final g = await t.startGesture(t.getCenter(sw));
    await t.pump(const Duration(milliseconds: 200));
    await t.pump(const Duration(milliseconds: 200));
    expect(lens, findsOneWidget);
    await g.moveBy(const Offset(0, -30));
    await t.pump();
    // Die Linse entfällt sofort, nicht erst nach dem Ausblenden.
    expect(lens, findsNothing);
    await g.moveBy(const Offset(0, -100));
    await g.up();
    await t.pumpAndSettle();
    expect(t.getCenter(sw).dy, lessThan(before - 80));
    expect(changes, isEmpty);
    expect(thumb(t), lessThan(0));
  });

  testWidgets('„Bewegung reduzieren“: Material-Schalter ohne Glas, bedienbar und beschriftet', (t) async {
    final h = t.ensureSemantics();
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final changes = <bool>[];
    await t.pumpWidget(themed(_Host(changes: changes)));
    expect(find.byType(Switch), findsOneWidget);
    await t.tap(find.byType(Switch));
    await t.pump(const Duration(milliseconds: 50));
    expect(find.byType(LiquidGlassLens), findsNothing);
    await t.pumpAndSettle();
    expect(changes, [true]);
    expect(t.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(
      t.getSemantics(find.bySemanticsLabel('Vergleich')),
      isSemantics(label: 'Vergleich', hasToggledState: true, isToggled: true, hasTapAction: true),
    );
    h.dispose();
  });

  testWidgets('Trefferfläche: Tipp am oberen und unteren Rand der 44 px schaltet um', (t) async {
    final changes = <bool>[];
    await t.pumpWidget(themed(_Host(changes: changes)));
    final r = t.getRect(sw);
    expect(r.height, greaterThanOrEqualTo(44));
    expect(r.width, greaterThanOrEqualTo(44));
    await t.tapAt(Offset(r.center.dx, r.center.dy - 21));
    await t.pumpAndSettle();
    await t.tapAt(Offset(r.center.dx, r.center.dy + 21));
    await t.pumpAndSettle();
    expect(changes, [true, false]);
  });

  testWidgets('Semantik: Schalter mit Beschriftung und Zustand, per Aktion bedienbar', (t) async {
    final h = t.ensureSemantics();
    final changes = <bool>[];
    await t.pumpWidget(themed(_Host(changes: changes)));
    final node = find.semantics.byLabel('Vergleich');
    Matcher state(bool on) => isSemantics(
      label: 'Vergleich',
      hasToggledState: true,
      isToggled: on,
      hasEnabledState: true,
      isEnabled: true,
      hasTapAction: true,
    );
    expect(node, findsOne);
    expect(t.getSemantics(sw), state(false));
    t.semantics.performAction(node, SemanticsAction.tap);
    await t.pumpAndSettle();
    expect(changes, [true]);
    expect(t.getSemantics(sw), state(true));
    await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
    h.dispose();
  });

  testWidgets('Zeile: Tipp auf die Beschriftung schaltet um, Ansage genau einmal', (t) async {
    final h = t.ensureSemantics();
    final changes = <bool>[];
    await t.pumpWidget(themed(_Host(changes: changes, tile: true)));
    await t.tap(find.text('Sperre'));
    await t.pumpAndSettle();
    expect(changes, [true]);
    expect(thumb(t), greaterThan(0));
    await t.tap(sw);
    await t.pumpAndSettle();
    expect(changes, [true, false]);
    final node = find.semantics.byLabel('Sperre');
    expect(node, findsOne);
    expect(
      t.getSemantics(find.byType(GlassSwitchTile)),
      isSemantics(label: 'Sperre', hasToggledState: true, isToggled: false, hasTapAction: true),
    );
    t.semantics.performAction(node, SemanticsAction.tap);
    await t.pumpAndSettle();
    expect(changes, [true, false, true]);
    h.dispose();
  });
}
