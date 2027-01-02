/// An/Aus-Schalter mit Glas-Griff. Gesten, Zustand und Semantik liegen hier;
/// aus dem Glas-Paket kommt nur die Linse des berührten Griffs.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

import '../../core/theme.dart';
import 'glass.dart';

/// Schalter: [value] bestimmt die Ruheposition. [onChanged] wird je Geste
/// höchstens einmal und erst beim Loslassen aufgerufen; übernimmt der Aufrufer
/// den neuen Wert nicht, gleitet der Griff zurück.
class GlassSwitch extends StatefulWidget {
  const GlassSwitch({super.key, required this.value, required this.onChanged, this.semanticLabel});

  final bool value;
  final ValueChanged<bool> onChanged;

  /// Beschriftung für Screenreader, wenn kein umgebendes Element sie liefert.
  final String? semanticLabel;

  /// Trefferfläche.
  static const size = Size(60, 44);

  @override
  State<GlassSwitch> createState() => _GlassSwitchState();
}

class _GlassSwitchState extends State<GlassSwitch> with TickerProviderStateMixin {
  static const _track = Size(54, 28);
  static const _rest = Size(34, 24);
  static const _held = Size(46, 36);
  static const _inset = 2.0;
  static final _travel = _track.width - _rest.width - 2 * _inset;
  static final _spring = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 320),
    bounce: 0.15,
  );

  /// Griffposition: 0 = Aus, 1 = An; die Feder darf leicht überschwingen.
  late final _position = AnimationController.unbounded(vsync: this, value: widget.value ? 1 : 0);

  /// Griff angehoben: 0 = deckend in Ruhe, 1 = Linse.
  late final _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    reverseDuration: const Duration(milliseconds: 240),
  );

  /// Griffposition des Fingers, unbegrenzt: Wer über das Ende hinaus zieht,
  /// muss denselben Weg zurück.
  double _dragged = 0;

  bool _down = false;

  /// Linse erlaubt. Scrollt die Liste los, entfällt sie sofort: Im Overscroll
  /// unter Android läse sie Schwarz.
  bool _lens = false;

  @override
  void didUpdateWidget(GlassSwitch old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value && !_down) _settle();
  }

  @override
  void dispose() {
    _position.dispose();
    _lift.dispose();
    super.dispose();
  }

  /// Zur Ruheposition des geltenden Werts gleiten.
  void _settle() => _position.animateWith(
    SpringSimulation(_spring, _position.value, widget.value ? 1 : 0, 0, snapToEnd: true),
  );

  void _press() {
    _down = true;
    _lens = true;
    _lift.forward();
  }

  /// Loslassen: Ein kurzer Tipp zeigt das Glas trotzdem einmal ganz.
  void _release() {
    _down = false;
    _lift.forward().whenComplete(() {
      if (mounted && !_down) _lift.reverse();
    });
  }

  void _cancel() {
    _down = false;
    setState(() => _lens = false);
    _lift.reverse();
    _settle();
  }

  void _change(bool value) {
    if (value == widget.value) return;
    HapticFeedback.lightImpact();
    widget.onChanged(value);
  }

  void _toggle() => _change(!widget.value);

  @override
  Widget build(BuildContext context) {
    if (glassOpaque(context)) {
      return Semantics(
        container: true,
        label: widget.semanticLabel,
        child: Switch(value: widget.value, onChanged: _change),
      );
    }
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      toggled: widget.value,
      enabled: true,
      onTap: _toggle,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        dragStartBehavior: DragStartBehavior.down,
        onTapDown: (_) => _press(),
        onTap: () {
          _release();
          _toggle();
        },
        // Scrollen oder Ziehen gewinnt; beim Ziehen folgt sofort der Start.
        onTapCancel: _cancel,
        onHorizontalDragStart: (_) {
          _position.stop();
          _dragged = _position.value;
          _press();
        },
        onHorizontalDragUpdate: (d) {
          _dragged += d.delta.dx / _travel;
          _position.value = _dragged.clamp(0, 1);
        },
        onHorizontalDragEnd: (_) {
          _release();
          _change(_position.value >= 0.5);
          // Gilt weiter der alte Wert, zurück; sonst übernimmt didUpdateWidget.
          _settle();
        },
        child: SizedBox.fromSize(
          size: GlassSwitch.size,
          child: AnimatedBuilder(animation: Listenable.merge([_position, _lift]), builder: _paint),
        ),
      ),
    );
  }

  Widget _paint(BuildContext context, _) {
    final c = context.rw;
    final on = _position.value.clamp(0.0, 1.0);
    final lift = Curves.easeOut.transform(_lift.value);
    final w = lerpDouble(_rest.width, _held.width, lift)!;
    final h = lerpDouble(_rest.height, _held.height, lift)!;
    final left = (GlassSwitch.size.width - _track.width) / 2;
    final center = left + _inset + _rest.width / 2 + _travel * _position.value;
    final corners = BorderRadius.circular(h / 2);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: left,
          top: (GlassSwitch.size.height - _track.height) / 2,
          width: _track.width,
          height: _track.height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color.alphaBlend(c.up.withValues(alpha: on), c.chip),
              border: Border.all(color: Color.lerp(c.borderStrong, c.borderStrong.withValues(alpha: 0), on)!),
              borderRadius: BorderRadius.circular(_track.height / 2),
            ),
          ),
        ),
        Positioned(
          left: center - w / 2,
          top: (GlassSwitch.size.height - h) / 2,
          width: w,
          height: h,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: corners,
              boxShadow: [
                // Nur außen: Unter der Linse bliebe sonst ein dunkler Fleck, bei
                // versetztem Schatten eine helle Sichel.
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 4,
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_lens && lift > 0)
                  LiquidGlassLens(
                    key: const ValueKey('switch-lens'),
                    honorBackdropAlpha: true,
                    style: LiquidGlassStyle(
                      shape: LiquidGlassShape.roundedRectangle(cornerRadius: h / 2),
                      color: const Color(0x1FFFFFFF),
                      refractionIndex: 1.04,
                      refractionWidth: 8,
                    ),
                  ),
                // Deckender Griff; löst sich beim Anheben in Glas auf.
                DecoratedBox(
                  key: const ValueKey('switch-thumb'),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: _lens ? 1 - lift : 1),
                    borderRadius: corners,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Einstellungszeile mit Schalter; ein Tipp auf die ganze Zeile schaltet um.
class GlassSwitchTile extends StatelessWidget {
  const GlassSwitchTile({
    super.key,
    required this.leading,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final Widget leading;
  final Widget title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ListTile(
      leading: leading,
      title: title,
      trailing: GlassSwitch(value: value, onChanged: onChanged),
      onTap: () {
        HapticFeedback.lightImpact();
        onChanged(!value);
      },
    ),
  );
}
