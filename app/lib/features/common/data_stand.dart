/// Datenstand-Zeile: „Stand: …“ bzw. offline „Offline – Stand: …“.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/connectivity.dart';
import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/connection_pages.dart';
import 'common_widgets.dart';

class DataStandLine extends ConsumerWidget {
  const DataStandLine(this.time, {super.key});

  /// Letzter erfolgreicher Abruf; null = noch nie (nur offline relevant).
  final DateTime? time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final online = ref.watch(onlineProvider).value ?? true;
    final t = time;
    final stamp = t == null ? l.never : formattersOf(context).dateTime(t);
    if (!online) {
      return StatusLine(
        key: const ValueKey('offline-line'),
        icon: Icons.cloud_off,
        color: Palette.peach,
        text: l.offlineAsOf(stamp),
      );
    }
    if (t == null) return const SizedBox.shrink();
    return StatusLine(key: const ValueKey('asof-line'), icon: Icons.schedule, text: l.asOf(stamp));
  }
}
