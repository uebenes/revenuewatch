/// Wiederverwendbare Bausteine: App-Leiste mit DEMO-Kennzeichen,
/// „Quelle nicht verbunden“, Statuszeilen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/logo.dart';
import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// DEMO-Kennzeichen (Text, nicht nur Farbe).
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      label: l.demoBanner,
      excludeSemantics: true,
      child: Container(
        key: const ValueKey('demo-badge'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Palette.peach.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Palette.peach.withValues(alpha: 0.5)),
        ),
        child: Text(
          l.demoBadge,
          style: const TextStyle(color: Palette.peach, fontWeight: FontWeight.w800, letterSpacing: 1, fontSize: 12),
        ),
      ),
    );
  }
}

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
        if (demo)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Center(child: DemoBadge()),
          ),
        ...actions,
      ],
    );
  }
}

/// Hinweis statt leerer Kurve, wenn eine Quelle weder verbunden noch im Demo-Modus ist.
class NotConnectedView extends StatelessWidget {
  const NotConnectedView({super.key, required this.source, required this.onConnect, this.icon = Icons.link_off});

  final String source;
  final VoidCallback onConnect;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: Palette.muted),
              const SizedBox(height: 12),
              Text(l.notConnectedTitle(source), style: t.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                l.notConnectedBody(source),
                style: t.bodyMedium?.copyWith(color: Palette.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(onPressed: onConnect, icon: const Icon(Icons.link), label: Text(l.connect)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Statuszeile mit Symbol + Text (Farbe nie allein).
class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.icon, required this.text, this.color = Palette.muted, this.action});
  final IconData icon;
  final String text;
  final Color color;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color)),
        ),
        ?action,
      ],
    ),
  );
}
