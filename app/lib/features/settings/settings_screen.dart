/// Bereich Einstellungen.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/sync_status.dart';
import '../../background/background_sync.dart';
import '../../core/locale.dart';
import '../../core/reset_service.dart';
import '../../core/theme.dart';
import '../../domain/net_model.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/labels.dart';
import '../ads/ads.dart';
import '../connections/connectors.dart';
import '../lock/app_lock.dart';
import '../premium/premium.dart';
import '../premium/premium_page.dart';
import '../rating/rating_service.dart';
import 'connection_pages.dart';

/// Rechtstexte (statische Seiten, Task 1.5) per `--dart-define`.
const privacyPolicyUrl = String.fromEnvironment('PRIVACY_URL');
const termsUrl = String.fromEnvironment('TERMS_URL');

/// Berichtswährungen zur Auswahl (von RevenueCat unterstützt).
const reportCurrencies = ['EUR', 'USD', 'GBP', 'CHF', 'JPY', 'CAD', 'AUD', 'BRL', 'PLN', 'TRY', 'KRW', 'CNY'];

class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Palette.mint)),
          ),
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(children: children),
        ),
      ],
    ),
  );
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);

    Widget sourceTile({
      required Key key,
      required String name,
      required SourceStatus status,
      required bool adMob,
      required String? detail,
    }) => ListTile(
      key: key,
      leading: Icon(sourceStatusIcon(status), color: sourceStatusColor(status)),
      title: Text(name),
      subtitle: Text(
        [sourceStatusText(l, status, adMob: adMob), ?detail].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        if (status == SourceStatus.none) {
          await (adMob ? openAdMobConnect(context) : openRcConnect(context));
        } else {
          await Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => adMob ? const AdMobSettingsPage() : const RcSettingsPage()));
        }
      },
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SettingsSection(
          title: l.settingsConnections,
          children: [
            sourceTile(
              key: const ValueKey('settings-rc'),
              name: 'RevenueCat',
              status: s.rcStatus,
              adMob: false,
              detail: s.rc?.projectName,
            ),
            sourceTile(
              key: const ValueKey('settings-admob'),
              name: 'AdMob',
              status: s.adMobStatus,
              adMob: true,
              detail: s.adMob?.publisherId,
            ),
            SwitchListTile(
              key: const ValueKey('settings-demo'),
              secondary: const Icon(Icons.science_outlined),
              title: Text(s.demoMode ? l.demoActive : l.demoStart),
              value: s.demoMode,
              onChanged: (v) => ref.read(settingsProvider.notifier).update((x) => x.copyWith(demoMode: v)),
            ),
            if (s.demoMode)
              ListTile(
                key: const ValueKey('settings-demo-end'),
                leading: const Icon(Icons.link),
                title: Text(l.demoEnd),
                onTap: () async {
                  await ref.read(settingsProvider.notifier).update((x) => x.copyWith(demoMode: false));
                  if (context.mounted && !ref.read(settingsProvider).rcHasData) await openRcConnect(context);
                },
              ),
          ],
        ),
        SettingsSection(
          title: l.settingsDisplay,
          children: [
            ListTile(
              key: const ValueKey('settings-currency'),
              leading: const Icon(Icons.currency_exchange),
              title: Text(l.reportCurrency),
              subtitle: Text(l.reportCurrencyHint),
              trailing: DropdownButton<String>(
                value: s.reportCurrency,
                underline: const SizedBox.shrink(),
                items: [
                  for (final c in {...reportCurrencies, s.reportCurrency}) DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (c) {
                  if (c != null) ref.read(rcConnectorProvider).setReportCurrency(c);
                },
              ),
            ),
            ListTile(
              key: const ValueKey('settings-net-model'),
              leading: const Icon(Icons.calculate_outlined),
              title: Text(l.netModelTitle),
              subtitle: Text(
                l.netModel(vat: compactPercent(s.netModel.vatPercent), fee: compactPercent(s.netModel.storeFeePercent)),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog<void>(context: context, builder: (_) => const NetModelDialog()),
            ),
            ListTile(
              key: const ValueKey('settings-language'),
              leading: const Icon(Icons.translate),
              title: Text(l.language),
              subtitle: DropdownButton<String?>(
                isExpanded: true,
                value: s.localeTag,
                underline: const SizedBox.shrink(),
                items: [
                  DropdownMenuItem(value: null, child: Text(l.systemLanguage)),
                  for (final loc in supportedAppLocales)
                    DropdownMenuItem(value: localeTag(loc), child: Text(nativeLanguageName(loc))),
                ],
                onChanged: (tag) => ref.read(settingsProvider.notifier).update((x) => x.copyWith(localeTag: () => tag)),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: l.settingsPrivacy,
          children: [
            SwitchListTile(
              key: const ValueKey('settings-background'),
              secondary: const Icon(Icons.sync),
              title: Text(l.backgroundRefresh),
              subtitle: Text(l.backgroundRefreshDesc),
              value: s.backgroundSync,
              onChanged: (v) async {
                await ref.read(settingsProvider.notifier).update((x) => x.copyWith(backgroundSync: v));
                await ref.read(backgroundSchedulerProvider)?.apply(enabled: v);
              },
            ),
            // Debug-Auslöser für den manuellen Test (TESTING.md).
            if (kDebugMode && ref.watch(backgroundSchedulerProvider) != null)
              ListTile(
                key: const ValueKey('settings-bg-debug'),
                leading: const Icon(Icons.bug_report_outlined),
                title: const Text('Debug: run background refresh now'),
                onTap: () => ref.read(backgroundSchedulerProvider)!.runOnceNow(),
              ),
            SwitchListTile(
              key: const ValueKey('settings-app-lock'),
              secondary: const Icon(Icons.lock_outline),
              title: Text(l.appLock),
              subtitle: Text(l.appLockDesc),
              value: s.appLock,
              onChanged: (v) async {
                // Einschalten nur nach erfolgreicher Geräte-Authentifizierung.
                if (v) {
                  final auth = ref.read(deviceAuthProvider);
                  if (!await auth.isSupported() || !await auth.authenticate(l.unlockReason)) return;
                }
                await ref.read(settingsProvider.notifier).update((x) => x.copyWith(appLock: v));
              },
            ),
            if (privacyPolicyUrl.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l.privacyPolicy),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => launchUrl(Uri.parse(privacyPolicyUrl), mode: LaunchMode.externalApplication),
              ),
            if (termsUrl.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l.terms),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => launchUrl(Uri.parse(termsUrl), mode: LaunchMode.externalApplication),
              ),
            if (ref.watch(adsPlatformProvider) != null && !ref.watch(premiumProvider)) const AdPrivacyTile(),
            ListTile(
              key: const ValueKey('settings-delete-all'),
              leading: const Icon(Icons.delete_forever_outlined, color: Palette.danger),
              title: Text(l.deleteAll, style: const TextStyle(color: Palette.danger)),
              onTap: () => _deleteAll(context, ref),
            ),
          ],
        ),
        SettingsSection(
          title: l.settingsAbout,
          children: [
            if (ref.watch(premiumProvider))
              ListTile(
                key: const ValueKey('settings-premium'),
                leading: const Icon(Icons.workspace_premium, color: Palette.mint),
                title: Text(l.premium),
                subtitle: Text(l.premiumActive),
              )
            else if (ref.watch(purchasesGatewayProvider).available)
              ListTile(
                key: const ValueKey('settings-premium'),
                leading: const Icon(Icons.workspace_premium_outlined),
                title: Text(l.removeAds),
                subtitle: Text(l.premiumTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openPremium(context),
              ),
            ListTile(
              key: const ValueKey('settings-rate'),
              leading: const Icon(Icons.star_outline),
              title: Text(l.rateApp),
              trailing: const Icon(Icons.open_in_new),
              // Direkt zur Store-Seite, ohne Voraussetzungen.
              onTap: () => ref.read(reviewClientProvider).openStoreListing(),
            ),
            if (supportEmail.isNotEmpty)
              ListTile(
                key: const ValueKey('settings-feedback'),
                leading: const Icon(Icons.mail_outline),
                title: Text(l.sendFeedback),
                onTap: () => sendFeedback(
                  subject: l.feedbackSubject,
                  appVersion: ref.read(appVersionProvider),
                  language: localeTag(Localizations.localeOf(context)),
                ),
              ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l.appTitle),
              subtitle: Text(ref.watch(appVersionProvider)),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.deleteAll),
        content: Text(l.deleteAllBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(
            key: const ValueKey('delete-all-confirm'),
            style: FilledButton.styleFrom(backgroundColor: Palette.danger),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final auth = ref.read(adMobAuthProvider);
    final hadAdMob = ref.read(settingsProvider).adMobStatus != SourceStatus.none;
    await ResetService(
      db: ref.read(databaseProvider),
      secrets: ref.read(secretStoreProvider),
      signOuts: [if (hadAdMob) auth.disconnect],
    ).resetAll();
    final premium = ref.read(settingsProvider).premiumCached;
    await ref.read(settingsProvider.notifier).update((_) => AppSettings(premiumCached: premium));
    ref.invalidate(syncStatusProvider);
    ref.read(dataVersionProvider.notifier).bump();
  }
}

/// Netto-Modell bearbeiten: Validierung 0–100, Komma oder Punkt; wirkt sofort
/// auf alle Ansichten (ohne API-Aufruf).
class NetModelDialog extends ConsumerStatefulWidget {
  const NetModelDialog({super.key});

  @override
  ConsumerState<NetModelDialog> createState() => _NetModelDialogState();
}

class _NetModelDialogState extends ConsumerState<NetModelDialog> {
  late final NetModel _initial = ref.read(settingsProvider).netModel;
  late final _vat = TextEditingController(text: compactPercent(_initial.vatPercent));
  late final _fee = TextEditingController(text: compactPercent(_initial.storeFeePercent));
  bool _tried = false;

  @override
  void dispose() {
    _vat.dispose();
    _fee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vat = NetModel.parsePercent(_vat.text);
    final fee = NetModel.parsePercent(_fee.text);
    InputDecoration deco(String label, double? v) =>
        InputDecoration(labelText: label, suffixText: '%', errorText: _tried && v == null ? l.invalidPercent : null);
    return AlertDialog(
      title: Text(l.netModelTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const ValueKey('net-vat'),
            controller: _vat,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: deco(l.vatLabel, vat),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('net-fee'),
            controller: _fee,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: deco(l.feeLabel, fee),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Text(l.netModelDisclaimer, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const ValueKey('net-save'),
          onPressed: () async {
            // Werte zum Zeitpunkt des Tippens lesen, nicht aus dem letzten Build.
            final vat = NetModel.parsePercent(_vat.text);
            final fee = NetModel.parsePercent(_fee.text);
            setState(() => _tried = true);
            if (vat == null || fee == null) return;
            await ref
                .read(settingsProvider.notifier)
                .setNetModel(NetModel.validated(vatPercent: vat, storeFeePercent: fee));
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
