/// „RevenueCat verbinden“: Anleitung, Key-Eingabe, Prüfung, Projektauswahl;
/// danach Projekt mit Icon und „Weiteres Projekt hinzufügen“. Mit
/// [RcConnectPage.replace] wird nur der Key dieses Projekts ersetzt.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme.dart';
import '../../domain/rc_projects.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../sources/revenuecat/rc_client.dart';
import '../common/common_widgets.dart';
import 'connectors.dart';
import '../common/glass.dart';
import '../common/dock_padding.dart';
import '../common/projects.dart';

String rcCheckErrorText(AppLocalizations l, RcCheckError e) => switch (e) {
  RcCheckError.empty => l.rcKeyEmpty,
  RcCheckError.publicSdkKey => l.rcKeyPublic,
  RcCheckError.developerKey => l.rcKeyDeveloper,
  RcCheckError.format => l.rcKeyFormat,
  RcCheckError.invalid => l.rcKeyInvalid,
  RcCheckError.noProjects => l.rcNoProjects,
  RcCheckError.otherProject => l.rcKeyOtherProject,
  RcCheckError.network => l.networkError,
};

class RcConnectPage extends ConsumerStatefulWidget {
  const RcConnectPage({super.key, this.replace});

  /// Projekt, dessen Key ersetzt wird; null = Projekt hinzufügen.
  final IncludedProject? replace;

  @override
  ConsumerState<RcConnectPage> createState() => _RcConnectPageState();
}

class _RcConnectPageState extends ConsumerState<RcConnectPage> {
  final _key = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  RcCheckError? _error;
  List<RcProject>? _projects;
  RcProject? _chosen;

  /// Gerade gespeichertes Projekt (Abschluss mit „Weiteres Projekt hinzufügen“).
  String? _savedId;
  final _previewed = <String, RcProject>{};
  late final RcConnector _connector = ref.read(rcConnectorProvider);

  @override
  void initState() {
    super.initState();
    _connector; // vor dispose() auflösen
  }

  @override
  void dispose() {
    unawaited(_connector.discardPreview(_previewed.values.toList()));
    _key.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    setState(() {
      _busy = true;
      _error = null;
      _projects = null;
      _chosen = null;
    });
    final r = await _connector.check(_key.text, replaceFor: widget.replace?.id);
    if (!mounted) return;
    _previewed.addAll({for (final p in r.projects) p.id: p});
    _connector.previewIcons(r.projects);
    setState(() {
      _busy = false;
      _error = r.error;
      if (r.error == null) {
        _projects = r.projects;
        _chosen = r.projects.length == 1 ? r.projects.single : null;
      }
    });
  }

  Future<void> _save() async {
    final project = _chosen;
    if (project == null) return;
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final audienceMissing = await _connector.save(_key.text, project);
    if (!mounted) return;
    if (audienceMissing) {
      // Key ist gespeichert; Hinweis auf die fehlende Audiences-Berechtigung.
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          key: const ValueKey('rc-audience-dialog'),
          title: Text(l.rcConnectedTo(project.name)),
          content: Text(l.rcAudienceHint),
          actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(l.confirm))],
        ),
      );
      if (!mounted) return;
    }
    if (widget.replace != null) {
      Navigator.of(context).pop(true);
      return;
    }
    _key.clear();
    setState(() {
      _busy = false;
      _projects = null;
      _chosen = null;
      _savedId = project.id;
    });
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    _key.text = text;
    setState(() {
      _projects = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final projects = _projects;
    final replace = widget.replace;
    final saved = ref.watch(settingsProvider.select((s) => s.rcProjects)).where((p) => p.id == _savedId).firstOrNull;
    if (saved != null) return _savedView(l, t, saved);
    return Scaffold(
      appBar: RwAppBar(title: replace == null ? l.rcConnectTitle : l.rcReplaceKey),
      body: ListView(
        padding: dockListPadding(context, top: 16),
        children: [
          if (replace != null) ...[ProjectLabel(replace, size: 40, style: t.titleMedium), const SizedBox(height: 16)],
          GlassCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: context.rw.text2),
                const SizedBox(width: 12),
                Expanded(child: Text(l.rcGuide, style: t.bodyMedium)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('rc-key-field'),
            controller: _key,
            obscureText: _obscure,
            autocorrect: false,
            enableSuggestions: false,
            enabled: !_busy,
            keyboardType: TextInputType.visiblePassword,
            decoration: InputDecoration(
              labelText: l.rcKeyLabel,
              hintText: 'sk_…',
              errorText: _error == null ? null : rcCheckErrorText(l, _error!),
              errorMaxLines: 3,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: _obscure ? l.showKey : l.hideKey,
                    icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  IconButton(tooltip: l.paste, icon: const Icon(Icons.content_paste), onPressed: _busy ? null : _paste),
                ],
              ),
            ),
            onChanged: (_) {
              if (_projects != null || _error != null) {
                setState(() {
                  _projects = null;
                  _error = null;
                });
              }
            },
            onSubmitted: (_) => _check(),
          ),
          const SizedBox(height: 16),
          if (projects == null)
            FilledButton.icon(
              key: const ValueKey('rc-check'),
              onPressed: _busy ? null : _check,
              icon: _busy
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.verified_user_outlined),
              label: Text(l.rcCheck),
            )
          else ...[
            if (projects.length > 1) ...[
              Text(l.rcChooseProject, style: t.titleSmall),
              const SizedBox(height: 8),
              RadioGroup<String>(
                groupValue: _chosen?.id,
                onChanged: (id) => setState(() => _chosen = projects.firstWhere((p) => p.id == id)),
                child: Column(
                  children: [
                    for (final p in projects)
                      RadioListTile<String>(
                        key: ValueKey('rc-project-${p.id}'),
                        value: p.id,
                        secondary: ProjectAvatar(RcConnector.previewOf(p), size: 36, large: true),
                        title: Text(p.name),
                        subtitle: Text(p.id),
                      ),
                  ],
                ),
              ),
            ] else
              ProjectLabel(
                RcConnector.previewOf(projects.single),
                key: ValueKey('rc-project-${projects.single.id}'),
                size: 40,
                style: t.titleMedium,
              ),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('rc-save'),
              onPressed: _busy || _chosen == null ? null : _save,
              child: Text(l.save),
            ),
          ],
        ],
      ),
    );
  }

  Widget _savedView(AppLocalizations l, TextTheme t, IncludedProject p) => Scaffold(
    appBar: RwAppBar(title: l.rcConnectTitle),
    body: ListView(
      key: const ValueKey('rc-saved'),
      padding: dockListPadding(context, top: 24),
      children: [
        Center(child: ExcludeSemantics(child: ProjectAvatar(p, size: 72, large: true))),
        const SizedBox(height: 16),
        Text(l.rcConnectedTo(p.name), style: t.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        FilledButton(
          key: const ValueKey('rc-done'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.done),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('rc-add-another'),
          onPressed: () => setState(() => _savedId = null),
          icon: const Icon(Icons.add),
          label: Text(l.rcAddAnotherProject),
        ),
      ],
    ),
  );
}
