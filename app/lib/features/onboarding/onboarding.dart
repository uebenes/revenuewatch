/// Onboarding (onboarding-Spec): Willkommen mit Datenschutzhinweis, Demo oder
/// Verbinden (RevenueCat, dann AdMob, jeweils überspringbar), Abschluss in
/// „Gesamt“. Erscheint nur einmal – bis „Alle lokalen Daten löschen“.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../core/logo.dart';
import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/common_widgets.dart';
import '../common/projects.dart';
import '../settings/connection_pages.dart';
import '../settings/settings_screen.dart' show privacyPolicyUrl, termsUrl;

/// Onboarding zeigen? Bestehende Installationen mit Verbindung gelten als
/// abgeschlossen (Aktualisierung von Versionen ohne Onboarding).
bool needsOnboarding(AppSettings s) => !s.onboardingDone && s.rcProjects.isEmpty && s.adMob == null && !s.demoMode;

enum _Step { welcome, revenueCat, adMob, needOne }

class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  _Step _step = _Step.welcome;

  SettingsController get _settings => ref.read(settingsProvider.notifier);

  Future<void> _startDemo() =>
      _settings.update((s) => s.copyWith(demoMode: true, onboardingDone: true, area: AppArea.overview));

  Future<void> _finish() async {
    final s = ref.read(settingsProvider);
    if (!s.rcHasData && !s.adMobHasData) {
      setState(() => _step = _Step.needOne);
      return;
    }
    await _settings.update((x) => x.copyWith(onboardingDone: true, area: AppArea.overview));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final body = switch (_step) {
      _Step.welcome => _Page(
        key: const ValueKey('onb-welcome'),
        hero: const LogoMark(size: 88),
        title: l.welcomeTitle,
        text: l.welcomeBody,
        extra: [
          StatusLine(icon: Icons.phone_iphone, color: context.rw.upText, text: l.noBackend),
          const SizedBox(height: 8),
          const _LegalLinks(),
        ],
        primary: (l.connect, () => setState(() => _step = _Step.revenueCat), const ValueKey('onb-connect')),
        secondary: (l.demoStart, _startDemo, const ValueKey('onb-demo')),
      ),
      _Step.revenueCat => _Page(
        key: const ValueKey('onb-rc'),
        hero: Icon(Icons.autorenew, size: 72, color: context.rw.rcText),
        title: l.rcConnectTitle,
        text: l.onboardingRcBody,
        extra: [
          if (s.rcProjects.length == 1)
            StatusLine(
              icon: Icons.check_circle,
              color: context.rw.upText,
              text: l.rcConnectedTo(s.rcProjects.single.name),
            )
          else if (s.rcProjects.length > 1)
            StatusLine(icon: Icons.check_circle, color: context.rw.upText, text: rcProjectsLabel(l, s.rcProjects)!),
          for (final p in s.rcProjects)
            Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: ProjectLabel(p, size: 32)),
        ],
        primary: s.rcProjects.isNotEmpty
            ? (l.next, () => setState(() => _step = _Step.adMob), const ValueKey('onb-next'))
            : (
                l.connect,
                () async {
                  final ok = await openRcConnect(context);
                  if (ok == true && mounted) setState(() => _step = _Step.adMob);
                },
                const ValueKey('onb-rc-connect'),
              ),
        secondary: s.rcProjects.isNotEmpty
            ? (l.rcAddAnotherProject, () => openRcConnect(context), const ValueKey('onb-rc-add'))
            : (l.skip, () => setState(() => _step = _Step.adMob), const ValueKey('onb-skip')),
      ),
      _Step.adMob => _Page(
        key: const ValueKey('onb-admob'),
        hero: Icon(Icons.campaign_outlined, size: 72, color: context.rw.adText),
        title: l.admobConnectTitle,
        text: l.onboardingAdBody,
        primary: s.adMob != null
            ? (l.done, _finish, const ValueKey('onb-done'))
            : (
                l.connect,
                () async {
                  final ok = await openAdMobConnect(context);
                  if (ok == true && mounted) await _finish();
                },
                const ValueKey('onb-admob-connect'),
              ),
        secondary: s.adMob != null ? null : (l.skip, _finish, const ValueKey('onb-skip')),
      ),
      _Step.needOne => _Page(
        key: const ValueKey('onb-need-one'),
        hero: Icon(Icons.info_outline, size: 72, color: context.rw.text2),
        title: l.onboardingNeedOne,
        text: '',
        primary: (l.demoStart, _startDemo, const ValueKey('onb-demo')),
        secondary: (l.connect, () => setState(() => _step = _Step.revenueCat), const ValueKey('onb-restart')),
      ),
    };
    return PopScope(
      canPop: _step == _Step.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = _Step.welcome);
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: body),
        ),
      ),
    );
  }
}

typedef _Action = (String label, VoidCallback onTap, Key key);

class _Page extends StatelessWidget {
  const _Page({
    super.key,
    required this.hero,
    required this.title,
    required this.text,
    required this.primary,
    this.secondary,
    this.extra = const [],
  });

  final Widget hero;
  final String title;
  final String text;
  final _Action primary;
  final _Action? secondary;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight - 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(child: hero),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(title, style: t.headlineSmall, textAlign: TextAlign.center),
              ),
              if (text.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  text,
                  style: t.bodyLarge?.copyWith(color: context.rw.text2),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              ...extra,
              const SizedBox(height: 24),
              FilledButton(key: primary.$3, onPressed: primary.$2, child: Text(primary.$1)),
              if (secondary != null) ...[
                const SizedBox(height: 8),
                OutlinedButton(key: secondary!.$3, onPressed: secondary!.$2, child: Text(secondary!.$1)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LegalLinks extends StatelessWidget {
  const _LegalLinks();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget link(String label, String url) => TextButton(
      onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Text(label),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        if (privacyPolicyUrl.isNotEmpty) link(l.privacyPolicy, privacyPolicyUrl),
        if (termsUrl.isNotEmpty) link(l.terms, termsUrl),
      ],
    );
  }
}
