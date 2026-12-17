/// Gemeinsame Ablese-Geste der Diagramme (design.md Entscheidung 8):
/// Long-Press (450 ms) markiert den nächsten Punkt, Ziehen wechselt den Punkt
/// mit Haptik; vertikales Scrollen gewinnt vor der Aktivierung.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ChartScrubber extends StatelessWidget {
  const ChartScrubber({
    super.key,
    required this.nearest,
    required this.selected,
    required this.onSelected,
    required this.builder,
    this.duration = const Duration(milliseconds: 450),
  });

  /// Nächster ablesbarer Index zur x-Position bei gegebener Breite.
  final int? Function(double dx, double width) nearest;
  final int? selected;
  final ValueChanged<int?> onSelected;
  final Widget Function(BuildContext context, double width) builder;
  final Duration duration;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => RawGestureDetector(
      gestures: {
        LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
          () => LongPressGestureRecognizer(duration: duration, debugOwner: this),
          (r) => r
            ..onLongPressStart = (d) {
              final i = nearest(d.localPosition.dx, c.maxWidth);
              if (i == null) return;
              HapticFeedback.lightImpact();
              onSelected(i);
            }
            ..onLongPressMoveUpdate = (d) {
              final i = nearest(d.localPosition.dx, c.maxWidth);
              if (i != null && i != selected) {
                HapticFeedback.selectionClick();
                onSelected(i);
              }
            }
            ..onLongPressEnd = ((_) => onSelected(null))
            ..onLongPressCancel = () => onSelected(null),
        ),
      },
      child: builder(context, c.maxWidth),
    ),
  );
}

/// Ablesezeile oberhalb des Diagramms (kein Tooltip-Kasten); feste Höhe,
/// damit nichts springt.
class ChartReadout extends StatelessWidget {
  const ChartReadout(this.text, {super.key});
  final String? text;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: Align(
      alignment: Alignment.bottomLeft,
      child: text == null
          ? const SizedBox.shrink()
          : ExcludeSemantics(
              child: Text(
                text!,
                key: const ValueKey('chart-readout'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
    ),
  );
}
