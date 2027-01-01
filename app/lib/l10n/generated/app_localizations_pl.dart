// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transakcje';

  @override
  String get tabSettings => 'Ustawienia';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Tryb demo – dane syntetyczne';

  @override
  String notConnectedTitle(Object source) {
    return '$source – brak połączenia';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Połącz $source, aby zobaczyć tutaj swoje dane.';
  }

  @override
  String get connect => 'Połącz';

  @override
  String get retry => 'Ponów';

  @override
  String get cancel => 'Anuluj';

  @override
  String get save => 'Zapisz';

  @override
  String get delete => 'Usuń';

  @override
  String get close => 'Zamknij';

  @override
  String get next => 'Dalej';

  @override
  String get skip => 'Pomiń';

  @override
  String get done => 'Gotowe';

  @override
  String asOf(Object time) {
    return 'Stan na $time';
  }

  @override
  String get staleHint => 'Aktualizacja nie powiodła się – wyświetlane są ostatnio zapisane dane';

  @override
  String get never => 'nigdy';

  @override
  String get loading => 'Ładowanie …';

  @override
  String get notAvailable => 'niedostępne';

  @override
  String get unknownValue => 'nieznane';

  @override
  String get provisional => 'wstępne';

  @override
  String get incomplete => 'niepełne';

  @override
  String get noData => 'Brak danych dla tego okresu';

  @override
  String get periodLabel => 'Okres';

  @override
  String get resolutionLabel => 'Rozdzielczość';

  @override
  String get periodCurrentMonth => 'Bieżący miesiąc do wczoraj';

  @override
  String get periodLastMonth => 'Poprzedni miesiąc';

  @override
  String get periodDays30 => 'Ostatnie 30 dni';

  @override
  String get periodDays90 => 'Ostatnie 90 dni';

  @override
  String periodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ostatnie $count miesiąca',
      many: 'Ostatnie $count miesięcy',
      few: 'Ostatnie $count miesiące',
    );
    return '$_temp0';
  }

  @override
  String get resolutionDay => 'Dzień';

  @override
  String get resolutionWeek => 'Tydzień';

  @override
  String get resolutionMonth => 'Miesiąc';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Przychód brutto';

  @override
  String get metricNet => 'Netto (model)';

  @override
  String get metricNewCustomers => 'Nowi klienci';

  @override
  String get metricActiveCustomers => 'Aktywni klienci';

  @override
  String get metricMrr => 'Miesięczny przychód cykliczny (MRR)';

  @override
  String get metricArr => 'Roczny przychód cykliczny (ARR)';

  @override
  String get metricSubscriptions => 'Aktywne płatne subskrypcje';

  @override
  String get metricChurn => 'Wskaźnik rezygnacji';

  @override
  String get metricArpu => 'Przychód na użytkownika';

  @override
  String get descGross => 'Przychody z subskrypcji i zakupów po zwrotach, w walucie raportu, według RevenueCat.';

  @override
  String get descNet =>
      'Szacunek: brutto ÷ (1 + VAT) × (1 − prowizja sklepu) z zapisanymi wartościami procentowymi. To nie wypłata ani porada podatkowa.';

  @override
  String get descNewCustomers =>
      'Nowo zarejestrowani klienci RevenueCat według daty kohorty. To nie instalacje ani wyłącznie płacący użytkownicy.';

  @override
  String get descActiveCustomers =>
      'Unikalni klienci z aktywnością SDK RevenueCat dziennie, niezależnie od zakupów. Wiarygodnie dostępne są tylko ostatnie 28 pełnych dni.';

  @override
  String get descMrr =>
      'Cykliczny przychód z subskrypcji na koniec każdego okresu, przeliczony na jeden miesiąc: subskrypcja roczna liczy się jako jedna dwunasta. Zakupy jednorazowe nie są uwzględnione. Brutto, przed odjęciem VAT i prowizji sklepu. Wartość stanu – nigdy nie jest sumowana między okresami.';

  @override
  String get descArr =>
      'MRR × 12: przelicza bieżący miesięczny przychód cykliczny na cały rok. To ekstrapolacja, a nie prognoza. Brutto, przed odjęciem VAT i prowizji sklepu. Wartość stanu – nigdy nie jest sumowana między okresami.';

  @override
  String get descSubscriptions =>
      'Aktywne płatne subskrypcje na koniec każdego okresu. Wartość stanu; anulowane subskrypcje pozostają aktywne do końca dostępu.';

  @override
  String get descChurn =>
      'Strata netto płatnych subskrypcji ÷ aktywne subskrypcje na początku okresu × 100. Natywny wskaźnik RevenueCat na dzień, tydzień lub miesiąc – nigdy średnia wskaźników dziennych.';

  @override
  String get descArpu =>
      '30-dniowe ARPU według kohorty nowych klientów: przychód z dni 0–30 na nowego klienta. Niedojrzałe kohorty są wykluczone.';

  @override
  String get metricAdRevenue => 'Przychody z reklam';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Wyświetlenia';

  @override
  String get metricRequests => 'Żądania reklam';

  @override
  String get metricMatchRate => 'Współczynnik dopasowania';

  @override
  String get metricShowRate => 'Współczynnik wyświetleń';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Przychody Android';

  @override
  String get metricIosRevenue => 'Przychody iOS';

  @override
  String get descAdRevenue => 'Szacunkowe zarobki AdMob wybranych aplikacji. Bez odliczenia prowizji sklepu ani VAT.';

  @override
  String get descEcpm => 'Zarobki na 1000 wyświetleń, obliczone z sum okresu (ważone wyświetleniami).';

  @override
  String get descImpressions => 'Faktycznie wyświetlone reklamy.';

  @override
  String get descRequests => 'Liczba żądań reklam.';

  @override
  String get descMatchRate => 'Dopasowane żądania ÷ żądania reklam × 100, obliczone z sum – nigdy średnia wskaźników.';

  @override
  String get descShowRate => 'Wyświetlenia ÷ dopasowane żądania × 100.';

  @override
  String get descCtr => 'Kliknięcia ÷ wyświetlenia × 100.';

  @override
  String get descAndroidRevenue => 'Szacunkowe zarobki AdMob wybranych aplikacji na Androida.';

  @override
  String get descIosRevenue => 'Szacunkowe zarobki AdMob wybranych aplikacji na iOS.';

  @override
  String get metricInfo => 'O tym wskaźniku';

  @override
  String get window28 => 'Okno 28-dniowe';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wykluczono $count niepełnego okresu',
      many: 'Wykluczono $count niepełnych okresów',
      few: 'Wykluczono $count niepełne okresy',
      one: 'Wykluczono 1 niepełny okres',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Nie udało się wczytać wykresu.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, od $start do $end. Minimum $min, maksimum $max, ostatnia wartość $last.';
  }

  @override
  String get exportCsv => 'Eksportuj CSV';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Model · VAT $vat % · prowizja sklepu $fee %';
  }

  @override
  String get netModelDisclaimer => 'Szacunek – to nie wypłata ani porada podatkowa.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected z $total aplikacji';
  }

  @override
  String get admobDelay => 'Dane AdMob docierają z kilkugodzinnym opóźnieniem; ostatnie dni są wstępne.';

  @override
  String admobTimezone(Object tz) {
    return 'Dni raportu w strefie $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Wczytywanie historii … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Ostatni pełny dzień: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob przekazał kwoty w $currency zamiast w walucie raportu.';
  }

  @override
  String get newAppsHint => 'Nowe aplikacje z Twojego konta AdMob nie są jeszcze uwzględnione.';

  @override
  String historyUnavailable(Object date) {
    return 'Brak danych przed $date';
  }

  @override
  String get mixedBasisHint =>
      'Razem = zaksięgowane przychody z subskrypcji + szacunkowe przychody z reklam. Mieszana podstawa, to nie wypłata.';

  @override
  String tzHint(Object tz) {
    return 'Dni AdMob w strefie $tz, dni RevenueCat w UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'Kwoty AdMob są w $adCurrency, subskrypcje w $rcCurrency – suma nie jest obliczana.';
  }

  @override
  String get basisGross => 'Brutto';

  @override
  String get basisNet => 'Model netto';

  @override
  String get firstLoad => 'Pierwsze wczytywanie Twoich danych …';

  @override
  String txCoverageComplete(Object time) {
    return 'W pełni sprawdzone · $time';
  }

  @override
  String get txCoveragePartial => 'Historia nie jest jeszcze w pełni sprawdzona – uzupełnianie w tle';

  @override
  String txScanProgress(Object count) {
    return 'Uzupełnianie historii w tle · sprawdzono $count klientów';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Uzupełnianie historii w tle · sprawdzono $count płacących klientów';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Aktualizowanie płacących klientów · $done z $total';
  }

  @override
  String get txTodayProgress => 'Wczytywanie dzisiejszych zakupów';

  @override
  String get syncRunning => 'Synchronizacja …';

  @override
  String get filterToday => 'Dziś';

  @override
  String get filter7 => '7 dni';

  @override
  String get filter30 => '30 dni';

  @override
  String get filterAllStores => 'Wszystkie sklepy';

  @override
  String get filterAllTypes => 'Wszystkie typy';

  @override
  String get filterAllCountries => 'Wszystkie kraje';

  @override
  String get searchHint => 'Produkt, klient lub ID transakcji';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności',
      many: '$count płatności',
      few: '$count płatności',
      one: '1 płatność',
    );
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności',
      many: '$count płatności',
      few: '$count płatności',
      one: '1 płatność',
    );
    return 'Łącznie $_temp0 · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'Brak transakcji dla tego filtra';

  @override
  String get loadMore => 'Wczytaj więcej';

  @override
  String get eventRenewal => 'Odnowienie';

  @override
  String get eventInitial => 'Pierwszy zakup';

  @override
  String get eventOneTime => 'Zakup jednorazowy';

  @override
  String get eventChange => 'Zmiana produktu';

  @override
  String get eventRefund => 'Zwrot';

  @override
  String get eventUnknown => 'Nieznane';

  @override
  String get statusPaid => 'Opłacone';

  @override
  String get statusRefunded => 'Zwrócone';

  @override
  String get statusUnknown => 'Status nieznany';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Inny sklep';

  @override
  String get txDetailTitle => 'Transakcja';

  @override
  String get txIdentifiers => 'Identyfikatory';

  @override
  String get txId => 'ID transakcji';

  @override
  String get txCustomer => 'Klient (pseudonimizowany)';

  @override
  String get txProduct => 'Produkt';

  @override
  String get txSubscription => 'ID subskrypcji';

  @override
  String get txPurchasedAt => 'Zakupiono';

  @override
  String get txExpiresAt => 'Wygasa';

  @override
  String get txCountry => 'Kraj';

  @override
  String get txComponents => 'Kwoty dostawcy (waluta oryginalna)';

  @override
  String get txGross => 'Brutto';

  @override
  String get txTax => 'Podatek';

  @override
  String get txCommission => 'Prowizja';

  @override
  String get txProceeds => 'Wpływy';

  @override
  String get txNetModel => 'Model netto';

  @override
  String get txNetModelUnavailable => 'Tylko dla kwot w walucie raportu';

  @override
  String get txSubscriptionState => 'Subskrypcja (bieżący stan)';

  @override
  String get txSubStatus => 'Status';

  @override
  String get txAutoRenew => 'Automatyczne odnawianie';

  @override
  String get txAccess => 'Daje dostęp';

  @override
  String get yes => 'Tak';

  @override
  String get no => 'Nie';

  @override
  String txIndexAsOf(Object time) {
    return 'Indeks na $time';
  }

  @override
  String get settingsAbout => 'Informacje';

  @override
  String get rcConnectTitle => 'Połącz RevenueCat';

  @override
  String get rcKeyLabel => 'Tajny klucz API (v2)';

  @override
  String get rcGuide =>
      'W RevenueCat otwórz Project settings → API keys i utwórz nowy tajny klucz (API v2) z dostępem tylko do odczytu do Charts & metrics, Customer information, Audiences i Project configuration. Klucz jest przechowywany wyłącznie w bezpiecznym magazynie urządzenia i wysyłany tylko do api.revenuecat.com. Klucz należy do dokładnie jednego projektu: dla każdego kolejnego projektu utwórz osobny klucz.';

  @override
  String get rcKeyEmpty => 'Wprowadź klucz.';

  @override
  String get rcKeyPublic => 'To jest publiczny klucz SDK. RevenueWatch potrzebuje tajnego klucza API (v2).';

  @override
  String get rcKeyFormat => 'To nie wygląda na tajny klucz API (v2).';

  @override
  String get rcKeyInvalid => 'Klucz nieprawidłowy lub bez uprawnień';

  @override
  String get rcNoProjects => 'Ten klucz nie ma dostępu do żadnego projektu.';

  @override
  String get rcChooseProject => 'Wybierz projekt';

  @override
  String get rcAudienceHint =>
      'Ten klucz nie ma dostępu do odczytu Audiences. Transakcje i tak zostaną uzupełnione, ale z dostępem do odczytu Audiences znacznie szybciej.';

  @override
  String get txAudienceHint =>
      'Z dostępem do odczytu Audiences dla klucza RevenueCat uzupełnianie historii byłoby znacznie szybsze.';

  @override
  String get rcCheck => 'Sprawdź klucz';

  @override
  String get rcDisconnect => 'Odłącz RevenueCat';

  @override
  String get rcDisconnectBody =>
      'Klucze wszystkich projektów zostaną usunięte. Zachować zapisane dane RevenueCat i indeks transakcji wszystkich projektów jako dane historyczne?';

  @override
  String get disconnectKeep => 'Zachowaj dane';

  @override
  String get disconnectDelete => 'Usuń dane';

  @override
  String get historicalBadge => 'Odłączono – dane historyczne';

  @override
  String get rcReauth => 'Klucz nieprawidłowy – połącz ponownie';

  @override
  String get reconnect => 'Połącz ponownie';

  @override
  String get project => 'Projekt';

  @override
  String get apiKey => 'Klucz API';

  @override
  String get reportCurrency => 'Waluta raportu';

  @override
  String get admobConnectTitle => 'Połącz AdMob';

  @override
  String get admobConnectBody =>
      'Zaloguj się przez Google i zezwól na dostęp tylko do odczytu do raportów AdMob. W RevenueWatch nie wpisujesz żadnego hasła.';

  @override
  String get admobScopeDenied => 'Dostęp do raportów AdMob jest wymagany, aby pokazać przychody z reklam.';

  @override
  String get admobNoAccount => 'Nie znaleziono konta AdMob dla tego konta Google';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Wydawca $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Uwzględniane aplikacje';

  @override
  String get admobMinOneApp => 'Wybierz co najmniej jedną aplikację';

  @override
  String get admobPermissionMissing => 'Brak uprawnień';

  @override
  String get admobReauth => 'Dostęp do AdMob wygasł – połącz ponownie';

  @override
  String admobAccountSwitch(Object id) {
    return 'To konto Google należy do innego konta AdMob ($id). Zastąpić istniejące dane AdMob?';
  }

  @override
  String get admobReplace => 'Zastąp dane';

  @override
  String get admobLocalDisconnect => 'Odłączono lokalnie – cofnięcie dostępu w Google niepotwierdzone';

  @override
  String get googlePermissions => 'Otwórz uprawnienia konta Google';

  @override
  String get admobDisconnect => 'Odłącz AdMob';

  @override
  String get admobDisconnectBody =>
      'Dostęp zostanie cofnięty w Google. Zachować zapisane dane AdMob jako dane historyczne?';

  @override
  String get publisherId => 'ID wydawcy';

  @override
  String get currency => 'Waluta';

  @override
  String get timezone => 'Strefa czasowa';

  @override
  String get lastFetch => 'Ostatnie pobranie';

  @override
  String lastError(Object kind, Object time) {
    return 'Ostatni błąd: $kind, $time';
  }

  @override
  String get statusConnected => 'Połączono';

  @override
  String get statusNotConnected => 'Nie połączono';

  @override
  String get errAuth => 'Autoryzacja';

  @override
  String get errForbidden => 'Uprawnienia';

  @override
  String get errRateLimit => 'Chwilowo zbyt wiele żądań';

  @override
  String get errNetwork => 'Sieć';

  @override
  String get errServer => 'Serwer';

  @override
  String get errInvalid => 'Nieprawidłowa odpowiedź';

  @override
  String get errUnknown => 'Nieznany';

  @override
  String get netModelTitle => 'Model netto';

  @override
  String get vatLabel => 'VAT (%)';

  @override
  String get feeLabel => 'Prowizja sklepu (%)';

  @override
  String get invalidPercent => 'Wprowadź wartość od 0 do 100';

  @override
  String get language => 'Język';

  @override
  String get systemLanguage => 'Język systemu';

  @override
  String get backgroundRefresh => 'Odświeżanie w tle';

  @override
  String get appLock => 'Blokada aplikacji';

  @override
  String get privacyPolicy => 'Polityka prywatności';

  @override
  String get terms => 'Warunki korzystania';

  @override
  String get deleteAll => 'Usuń wszystkie dane lokalne';

  @override
  String get deleteAllBody =>
      'Usuwa zapisane dane, indeks transakcji, stany synchronizacji i wszystkie klucze dostępu. Premium pozostaje aktywne.';

  @override
  String get demoStart => 'Zobacz demo';

  @override
  String get demoEnd => 'Połącz prawdziwe dane';

  @override
  String get demoActive => 'Tryb demo jest aktywny';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Usuń reklamy';

  @override
  String get rateApp => 'Oceń aplikację';

  @override
  String get sendFeedback => 'Wyślij opinię';

  @override
  String get adPrivacyOptions => 'Opcje prywatności reklam';

  @override
  String get welcomeTitle => 'Wszystkie przychody z aplikacji w jednym miejscu';

  @override
  String get welcomeBody =>
      'Subskrypcje z RevenueCat i przychody z reklam z AdMob – razem, tylko do odczytu i dostępne offline.';

  @override
  String get noBackend => 'Bez własnego serwera – Twoje dane pozostają na Twoim urządzeniu.';

  @override
  String get onboardingRcBody => 'Połącz projekt RevenueCat tajnym kluczem tylko do odczytu.';

  @override
  String get onboardingAdBody => 'Połącz konto AdMob przez logowanie Google.';

  @override
  String get onboardingNeedOne => 'Połącz co najmniej jedno źródło lub zobacz demo.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'Zakup jednorazowy, ważny na zawsze. Usuwa wszystkie reklamy i wspiera dalszy rozwój. Wszystkie funkcje pozostają bezpłatne.';

  @override
  String buy(Object price) {
    return 'Kup za $price';
  }

  @override
  String get restorePurchases => 'Przywróć zakupy';

  @override
  String get purchasePending => 'Zakup w toku';

  @override
  String get purchaseThanks => 'Dziękujemy! Premium jest aktywne.';

  @override
  String get nothingToRestore => 'Nie znaleziono zakupu';

  @override
  String get purchaseError => 'Nie udało się sfinalizować zakupu. Spróbuj ponownie później.';

  @override
  String get premiumActive => 'Premium aktywne – dziękujemy!';

  @override
  String get priceUnavailable => 'Cena obecnie niedostępna';

  @override
  String get lockedTitle => 'RevenueWatch jest zablokowany';

  @override
  String get unlock => 'Odblokuj';

  @override
  String get unlockReason => 'Odblokuj, aby zobaczyć swoje przychody';

  @override
  String get feedbackSubject => 'Opinia o RevenueWatch';

  @override
  String get networkError => 'Brak połączenia z serwerem. Spróbuj ponownie.';

  @override
  String get showKey => 'Pokaż klucz';

  @override
  String get hideKey => 'Ukryj klucz';

  @override
  String get paste => 'Wklej';

  @override
  String rcConnectedTo(String project) {
    return 'Połączono z $project';
  }

  @override
  String get confirm => 'Potwierdź';

  @override
  String get admobSignIn => 'Zaloguj się przez Google';

  @override
  String get admobChooseAccount => 'Konto AdMob';

  @override
  String get admobNoApps => 'Na tym koncie AdMob nie ma jeszcze aplikacji.';

  @override
  String get admobAuthFailed => 'Logowanie przez Google nie powiodło się. Spróbuj ponownie.';

  @override
  String get admobFirstReport => 'Wczytywanie pierwszego raportu …';

  @override
  String get admobPermissionMissingBody =>
      'Logowanie przez Google się powiodło, ale AdMob odmówił dostępu do raportów. Sprawdź, czy to konto Google ma dostęp do konta AdMob.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => 'Uwzględnione aplikacje';

  @override
  String get lastCompleteDayLabel => 'Ostatni pełny dzień';

  @override
  String get newBadge => 'Nowa';

  @override
  String get disconnected => 'Odłączono';

  @override
  String get googleNotConfigured => 'Logowanie Google nie jest skonfigurowane w tej wersji (brak ID klienta).';

  @override
  String get saved => 'Zapisano';

  @override
  String get filterCurrentMonth => 'Ten miesiąc';

  @override
  String get txNotFound => 'Tej transakcji nie ma już w indeksie.';

  @override
  String get txStore => 'Sklep';

  @override
  String get txType => 'Typ zdarzenia';

  @override
  String get txPaymentStatus => 'Status płatności';

  @override
  String get txAmount => 'Kwota';

  @override
  String get txReportAmount => 'Kwota w walucie raportu';

  @override
  String get appearance => 'Wygląd';

  @override
  String get appearanceSystem => 'Systemowy';

  @override
  String get appearanceLight => 'Jasny';

  @override
  String get appearanceDark => 'Ciemny';

  @override
  String deltaUp(String value) {
    return 'Wzrost o $value';
  }

  @override
  String deltaDown(String value) {
    return 'Spadek o $value';
  }

  @override
  String deltaFlat(String value) {
    return 'Bez zmian ($value)';
  }

  @override
  String get deltaNoBase => 'Brak wartości porównawczej';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Porównanie niedostępne';

  @override
  String get periodDays7 => 'Ostatnie 7 dni';

  @override
  String get tabOverview => 'Przegląd';

  @override
  String metaUpdated(String time) {
    return 'Zaktualizowano $time';
  }

  @override
  String metaStale(String time) {
    return 'Nieaktualne · stan $time';
  }

  @override
  String metaOffline(String time) {
    return 'Offline · stan $time';
  }

  @override
  String get metaUpdating => 'Aktualizowanie …';

  @override
  String get cardToday => 'Dziś';

  @override
  String get cardYesterday => 'Wczoraj';

  @override
  String get cardThisMonth => 'Ten miesiąc';

  @override
  String get cardThisYear => 'Ten rok';

  @override
  String get cardLastYear => 'Poprzedni rok';

  @override
  String get cmpSameWeekday => 'vs. ten sam dzień tydz. temu';

  @override
  String get cmpPrev7 => 'vs. poprzednie 7 dni';

  @override
  String get cmpPrevMonthSame => 'vs. ten sam okres poprz. miesiąca';

  @override
  String get cmpPrevMonth => 'vs. poprzedni miesiąc';

  @override
  String get cmpPrevYearSame => 'vs. ten sam okres rok temu';

  @override
  String get cmpPrevYear => 'vs. rok wcześniej';

  @override
  String get sectionPeriods => 'Okresy';

  @override
  String todayAsOf(String time) {
    return 'Stan na $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count zakupu w innej walucie',
      many: '+ $count zakupów w innej walucie',
      few: '+ $count zakupy w innej walucie',
      one: '+ 1 zakup w innej walucie',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'O tych liczbach';

  @override
  String todayTzShort(String tz) {
    return 'Dzień AdMob w $tz';
  }

  @override
  String get kpiCurrent => 'Obecnie';

  @override
  String get kpiCurrentGross => 'Obecnie · brutto';

  @override
  String kpiDataUntil(String date) {
    return 'Dane do $date';
  }

  @override
  String get windowLast28 => 'Ostatnie 28 dni';

  @override
  String get windowArpu30 => 'ARPU 30 dni';

  @override
  String get kpiLoadError => 'Nie udało się wczytać';

  @override
  String get legendPeriod => 'Okres';

  @override
  String get previousPeriod => 'Poprzedni okres';

  @override
  String get statSum => 'Suma';

  @override
  String statAverage(String unit) {
    return 'Śr. na $unit';
  }

  @override
  String get statMax => 'Maksimum';

  @override
  String get statMin => 'Minimum';

  @override
  String get statLast => 'Ostatnia wartość';

  @override
  String get basisLabel => 'Podstawa';

  @override
  String get filterLabel => 'Filtr';

  @override
  String get compareLabel => 'Porównanie';

  @override
  String get filterAllProducts => 'Wszystkie produkty';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return '$n min temu';
  }

  @override
  String relHours(int n) {
    return '$n godz. temu';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dnia temu',
      many: '$n dni temu',
      few: '$n dni temu',
      one: '1 dzień temu',
    );
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Status';

  @override
  String get filterAllStatuses => 'Wszystkie statusy';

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
    return '$product, $amount, $status, $type, $store, kraj $country, $time';
  }

  @override
  String get tabAnalysis => 'Analiza';

  @override
  String adTodayProvisional(String tz) {
    return 'Wstępne · czas konta $tz';
  }

  @override
  String get metricClicks => 'Kliknięcia';

  @override
  String get metricMatched => 'Dopasowane żądania';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => 'Według aplikacji';

  @override
  String get filterApp => 'Aplikacja';

  @override
  String get filterPlatform => 'Platforma';

  @override
  String get filterAll => 'Wszystkie';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app: $amount, $share przychodu';
  }

  @override
  String get settingsDataSources => 'Źródła danych';

  @override
  String get settingsPresentation => 'Wyświetlanie';

  @override
  String get settingsSecurity => 'Bezpieczeństwo';

  @override
  String get settingsData => 'Dane';

  @override
  String get customersOpen => 'Klienci';

  @override
  String get customersTitle => 'Klienci';

  @override
  String get customerStateActive => 'Aktywny';

  @override
  String get customerStateCancelled => 'Anulowany – jeszcze aktywny';

  @override
  String get customerStateBillingIssue => 'Problem z płatnością';

  @override
  String get customerStatePaused => 'Wstrzymany';

  @override
  String get customerStateExpired => 'Wygasły';

  @override
  String get customerStateOneTime => 'Tylko zakup jednorazowy';

  @override
  String get customerTrial => 'Okres próbny';

  @override
  String get customerWithAccess => 'z dostępem';

  @override
  String get customerWithoutAccess => 'bez dostępu';

  @override
  String get customerEndingSoon => 'Kończy się w ciągu 7 dni';

  @override
  String get customerReasonVoluntary => 'dobrowolnie';

  @override
  String get customerReasonBillingError => 'błąd płatności';

  @override
  String get customerReasonUnknown => 'powód nieznany';

  @override
  String customerExpiredReason(String reason) {
    return 'Wygasły – $reason';
  }

  @override
  String customerUntil(String date) {
    return 'do $date';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Wczytywanie klientów: $done z $total';
  }

  @override
  String get customersLoadingHint => 'Liczby pojawią się, gdy wszyscy płacący klienci zostaną sprawdzeni.';

  @override
  String get customersEmpty => 'Brak klientów dla tych filtrów.';

  @override
  String get customerFilterState => 'Stan';

  @override
  String get customerFilterAllStates => 'Wszystkie stany';

  @override
  String get customerSort => 'Sortowanie';

  @override
  String get customerSortRevenue => 'Przychód';

  @override
  String get customerSortActiveTime => 'Czas aktywności';

  @override
  String get customerSortLastPurchase => 'Ostatni zakup';

  @override
  String get customerSortEndsAt => 'Najbliższe wygaśnięcie';

  @override
  String get customerSearchHint => 'Szukaj ID klienta';

  @override
  String customersCount(String count) {
    return 'Klienci: $count';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Zakończone: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Czas aktywności: $range';
  }

  @override
  String get customerFilterClear => 'Usuń filtr';

  @override
  String customerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dni', one: '1 dzień');
    return '$_temp0';
  }

  @override
  String customerMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miesiąca',
      many: '$count miesięcy',
      few: '$count miesiące',
      one: '1 miesiąc',
    );
    return '$_temp0';
  }

  @override
  String get customersReasonsTitle => 'Dlaczego subskrypcje się zakończyły';

  @override
  String get customersActiveTitle => 'Czas aktywności klientów';

  @override
  String get customerBucketUnder1 => '< 1 miesiąc';

  @override
  String get customerBucket1to3 => '1–3 miesiące';

  @override
  String get customerBucket3to12 => '3–12 miesięcy';

  @override
  String get customerBucketOver12 => '> 12 miesięcy';

  @override
  String get customerWindow30 => '30 dni';

  @override
  String get customerWindow90 => '90 dni';

  @override
  String get customerWindow12m => '12 miesięcy';

  @override
  String get customerDetailTitle => 'Klient';

  @override
  String get customerIdLabel => 'ID klienta';

  @override
  String get customerCopyId => 'Kopiuj ID klienta';

  @override
  String get customerIdCopied => 'Skopiowano ID klienta';

  @override
  String get customerStatus => 'Stan';

  @override
  String get customerActiveTime => 'Czas aktywności';

  @override
  String get customerRevenue => 'Przychód';

  @override
  String get customerRenewals => 'Odnowienia';

  @override
  String get customerSince => 'Klient od';

  @override
  String get customerEndsAt => 'Koniec';

  @override
  String get customerCancelledAt => 'Anulowano';

  @override
  String get customerTimeline => 'Oś czasu';

  @override
  String get customerSectionSubscription => 'Subskrypcja';

  @override
  String get customerSectionUsage => 'Użytkowanie';

  @override
  String get customerLastOpened => 'Ostatnie otwarcie';

  @override
  String get customerLastSeenCountry => 'Ostatnio widziany w';

  @override
  String get customerStoreCountry => 'Kraj (sklep)';

  @override
  String get customerAppVersion => 'Wersja aplikacji';

  @override
  String get customerUsageAsOf => 'Stan na';

  @override
  String get customerUsageLoading => 'Wczytywanie';

  @override
  String get customerUsageFailed => 'Nie udało się wczytać danych o użytkowaniu';

  @override
  String timelineApp(String version) {
    return 'Aplikacja $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date: $event, $product, $amount';
  }

  @override
  String timelineStarted(String product) {
    return 'Rozpoczęto $product';
  }

  @override
  String timelineEnded(String product) {
    return 'Zakończono $product';
  }

  @override
  String timelineCancelled(String reason) {
    return 'Anulowano ($reason)';
  }

  @override
  String get timelineUncancelled => 'Anulowanie wycofane';

  @override
  String timelineExpired(String reason) {
    return 'Wygasło ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Problem z płatnością';

  @override
  String timelineProductChange(String from, String to) {
    return 'Zmiana z $from na $to';
  }

  @override
  String get timelinePaused => 'Wstrzymano';

  @override
  String get customerOpenDashboard => 'Otwórz w RevenueCat';

  @override
  String get customerDashboardDemo => 'Niedostępne w trybie demo';

  @override
  String get customerDashboardFailed => 'Nie udało się otworzyć przeglądarki';

  @override
  String get txShowCustomer => 'Pokaż klienta';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, aktywny przez $time, przychód $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label: klienci $count';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date: $event';
  }

  @override
  String get rcAddProject => 'Dodaj projekt';

  @override
  String get rcAddAnotherProject => 'Dodaj kolejny projekt';

  @override
  String get rcReplaceKey => 'Zastąp klucz';

  @override
  String get rcEnterKey => 'Wprowadź klucz';

  @override
  String get rcKeyDeveloper =>
      'To jest klucz deweloperski. RevenueWatch wymaga tajnego klucza API (v2) dla każdego projektu.';

  @override
  String get rcKeyOtherProject => 'Ten klucz należy do innego projektu. Nic nie zapisano.';

  @override
  String get rcRemoveProject => 'Usuń';

  @override
  String rcRemoveProjectTitle(String project) {
    return 'Usunąć $project?';
  }

  @override
  String get rcRemoveProjectBody =>
      'Klucz, ikona, wskaźniki, transakcje i klienci tego projektu zostaną usunięci z tego urządzenia. Inne projekty pozostaną bez zmian.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projektu',
      many: '$count projektów',
      few: '$count projekty',
      one: '1 projekt',
    );
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'Wszystkie projekty';

  @override
  String get perProject => 'dla każdego projektu';

  @override
  String withoutProjects(String projects) {
    return 'bez projektu $projects';
  }

  @override
  String staleProjects(String projects) {
    return 'Nieaktualne: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Wciąż sprawdzane: $projects';
  }

  @override
  String get filterNeedsProject => 'Sklep, kraj i produkt można filtrować tylko dla pojedynczego projektu.';

  @override
  String approxValue(String value) {
    return 'ok. $value';
  }

  @override
  String get deltaUnchanged => 'bez zmian';

  @override
  String get cmpSameTime => 'vs. zeszły tydzień, ta sama godzina';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, w przybliżeniu, $comparison';
  }

  @override
  String get todayApproxHint =>
      'Porównanie dla dzisiejszego dnia jest przybliżone: dotyczy tego samego dnia zeszłego tygodnia do godziny wyświetlanej wartości.';

  @override
  String get todayApproxAdHint =>
      'Wartość porównawcza AdMob jest obliczana proporcjonalnie do godziny, ponieważ AdMob nie podaje wartości godzinowych.';

  @override
  String get overviewBasis => 'Przychód w przeglądzie';

  @override
  String overviewBasisInfo(String basis) {
    return 'Udział RevenueCat: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Zeszły tydzień do $time';
  }

  @override
  String get lastWeekFullDay => 'Zeszły tydzień, cały dzień';

  @override
  String get comparisonValue => 'Wartość porównawcza';

  @override
  String get sectionFromIndex => 'Według indeksu transakcji';

  @override
  String get indexIncompleteHint => 'niepełne – historia transakcji nie została jeszcze w pełni sprawdzona';

  @override
  String get countNewPurchases => 'Nowe zakupy';

  @override
  String get countRenewals => 'Odnowienia';

  @override
  String get countOneTime => 'Zakupy jednorazowe';

  @override
  String get countOther => 'Inne zakupy';

  @override
  String get countRefunded => 'Zwrócone';

  @override
  String get sectionTopProducts => 'Produkty o najwyższym przychodzie';

  @override
  String get sectionByProject => 'Według projektu';

  @override
  String get sectionLatestPurchases => 'Ostatnie zakupy dzisiaj';

  @override
  String get noPurchasesToday => 'Dziś jeszcze brak zakupów';
}
