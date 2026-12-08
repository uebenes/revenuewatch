// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabCombined => 'Totaal';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transacties';

  @override
  String get tabSettings => 'Instellingen';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Demomodus – synthetische gegevens';

  @override
  String notConnectedTitle(Object source) {
    return '$source niet verbonden';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Verbind $source om je cijfers hier te zien.';
  }

  @override
  String get connect => 'Verbinden';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get cancel => 'Annuleren';

  @override
  String get save => 'Opslaan';

  @override
  String get delete => 'Verwijderen';

  @override
  String get close => 'Sluiten';

  @override
  String get next => 'Volgende';

  @override
  String get skip => 'Overslaan';

  @override
  String get done => 'Klaar';

  @override
  String asOf(Object time) {
    return 'Stand: $time';
  }

  @override
  String offlineAsOf(Object time) {
    return 'Offline – stand: $time';
  }

  @override
  String get staleHint => 'Bijwerken mislukt – laatst opgeslagen gegevens worden getoond';

  @override
  String get never => 'nooit';

  @override
  String get loading => 'Laden …';

  @override
  String get notAvailable => 'niet beschikbaar';

  @override
  String get unknownValue => 'onbekend';

  @override
  String get provisional => 'voorlopig';

  @override
  String get incomplete => 'onvolledig';

  @override
  String get noData => 'Geen gegevens voor deze periode';

  @override
  String get noDataAvailable => 'Geen gegevens beschikbaar';

  @override
  String get periodLabel => 'Periode';

  @override
  String get metricLabel => 'Metriek';

  @override
  String get resolutionLabel => 'Resolutie';

  @override
  String get periodCurrentMonth => 'Deze maand tot gisteren';

  @override
  String get periodLastMonth => 'Vorige maand';

  @override
  String get periodDays30 => 'Laatste 30 dagen';

  @override
  String get periodDays90 => 'Laatste 90 dagen';

  @override
  String periodMonths(int count) {
    return 'Laatste $count maanden';
  }

  @override
  String get resolutionDay => 'Dag';

  @override
  String get resolutionWeek => 'Week';

  @override
  String get resolutionMonth => 'Maand';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Bruto-omzet';

  @override
  String get metricNet => 'Netto (model)';

  @override
  String get metricNewCustomers => 'Nieuwe klanten';

  @override
  String get metricActiveCustomers => 'Actieve klanten';

  @override
  String get metricMrr => 'MRR';

  @override
  String get metricSubscriptions => 'Actieve betaalde abonnementen';

  @override
  String get metricChurn => 'Churnpercentage';

  @override
  String get metricArpu => 'Omzet per gebruiker';

  @override
  String get descGross =>
      'Omzet uit abonnementen en aankopen na terugbetalingen, in de rapportvaluta, zoals gemeld door RevenueCat.';

  @override
  String get descNet =>
      'Schatting: bruto ÷ (1 + btw) × (1 − storecommissie) met je opgeslagen percentages. Geen uitbetaling en geen belastingadvies.';

  @override
  String get descNewCustomers =>
      'Nieuw geregistreerde RevenueCat-klanten per cohortdatum. Geen installaties en niet alleen betalende gebruikers.';

  @override
  String get descActiveCustomers =>
      'Unieke klanten met RevenueCat-SDK-activiteit per dag, ongeacht aankopen. Alleen de laatste 28 volledige dagen zijn betrouwbaar beschikbaar.';

  @override
  String get descMrr =>
      'Maandelijks terugkerende omzet aan het einde van elke periode. Een standwaarde – nooit opgeteld over periodes.';

  @override
  String get descSubscriptions =>
      'Actieve betaalde abonnementen aan het einde van elke periode. Een standwaarde; opgezegde abonnementen blijven actief tot de toegang eindigt.';

  @override
  String get descChurn =>
      'Netto verlies van betaalde abonnementen ÷ actieve abonnementen aan het begin van de periode × 100. Het eigen percentage van RevenueCat per dag, week of maand – nooit een gemiddelde van dagpercentages.';

  @override
  String get descArpu =>
      'ARPU over 30 dagen per cohort nieuwe klanten: omzet op dag 0–30 per nieuwe klant. Onvolgroeide cohorten worden uitgesloten.';

  @override
  String get metricAdRevenue => 'Advertentie-inkomsten';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Vertoningen';

  @override
  String get metricRequests => 'Advertentieverzoeken';

  @override
  String get metricMatchRate => 'Matchpercentage';

  @override
  String get metricShowRate => 'Weergavepercentage';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Inkomsten Android';

  @override
  String get metricIosRevenue => 'Inkomsten iOS';

  @override
  String get descAdRevenue =>
      'Geschatte AdMob-inkomsten van de geselecteerde apps. Zonder aftrek van storecommissie of btw.';

  @override
  String get descEcpm =>
      'Inkomsten per 1.000 vertoningen, berekend uit de totalen van de periode (gewogen naar vertoningen).';

  @override
  String get descImpressions => 'Daadwerkelijk getoonde advertentievertoningen.';

  @override
  String get descRequests => 'Aantal advertentieverzoeken.';

  @override
  String get descMatchRate =>
      'Gematchte verzoeken ÷ advertentieverzoeken × 100, berekend uit totalen – nooit een gemiddelde van percentages.';

  @override
  String get descShowRate => 'Vertoningen ÷ gematchte verzoeken × 100.';

  @override
  String get descCtr => 'Klikken ÷ vertoningen × 100.';

  @override
  String get descAndroidRevenue => 'Geschatte AdMob-inkomsten van de geselecteerde Android-apps.';

  @override
  String get descIosRevenue => 'Geschatte AdMob-inkomsten van de geselecteerde iOS-apps.';

  @override
  String get metricInfo => 'Over deze metriek';

  @override
  String get window28 => 'Venster van 28 dagen';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count onvolledige periodes uitgesloten',
      one: '1 onvolledige periode uitgesloten',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Kan de grafiek niet laden.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, $start tot $end. Minimum $min, maximum $max, laatste $last.';
  }

  @override
  String chartPoint(Object date, Object value) {
    return '$date: $value';
  }

  @override
  String get exportCsv => 'CSV exporteren';

  @override
  String get tileGross => 'Bruto-omzet';

  @override
  String get tileNet => 'Netto (model)';

  @override
  String get tileMrr => 'MRR nu';

  @override
  String get tileSubscriptions => 'Actieve abonnementen';

  @override
  String get tileActiveCustomers => 'Actieve klanten (28 dagen)';

  @override
  String get tileAdRevenue => 'Advertentie-inkomsten';

  @override
  String get tileEcpm => 'eCPM';

  @override
  String get tileImpressions => 'Vertoningen';

  @override
  String tilePlatformSplit(Object android, Object ios) {
    return 'Android $android · iOS $ios';
  }

  @override
  String get tileTotal => 'Totale omzet';

  @override
  String get tileSubscriptionShare => 'Abonnementen';

  @override
  String get tileAdShare => 'Advertenties';

  @override
  String get tileAdSharePercent => 'Aandeel advertenties';

  @override
  String get tileChange => 't.o.v. vorige periode';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Model · btw $vat % · storecommissie $fee %';
  }

  @override
  String get netModelDisclaimer => 'Schatting – geen uitbetaling en geen belastingadvies.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected van $total apps';
  }

  @override
  String get admobDelay => 'AdMob-gegevens komen met enkele uren vertraging binnen; recente dagen zijn voorlopig.';

  @override
  String admobTimezone(Object tz) {
    return 'Rapportdagen in $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Geschiedenis laden … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Laatste volledige dag: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob leverde bedragen in $currency in plaats van de rapportvaluta.';
  }

  @override
  String get newAppsHint => 'Nieuwe apps in je AdMob-account zijn nog niet opgenomen.';

  @override
  String historyUnavailable(Object date) {
    return 'Geen gegevens beschikbaar vóór $date';
  }

  @override
  String get mixedBasisHint =>
      'Totaal = geboekte abonnementsomzet + geschatte advertentie-inkomsten. Gemengde basis, geen uitbetaling.';

  @override
  String tzHint(Object tz) {
    return 'AdMob-dagen in $tz, RevenueCat-dagen in UTC';
  }

  @override
  String get connectAdMobHint => 'Verbind AdMob om advertentie-inkomsten mee te nemen';

  @override
  String get connectRcHint => 'Verbind RevenueCat om abonnementsomzet mee te nemen';

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'AdMob-bedragen zijn in $adCurrency, abonnementen in $rcCurrency – er wordt geen totaal berekend.';
  }

  @override
  String get basisGross => 'Bruto';

  @override
  String get basisNet => 'Nettomodel';

  @override
  String get firstLoad => 'Je gegevens worden voor het eerst geladen …';

  @override
  String get seriesSubscriptions => 'Abonnementen';

  @override
  String get seriesAds => 'Advertenties';

  @override
  String txCoverageComplete(Object time) {
    return 'Volledig gecontroleerd · $time';
  }

  @override
  String get txCoveragePartial => 'Mogelijk onvolledig – volledige synchronisatie aanbevolen';

  @override
  String txLastQuick(Object time) {
    return 'Laatste snelle synchronisatie: $time';
  }

  @override
  String get quickSync => 'Snelle synchronisatie';

  @override
  String get fullSync => 'Volledige synchronisatie';

  @override
  String get fullSyncResume => 'Volledige synchronisatie hervatten';

  @override
  String get fullSyncResumeHint => 'Een volledige synchronisatie is onderbroken.';

  @override
  String syncProgress(Object done, Object total) {
    return '$done van $total klanten gecontroleerd';
  }

  @override
  String get syncRunning => 'Synchroniseren …';

  @override
  String get filterToday => 'Vandaag';

  @override
  String get filter7 => '7 dagen';

  @override
  String get filter30 => '30 dagen';

  @override
  String get filterAllStores => 'Alle stores';

  @override
  String get filterAllTypes => 'Alle typen';

  @override
  String get filterAllCountries => 'Alle landen';

  @override
  String get searchHint => 'Product, klant of transactie-ID';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count betalingen', one: '1 betaling');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count betalingen', one: '1 betaling');
    return '$_temp0 in totaal · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'Geen transacties voor dit filter';

  @override
  String get loadMore => 'Meer laden';

  @override
  String get eventRenewal => 'Verlenging';

  @override
  String get eventInitial => 'Eerste aankoop';

  @override
  String get eventOneTime => 'Eenmalige aankoop';

  @override
  String get eventChange => 'Productwijziging';

  @override
  String get eventRefund => 'Terugbetaling';

  @override
  String get eventUnknown => 'Onbekend';

  @override
  String get statusPaid => 'Betaald';

  @override
  String get statusRefunded => 'Terugbetaald';

  @override
  String get statusUnknown => 'Status onbekend';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Andere store';

  @override
  String get txDetailTitle => 'Transactie';

  @override
  String get txIdentifiers => 'Kenmerken';

  @override
  String get txId => 'Transactie-ID';

  @override
  String get txCustomer => 'Klant (gepseudonimiseerd)';

  @override
  String get txProduct => 'Product';

  @override
  String get txSubscription => 'Abonnements-ID';

  @override
  String get txPurchasedAt => 'Gekocht';

  @override
  String get txExpiresAt => 'Verloopt';

  @override
  String get txEvent => 'Gebeurtenis';

  @override
  String get txCountry => 'Land';

  @override
  String get txComponents => 'Bedragen van de aanbieder (oorspronkelijke valuta)';

  @override
  String get txGross => 'Bruto';

  @override
  String get txTax => 'Belasting';

  @override
  String get txCommission => 'Commissie';

  @override
  String get txProceeds => 'Opbrengst';

  @override
  String get txNetModel => 'Nettomodel';

  @override
  String get txNetModelUnavailable => 'Alleen voor bedragen in de rapportvaluta';

  @override
  String get txSubscriptionState => 'Abonnement (huidige stand)';

  @override
  String get txSubStatus => 'Status';

  @override
  String get txAutoRenew => 'Automatische verlenging';

  @override
  String get txAccess => 'Geeft toegang';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nee';

  @override
  String txIndexAsOf(Object time) {
    return 'Index per $time';
  }

  @override
  String get settingsConnections => 'Verbindingen';

  @override
  String get settingsDisplay => 'Weergave en berekening';

  @override
  String get settingsPrivacy => 'Privacy en beveiliging';

  @override
  String get settingsAbout => 'Over';

  @override
  String get rcConnectTitle => 'RevenueCat verbinden';

  @override
  String get rcKeyLabel => 'Geheime API-sleutel (v2)';

  @override
  String get rcGuide =>
      'Open in RevenueCat Project settings → API keys en maak een nieuwe geheime sleutel (API v2) met alleen-lezen toegang tot Charts & metrics, Customer information en Project configuration. De sleutel wordt alleen in de beveiligde opslag van je apparaat bewaard en alleen naar api.revenuecat.com verzonden.';

  @override
  String get rcKeyEmpty => 'Voer een sleutel in.';

  @override
  String get rcKeyPublic => 'Dit is een openbare SDK-sleutel. RevenueWatch heeft een geheime API-sleutel (v2) nodig.';

  @override
  String get rcKeyFormat => 'Dit lijkt geen geheime API-sleutel (v2).';

  @override
  String get rcKeyInvalid => 'Sleutel ongeldig of zonder rechten';

  @override
  String get rcNoProjects => 'Deze sleutel heeft geen toegang tot een project.';

  @override
  String get rcChooseProject => 'Project kiezen';

  @override
  String get rcProjectSwitchWarn =>
      'Overstappen naar een ander project verwijdert alle gegevens van het vorige project.';

  @override
  String get rcCheck => 'Sleutel controleren';

  @override
  String get rcDisconnect => 'RevenueCat loskoppelen';

  @override
  String get rcDisconnectBody =>
      'De sleutel wordt verwijderd. De gecachte RevenueCat-gegevens en de transactie-index als historische gegevens bewaren?';

  @override
  String get disconnectKeep => 'Gegevens bewaren';

  @override
  String get disconnectDelete => 'Gegevens verwijderen';

  @override
  String get historicalBadge => 'Losgekoppeld – historische gegevens';

  @override
  String get rcReauth => 'Sleutel ongeldig – opnieuw verbinden';

  @override
  String get reconnect => 'Opnieuw verbinden';

  @override
  String get project => 'Project';

  @override
  String get apiKey => 'API-sleutel';

  @override
  String get reportCurrency => 'Rapportvaluta';

  @override
  String get reportCurrencyHint => 'RevenueCat-cijfers worden in deze valuta opgevraagd. Wijzigen laadt ze opnieuw.';

  @override
  String get admobConnectTitle => 'AdMob verbinden';

  @override
  String get admobConnectBody =>
      'Log in met Google en sta alleen-lezen toegang tot AdMob-rapporten toe. Er wordt geen wachtwoord ingevoerd in RevenueWatch.';

  @override
  String get admobScopeDenied => 'Toegang tot AdMob-rapporten is nodig om je advertentie-inkomsten te tonen.';

  @override
  String get admobNoAccount => 'Geen AdMob-account gevonden voor dit Google-account';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Uitgever $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Apps om mee te nemen';

  @override
  String get admobMinOneApp => 'Selecteer ten minste één app';

  @override
  String get admobPermissionMissing => 'Toestemming ontbreekt';

  @override
  String get admobReauth => 'AdMob-toegang verlopen – opnieuw verbinden';

  @override
  String admobAccountSwitch(Object id) {
    return 'Dit Google-account hoort bij een ander AdMob-account ($id). De bestaande AdMob-gegevens vervangen?';
  }

  @override
  String get admobReplace => 'Gegevens vervangen';

  @override
  String get admobLocalDisconnect => 'Lokaal losgekoppeld – intrekking bij Google niet bevestigd';

  @override
  String get googlePermissions => 'Rechten van Google-account openen';

  @override
  String get admobDisconnect => 'AdMob loskoppelen';

  @override
  String get admobDisconnectBody =>
      'De toegang wordt bij Google ingetrokken. De gecachte AdMob-gegevens als historische gegevens bewaren?';

  @override
  String get publisherId => 'Uitgevers-ID';

  @override
  String get currency => 'Valuta';

  @override
  String get timezone => 'Tijdzone';

  @override
  String get lastFetch => 'Laatst opgehaald';

  @override
  String lastError(Object kind, Object time) {
    return 'Laatste fout: $kind, $time';
  }

  @override
  String get statusConnected => 'Verbonden';

  @override
  String get statusNotConnected => 'Niet verbonden';

  @override
  String get errAuth => 'Autorisatie';

  @override
  String get errForbidden => 'Toestemming';

  @override
  String get errRateLimit => 'Tijdelijk te veel verzoeken';

  @override
  String get errNetwork => 'Netwerk';

  @override
  String get errServer => 'Server';

  @override
  String get errInvalid => 'Ongeldig antwoord';

  @override
  String get errUnknown => 'Onbekend';

  @override
  String get netModelTitle => 'Nettomodel';

  @override
  String get vatLabel => 'Btw (%)';

  @override
  String get feeLabel => 'Storecommissie (%)';

  @override
  String get invalidPercent => 'Voer een waarde tussen 0 en 100 in';

  @override
  String get language => 'Taal';

  @override
  String get systemLanguage => 'Systeemtaal';

  @override
  String get backgroundRefresh => 'Vernieuwen op de achtergrond';

  @override
  String get backgroundRefreshDesc => 'Ongeveer elk uur, als het systeem het toestaat';

  @override
  String get appLock => 'App-vergrendeling';

  @override
  String get appLockDesc => 'Face ID, vingerafdruk of apparaatcode vereisen';

  @override
  String get privacyPolicy => 'Privacybeleid';

  @override
  String get terms => 'Gebruiksvoorwaarden';

  @override
  String get deleteAll => 'Alle lokale gegevens verwijderen';

  @override
  String get deleteAllBody =>
      'Verwijdert gecachte gegevens, de transactie-index, synchronisatiestatussen en alle toegangssleutels. Premium blijft actief.';

  @override
  String get demoStart => 'Demo bekijken';

  @override
  String get demoEnd => 'Echte gegevens verbinden';

  @override
  String get demoActive => 'Demomodus is actief';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Advertenties verwijderen';

  @override
  String get rateApp => 'App beoordelen';

  @override
  String get sendFeedback => 'Feedback sturen';

  @override
  String get adPrivacyOptions => 'Privacyopties voor advertenties';

  @override
  String get syncStatus => 'Synchronisatiestatus';

  @override
  String get welcomeTitle => 'Al je app-inkomsten in één oogopslag';

  @override
  String get welcomeBody =>
      'Abonnementen uit RevenueCat en advertentie-inkomsten uit AdMob – gecombineerd, alleen-lezen en offline beschikbaar.';

  @override
  String get noBackend => 'Geen eigen server – je gegevens blijven op je apparaat.';

  @override
  String get onboardingRcBody => 'Verbind je RevenueCat-project met een geheime alleen-lezen sleutel.';

  @override
  String get onboardingAdBody => 'Verbind je AdMob-account via inloggen met Google.';

  @override
  String get onboardingNeedOne => 'Verbind ten minste één bron of bekijk de demo.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'Eenmalige aankoop, voor altijd geldig. Verwijdert alle advertenties en steunt de verdere ontwikkeling. Alle functies blijven gratis.';

  @override
  String buy(Object price) {
    return 'Kopen voor $price';
  }

  @override
  String get restorePurchases => 'Aankopen herstellen';

  @override
  String get purchasePending => 'Aankoop in behandeling';

  @override
  String get purchaseThanks => 'Bedankt! Premium is actief.';

  @override
  String get nothingToRestore => 'Geen aankoop gevonden';

  @override
  String get purchaseError => 'De aankoop kon niet worden voltooid. Probeer het later opnieuw.';

  @override
  String get premiumActive => 'Premium actief – bedankt!';

  @override
  String get priceUnavailable => 'Prijs momenteel niet beschikbaar';

  @override
  String get lockedTitle => 'RevenueWatch is vergrendeld';

  @override
  String get unlock => 'Ontgrendelen';

  @override
  String get unlockReason => 'Ontgrendel om je inkomsten te bekijken';

  @override
  String get feedbackSubject => 'Feedback over RevenueWatch';

  @override
  String get csvDemoNote => 'DEMO – synthetische gegevens';

  @override
  String get unitPercent => 'Procent';

  @override
  String get unitCount => 'Aantal';

  @override
  String get networkError => 'Geen verbinding met de server. Probeer het opnieuw.';

  @override
  String get showKey => 'Sleutel tonen';

  @override
  String get hideKey => 'Sleutel verbergen';

  @override
  String get paste => 'Plakken';

  @override
  String rcConnectedTo(String project) {
    return 'Verbonden met $project';
  }

  @override
  String get confirm => 'Bevestigen';

  @override
  String get admobSignIn => 'Inloggen met Google';

  @override
  String get admobChooseAccount => 'AdMob-account';

  @override
  String get admobNoApps => 'Er zijn nog geen apps in dit AdMob-account.';

  @override
  String get admobAuthFailed => 'Inloggen met Google is mislukt. Probeer het opnieuw.';

  @override
  String get admobFirstReport => 'Eerste rapport laden …';

  @override
  String get admobPermissionMissingBody =>
      'Inloggen met Google is gelukt, maar AdMob weigerde toegang tot de rapporten. Controleer of dit Google-account toegang heeft tot het AdMob-account.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get statusLabel => 'Status';

  @override
  String get includedApps => 'Opgenomen apps';

  @override
  String get lastCompleteDayLabel => 'Laatste volledige dag';

  @override
  String get newBadge => 'Nieuw';

  @override
  String get disconnected => 'Losgekoppeld';

  @override
  String get googleNotConfigured => 'Inloggen met Google is in deze build niet geconfigureerd (client-ID ontbreekt).';

  @override
  String get saved => 'Opgeslagen';

  @override
  String get filterCurrentMonth => 'Deze maand';

  @override
  String get txNotFound => 'Deze transactie staat niet meer in de index.';

  @override
  String get txStore => 'Store';

  @override
  String get txType => 'Type gebeurtenis';

  @override
  String get txPaymentStatus => 'Betaalstatus';

  @override
  String get txAmount => 'Bedrag';

  @override
  String get txReportAmount => 'Bedrag in rapportvaluta';
}
