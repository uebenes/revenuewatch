// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transaktionen';

  @override
  String get tabSettings => 'Einstellungen';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Demo-Modus – synthetische Daten';

  @override
  String notConnectedTitle(Object source) {
    return '$source nicht verbunden';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Verbinde $source, um deine Zahlen hier zu sehen.';
  }

  @override
  String get connect => 'Verbinden';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get close => 'Schließen';

  @override
  String get next => 'Weiter';

  @override
  String get skip => 'Überspringen';

  @override
  String get done => 'Fertig';

  @override
  String asOf(Object time) {
    return 'Stand: $time';
  }

  @override
  String get staleHint => 'Aktualisierung fehlgeschlagen – letzter gespeicherter Stand';

  @override
  String get never => 'nie';

  @override
  String get loading => 'Wird geladen …';

  @override
  String get notAvailable => 'nicht verfügbar';

  @override
  String get unknownValue => 'unbekannt';

  @override
  String get provisional => 'vorläufig';

  @override
  String get incomplete => 'unvollständig';

  @override
  String get noData => 'Keine Daten für diesen Zeitraum';

  @override
  String get periodLabel => 'Zeitraum';

  @override
  String get resolutionLabel => 'Auflösung';

  @override
  String get periodCurrentMonth => 'Laufender Monat bis gestern';

  @override
  String get periodLastMonth => 'Letzter Monat';

  @override
  String get periodDays30 => 'Letzte 30 Tage';

  @override
  String get periodDays90 => 'Letzte 90 Tage';

  @override
  String periodMonths(int count) {
    return 'Letzte $count Monate';
  }

  @override
  String get resolutionDay => 'Tag';

  @override
  String get resolutionWeek => 'Woche';

  @override
  String get resolutionMonth => 'Monat';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Bruttoumsatz';

  @override
  String get metricNet => 'Netto (Modell)';

  @override
  String get metricNewCustomers => 'Neue Kunden';

  @override
  String get metricActiveCustomers => 'Aktive Kunden';

  @override
  String get metricMrr => 'Monatlich wiederkehrender Umsatz (MRR)';

  @override
  String get metricArr => 'Jährlich wiederkehrender Umsatz (ARR)';

  @override
  String get metricSubscriptions => 'Aktive zahlende Abos';

  @override
  String get metricChurn => 'Churn-Rate';

  @override
  String get metricArpu => 'Umsatz pro Nutzer';

  @override
  String get descGross => 'Abo- und Kaufumsatz nach Erstattungen in der Berichtswährung, wie von RevenueCat gemeldet.';

  @override
  String get descNet =>
      'Schätzung: Brutto ÷ (1 + USt.) × (1 − Store-Gebühr) mit deinen gespeicherten Prozentsätzen. Keine Auszahlung und keine Steuerberatung.';

  @override
  String get descNewCustomers =>
      'Neu erfasste RevenueCat-Kunden nach Kohortendatum. Keine Installationen und nicht nur zahlende Nutzer.';

  @override
  String get descActiveCustomers =>
      'Eindeutige Kunden mit RevenueCat-SDK-Aktivität je Tag, unabhängig vom Kauf. Nur die letzten 28 abgeschlossenen Tage sind zuverlässig verfügbar.';

  @override
  String get descMrr =>
      'Wiederkehrender Abo-Umsatz am Ende jeder Periode, auf einen Monat umgerechnet: Ein Jahresabo zählt mit einem Zwölftel. Einmalkäufe sind nicht enthalten. Brutto, vor Abzug von Umsatzsteuer und Store-Gebühr. Bestandswert – nie über Perioden summiert.';

  @override
  String get descArr =>
      'MRR × 12: rechnet den aktuellen monatlich wiederkehrenden Umsatz auf ein Jahr hoch. Eine Hochrechnung, keine Prognose. Brutto, vor Abzug von Umsatzsteuer und Store-Gebühr. Bestandswert – nie über Perioden summiert.';

  @override
  String get descSubscriptions =>
      'Aktive zahlende Abos am Ende jeder Periode. Bestandswert; gekündigte Abos bleiben bis zum Zugangsende aktiv.';

  @override
  String get descChurn =>
      'Netto-Verlust zahlender Abos ÷ aktive Abos zu Periodenbeginn × 100. Native RevenueCat-Rate je Tag, Woche oder Monat – nie ein Mittel aus Tagesraten.';

  @override
  String get descArpu =>
      '30-Tage-ARPU nach Neukundenkohorten: Umsatz an Tag 0–30 je neuem Kunden. Unreife Kohorten sind ausgeschlossen.';

  @override
  String get metricAdRevenue => 'Werbeeinnahmen';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Impressionen';

  @override
  String get metricRequests => 'Anzeigenanfragen';

  @override
  String get metricMatchRate => 'Match Rate';

  @override
  String get metricShowRate => 'Show Rate';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Einnahmen Android';

  @override
  String get metricIosRevenue => 'Einnahmen iOS';

  @override
  String get descAdRevenue =>
      'Geschätzte AdMob-Einnahmen der ausgewählten Apps. Keine Store-Gebühren oder USt.-Abzüge.';

  @override
  String get descEcpm =>
      'Einnahmen je 1.000 Impressionen, berechnet aus den Summen des Zeitraums (nach Impressionen gewichtet).';

  @override
  String get descImpressions => 'Tatsächlich ausgelieferte Anzeigenimpressionen.';

  @override
  String get descRequests => 'Anzahl der Anzeigenanfragen.';

  @override
  String get descMatchRate =>
      'Passende Anfragen ÷ Anzeigenanfragen × 100, berechnet aus Summen – nie ein Mittel aus Quoten.';

  @override
  String get descShowRate => 'Impressionen ÷ passende Anfragen × 100.';

  @override
  String get descCtr => 'Klicks ÷ Impressionen × 100.';

  @override
  String get descAndroidRevenue => 'Geschätzte AdMob-Einnahmen der ausgewählten Android-Apps.';

  @override
  String get descIosRevenue => 'Geschätzte AdMob-Einnahmen der ausgewählten iOS-Apps.';

  @override
  String get metricInfo => 'Zu dieser Kennzahl';

  @override
  String get window28 => '28-Tage-Fenster';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unvollständige Perioden ausgeschlossen',
      one: '1 unvollständige Periode ausgeschlossen',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Die Kurve konnte nicht geladen werden.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, $start bis $end. Minimum $min, Maximum $max, letzter Wert $last.';
  }

  @override
  String get exportCsv => 'CSV exportieren';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Modell · USt. $vat % · Store-Gebühr $fee %';
  }

  @override
  String get netModelDisclaimer => 'Schätzung – keine Auszahlung und keine Steuerberatung.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected von $total Apps';
  }

  @override
  String get admobDelay => 'AdMob-Daten liegen mit einigen Stunden Verzögerung vor; die letzten Tage sind vorläufig.';

  @override
  String admobTimezone(Object tz) {
    return 'Berichtstage in $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Historie wird geladen … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Letzter vollständiger Tag: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob hat Beträge in $currency statt in der Berichtswährung geliefert.';
  }

  @override
  String get newAppsHint => 'Neue Apps in deinem AdMob-Konto sind noch nicht einbezogen.';

  @override
  String historyUnavailable(Object date) {
    return 'Vor dem $date sind keine Daten verfügbar';
  }

  @override
  String get mixedBasisHint =>
      'Gesamt = gebuchter Abo-Umsatz + geschätzte Werbeeinnahmen. Gemischte Basis, keine Auszahlung.';

  @override
  String tzHint(Object tz) {
    return 'AdMob-Tage in $tz, RevenueCat-Tage in UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'AdMob-Beträge liegen in $adCurrency, Abos in $rcCurrency vor – es wird keine Summe gebildet.';
  }

  @override
  String get basisGross => 'Brutto';

  @override
  String get basisNet => 'Netto-Modell';

  @override
  String get firstLoad => 'Deine Daten werden zum ersten Mal geladen …';

  @override
  String txCoverageComplete(Object time) {
    return 'Vollständig geprüft · $time';
  }

  @override
  String get txCoveragePartial => 'Historie noch nicht vollständig geprüft – wird im Hintergrund ergänzt';

  @override
  String txScanProgress(Object count) {
    return 'Historie wird im Hintergrund vervollständigt · $count Kunden geprüft';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Historie wird im Hintergrund vervollständigt · $count zahlende Kunden geprüft';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Zahlende Kunden werden aktualisiert · $done von $total';
  }

  @override
  String get txTodayProgress => 'Heutige Käufe werden geladen';

  @override
  String get syncRunning => 'Synchronisiert …';

  @override
  String get filterToday => 'Heute';

  @override
  String get filter7 => '7 Tage';

  @override
  String get filter30 => '30 Tage';

  @override
  String get filterAllStores => 'Alle Stores';

  @override
  String get filterAllTypes => 'Alle Typen';

  @override
  String get filterAllCountries => 'Alle Länder';

  @override
  String get searchHint => 'Produkt, Kunde oder Transaktions-ID';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Zahlungen', one: '1 Zahlung');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Zahlungen', one: '1 Zahlung');
    return '$_temp0 insgesamt · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'Keine Transaktionen für diesen Filter';

  @override
  String get loadMore => 'Mehr laden';

  @override
  String get eventRenewal => 'Verlängerung';

  @override
  String get eventInitial => 'Erstkauf';

  @override
  String get eventOneTime => 'Einmalkauf';

  @override
  String get eventChange => 'Produktwechsel';

  @override
  String get eventRefund => 'Erstattung';

  @override
  String get eventUnknown => 'Unbekannt';

  @override
  String get statusPaid => 'Bezahlt';

  @override
  String get statusRefunded => 'Erstattet';

  @override
  String get statusUnknown => 'Status unbekannt';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Anderer Store';

  @override
  String get txDetailTitle => 'Transaktion';

  @override
  String get txIdentifiers => 'Kennungen';

  @override
  String get txId => 'Transaktions-ID';

  @override
  String get txCustomer => 'Kunde (pseudonymisiert)';

  @override
  String get txProduct => 'Produkt';

  @override
  String get txSubscription => 'Abo-ID';

  @override
  String get txPurchasedAt => 'Gekauft';

  @override
  String get txExpiresAt => 'Läuft ab';

  @override
  String get txCountry => 'Land';

  @override
  String get txComponents => 'Anbieterbeträge (Originalwährung)';

  @override
  String get txGross => 'Brutto';

  @override
  String get txTax => 'Steuer';

  @override
  String get txCommission => 'Provision';

  @override
  String get txProceeds => 'Erlös';

  @override
  String get txNetModel => 'Netto-Modell';

  @override
  String get txNetModelUnavailable => 'Nur für Beträge in der Berichtswährung';

  @override
  String get txSubscriptionState => 'Abo (aktueller Stand)';

  @override
  String get txSubStatus => 'Status';

  @override
  String get txAutoRenew => 'Automatische Verlängerung';

  @override
  String get txAccess => 'Gewährt Zugang';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String txIndexAsOf(Object time) {
    return 'Index-Stand: $time';
  }

  @override
  String get settingsAbout => 'Über';

  @override
  String get rcConnectTitle => 'RevenueCat verbinden';

  @override
  String get rcKeyLabel => 'Secret-API-Key (v2)';

  @override
  String get rcGuide =>
      'Öffne in RevenueCat Projekteinstellungen → API keys und lege einen neuen Secret-Key (API v2) nur mit Lesezugriff auf Charts & Metrics, Kundeninformationen und Audiences und Projektkonfiguration an. Der Key wird nur im sicheren Speicher deines Geräts abgelegt und nur an api.revenuecat.com gesendet. Ein Key gehört zu genau einem Projekt: Lege für jedes weitere Projekt einen eigenen Key an.';

  @override
  String get rcKeyEmpty => 'Bitte einen Key eingeben.';

  @override
  String get rcKeyPublic => 'Das ist ein öffentlicher SDK-Key. RevenueWatch benötigt einen Secret-API-Key (v2).';

  @override
  String get rcKeyFormat => 'Das sieht nicht nach einem Secret-API-Key (v2) aus.';

  @override
  String get rcKeyInvalid => 'Key ungültig oder ohne Berechtigung';

  @override
  String get rcNoProjects => 'Mit diesem Key ist kein Projekt zugänglich.';

  @override
  String get rcChooseProject => 'Projekt wählen';

  @override
  String get rcAudienceHint =>
      'Diesem Key fehlt die Leseberechtigung für Audiences. Die Transaktionen werden trotzdem ergänzt, mit Audiences-Leserechten aber deutlich schneller.';

  @override
  String get txAudienceHint =>
      'Mit Audiences-Leserechten für den RevenueCat-Key wäre die Vervollständigung deutlich schneller.';

  @override
  String get rcCheck => 'Key prüfen';

  @override
  String get rcDisconnect => 'RevenueCat trennen';

  @override
  String get rcDisconnectBody =>
      'Die Keys aller Projekte werden entfernt. Sollen die gecachten RevenueCat-Daten und der Transaktionsindex aller Projekte als historischer Stand erhalten bleiben?';

  @override
  String get disconnectKeep => 'Daten behalten';

  @override
  String get disconnectDelete => 'Daten löschen';

  @override
  String get historicalBadge => 'Getrennt – historischer Stand';

  @override
  String get rcReauth => 'Key ungültig – erneut verbinden';

  @override
  String get reconnect => 'Erneut verbinden';

  @override
  String get project => 'Projekt';

  @override
  String get apiKey => 'API-Key';

  @override
  String get reportCurrency => 'Berichtswährung';

  @override
  String get admobConnectTitle => 'AdMob verbinden';

  @override
  String get admobConnectBody =>
      'Melde dich mit Google an und erlaube den lesenden Zugriff auf AdMob-Berichte. In RevenueWatch wird kein Passwort eingegeben.';

  @override
  String get admobScopeDenied => 'Der Zugriff auf AdMob-Berichte ist nötig, um deine Werbeeinnahmen zu zeigen.';

  @override
  String get admobNoAccount => 'Kein AdMob-Konto für dieses Google-Konto gefunden';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Publisher $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Einbezogene Apps';

  @override
  String get admobMinOneApp => 'Mindestens eine App auswählen';

  @override
  String get admobPermissionMissing => 'Berechtigung fehlt';

  @override
  String get admobReauth => 'AdMob-Zugriff abgelaufen – erneut verbinden';

  @override
  String admobAccountSwitch(Object id) {
    return 'Dieses Google-Konto gehört zu einem anderen AdMob-Konto ($id). Bisherige AdMob-Daten ersetzen?';
  }

  @override
  String get admobReplace => 'Daten ersetzen';

  @override
  String get admobLocalDisconnect => 'Lokal getrennt – Widerruf bei Google nicht bestätigt';

  @override
  String get googlePermissions => 'Google-Kontoberechtigungen öffnen';

  @override
  String get admobDisconnect => 'AdMob trennen';

  @override
  String get admobDisconnectBody =>
      'Der Zugriff wird bei Google widerrufen. Sollen die gecachten AdMob-Daten als historischer Stand erhalten bleiben?';

  @override
  String get publisherId => 'Publisher-ID';

  @override
  String get currency => 'Währung';

  @override
  String get timezone => 'Zeitzone';

  @override
  String get lastFetch => 'Letzter Abruf';

  @override
  String lastError(Object kind, Object time) {
    return 'Letzter Fehler: $kind, $time';
  }

  @override
  String get statusConnected => 'Verbunden';

  @override
  String get statusNotConnected => 'Nicht verbunden';

  @override
  String get errAuth => 'Autorisierung';

  @override
  String get errForbidden => 'Berechtigung';

  @override
  String get errRateLimit => 'Vorübergehend zu viele Anfragen';

  @override
  String get errNetwork => 'Netzwerk';

  @override
  String get errServer => 'Server';

  @override
  String get errInvalid => 'Ungültige Antwort';

  @override
  String get errUnknown => 'Unbekannt';

  @override
  String get netModelTitle => 'Netto-Modell';

  @override
  String get vatLabel => 'Umsatzsteuer (%)';

  @override
  String get feeLabel => 'Store-Gebühr (%)';

  @override
  String get invalidPercent => 'Wert zwischen 0 und 100 eingeben';

  @override
  String get language => 'Sprache';

  @override
  String get systemLanguage => 'Systemsprache';

  @override
  String get backgroundRefresh => 'Hintergrund-Aktualisierung';

  @override
  String get appLock => 'App-Sperre';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get terms => 'Nutzungsbedingungen';

  @override
  String get deleteAll => 'Alle lokalen Daten löschen';

  @override
  String get deleteAllBody =>
      'Entfernt Cache, Transaktionsindex, Sync-Zustände und alle Zugangsdaten. Premium bleibt aktiv.';

  @override
  String get demoStart => 'Demo ansehen';

  @override
  String get demoEnd => 'Echte Daten verbinden';

  @override
  String get demoActive => 'Demo-Modus ist aktiv';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Werbung entfernen';

  @override
  String get rateApp => 'App bewerten';

  @override
  String get sendFeedback => 'Feedback senden';

  @override
  String get adPrivacyOptions => 'Datenschutzoptionen für Werbung';

  @override
  String get welcomeTitle => 'Alle App-Umsätze auf einen Blick';

  @override
  String get welcomeBody =>
      'Abos aus RevenueCat und Werbeeinnahmen aus AdMob – gemeinsam, nur lesend und offline nutzbar.';

  @override
  String get noBackend => 'Kein eigenes Backend – deine Daten bleiben auf deinem Gerät.';

  @override
  String get onboardingRcBody => 'Verbinde dein RevenueCat-Projekt mit einem Secret-Key mit Leserechten.';

  @override
  String get onboardingAdBody => 'Verbinde dein AdMob-Konto über die Google-Anmeldung.';

  @override
  String get onboardingNeedOne => 'Verbinde mindestens eine Quelle oder sieh dir die Demo an.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'Einmaliger Kauf, gilt dauerhaft. Entfernt alle Werbung und unterstützt die Weiterentwicklung. Alle Funktionen bleiben kostenlos.';

  @override
  String buy(Object price) {
    return 'Für $price kaufen';
  }

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get purchasePending => 'Kauf ausstehend';

  @override
  String get purchaseThanks => 'Danke! Premium ist aktiv.';

  @override
  String get nothingToRestore => 'Kein Kauf gefunden';

  @override
  String get purchaseError => 'Der Kauf konnte nicht abgeschlossen werden. Bitte später erneut versuchen.';

  @override
  String get premiumActive => 'Premium aktiv – danke!';

  @override
  String get priceUnavailable => 'Preis derzeit nicht verfügbar';

  @override
  String get lockedTitle => 'RevenueWatch ist gesperrt';

  @override
  String get unlock => 'Entsperren';

  @override
  String get unlockReason => 'Entsperren, um deine Umsätze zu sehen';

  @override
  String get feedbackSubject => 'RevenueWatch-Feedback';

  @override
  String get networkError => 'Keine Verbindung zum Server. Bitte erneut versuchen.';

  @override
  String get showKey => 'Key anzeigen';

  @override
  String get hideKey => 'Key verbergen';

  @override
  String get paste => 'Einfügen';

  @override
  String rcConnectedTo(String project) {
    return 'Verbunden mit $project';
  }

  @override
  String get confirm => 'Bestätigen';

  @override
  String get admobSignIn => 'Mit Google anmelden';

  @override
  String get admobChooseAccount => 'AdMob-Konto';

  @override
  String get admobNoApps => 'In diesem AdMob-Konto gibt es noch keine Apps.';

  @override
  String get admobAuthFailed => 'Die Google-Anmeldung ist fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get admobFirstReport => 'Erster Bericht wird geladen …';

  @override
  String get admobPermissionMissingBody =>
      'Die Google-Anmeldung hat geklappt, aber AdMob verweigert den Zugriff auf die Berichte. Prüfe, ob dieses Google-Konto Zugriff auf das AdMob-Konto hat.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => 'Einbezogene Apps';

  @override
  String get lastCompleteDayLabel => 'Letzter vollständiger Tag';

  @override
  String get newBadge => 'Neu';

  @override
  String get disconnected => 'Getrennt';

  @override
  String get googleNotConfigured => 'Die Google-Anmeldung ist in diesem Build nicht eingerichtet (Client-ID fehlt).';

  @override
  String get saved => 'Gespeichert';

  @override
  String get filterCurrentMonth => 'Laufender Monat';

  @override
  String get txNotFound => 'Diese Transaktion ist nicht mehr im Index.';

  @override
  String get txStore => 'Store';

  @override
  String get txType => 'Ereignistyp';

  @override
  String get txPaymentStatus => 'Zahlungsstatus';

  @override
  String get txAmount => 'Betrag';

  @override
  String get txReportAmount => 'Betrag in Berichtswährung';

  @override
  String get appearance => 'Erscheinungsbild';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Hell';

  @override
  String get appearanceDark => 'Dunkel';

  @override
  String deltaUp(String value) {
    return 'Anstieg um $value';
  }

  @override
  String deltaDown(String value) {
    return 'Rückgang um $value';
  }

  @override
  String deltaFlat(String value) {
    return 'Unverändert ($value)';
  }

  @override
  String get deltaNoBase => 'Kein Vergleichswert';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Vergleich nicht verfügbar';

  @override
  String get periodDays7 => 'Letzte 7 Tage';

  @override
  String get tabOverview => 'Übersicht';

  @override
  String metaUpdated(String time) {
    return 'Aktualisiert $time';
  }

  @override
  String metaStale(String time) {
    return 'Veraltet · Stand $time';
  }

  @override
  String metaOffline(String time) {
    return 'Offline · Stand $time';
  }

  @override
  String get metaUpdating => 'Wird aktualisiert …';

  @override
  String get cardToday => 'Heute';

  @override
  String get cardYesterday => 'Gestern';

  @override
  String get cardThisMonth => 'Dieser Monat';

  @override
  String get cardThisYear => 'Dieses Jahr';

  @override
  String get cardLastYear => 'Letztes Jahr';

  @override
  String get cmpSameWeekday => 'ggü. gleichem Tag Vorwoche';

  @override
  String get cmpPrev7 => 'ggü. 7 Tagen davor';

  @override
  String get cmpPrevMonthSame => 'ggü. gleichem Zeitraum Vormonat';

  @override
  String get cmpPrevMonth => 'ggü. vorletztem Monat';

  @override
  String get cmpPrevYearSame => 'ggü. gleichem Zeitraum Vorjahr';

  @override
  String get cmpPrevYear => 'ggü. vorletztem Jahr';

  @override
  String get sectionPeriods => 'Zeiträume';

  @override
  String todayAsOf(String time) {
    return 'Stand $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count Käufe in anderer Währung',
      one: '+ 1 Kauf in anderer Währung',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'Zu diesen Zahlen';

  @override
  String todayTzShort(String tz) {
    return 'AdMob-Tag in $tz';
  }

  @override
  String get kpiCurrent => 'aktuell';

  @override
  String get kpiCurrentGross => 'Aktuell · brutto';

  @override
  String kpiDataUntil(String date) {
    return 'Stand bis $date';
  }

  @override
  String get windowLast28 => 'Letzte 28 Tage';

  @override
  String get windowArpu30 => '30-Tage-ARPU';

  @override
  String get kpiLoadError => 'Konnte nicht geladen werden';

  @override
  String get legendPeriod => 'Zeitraum';

  @override
  String get previousPeriod => 'Vorperiode';

  @override
  String get statSum => 'Summe';

  @override
  String statAverage(String unit) {
    return 'Ø je $unit';
  }

  @override
  String get statMax => 'Maximum';

  @override
  String get statMin => 'Minimum';

  @override
  String get statLast => 'Letzter Wert';

  @override
  String get basisLabel => 'Basis';

  @override
  String get filterLabel => 'Filter';

  @override
  String get compareLabel => 'Vergleich';

  @override
  String get filterAllProducts => 'Alle Produkte';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return 'vor $n Min';
  }

  @override
  String relHours(int n) {
    return 'vor $n Std';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'vor $n Tagen', one: 'vor 1 Tag');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Status';

  @override
  String get filterAllStatuses => 'Alle Status';

  @override
  String txRowSemantics(
    String product,
    String amount,
    String status,
    String type,
    String store,
    String country,
    String time,
  ) {
    return '$product, $amount, $status, $type, $store, Land $country, $time';
  }

  @override
  String get tabAnalysis => 'Analyse';

  @override
  String adTodayProvisional(String tz) {
    return 'Vorläufig · Kontozeit $tz';
  }

  @override
  String get metricClicks => 'Klicks';

  @override
  String get metricMatched => 'Passende Anfragen';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => 'Nach App';

  @override
  String get filterApp => 'App';

  @override
  String get filterPlatform => 'Plattform';

  @override
  String get filterAll => 'Alle';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app: $amount, $share der Einnahmen';
  }

  @override
  String get settingsDataSources => 'Datenquellen';

  @override
  String get settingsPresentation => 'Darstellung';

  @override
  String get settingsSecurity => 'Sicherheit';

  @override
  String get settingsData => 'Daten';

  @override
  String get customersOpen => 'Kunden';

  @override
  String get customersTitle => 'Kunden';

  @override
  String get customerStateActive => 'Aktiv';

  @override
  String get customerStateCancelled => 'Gekündigt – läuft noch';

  @override
  String get customerStateBillingIssue => 'Zahlungsproblem';

  @override
  String get customerStatePaused => 'Pausiert';

  @override
  String get customerStateExpired => 'Abgelaufen';

  @override
  String get customerStateOneTime => 'Nur Einmalkauf';

  @override
  String get customerTrial => 'Testphase';

  @override
  String get customerWithAccess => 'mit Zugang';

  @override
  String get customerWithoutAccess => 'ohne Zugang';

  @override
  String get customerEndingSoon => 'Endet in 7 Tagen';

  @override
  String get customerReasonVoluntary => 'freiwillig';

  @override
  String get customerReasonBillingError => 'Zahlungsfehler';

  @override
  String get customerReasonUnknown => 'Grund unbekannt';

  @override
  String customerExpiredReason(String reason) {
    return 'Abgelaufen – $reason';
  }

  @override
  String customerUntil(String date) {
    return 'bis $date';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Kunden werden geladen: $done von $total';
  }

  @override
  String get customersLoadingHint => 'Die Zahlen erscheinen, sobald alle zahlenden Kunden geprüft sind.';

  @override
  String get customersEmpty => 'Keine Kunden für diese Filter.';

  @override
  String get customerFilterState => 'Zustand';

  @override
  String get customerFilterAllStates => 'Alle Zustände';

  @override
  String get customerSort => 'Sortierung';

  @override
  String get customerSortRevenue => 'Umsatz';

  @override
  String get customerSortActiveTime => 'Aktive Zeit';

  @override
  String get customerSortLastPurchase => 'Letzter Kauf';

  @override
  String get customerSortEndsAt => 'Nächstes Ablaufdatum';

  @override
  String get customerSearchHint => 'Kunden-ID suchen';

  @override
  String customersCount(String count) {
    return '$count Kunden';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Beendet: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Aktive Zeit: $range';
  }

  @override
  String get customerFilterClear => 'Filter entfernen';

  @override
  String customerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Tage', one: '1 Tag');
    return '$_temp0';
  }

  @override
  String customerMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Monate', one: '1 Monat');
    return '$_temp0';
  }

  @override
  String get customersReasonsTitle => 'Warum Abos endeten';

  @override
  String get customersActiveTitle => 'Aktive Zeit der Kunden';

  @override
  String get customerBucketUnder1 => '< 1 Monat';

  @override
  String get customerBucket1to3 => '1–3 Monate';

  @override
  String get customerBucket3to12 => '3–12 Monate';

  @override
  String get customerBucketOver12 => '> 12 Monate';

  @override
  String get customerWindow30 => '30 Tage';

  @override
  String get customerWindow90 => '90 Tage';

  @override
  String get customerWindow12m => '12 Monate';

  @override
  String get customerDetailTitle => 'Kunde';

  @override
  String get customerIdLabel => 'Kunden-ID';

  @override
  String get customerCopyId => 'Kunden-ID kopieren';

  @override
  String get customerIdCopied => 'Kunden-ID kopiert';

  @override
  String get customerStatus => 'Zustand';

  @override
  String get customerActiveTime => 'Aktive Zeit';

  @override
  String get customerRevenue => 'Umsatz';

  @override
  String get customerRenewals => 'Verlängerungen';

  @override
  String get customerSince => 'Kunde seit';

  @override
  String get customerEndsAt => 'Endet';

  @override
  String get customerCancelledAt => 'Gekündigt am';

  @override
  String get customerTimeline => 'Zeitleiste';

  @override
  String get customerSectionSubscription => 'Abo';

  @override
  String get customerSectionUsage => 'Nutzung';

  @override
  String get customerLastOpened => 'Zuletzt geöffnet';

  @override
  String get customerLastSeenCountry => 'Zuletzt gesehen in';

  @override
  String get customerStoreCountry => 'Land (Store)';

  @override
  String get customerAppVersion => 'App-Version';

  @override
  String get customerUsageAsOf => 'Stand';

  @override
  String get customerUsageLoading => 'Wird geladen';

  @override
  String get customerUsageFailed => 'Nutzungsdaten konnten nicht geladen werden';

  @override
  String timelineApp(String version) {
    return 'App $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date: $event, $product, $amount';
  }

  @override
  String timelineStarted(String product) {
    return '$product begonnen';
  }

  @override
  String timelineEnded(String product) {
    return '$product beendet';
  }

  @override
  String timelineCancelled(String reason) {
    return 'Gekündigt ($reason)';
  }

  @override
  String get timelineUncancelled => 'Kündigung zurückgenommen';

  @override
  String timelineExpired(String reason) {
    return 'Abgelaufen ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Zahlungsproblem';

  @override
  String timelineProductChange(String from, String to) {
    return 'Gewechselt von $from zu $to';
  }

  @override
  String get timelinePaused => 'Pausiert';

  @override
  String get customerOpenDashboard => 'In RevenueCat öffnen';

  @override
  String get customerDashboardDemo => 'Im Demo-Modus nicht verfügbar';

  @override
  String get customerDashboardFailed => 'Browser konnte nicht geöffnet werden';

  @override
  String get txShowCustomer => 'Kunde anzeigen';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, aktiv seit $time, Umsatz $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label: $count Kunden';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date: $event';
  }

  @override
  String get rcAddProject => 'Projekt hinzufügen';

  @override
  String get rcAddAnotherProject => 'Weiteres Projekt hinzufügen';

  @override
  String get rcReplaceKey => 'Key ersetzen';

  @override
  String get rcEnterKey => 'Key eingeben';

  @override
  String get rcKeyDeveloper => 'Das ist ein Developer-Key. RevenueWatch benötigt je Projekt einen Secret-API-Key (v2).';

  @override
  String get rcKeyOtherProject => 'Dieser Key gehört zu einem anderen Projekt. Es wurde nichts gespeichert.';

  @override
  String get rcRemoveProject => 'Entfernen';

  @override
  String rcRemoveProjectTitle(String project) {
    return '$project entfernen?';
  }

  @override
  String get rcRemoveProjectBody =>
      'Key, Icon, Kennzahlen, Transaktionen und Kunden dieses Projekts werden von diesem Gerät gelöscht. Andere Projekte bleiben unverändert.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Projekte', one: '1 Projekt');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'Alle Projekte';

  @override
  String get perProject => 'je Projekt';

  @override
  String withoutProjects(String projects) {
    return 'ohne Projekt $projects';
  }

  @override
  String staleProjects(String projects) {
    return 'Veraltet: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Noch in Prüfung: $projects';
  }

  @override
  String get filterNeedsProject => 'Store, Land und Produkt lassen sich nur für ein einzelnes Projekt filtern.';

  @override
  String approxValue(String value) {
    return 'ca. $value';
  }

  @override
  String get deltaUnchanged => 'unverändert';

  @override
  String get cmpSameTime => 'ggü. Vorwoche, gleiche Uhrzeit';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, angenähert, $comparison';
  }

  @override
  String get todayApproxHint =>
      'Der Vergleich für heute ist eine Näherung: Er bezieht sich auf den gleichen Wochentag der Vorwoche bis zur Uhrzeit des angezeigten Stands.';

  @override
  String get todayApproxAdHint =>
      'Der AdMob-Vergleichswert ist anteilig nach Uhrzeit berechnet, weil AdMob keine Stundenwerte liefert.';

  @override
  String get overviewBasis => 'Umsatz in der Übersicht';

  @override
  String overviewBasisInfo(String basis) {
    return 'RevenueCat-Anteil: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Vorwoche bis $time';
  }

  @override
  String get lastWeekFullDay => 'Vorwoche, ganzer Tag';

  @override
  String get comparisonValue => 'Vergleichswert';

  @override
  String get sectionFromIndex => 'Laut Transaktions-Index';

  @override
  String get indexIncompleteHint => 'unvollständig – die Transaktionshistorie ist noch nicht vollständig geprüft';

  @override
  String get countNewPurchases => 'Neue Käufe';

  @override
  String get countRenewals => 'Verlängerungen';

  @override
  String get countOneTime => 'Einmalkäufe';

  @override
  String get countOther => 'Sonstige Käufe';

  @override
  String get countRefunded => 'Erstattet';

  @override
  String get sectionTopProducts => 'Umsatzstärkste Produkte';

  @override
  String get sectionByProject => 'Nach Projekt';

  @override
  String get sectionLatestPurchases => 'Letzte Käufe heute';

  @override
  String get noPurchasesToday => 'Heute noch keine Käufe';
}
