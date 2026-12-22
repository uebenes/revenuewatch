/// Detailseiten der Verbindungen (RevenueCat, AdMob): Status, Angaben,
/// Neuverbinden und Trennen (revenuecat-connection, admob-connection 9.5).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../core/errors.dart';
import '../../app/sync_status.dart';
import '../../app/settings.dart';
import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/repositories.dart';
import '../common/common_widgets.dart';
import '../common/formatting.dart';

export '../common/formatting.dart' show formattersOf;
import '../connections/admob_connect_page.dart';
import '../connections/connectors.dart';
import '../connections/rc_connect_page.dart';
import '../common/glass.dart';
import '../common/dock_padding.dart';

String sourceStatusText(AppLocalizations l, SourceStatus s, {required bool adMob}) => switch (s) {
  SourceStatus.none => l.statusNotConnected,
  SourceStatus.connected => l.statusConnected,
  SourceStatus.reauthRequired => adMob ? l.admobReauth : l.rcReauth,
  SourceStatus.historical => l.historicalBadge,
};

IconData sourceStatusIcon(SourceStatus s) => switch (s) {
  SourceStatus.none => Icons.link_off,
  SourceStatus.connected => Icons.check_circle,
  SourceStatus.reauthRequired => Icons.error_outline,
  SourceStatus.historical => Icons.history,
};

Color sourceStatusColor(BuildContext context, SourceStatus s) => switch (s) {
  SourceStatus.connected => context.rw.upText,
  SourceStatus.reauthRequired => context.rw.text2,
  _ => context.rw.text2,
};

String errorKindText(AppLocalizations l, String kind) => switch (kind) {
  'auth' => l.errAuth,
  'forbidden' => l.errForbidden,
  'rateLimit' => l.errRateLimit,
  'network' => l.errNetwork,
  'server' => l.errServer,
  'invalidResponse' => l.errInvalid,
  _ => l.errUnknown,
};

Future<bool?> openRcConnect(BuildContext context) =>
    Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const RcConnectPage()));

Future<bool?> openAdMobConnect(BuildContext context) =>
    Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const AdMobConnectPage()));

