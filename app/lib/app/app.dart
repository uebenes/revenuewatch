/// Wurzel-Widget: Theme, Lokalisierung, Textskalierung, Shell.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/locale.dart';
import '../core/theme.dart';
import '../features/lock/app_lock.dart';
import '../features/onboarding/onboarding.dart';
import '../features/premium/premium.dart';
import '../features/rating/rating_service.dart';
import '../l10n/generated/app_localizations.dart';
import 'providers.dart';
import 'shell.dart';

/// Aufgelöste App-Sprache (manuelle Wahl vor System, Fallback Englisch).
Locale effectiveLocale(String? manualTag, List<Locale> systemLocales) {
  final resolved = resolveAppLocale(manualTag: manualTag, systemLocales: systemLocales);
  return AppLocalizations.supportedLocales.contains(resolved) ? resolved : const Locale('en');
}

class RevenueWatchApp extends ConsumerStatefulWidget {
  const RevenueWatchApp({super.key, required this.tabBuilder, this.home, this.onboarding = false});

  final TabBuilder tabBuilder;

  /// Onboarding beim ersten Start zeigen (in der App an, in Widget-Tests
  /// standardmäßig aus, damit diese direkt die Bereiche prüfen).
  final bool onboarding;

  /// Optional abweichender Startbildschirm (z. B. Onboarding, Sperre).
  final Widget? home;

  @override
  ConsumerState<RevenueWatchApp> createState() => _RevenueWatchAppState();
}

class _RevenueWatchAppState extends ConsumerState<RevenueWatchApp> with WidgetsBindingObserver {
  late List<Locale> _system = WidgetsBinding.instance.platformDispatcher.locales;
  late bool _onboarding = needsOnboarding(ref.read(settingsProvider));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _countSession();
      if (mounted) unawaited(ref.read(premiumServiceProvider).start());
    });
  }

  void _countSession() {
    if (mounted) unawaited(ref.read(ratingServiceProvider).sessionStarted());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _countSession();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    setState(() => _system = locales ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final manual = ref.watch(settingsProvider.select((s) => s.localeTag));
    final locale = effectiveLocale(manual, _system);
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    // Einmal entschieden, bleibt das Onboarding bis zum Abschluss sichtbar –
    // auch wenn währenddessen schon eine Quelle verbunden wurde.
    ref.listen(settingsProvider, (_, next) {
      if (next.onboardingDone && _onboarding) setState(() => _onboarding = false);
      if (!_onboarding && needsOnboarding(next)) setState(() => _onboarding = true); // nach „Alle Daten löschen“
    });
    final showOnboarding = _onboarding;
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        // Textskalierung bis 200 % unterstützen, darüber begrenzen.
        Widget content = GlassBackground(child: AppLockGate(child: child!));
        // Bewegung reduzieren: Detailseiten ohne Übergangsanimation.
        if (mq.disableAnimations) {
          final theme = Theme.of(context);
          content = Theme(
            data: theme.copyWith(
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: {
                  TargetPlatform.android: _NoTransition(),
                  TargetPlatform.iOS: _NoTransition(),
                  TargetPlatform.linux: _NoTransition(),
                  TargetPlatform.macOS: _NoTransition(),
                  TargetPlatform.windows: _NoTransition(),
                  TargetPlatform.fuchsia: _NoTransition(),
                },
              ),
            ),
            child: content,
          );
        }
        return MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 2)),
          child: content,
        );
      },
      themeAnimationDuration: MediaQuery.maybeDisableAnimationsOf(context) ?? false
          ? Duration.zero
          : kThemeAnimationDuration,
      home:
          widget.home ??
          (widget.onboarding && showOnboarding ? const OnboardingFlow() : AppShell(tabBuilder: widget.tabBuilder)),
    );
  }
}

class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
