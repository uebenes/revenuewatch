/// „AdMob verbinden“: Google-Anmeldung → Konto bestätigen/wählen → Apps
/// wählen → erster Bericht. Erst danach gilt AdMob als verbunden.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../sources/admob/admob_client.dart';
import '../common/common_widgets.dart';
import 'connectors.dart';
import '../common/glass.dart';
import '../common/dock_padding.dart';

String adMobErrorText(AppLocalizations l, AdMobConnectError e) => switch (e) {
  AdMobConnectError.notConfigured => l.googleNotConfigured,
  AdMobConnectError.cancelled => '',
  AdMobConnectError.scopeDenied => l.admobScopeDenied,
  AdMobConnectError.failed => l.admobAuthFailed,
  AdMobConnectError.noAccount => l.admobNoAccount,
  AdMobConnectError.permissionMissing => '${l.admobPermissionMissing}. ${l.admobPermissionMissingBody}',
  AdMobConnectError.network => l.networkError,
  AdMobConnectError.noApps => l.admobNoApps,
};

enum _Step { signIn, account, apps }

class AdMobConnectPage extends ConsumerStatefulWidget {
  const AdMobConnectPage({super.key});

  @override
  ConsumerState<AdMobConnectPage> createState() => _AdMobConnectPageState();
}

class _AdMobConnectPageState extends ConsumerState<AdMobConnectPage> {
  _Step _step = _Step.signIn;
  bool _busy = false;
  String? _busyText;
  AdMobConnectError? _error;
  List<PublisherAccount> _accounts = const [];
  PublisherAccount? _account;
  List<AdMobAppInfo> _apps = const [];
  Set<String> _selected = {};

  AdMobConnector get _connector => ref.read(adMobConnectorProvider);

  void _fail(AdMobConnectError? e) => setState(() {
    _busy = false;
    _busyText = null;
    // Abbruch ist kein Fehlerzustand: einfach wieder „Anmelden“ zeigen.
    _error = e == AdMobConnectError.cancelled ? null : e;
  });

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await _connector.signInAndListAccounts();
    if (!mounted) return;
    if (!r.ok) return _fail(r.error);
    setState(() {
      _busy = false;
      _accounts = r.value!;
      _account = _accounts.length == 1 ? _accounts.single : null;
      _step = _Step.account;
    });
  }

  Future<void> _confirmAccount() async {
    final account = _account;
    if (account == null) return;
    final l = AppLocalizations.of(context);
    if (_connector.switchesAccount(account)) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(l.admobAccountSwitch(account.publisherId)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.admobReplace)),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await _connector.listApps(account);
    if (!mounted) return;
    if (!r.ok) return _fail(r.error);
    setState(() {
      _busy = false;
      _apps = r.value!;
      _selected = {for (final a in _apps) a.appId};
      _step = _Step.apps;
    });
  }

  Future<void> _complete() async {
    if (_selected.isEmpty) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _busyText = l.admobFirstReport;
      _error = null;
    });
    final r = await _connector.complete(account: _account!, apps: _apps, selected: _selected);
    if (!mounted) return;
    if (!r.ok) return _fail(r.error);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final error = _error;
    return Scaffold(
      appBar: RwAppBar(title: l.admobConnectTitle),
      body: ListView(
        padding: dockListPadding(context, top: 16),
        children: [
          if (error != null) ...[
            GlassCard(
              child: StatusLine(icon: Icons.error_outline, color: context.rw.text2, text: adMobErrorText(l, error)),
            ),
            const SizedBox(height: 16),
          ],
          ...switch (_step) {
            _Step.signIn => [
              GlassCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, color: context.rw.text2),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l.admobConnectBody, style: t.bodyMedium)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const ValueKey('admob-sign-in'),
                onPressed: _busy ? null : _signIn,
                icon: const Icon(Icons.account_circle_outlined),
                label: Text(l.admobSignIn),
              ),
            ],
            _Step.account => [
              Text(l.admobChooseAccount, style: t.titleSmall),
              const SizedBox(height: 8),
              RadioGroup<String>(
                groupValue: _account?.publisherId,
                onChanged: (id) => setState(() => _account = _accounts.firstWhere((a) => a.publisherId == id)),
                child: Column(
                  children: [
                    for (final a in _accounts)
                      RadioListTile<String>(
                        key: ValueKey('admob-account-${a.publisherId}'),
                        value: a.publisherId,
                        title: Text(a.publisherId),
                        subtitle: Text(l.admobConfirm(a.currencyCode, a.publisherId, a.reportingTimeZone)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('admob-confirm-account'),
                onPressed: _busy || _account == null ? null : _confirmAccount,
                child: Text(l.confirm),
              ),
            ],
            _Step.apps => [
              Text(l.admobChooseApps, style: t.titleSmall),
              const SizedBox(height: 8),
              AdMobAppChecklist(
                apps: [for (final a in _apps) (id: a.appId, name: a.name, platform: a.platform, isNew: false)],
                selected: _selected,
                onChanged: _busy ? null : (s) => setState(() => _selected = s),
              ),
              if (_selected.isEmpty)
                StatusLine(icon: Icons.warning_amber, color: context.rw.text2, text: l.admobMinOneApp),
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('admob-complete'),
                onPressed: _busy || _selected.isEmpty ? null : _complete,
                child: Text(l.save),
              ),
            ],
          },
          if (_busy) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
            if (_busyText != null) ...[
              const SizedBox(height: 12),
              Text(_busyText!, textAlign: TextAlign.center, style: t.bodySmall),
            ],
          ],
        ],
      ),
    );
  }
}

typedef AppChoice = ({String id, String name, String platform, bool isNew});

/// Auswahlliste der AdMob-Apps (Zuordnung über die App-ID).
class AdMobAppChecklist extends StatelessWidget {
  const AdMobAppChecklist({super.key, required this.apps, required this.selected, required this.onChanged});
  final List<AppChoice> apps;
  final Set<String> selected;
  final ValueChanged<Set<String>>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        for (final a in apps)
          CheckboxListTile(
            key: ValueKey('admob-app-${a.id}'),
            value: selected.contains(a.id),
            onChanged: onChanged == null
                ? null
                : (v) => onChanged!(v == true ? {...selected, a.id} : ({...selected}..remove(a.id))),
            secondary: Icon(a.platform == 'iOS' ? Icons.phone_iphone : Icons.android),
            title: Row(
              children: [
                Flexible(child: Text(a.name, overflow: TextOverflow.ellipsis)),
                if (a.isNew) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: context.rw.upText.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(l.newBadge, style: TextStyle(color: context.rw.upText, fontSize: 12)),
                  ),
                ],
              ],
            ),
            subtitle: Text('${a.platform} · ${a.id}', maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
      ],
    );
  }
}