/// Fragt „Daten behalten / löschen / abbrechen“. null = abgebrochen.
Future<bool?> askKeepData(BuildContext context, {required String title, required String body}) {
  final l = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
        TextButton(
          key: const ValueKey('disconnect-delete'),
          onPressed: () => Navigator.pop(c, false),
          child: Text(l.disconnectDelete),
        ),
        FilledButton(
          key: const ValueKey('disconnect-keep'),
          onPressed: () => Navigator.pop(c, true),
          child: Text(l.disconnectKeep),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: t.bodyMedium?.copyWith(color: context.rw.text2)),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(value, style: t.bodyMedium, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class RcSettingsPage extends ConsumerWidget {
  const RcSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final rc = s.rc;
    return Scaffold(
      appBar: RwAppBar(title: l.rcSettingsTitle),
      body: ListView(
        padding: dockListPadding(context, top: 16),
        children: [
          GlassCard(
            child: Column(
              children: [
                StatusLine(
                  icon: sourceStatusIcon(s.rcStatus),
                  color: sourceStatusColor(context, s.rcStatus),
                  text: sourceStatusText(l, s.rcStatus, adMob: false),
                ),
                if (rc != null) ...[
                  _InfoRow(l.project, rc.projectName),
                  _InfoRow(l.apiKey, s.rcStatus == SourceStatus.historical ? '–' : rc.maskedKey),
                ],
                _InfoRow(l.reportCurrency, s.reportCurrency),
                const SyncStatusRows(DataSource.revenueCat),
              ],
            ),
          ),
          if (ref.watch(rcAudienceForbiddenProvider).value ?? false) ...[
            const SizedBox(height: 12),
            GlassCard(
              key: const ValueKey('rc-audience-hint'),
              child: StatusLine(icon: Icons.info_outline, color: context.rw.text2, text: l.rcAudienceHint),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('rc-reconnect'),
            onPressed: () => openRcConnect(context),
            icon: const Icon(Icons.key),
            label: Text(s.rcStatus == SourceStatus.connected ? l.rcConnectTitle : l.reconnect),
          ),
          if (s.rcStatus != SourceStatus.none) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('rc-disconnect'),
              onPressed: () async {
                final keep = await askKeepData(context, title: l.rcDisconnect, body: l.rcDisconnectBody);
                if (keep == null) return;
                await ref.read(rcConnectorProvider).disconnect(keepData: keep);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.disconnected)));
                  Navigator.of(context).maybePop();
                }
              },
              icon: const Icon(Icons.link_off),
              label: Text(l.rcDisconnect),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

final adMobSnapshotProvider = FutureProvider.autoDispose<AdMobSnapshot?>((ref) async {
  final repo = ref.watch(adMobRepositoryProvider);
  return repo?.snapshot();
});

class AdMobSettingsPage extends ConsumerStatefulWidget {
  const AdMobSettingsPage({super.key});

  @override
  ConsumerState<AdMobSettingsPage> createState() => _AdMobSettingsPageState();
}

class _AdMobSettingsPageState extends ConsumerState<AdMobSettingsPage> {
  Set<String>? _editSelection;

  Future<void> _saveSelection() async {
    final l = AppLocalizations.of(context);
    final sel = _editSelection;
    final repo = ref.read(adMobRepositoryProvider);
    if (sel == null || sel.isEmpty || repo == null) return;
    await repo.setSelection(sel);
    ref.invalidate(adMobSnapshotProvider);
    ref.read(dataVersionProvider.notifier).bump();
    if (!mounted) return;
    setState(() => _editSelection = null);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.saved)));
  }

  Future<void> _disconnect() async {
    final l = AppLocalizations.of(context);
    final keep = await askKeepData(context, title: l.admobDisconnect, body: l.admobDisconnectBody);
    if (keep == null) return;
    final revoked = await ref.read(adMobConnectorProvider).disconnect(keepData: keep);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (revoked) {
      messenger.showSnackBar(SnackBar(content: Text(l.disconnected)));
    } else {
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 10),
          content: Text(l.admobLocalDisconnect),
          action: SnackBarAction(
            label: l.googlePermissions,
            onPressed: () =>
                launchUrl(Uri.parse('https://myaccount.google.com/connections'), mode: LaunchMode.externalApplication),
          ),
        ),
      );
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final s = ref.watch(settingsProvider);
    final conn = s.adMob;
    final snap = ref.watch(adMobSnapshotProvider).value;
    final apps = snap?.apps ?? const <AdMobApp>[];
    final selection =
        _editSelection ??
        {
          for (final a in apps)
            if (a.selected) a.appId,
        };
    final editable = s.adMobStatus == SourceStatus.connected || s.adMobStatus == SourceStatus.reauthRequired;
    return Scaffold(
      appBar: RwAppBar(title: l.admobSettingsTitle),
      body: ListView(
        padding: dockListPadding(context, top: 16),
        children: [
          GlassCard(
            child: Column(
              children: [
                StatusLine(
                  icon: sourceStatusIcon(s.adMobStatus),
                  color: sourceStatusColor(context, s.adMobStatus),
                  text: sourceStatusText(l, s.adMobStatus, adMob: true),
                ),
                if (conn != null) ...[
                  _InfoRow(l.publisherId, conn.publisherId),
                  _InfoRow(l.currency, snap?.currency ?? conn.currency),
                  _InfoRow(l.timezone, snap?.timeZone ?? conn.timeZone),
                ],
                if (snap != null) ...[
                  _InfoRow(l.includedApps, l.appsIncluded(snap.selectedCount, apps.length)),
                  _InfoRow(l.lastFetch, snap.lastOk == null ? l.never : f.dateTime(snap.lastOk!)),
                  _InfoRow(l.lastCompleteDayLabel, snap.lastCompleteDay == null ? '–' : f.date(snap.lastCompleteDay!)),
                  if (snap.lastError != null && snap.lastErrorAt != null)
                    StatusLine(
                      icon: Icons.warning_amber,
                      color: context.rw.text2,
                      text: l.lastError(errorKindText(l, snap.lastError!), f.dateTime(snap.lastErrorAt!)),
                    ),
                ],
                const SyncStatusRows(DataSource.adMob, runningOnly: true),
              ],
            ),
          ),
          if (apps.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(l.admobChooseApps, style: Theme.of(context).textTheme.titleSmall),
            if (snap!.hasUnacknowledgedApps)
              StatusLine(icon: Icons.fiber_new_outlined, color: context.rw.upText, text: l.newAppsHint),
            AdMobAppChecklist(
              apps: [for (final a in apps) (id: a.appId, name: a.name, platform: a.platform, isNew: !a.acknowledged)],
              selected: selection,
              onChanged: editable ? (v) => setState(() => _editSelection = v) : null,
            ),
            if (_editSelection != null) ...[
              if (selection.isEmpty)
                StatusLine(icon: Icons.warning_amber, color: context.rw.text2, text: l.admobMinOneApp),
              FilledButton(
                key: const ValueKey('admob-save-apps'),
                onPressed: selection.isEmpty ? null : _saveSelection,
                child: Text(l.save),
              ),
            ],
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('admob-reconnect'),
            onPressed: () async {
              await openAdMobConnect(context);
              ref.invalidate(adMobSnapshotProvider);
            },
            icon: const Icon(Icons.account_circle_outlined),
            label: Text(s.adMobStatus == SourceStatus.none ? l.admobConnectTitle : l.reconnect),
          ),
          if (s.adMobStatus != SourceStatus.none) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('admob-disconnect'),
              onPressed: _disconnect,
              icon: const Icon(Icons.link_off),
              label: Text(l.admobDisconnect),
            ),
          ],
        ],
      ),
    );
  }
}

/// Sync-Status einer Quelle: letzter Abruf, letzter Fehler, läuft gerade.
class SyncStatusRows extends ConsumerWidget {
  const SyncStatusRows(this.source, {super.key, this.runningOnly = false});
  final DataSource source;

  /// Nur „wird synchronisiert“ zeigen (AdMob liefert Abruf/Fehler aus dem Bericht-Cache).
  final bool runningOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final st = ref.watch(syncStatusProvider)[source] ?? const SourceSync();
    return Column(
      key: ValueKey('sync-status-${source.name}'),
      children: [
        if (!runningOnly) ...[
          _InfoRow(l.lastFetch, st.lastOk == null ? l.never : f.dateTime(st.lastOk!)),
          if (st.failedLast && st.lastError != null)
            StatusLine(
              icon: Icons.warning_amber,
              color: context.rw.text2,
              text: l.lastError(errorKindText(l, st.lastError!.name), f.dateTime(st.lastErrorAt!)),
            ),
        ],
        if (st.isRunning) StatusLine(icon: Icons.sync, color: context.rw.upText, text: l.syncRunning),
      ],
    );
  }
}
