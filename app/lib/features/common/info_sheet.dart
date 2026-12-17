/// Info-Sheet (Hinweise, Kennzahlbeschreibungen, Detail-Sheets): Glas-Sheet
/// mit Griff; bei „Bewegung reduzieren“ ohne Animation.
library;

import 'package:flutter/material.dart';

import '../../core/theme.dart';

Future<T?> showRwSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return showModalBottomSheet<T>(
    context: context,
    // Über Tab-Leiste und Banner (Tabs haben eigene Navigatoren).
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: reduce ? AnimationStyle.noAnimation : null,
    builder: (c) => SafeArea(
      top: false,
      child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), child: builder(c)),
    ),
  );
}

/// Kopf eines Sheets: Titel links, Zusatz (z. B. Datum) rechts, Linie darunter.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.trailing});
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    return Container(
      padding: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.text),
            ),
          ),
          if (trailing != null) Text(trailing!, style: TextStyle(fontSize: 13, color: c.text2)),
        ],
      ),
    );
  }
}

/// Einfaches Info-Sheet mit Titel und Absätzen.
Future<void> showInfoSheet(BuildContext context, {required String title, required List<String> paragraphs}) =>
    showRwSheet<void>(
      context,
      builder: (c) => InfoSheetBody(title: title, paragraphs: paragraphs),
    );

class InfoSheetBody extends StatelessWidget {
  const InfoSheetBody({super.key, required this.title, required this.paragraphs});
  final String title;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    final c = context.rw;
    return Column(
      key: const ValueKey('info-sheet'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: title),
        for (final p in paragraphs)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(p, style: TextStyle(fontSize: 15, height: 1.4, color: c.text2)),
          ),
      ],
    );
  }
}
