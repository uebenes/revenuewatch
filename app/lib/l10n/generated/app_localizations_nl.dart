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
  String get periodLabel => 'Periode';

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
  String get metricMrr => 'Maandelijks terugkerende omzet (MRR)';

  @override
  String get metricArr => 'Jaarlijks terugkerende omzet (ARR)';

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
      'Terugkerende abonnementsomzet aan het einde van elke periode, omgerekend naar één maand: een jaarabonnement telt voor een twaalfde mee. Eenmalige aankopen zijn niet inbegrepen. Bruto, vóór aftrek van btw en storecommissie. Een standwaarde – nooit opgeteld over periodes.';

  @override
  String get descArr =>
      'MRR × 12: rekent de huidige maandelijks terugkerende omzet door naar een jaar. Een doorrekening, geen prognose. Bruto, vóór aftrek van btw en storecommissie. Een standwaarde – nooit opgeteld over periodes.';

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
  String get exportCsv => 'CSV exporteren';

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
  String txCoverageComplete(Object time) {
    return 'Volledig gecontroleerd · $time';
  }

  @override
  String get txCoveragePartial => 'Geschiedenis nog niet volledig gecontroleerd – wordt op de achtergrond aangevuld';

  @override
  String txScanProgress(Object count) {
    return 'Geschiedenis wordt op de achtergrond aangevuld · $count klanten gecontroleerd';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Geschiedenis wordt op de achtergrond aangevuld · $count betalende klanten gecontroleerd';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Betalende klanten bijwerken · $done van $total';
  }

  @override
  String get txTodayProgress => 'Aankopen van vandaag laden';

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
  String get settingsAbout => 'Over';

  @override
  String get rcConnectTitle => 'RevenueCat verbinden';

  @override
  String get rcKeyLabel => 'Geheime API-sleutel (v2)';

  @override
  String get rcGuide =>
      'Open in RevenueCat Project settings → API keys en maak een nieuwe geheime sleutel (API v2) met alleen-lezen toegang tot Charts & metrics, Customer information, Audiences en Project configuration. De sleutel wordt alleen in de beveiligde opslag van je apparaat bewaard en alleen naar api.revenuecat.com verzonden. Een sleutel hoort bij precies één project: maak voor elk extra project een eigen sleutel.';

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
  String get rcAudienceHint =>
      'Deze sleutel heeft geen leestoegang tot Audiences. Transacties worden toch aangevuld, maar met leestoegang tot Audiences veel sneller.';

  @override
  String get txAudienceHint =>
      'Met leestoegang tot Audiences voor de RevenueCat-sleutel zou het aanvullen van de geschiedenis veel sneller gaan.';

  @override
  String get rcCheck => 'Sleutel controleren';

  @override
  String get rcDisconnect => 'RevenueCat loskoppelen';

  @override
  String get rcDisconnectBody =>
      'De sleutels van alle projecten worden verwijderd. De gecachte RevenueCat-gegevens en de transactie-index van alle projecten als historische gegevens bewaren?';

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
  String get appLock => 'App-vergrendeling';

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

  @override
  String get appearance => 'Weergave';

  @override
  String get appearanceSystem => 'Systeem';

  @override
  String get appearanceLight => 'Licht';

  @override
  String get appearanceDark => 'Donker';

  @override
  String deltaUp(String value) {
    return 'Stijging van $value';
  }

  @override
  String deltaDown(String value) {
    return 'Daling van $value';
  }

  @override
  String deltaFlat(String value) {
    return 'Ongewijzigd ($value)';
  }

  @override
  String get deltaNoBase => 'Geen vergelijkingswaarde';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Vergelijking niet beschikbaar';

  @override
  String get periodDays7 => 'Laatste 7 dagen';

  @override
  String get tabOverview => 'Overzicht';

  @override
  String metaUpdated(String time) {
    return 'Bijgewerkt $time';
  }

  @override
  String metaStale(String time) {
    return 'Verouderd · stand $time';
  }

  @override
  String metaOffline(String time) {
    return 'Offline · stand $time';
  }

  @override
  String get metaUpdating => 'Bijwerken …';

  @override
  String get cardToday => 'Vandaag';

  @override
  String get cardYesterday => 'Gisteren';

  @override
  String get cardThisMonth => 'Deze maand';

  @override
  String get cardThisYear => 'Dit jaar';

  @override
  String get cardLastYear => 'Vorig jaar';

  @override
  String get cmpSameWeekday => 'vs. zelfde dag vorige week';

  @override
  String get cmpPrev7 => 'vs. 7 dagen ervoor';

  @override
  String get cmpPrevMonthSame => 'vs. zelfde periode vorige maand';

  @override
  String get cmpPrevMonth => 'vs. maand ervoor';

  @override
  String get cmpPrevYearSame => 'vs. zelfde periode vorig jaar';

  @override
  String get cmpPrevYear => 'vs. jaar ervoor';

  @override
  String get sectionPeriods => 'Perioden';

  @override
  String todayAsOf(String time) {
    return 'Stand $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count aankopen in andere valuta',
      one: '+ 1 aankoop in andere valuta',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'Over deze cijfers';

  @override
  String todayTzShort(String tz) {
    return 'AdMob-dag in $tz';
  }

  @override
  String get kpiCurrent => 'Actueel';

  @override
  String get kpiCurrentGross => 'Actueel · bruto';

  @override
  String kpiDataUntil(String date) {
    return 'Gegevens t/m $date';
  }

  @override
  String get windowLast28 => 'Laatste 28 dagen';

  @override
  String get windowArpu30 => 'ARPU 30 dagen';

  @override
  String get kpiLoadError => 'Kon niet worden geladen';

  @override
  String get legendPeriod => 'Periode';

  @override
  String get previousPeriod => 'Vorige periode';

  @override
  String get statSum => 'Som';

  @override
  String statAverage(String unit) {
    return 'Gem. per $unit';
  }

  @override
  String get statMax => 'Maximum';

  @override
  String get statMin => 'Minimum';

  @override
  String get statLast => 'Laatste waarde';

  @override
  String get basisLabel => 'Basis';

  @override
  String get filterLabel => 'Filter';

  @override
  String get compareLabel => 'Vergelijking';

  @override
  String get filterAllProducts => 'Alle producten';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return '$n min geleden';
  }

  @override
  String relHours(int n) {
    return '$n uur geleden';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n dagen geleden', one: '1 dag geleden');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Status';

  @override
  String get filterAllStatuses => 'Alle statussen';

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
    return '$product, $amount, $status, $type, $store, land $country, $time';
  }

  @override
  String get tabAnalysis => 'Analyse';

  @override
  String adTodayProvisional(String tz) {
    return 'Voorlopig · accounttijd $tz';
  }

  @override
  String get metricClicks => 'Klikken';

  @override
  String get metricMatched => 'Overeenkomende verzoeken';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => 'Per app';

  @override
  String get filterApp => 'App';

  @override
  String get filterPlatform => 'Platform';

  @override
  String get filterAll => 'Alle';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app: $amount, $share van de inkomsten';
  }

  @override
  String get settingsDataSources => 'Gegevensbronnen';

  @override
  String get settingsPresentation => 'Weergave';

  @override
  String get settingsSecurity => 'Beveiliging';

  @override
  String get settingsData => 'Gegevens';

  @override
  String get customersOpen => 'Klanten';

  @override
  String get customersTitle => 'Klanten';

  @override
  String get customerStateActive => 'Actief';

  @override
  String get customerStateCancelled => 'Opgezegd – loopt nog';

  @override
  String get customerStateBillingIssue => 'Betalingsprobleem';

  @override
  String get customerStatePaused => 'Gepauzeerd';

  @override
  String get customerStateExpired => 'Verlopen';

  @override
  String get customerStateOneTime => 'Alleen eenmalige aankoop';

  @override
  String get customerTrial => 'Proefperiode';

  @override
  String get customerWithAccess => 'met toegang';

  @override
  String get customerWithoutAccess => 'zonder toegang';

  @override
  String get customerEndingSoon => 'Eindigt binnen 7 dagen';

  @override
  String get customerReasonVoluntary => 'vrijwillig';

  @override
  String get customerReasonBillingError => 'betalingsfout';

  @override
  String get customerReasonUnknown => 'reden onbekend';

  @override
  String customerExpiredReason(String reason) {
    return 'Verlopen – $reason';
  }

  @override
  String customerUntil(String date) {
    return 'tot $date';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Klanten laden: $done van $total';
  }

  @override
  String get customersLoadingHint => 'De cijfers verschijnen zodra alle betalende klanten zijn gecontroleerd.';

  @override
  String get customersEmpty => 'Geen klanten voor deze filters.';

  @override
  String get customerFilterState => 'Status';

  @override
  String get customerFilterAllStates => 'Alle statussen';

  @override
  String get customerSort => 'Sortering';

  @override
  String get customerSortRevenue => 'Omzet';

  @override
  String get customerSortActiveTime => 'Actieve tijd';

  @override
  String get customerSortLastPurchase => 'Laatste aankoop';

  @override
  String get customerSortEndsAt => 'Eerstvolgende einddatum';

  @override
  String get customerSearchHint => 'Klant-ID zoeken';

  @override
  String customersCount(String count) {
    return '$count klanten';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Beëindigd: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Actieve tijd: $range';
  }

  @override
  String get customerFilterClear => 'Filter verwijderen';

  @override
  String customerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dagen', one: '1 dag');
    return '$_temp0';
  }

  @override
  String customerMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count maanden', one: '1 maand');
    return '$_temp0';
  }

  @override
  String get customersReasonsTitle => 'Waarom abonnementen eindigden';

  @override
  String get customersActiveTitle => 'Actieve tijd van klanten';

  @override
  String get customerBucketUnder1 => '< 1 maand';

  @override
  String get customerBucket1to3 => '1–3 maanden';

  @override
  String get customerBucket3to12 => '3–12 maanden';

  @override
  String get customerBucketOver12 => '> 12 maanden';

  @override
  String get customerWindow30 => '30 dagen';

  @override
  String get customerWindow90 => '90 dagen';

  @override
  String get customerWindow12m => '12 maanden';

  @override
  String get customerDetailTitle => 'Klant';

  @override
  String get customerIdLabel => 'Klant-ID';

  @override
  String get customerCopyId => 'Klant-ID kopiëren';

  @override
  String get customerIdCopied => 'Klant-ID gekopieerd';

  @override
  String get customerStatus => 'Status';

  @override
  String get customerActiveTime => 'Actieve tijd';

  @override
  String get customerRevenue => 'Omzet';

  @override
  String get customerRenewals => 'Verlengingen';

  @override
  String get customerSince => 'Klant sinds';

  @override
  String get customerEndsAt => 'Eindigt';

  @override
  String get customerCancelledAt => 'Opgezegd op';

  @override
  String get customerTimeline => 'Tijdlijn';

  @override
  String get customerSectionSubscription => 'Abonnement';

  @override
  String get customerSectionUsage => 'Gebruik';

  @override
  String get customerLastOpened => 'Laatst geopend';

  @override
  String get customerLastSeenCountry => 'Laatst gezien in';

  @override
  String get customerStoreCountry => 'Land (store)';

  @override
  String get customerAppVersion => 'App-versie';

  @override
  String get customerUsageAsOf => 'Stand';

  @override
  String get customerUsageLoading => 'Laden';

  @override
  String get customerUsageFailed => 'Gebruiksgegevens konden niet worden geladen';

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
    return '$product gestart';
  }

  @override
  String timelineEnded(String product) {
    return '$product beëindigd';
  }

  @override
  String timelineCancelled(String reason) {
    return 'Opgezegd ($reason)';
  }

  @override
  String get timelineUncancelled => 'Opzegging ingetrokken';

  @override
  String timelineExpired(String reason) {
    return 'Verlopen ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Betalingsprobleem';

  @override
  String timelineProductChange(String from, String to) {
    return 'Gewisseld van $from naar $to';
  }

  @override
  String get timelinePaused => 'Gepauzeerd';

  @override
  String get customerOpenDashboard => 'Openen in RevenueCat';

  @override
  String get customerDashboardDemo => 'Niet beschikbaar in demomodus';

  @override
  String get customerDashboardFailed => 'Browser kon niet worden geopend';

  @override
  String get txShowCustomer => 'Klant tonen';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, $time actief, omzet $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label: $count klanten';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date: $event';
  }

  @override
  String get rcAddProject => 'Project toevoegen';

  @override
  String get rcAddAnotherProject => 'Nog een project toevoegen';

  @override
  String get rcReplaceKey => 'Sleutel vervangen';

  @override
  String get rcEnterKey => 'Sleutel invoeren';

  @override
  String get rcKeyDeveloper =>
      'Dit is een ontwikkelaarssleutel. RevenueWatch heeft per project een geheime API-sleutel (v2) nodig.';

  @override
  String get rcKeyOtherProject => 'Deze sleutel hoort bij een ander project. Er is niets opgeslagen.';

  @override
  String get rcRemoveProject => 'Verwijderen';

  @override
  String rcRemoveProjectTitle(String project) {
    return '$project verwijderen?';
  }

  @override
  String get rcRemoveProjectBody =>
      'De sleutel, het pictogram, de statistieken, transacties en klanten van dit project worden van dit apparaat verwijderd. Andere projecten blijven ongewijzigd.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count projecten', one: '1 project');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'Alle projecten';

  @override
  String get perProject => 'per project';

  @override
  String withoutProjects(String projects) {
    return 'zonder project $projects';
  }

  @override
  String staleProjects(String projects) {
    return 'Verouderd: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Wordt nog gecontroleerd: $projects';
  }

  @override
  String get filterNeedsProject => 'Store, land en product kun je alleen voor één project filteren.';

  @override
  String approxValue(String value) {
    return 'ca. $value';
  }

  @override
  String get deltaUnchanged => 'ongewijzigd';

  @override
  String get cmpSameTime => 'vs. vorige week, zelfde tijd';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, bij benadering, $comparison';
  }

  @override
  String get todayApproxHint =>
      'De vergelijking voor vandaag is een benadering: ze betreft dezelfde weekdag van vorige week tot het tijdstip van de getoonde waarde.';

  @override
  String get todayApproxAdHint =>
      'De AdMob-vergelijkingswaarde is naar rato van het tijdstip berekend, omdat AdMob geen uurwaarden levert.';

  @override
  String get overviewBasis => 'Omzet in het overzicht';

  @override
  String overviewBasisInfo(String basis) {
    return 'RevenueCat-aandeel: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Vorige week tot $time';
  }

  @override
  String get lastWeekFullDay => 'Vorige week, hele dag';

  @override
  String get comparisonValue => 'Vergelijkingswaarde';

  @override
  String get sectionFromIndex => 'Volgens de transactie-index';

  @override
  String get indexIncompleteHint => 'onvolledig – de transactiegeschiedenis is nog niet volledig gecontroleerd';

  @override
  String get countNewPurchases => 'Nieuwe aankopen';

  @override
  String get countRenewals => 'Verlengingen';

  @override
  String get countOneTime => 'Eenmalige aankopen';

  @override
  String get countOther => 'Overige aankopen';

  @override
  String get countRefunded => 'Terugbetaald';

  @override
  String get sectionTopProducts => 'Producten met de meeste omzet';

  @override
  String get sectionByProject => 'Per project';

  @override
  String get sectionLatestPurchases => 'Laatste aankopen vandaag';

  @override
  String get noPurchasesToday => 'Vandaag nog geen aankopen';
}
