/// Wurzel-Widget: Theme, Lokalisierung, Textskalierung, Shell.
library;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/locale.dart';
import '../core/theme.dart';
import '../l10n/generated/app_localizations.dart';
import 'providers.dart';
import 'shell.dart';

/// Aufgelöste App-Sprache (manuelle Wahl vor System, Fallback Englisch).
Locale effectiveLocale(String? manualTag, List<Locale> systemLocales) {
  final resolved = resolveAppLocale(manualTag: manualTag, systemLocales: systemLocales);
  return AppLocalizations.supportedLocales.contains(resolved) ? resolved : const Locale('en');
}

class RevenueWatchApp extends ConsumerStatefulWidget {
  const RevenueWatchApp({super.key, required this.tabBuilder, this.home});

  final TabBuilder tabBuilder;

  /// Optional abweichender Startbildschirm (z. B. Onboarding, Sperre).
  final Widget? home;

  @override
  ConsumerState<RevenueWatchApp> createState() => _RevenueWatchAppState();
}

class _RevenueWatchAppState extends ConsumerState<RevenueWatchApp> with WidgetsBindingObserver {
  late List<Locale> _system = WidgetsBinding.instance.platformDispatcher.locales;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      darkTheme: buildTheme(),
      themeMode: ThemeMode.dark,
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
        return MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 2)),
          child: GlassBackground(child: child!),
        );
      },
      themeAnimationDuration: MediaQuery.maybeDisableAnimationsOf(context) ?? false
          ? Duration.zero
          : kThemeAnimationDuration,
      home: widget.home ?? AppShell(tabBuilder: widget.tabBuilder),
    );
  }
}
