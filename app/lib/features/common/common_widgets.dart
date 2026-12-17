/// Wiederverwendbare Bausteine: App-Leiste mit DEMO-Kennzeichen, Statuszeilen.
/// „Nicht verbunden“: siehe status_meta.dart.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/logo.dart';
import '../../core/theme.dart';
import 'header.dart';

export 'header.dart' show DemoBadge;

/// App-Leiste für alle Ansichten: im Demo-Modus immer mit DEMO-Kennzeichen.
class RwAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const RwAppBar({super.key, this.title, this.actions = const []});

  /// `null` → Wortmarke (Hauptbereiche).
  final String? title;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demo = ref.watch(demoModeProvider);
    return AppBar(
      title: title == null ? const Wordmark() : Text(title!),
      actions: [
        ...actions,
        // DEMO steht immer ganz rechts (design.md Entscheidung 12).
        if (demo)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Center(child: DemoBadge()),
          ),
      ],
    );
  }
}

/// Statuszeile mit Symbol + Text (Farbe nie allein).
class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.icon, required this.text, this.color, this.action});
  final IconData icon;
  final String text;

  /// null → neutrale Sekundärfarbe.
  final Color? color;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: color ?? context.rw.text2),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color ?? context.rw.text2)),
        ),
        ?action,
      ],
    ),
  );
}
