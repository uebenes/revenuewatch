import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/core/theme.dart';
import 'package:revenuewatch/l10n/generated/app_localizations.dart';

/// Baustein-Test im neuen Theme (hell/dunkel) mit deutscher Lokalisierung.
Widget themed(
  Widget child, {
  Brightness brightness = Brightness.dark,
  Locale locale = const Locale('de'),
  bool demo = false,
  List<Override> overrides = const [],
  bool scroll = true,
  AppSettings? settings,
}) => ProviderScope(
  overrides: [
    initialSettingsProvider.overrideWithValue(settings ?? AppSettings(demoMode: demo)),
    ...overrides,
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(brightness),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: GlassBackground(
      child: Scaffold(
        body: SafeArea(
          child: scroll ? ListView(padding: const EdgeInsets.all(16), children: [child]) : child,
        ),
      ),
    ),
  ),
);
