/// Zustände im neuen Layout (design.md Entscheidung 11): Meta-Zeile als
/// Statusträger, Backfill-/Erstabruf-Karte und „nicht verbunden“-Karte.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/connectivity.dart';
import '../../app/providers.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/connection_pages.dart';
import 'cards.dart';
import 'glass.dart';
import 'rw_icons.dart';

/// Datenzustand einer Quelle für die Meta-Zeile. „Offline“ wird nicht
/// übergeben, sondern aus der Verbindung abgeleitet.
enum MetaState { fresh, stale, error, loading }

class SourceMeta {
  const SourceMeta({required this.state, this.source, this.asOf, this.errorKind, this.onRetry, this.note});

  final MetaState state;

  /// Quelle; nur in der Übersicht gesetzt (Status je Quelle).
  final DataSource? source;

  /// Letzter erfolgreicher Abruf; null = noch nie.
  final DateTime? asOf;
  final ErrorKind? errorKind;
  final VoidCallback? onRetry;

  /// Zusatz, z. B. „Veraltet: Projekt B“.
  final String? note;
}

/// „● Aktualisiert 14:02“ bzw. „⚠ Veraltet · Stand 09:12“, Fehlerklasse mit
/// Wiederholen, „Offline · Stand …“; in der Übersicht je Quelle.
class MetaStatusLine extends ConsumerWidget {
  const MetaStatusLine({super.key, required this.sources});
  final List<SourceMeta> sources;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(onlineProvider).value ?? true;
    final now = ref.watch(clockProvider).now();
    return Wrap(
      key: const ValueKey('meta-line'),
      spacing: 14,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [for (final s in sources) _SourceMetaItem(meta: s, online: online, now: now)],
    );
  }
}

class _SourceMetaItem extends StatelessWidget {
  const _SourceMetaItem({required this.meta, required this.online, required this.now});
  final SourceMeta meta;
  final bool online;
  final DateTime now;

  String _stamp(BuildContext context, AppLocalizations l, DateTime? t) {
    if (t == null) return l.never;
    final local = t.toLocal();
    final n = now.toLocal();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final sameDay = local.year == n.year && local.month == n.month && local.day == n.day;
    return sameDay ? DateFormat.Hm(locale).format(local) : formattersOf(context).dateTime(local);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    final stamp = _stamp(context, l, meta.asOf);
    final style = TextStyle(fontSize: 13, color: rw.text2);
    final (String key, Widget lead, String text) = switch (meta.state) {
      _ when !online => ('meta-offline', Icon(RwIcons.offline, size: 15, color: rw.text2), l.metaOffline(stamp)),
      MetaState.fresh => ('meta-fresh', SourceDot(rw.up, size: 7), l.metaUpdated(stamp)),
      MetaState.stale => ('meta-stale', Icon(RwIcons.warning, size: 15, color: rw.text2), l.metaStale(stamp)),
      MetaState.error => (
        'meta-error',
        Icon(RwIcons.error, size: 15, color: rw.downText),
        errorKindText(l, (meta.errorKind ?? ErrorKind.unknown).name),
      ),
      MetaState.loading => (
        'meta-loading',
        SizedBox.square(dimension: 12, child: CircularProgressIndicator(strokeWidth: 1.6, color: rw.text2)),
        l.metaUpdating,
      ),
    };
    final source = meta.source;
    final showRetry = online && meta.state == MetaState.error && meta.onRetry != null;
    return Row(
      key: ValueKey(source == null ? key : '$key-${source.name}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (source != null) ...[
          Text(
            source == DataSource.adMob ? 'AdMob' : 'RevenueCat',
            style: style.copyWith(
              fontWeight: FontWeight.w600,
              color: source == DataSource.adMob ? rw.adText : rw.rcText,
            ),
          ),
          const SizedBox(width: 6),
        ],
        lead,
        const SizedBox(width: 6),
        Flexible(child: Text(meta.note == null ? text : '$text · ${meta.note}', style: style)),
        if (showRetry)
          TextButton(
            key: ValueKey(source == null ? 'meta-retry' : 'meta-retry-${source.name}'),
            style: TextButton.styleFrom(
              foregroundColor: rw.text,
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            onPressed: meta.onRetry,
            child: Text(l.retry),
          ),
      ],
    );
  }
}

/// Fortschritt des AdMob-Backfills bzw. des ersten Abrufs als Glaskarte
/// direkt unter der Meta-Zeile. [percent] null = unbestimmt (erster Abruf).
class BackfillCard extends StatelessWidget {
  const BackfillCard({super.key, this.percent});
  final int? percent;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    final p = percent;
    return GlassCard(
      key: const ValueKey('backfill-card'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(RwIcons.sync, size: 18, color: rw.text2),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p == null ? l.firstLoad : l.backfillProgress(p),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: rw.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: p == null ? null : (p.clamp(0, 100) / 100),
              minHeight: 6,
              color: rw.text,
              backgroundColor: rw.chip,
              semanticsLabel: p == null ? l.firstLoad : l.backfillProgress(p),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quelle nicht verbunden: Glaskarte mit Quellfarbe, Symbol und „Verbinden“.
/// [compact]: einzeilige Variante für die Übersicht (unter der Heute-Karte).
class NotConnectedCard extends StatelessWidget {
  const NotConnectedCard({super.key, required this.source, required this.onConnect, this.compact = false});

  /// null = keine Quelle verbunden.
  final DataSource? source;
  final VoidCallback onConnect;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    final (name, icon, accent, soft) = switch (source) {
      DataSource.revenueCat => ('RevenueCat', RwIcons.revenueCat, rw.rcText, rw.rcSoft),
      DataSource.adMob => ('AdMob', RwIcons.adMob, rw.adText, rw.adSoft),
      _ => ('RevenueCat / AdMob', RwIcons.linkOff, rw.text2, rw.chip),
    };
    final key = ValueKey('not-connected-${source?.name ?? 'all'}');
    if (compact) {
      return GlassCard(
        key: key,
        padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
        child: Row(
          children: [
            Icon(icon, size: 18, color: accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(l.notConnectedTitle(name), style: TextStyle(fontSize: 14, color: rw.text)),
            ),
            TextButton(
              key: const ValueKey('not-connected-connect'),
              style: TextButton.styleFrom(foregroundColor: accent, minimumSize: const Size(44, 44)),
              onPressed: onConnect,
              child: Text(l.connect),
            ),
          ],
        ),
      );
    }
    return GlassCard(
      key: key,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
            child: Icon(icon, size: 28, color: accent),
          ),
          const SizedBox(height: 14),
          Text(
            l.notConnectedTitle(name),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: rw.text),
          ),
          const SizedBox(height: 8),
          Text(
            l.notConnectedBody(name),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: rw.text2),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const ValueKey('not-connected-connect'),
            onPressed: onConnect,
            icon: const Icon(RwIcons.link),
            label: Text(l.connect),
          ),
        ],
      ),
    );
  }
}
