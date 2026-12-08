/// Locale-Auflösung (localization, design.md D11).
library;

import 'dart:ui';

/// Die zwölf unterstützten Sprachen in der Reihenfolge der Sprachauswahl.
const supportedAppLocales = <Locale>[
  Locale('de'),
  Locale('en'),
  Locale('fr'),
  Locale('es'),
  Locale('pt', 'BR'),
  Locale('it'),
  Locale('nl'),
  Locale('pl'),
  Locale('tr'),
  Locale('ja'),
  Locale('ko'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
];

const _fallback = Locale('en');

const _traditionalRegions = {'TW', 'HK', 'MO'};

/// Bildet eine Gerätesprache auf eine unterstützte Sprache ab oder null.
Locale? matchSupported(Locale l) {
  switch (l.languageCode) {
    case 'pt':
      return const Locale('pt', 'BR');
    case 'zh':
      final script = l.scriptCode;
      if (script == 'Hant') return null;
      if (script == null && _traditionalRegions.contains(l.countryCode)) return null;
      return const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
  }
  for (final s in supportedAppLocales) {
    if (s.languageCode == l.languageCode) return s;
  }
  return null;
}

/// Wählt die App-Sprache: manuelle Wahl vor Systemsprachen, sonst Englisch.
Locale resolveAppLocale({String? manualTag, List<Locale> systemLocales = const []}) {
  if (manualTag != null) {
    final manual = localeFromTag(manualTag);
    if (manual != null) {
      final m = matchSupported(manual);
      if (m != null) return m;
    }
  }
  for (final l in systemLocales) {
    final m = matchSupported(l);
    if (m != null) return m;
  }
  return _fallback;
}

/// Tag-Darstellung zum Speichern („pt_BR“, „zh_Hans“).
String localeTag(Locale l) => [l.languageCode, l.scriptCode, l.countryCode].whereType<String>().join('_');

Locale? localeFromTag(String tag) {
  final parts = tag.replaceAll('-', '_').split('_').where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return null;
  String? script;
  String? country;
  for (final p in parts.skip(1)) {
    if (p.length == 4) {
      script = p[0].toUpperCase() + p.substring(1).toLowerCase();
    } else {
      country = p.toUpperCase();
    }
  }
  return Locale.fromSubtags(languageCode: parts.first.toLowerCase(), scriptCode: script, countryCode: country);
}

/// Name einer Sprache in ihrer eigenen Sprache (für die Sprachauswahl).
String nativeLanguageName(Locale l) => switch (localeTag(l)) {
  'de' => 'Deutsch',
  'en' => 'English',
  'fr' => 'Français',
  'es' => 'Español',
  'pt_BR' => 'Português (Brasil)',
  'it' => 'Italiano',
  'nl' => 'Nederlands',
  'pl' => 'Polski',
  'tr' => 'Türkçe',
  'ja' => '日本語',
  'ko' => '한국어',
  'zh_Hans' => '简体中文',
  _ => localeTag(l),
};

/// intl-Locale-Name für Formatierer.
String intlLocaleName(Locale l) => switch (localeTag(l)) {
  'pt_BR' => 'pt_BR',
  'zh_Hans' => 'zh_CN',
  final t => t,
};
