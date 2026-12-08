// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabCombined => 'Totale';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transazioni';

  @override
  String get tabSettings => 'Impostazioni';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Modalità demo – dati sintetici';

  @override
  String notConnectedTitle(Object source) {
    return '$source non collegato';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Collega $source per vedere qui i tuoi dati.';
  }

  @override
  String get connect => 'Collega';

  @override
  String get retry => 'Riprova';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get delete => 'Elimina';

  @override
  String get close => 'Chiudi';

  @override
  String get next => 'Avanti';

  @override
  String get skip => 'Salta';

  @override
  String get done => 'Fine';

  @override
  String asOf(Object time) {
    return 'Aggiornato al $time';
  }

  @override
  String offlineAsOf(Object time) {
    return 'Offline – aggiornato al $time';
  }

  @override
  String get staleHint => 'Aggiornamento non riuscito – vengono mostrati gli ultimi dati salvati';

  @override
  String get never => 'mai';

  @override
  String get loading => 'Caricamento …';

  @override
  String get notAvailable => 'non disponibile';

  @override
  String get unknownValue => 'sconosciuto';

  @override
  String get provisional => 'provvisorio';

  @override
  String get incomplete => 'incompleto';

  @override
  String get noData => 'Nessun dato per questo periodo';

  @override
  String get noDataAvailable => 'Nessun dato disponibile';

  @override
  String get periodLabel => 'Periodo';

  @override
  String get metricLabel => 'Metrica';

  @override
  String get resolutionLabel => 'Risoluzione';

  @override
  String get periodCurrentMonth => 'Questo mese fino a ieri';

  @override
  String get periodLastMonth => 'Mese scorso';

  @override
  String get periodDays30 => 'Ultimi 30 giorni';

  @override
  String get periodDays90 => 'Ultimi 90 giorni';

  @override
  String periodMonths(int count) {
    return 'Ultimi $count mesi';
  }

  @override
  String get resolutionDay => 'Giorno';

  @override
  String get resolutionWeek => 'Settimana';

  @override
  String get resolutionMonth => 'Mese';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Ricavi lordi';

  @override
  String get metricNet => 'Netto (modello)';

  @override
  String get metricNewCustomers => 'Nuovi clienti';

  @override
  String get metricActiveCustomers => 'Clienti attivi';

  @override
  String get metricMrr => 'MRR';

  @override
  String get metricSubscriptions => 'Abbonamenti a pagamento attivi';

  @override
  String get metricChurn => 'Tasso di abbandono';

  @override
  String get metricArpu => 'Ricavo per utente';

  @override
  String get descGross =>
      'Ricavi da abbonamenti e acquisti al netto dei rimborsi, nella valuta del report, come forniti da RevenueCat.';

  @override
  String get descNet =>
      'Stima: lordo ÷ (1 + IVA) × (1 − commissione dello store) con le percentuali salvate. Non è un pagamento né una consulenza fiscale.';

  @override
  String get descNewCustomers =>
      'Nuovi clienti RevenueCat registrati, per data di coorte. Non sono installazioni né solo utenti paganti.';

  @override
  String get descActiveCustomers =>
      'Clienti unici con attività dell\'SDK RevenueCat al giorno, indipendentemente dagli acquisti. Solo gli ultimi 28 giorni completi sono disponibili in modo affidabile.';

  @override
  String get descMrr =>
      'Ricavi ricorrenti mensili alla fine di ogni periodo. Valore di stock – mai sommato tra periodi.';

  @override
  String get descSubscriptions =>
      'Abbonamenti a pagamento attivi alla fine di ogni periodo. Valore di stock; gli abbonamenti disdetti restano attivi fino alla fine dell\'accesso.';

  @override
  String get descChurn =>
      'Perdita netta di abbonamenti a pagamento ÷ abbonamenti attivi a inizio periodo × 100. Tasso nativo di RevenueCat per giorno, settimana o mese – mai una media di tassi giornalieri.';

  @override
  String get descArpu =>
      'ARPU a 30 giorni per coorte di nuovi clienti: ricavi dei giorni 0–30 per nuovo cliente. Le coorti non mature sono escluse.';

  @override
  String get metricAdRevenue => 'Ricavi pubblicitari';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Impressioni';

  @override
  String get metricRequests => 'Richieste di annunci';

  @override
  String get metricMatchRate => 'Tasso di corrispondenza';

  @override
  String get metricShowRate => 'Tasso di visualizzazione';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Ricavi Android';

  @override
  String get metricIosRevenue => 'Ricavi iOS';

  @override
  String get descAdRevenue => 'Guadagni AdMob stimati delle app selezionate. Senza detrazione di commissioni o IVA.';

  @override
  String get descEcpm =>
      'Guadagni per 1.000 impressioni, calcolati dai totali del periodo (ponderati per impressioni).';

  @override
  String get descImpressions => 'Impressioni di annunci effettivamente pubblicate.';

  @override
  String get descRequests => 'Numero di richieste di annunci.';

  @override
  String get descMatchRate =>
      'Richieste corrispondenti ÷ richieste di annunci × 100, calcolato dai totali – mai una media di tassi.';

  @override
  String get descShowRate => 'Impressioni ÷ richieste corrispondenti × 100.';

  @override
  String get descCtr => 'Clic ÷ impressioni × 100.';

  @override
  String get descAndroidRevenue => 'Guadagni AdMob stimati delle app Android selezionate.';

  @override
  String get descIosRevenue => 'Guadagni AdMob stimati delle app iOS selezionate.';

  @override
  String get metricInfo => 'Informazioni su questa metrica';

  @override
  String get window28 => 'Finestra di 28 giorni';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count periodi incompleti esclusi',
      one: '1 periodo incompleto escluso',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Impossibile caricare il grafico.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, dal $start al $end. Minimo $min, massimo $max, ultimo $last.';
  }

  @override
  String chartPoint(Object date, Object value) {
    return '$date: $value';
  }

  @override
  String get exportCsv => 'Esporta CSV';

  @override
  String get tileGross => 'Ricavi lordi';

  @override
  String get tileNet => 'Netto (modello)';

  @override
  String get tileMrr => 'MRR attuale';

  @override
  String get tileSubscriptions => 'Abbonamenti attivi';

  @override
  String get tileActiveCustomers => 'Clienti attivi (28 giorni)';

  @override
  String get tileAdRevenue => 'Ricavi pubblicitari';

  @override
  String get tileEcpm => 'eCPM';

  @override
  String get tileImpressions => 'Impressioni';

  @override
  String tilePlatformSplit(Object android, Object ios) {
    return 'Android $android · iOS $ios';
  }

  @override
  String get tileTotal => 'Ricavi totali';

  @override
  String get tileSubscriptionShare => 'Abbonamenti';

  @override
  String get tileAdShare => 'Pubblicità';

  @override
  String get tileAdSharePercent => 'Quota pubblicitaria';

  @override
  String get tileChange => 'rispetto al periodo precedente';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Modello · IVA $vat % · commissione $fee %';
  }

  @override
  String get netModelDisclaimer => 'Stima – non è un pagamento né una consulenza fiscale.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected di $total app';
  }

  @override
  String get admobDelay => 'I dati AdMob arrivano con alcune ore di ritardo; gli ultimi giorni sono provvisori.';

  @override
  String admobTimezone(Object tz) {
    return 'Giorni del report in $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Caricamento cronologia … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Ultimo giorno completo: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob ha fornito importi in $currency anziché nella valuta del report.';
  }

  @override
  String get newAppsHint => 'Le nuove app del tuo account AdMob non sono ancora incluse.';

  @override
  String historyUnavailable(Object date) {
    return 'Nessun dato disponibile prima del $date';
  }

  @override
  String get mixedBasisHint =>
      'Totale = ricavi da abbonamenti contabilizzati + ricavi pubblicitari stimati. Base mista, non un pagamento.';

  @override
  String tzHint(Object tz) {
    return 'Giorni AdMob in $tz, giorni RevenueCat in UTC';
  }

  @override
  String get connectAdMobHint => 'Collega AdMob per includere i ricavi pubblicitari';

  @override
  String get connectRcHint => 'Collega RevenueCat per includere i ricavi da abbonamenti';

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'Gli importi AdMob sono in $adCurrency, gli abbonamenti in $rcCurrency: nessun totale viene calcolato.';
  }

  @override
  String get basisGross => 'Lordo';

  @override
  String get basisNet => 'Modello netto';

  @override
  String get firstLoad => 'Primo caricamento dei tuoi dati …';

  @override
  String get seriesSubscriptions => 'Abbonamenti';

  @override
  String get seriesAds => 'Pubblicità';

  @override
  String txCoverageComplete(Object time) {
    return 'Verificato completamente · $time';
  }

  @override
  String get txCoveragePartial => 'Forse incompleto – consigliata una sincronizzazione completa';

  @override
  String txLastQuick(Object time) {
    return 'Ultima sincronizzazione rapida: $time';
  }

  @override
  String get quickSync => 'Sincronizzazione rapida';

  @override
  String get fullSync => 'Sincronizzazione completa';

  @override
  String get fullSyncResume => 'Riprendi sincronizzazione completa';

  @override
  String get fullSyncResumeHint => 'Una sincronizzazione completa è stata interrotta.';

  @override
  String syncProgress(Object done, Object total) {
    return '$done di $total clienti controllati';
  }

  @override
  String get syncRunning => 'Sincronizzazione …';

  @override
  String get filterToday => 'Oggi';

  @override
  String get filter7 => '7 giorni';

  @override
  String get filter30 => '30 giorni';

  @override
  String get filterAllStores => 'Tutti gli store';

  @override
  String get filterAllTypes => 'Tutti i tipi';

  @override
  String get filterAllCountries => 'Tutti i paesi';

  @override
  String get searchHint => 'Prodotto, cliente o ID transazione';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagamenti', one: '1 pagamento');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagamenti', one: '1 pagamento');
    return '$_temp0 in totale · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'Nessuna transazione per questo filtro';

  @override
  String get loadMore => 'Carica altro';

  @override
  String get eventRenewal => 'Rinnovo';

  @override
  String get eventInitial => 'Primo acquisto';

  @override
  String get eventOneTime => 'Acquisto singolo';

  @override
  String get eventChange => 'Cambio prodotto';

  @override
  String get eventRefund => 'Rimborso';

  @override
  String get eventUnknown => 'Sconosciuto';

  @override
  String get statusPaid => 'Pagato';

  @override
  String get statusRefunded => 'Rimborsato';

  @override
  String get statusUnknown => 'Stato sconosciuto';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Altro store';

  @override
  String get txDetailTitle => 'Transazione';

  @override
  String get txIdentifiers => 'Identificativi';

  @override
  String get txId => 'ID transazione';

  @override
  String get txCustomer => 'Cliente (pseudonimizzato)';

  @override
  String get txProduct => 'Prodotto';

  @override
  String get txSubscription => 'ID abbonamento';

  @override
  String get txPurchasedAt => 'Acquistato';

  @override
  String get txExpiresAt => 'Scade';

  @override
  String get txEvent => 'Evento';

  @override
  String get txCountry => 'Paese';

  @override
  String get txComponents => 'Importi del fornitore (valuta originale)';

  @override
  String get txGross => 'Lordo';

  @override
  String get txTax => 'Imposte';

  @override
  String get txCommission => 'Commissione';

  @override
  String get txProceeds => 'Proventi';

  @override
  String get txNetModel => 'Modello netto';

  @override
  String get txNetModelUnavailable => 'Solo per importi nella valuta del report';

  @override
  String get txSubscriptionState => 'Abbonamento (stato attuale)';

  @override
  String get txSubStatus => 'Stato';

  @override
  String get txAutoRenew => 'Rinnovo automatico';

  @override
  String get txAccess => 'Concede l\'accesso';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String txIndexAsOf(Object time) {
    return 'Indice al $time';
  }

  @override
  String get settingsConnections => 'Connessioni';

  @override
  String get settingsDisplay => 'Visualizzazione e calcolo';

  @override
  String get settingsPrivacy => 'Privacy e sicurezza';

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String get rcConnectTitle => 'Collega RevenueCat';

  @override
  String get rcKeyLabel => 'Chiave API segreta (v2)';

  @override
  String get rcGuide =>
      'In RevenueCat apri Project settings → API keys e crea una nuova chiave segreta (API v2) con accesso in sola lettura a Charts & metrics, Customer information e Project configuration. La chiave viene salvata solo nell\'archivio sicuro del tuo dispositivo e inviata solo ad api.revenuecat.com.';

  @override
  String get rcKeyEmpty => 'Inserisci una chiave.';

  @override
  String get rcKeyPublic => 'Questa è una chiave SDK pubblica. RevenueWatch richiede una chiave API segreta (v2).';

  @override
  String get rcKeyFormat => 'Non sembra una chiave API segreta (v2).';

  @override
  String get rcKeyInvalid => 'Chiave non valida o senza autorizzazione';

  @override
  String get rcNoProjects => 'Questa chiave non ha accesso ad alcun progetto.';

  @override
  String get rcChooseProject => 'Scegli progetto';

  @override
  String get rcProjectSwitchWarn => 'Passare a un altro progetto elimina tutti i dati del progetto precedente.';

  @override
  String get rcCheck => 'Verifica chiave';

  @override
  String get rcDisconnect => 'Scollega RevenueCat';

  @override
  String get rcDisconnectBody =>
      'La chiave verrà rimossa. Conservare i dati RevenueCat in cache e l\'indice delle transazioni come dati storici?';

  @override
  String get disconnectKeep => 'Conserva dati';

  @override
  String get disconnectDelete => 'Elimina dati';

  @override
  String get historicalBadge => 'Scollegato – dati storici';

  @override
  String get rcReauth => 'Chiave non valida – ricollega';

  @override
  String get reconnect => 'Ricollega';

  @override
  String get project => 'Progetto';

  @override
  String get apiKey => 'Chiave API';

  @override
  String get reportCurrency => 'Valuta del report';

  @override
  String get reportCurrencyHint => 'I dati RevenueCat vengono richiesti in questa valuta. Modificarla li ricarica.';

  @override
  String get admobConnectTitle => 'Collega AdMob';

  @override
  String get admobConnectBody =>
      'Accedi con Google e consenti l\'accesso in sola lettura ai report AdMob. In RevenueWatch non viene inserita alcuna password.';

  @override
  String get admobScopeDenied => 'L\'accesso ai report AdMob è necessario per mostrare i tuoi ricavi pubblicitari.';

  @override
  String get admobNoAccount => 'Nessun account AdMob trovato per questo account Google';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Publisher $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'App da includere';

  @override
  String get admobMinOneApp => 'Seleziona almeno un\'app';

  @override
  String get admobPermissionMissing => 'Autorizzazione mancante';

  @override
  String get admobReauth => 'Accesso AdMob scaduto – ricollega';

  @override
  String admobAccountSwitch(Object id) {
    return 'Questo account Google appartiene a un altro account AdMob ($id). Sostituire i dati AdMob esistenti?';
  }

  @override
  String get admobReplace => 'Sostituisci dati';

  @override
  String get admobLocalDisconnect => 'Scollegato localmente – revoca presso Google non confermata';

  @override
  String get googlePermissions => 'Apri le autorizzazioni dell\'account Google';

  @override
  String get admobDisconnect => 'Scollega AdMob';

  @override
  String get admobDisconnectBody =>
      'L\'accesso verrà revocato presso Google. Conservare i dati AdMob in cache come dati storici?';

  @override
  String get publisherId => 'ID publisher';

  @override
  String get currency => 'Valuta';

  @override
  String get timezone => 'Fuso orario';

  @override
  String get lastFetch => 'Ultimo recupero';

  @override
  String lastError(Object kind, Object time) {
    return 'Ultimo errore: $kind, $time';
  }

  @override
  String get statusConnected => 'Collegato';

  @override
  String get statusNotConnected => 'Non collegato';

  @override
  String get errAuth => 'Autorizzazione';

  @override
  String get errForbidden => 'Permesso';

  @override
  String get errRateLimit => 'Troppe richieste al momento';

  @override
  String get errNetwork => 'Rete';

  @override
  String get errServer => 'Server';

  @override
  String get errInvalid => 'Risposta non valida';

  @override
  String get errUnknown => 'Sconosciuto';

  @override
  String get netModelTitle => 'Modello netto';

  @override
  String get vatLabel => 'IVA (%)';

  @override
  String get feeLabel => 'Commissione store (%)';

  @override
  String get invalidPercent => 'Inserisci un valore tra 0 e 100';

  @override
  String get language => 'Lingua';

  @override
  String get systemLanguage => 'Lingua di sistema';

  @override
  String get backgroundRefresh => 'Aggiornamento in background';

  @override
  String get backgroundRefreshDesc => 'Circa ogni ora, quando il sistema lo consente';

  @override
  String get appLock => 'Blocco app';

  @override
  String get appLockDesc => 'Richiedi Face ID, impronta digitale o codice del dispositivo';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get terms => 'Condizioni d\'uso';

  @override
  String get deleteAll => 'Elimina tutti i dati locali';

  @override
  String get deleteAllBody =>
      'Rimuove dati in cache, indice delle transazioni, stati di sincronizzazione e tutte le chiavi di accesso. Premium resta attivo.';

  @override
  String get demoStart => 'Guarda la demo';

  @override
  String get demoEnd => 'Collega dati reali';

  @override
  String get demoActive => 'La modalità demo è attiva';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Rimuovi pubblicità';

  @override
  String get rateApp => 'Valuta l\'app';

  @override
  String get sendFeedback => 'Invia feedback';

  @override
  String get adPrivacyOptions => 'Opzioni privacy annunci';

  @override
  String get syncStatus => 'Stato sincronizzazione';

  @override
  String get welcomeTitle => 'Tutti i ricavi delle tue app a colpo d\'occhio';

  @override
  String get welcomeBody =>
      'Abbonamenti da RevenueCat e ricavi pubblicitari da AdMob – combinati, in sola lettura e disponibili offline.';

  @override
  String get noBackend => 'Nessun server nostro – i tuoi dati restano sul tuo dispositivo.';

  @override
  String get onboardingRcBody => 'Collega il tuo progetto RevenueCat con una chiave segreta in sola lettura.';

  @override
  String get onboardingAdBody => 'Collega il tuo account AdMob tramite l\'accesso Google.';

  @override
  String get onboardingNeedOne => 'Collega almeno una fonte o guarda la demo.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'Acquisto singolo, valido per sempre. Rimuove tutta la pubblicità e sostiene lo sviluppo. Tutte le funzioni restano gratuite.';

  @override
  String buy(Object price) {
    return 'Acquista per $price';
  }

  @override
  String get restorePurchases => 'Ripristina acquisti';

  @override
  String get purchasePending => 'Acquisto in sospeso';

  @override
  String get purchaseThanks => 'Grazie! Premium è attivo.';

  @override
  String get nothingToRestore => 'Nessun acquisto trovato';

  @override
  String get purchaseError => 'Impossibile completare l\'acquisto. Riprova più tardi.';

  @override
  String get premiumActive => 'Premium attivo – grazie!';

  @override
  String get priceUnavailable => 'Prezzo al momento non disponibile';

  @override
  String get lockedTitle => 'RevenueWatch è bloccato';

  @override
  String get unlock => 'Sblocca';

  @override
  String get unlockReason => 'Sblocca per vedere i tuoi ricavi';

  @override
  String get feedbackSubject => 'Feedback su RevenueWatch';

  @override
  String get csvDemoNote => 'DEMO – dati sintetici';

  @override
  String get unitPercent => 'Percentuale';

  @override
  String get unitCount => 'Numero';

  @override
  String get networkError => 'Nessuna connessione al server. Riprova.';

  @override
  String get showKey => 'Mostra chiave';

  @override
  String get hideKey => 'Nascondi chiave';

  @override
  String get paste => 'Incolla';

  @override
  String rcConnectedTo(String project) {
    return 'Collegato a $project';
  }

  @override
  String get confirm => 'Conferma';

  @override
  String get admobSignIn => 'Accedi con Google';

  @override
  String get admobChooseAccount => 'Account AdMob';

  @override
  String get admobNoApps => 'Non ci sono ancora app in questo account AdMob.';

  @override
  String get admobAuthFailed => 'Accesso con Google non riuscito. Riprova.';

  @override
  String get admobFirstReport => 'Caricamento del primo report …';

  @override
  String get admobPermissionMissingBody =>
      'L\'accesso con Google è riuscito, ma AdMob ha negato l\'accesso ai report. Verifica che questo account Google abbia accesso all\'account AdMob.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get statusLabel => 'Stato';

  @override
  String get includedApps => 'App incluse';

  @override
  String get lastCompleteDayLabel => 'Ultimo giorno completo';

  @override
  String get newBadge => 'Nuova';

  @override
  String get disconnected => 'Scollegato';

  @override
  String get googleNotConfigured => 'L\'accesso con Google non è configurato in questa build (ID client mancante).';

  @override
  String get saved => 'Salvato';

  @override
  String get filterCurrentMonth => 'Questo mese';

  @override
  String get txNotFound => 'Questa transazione non è più nell\'indice.';

  @override
  String get txStore => 'Store';

  @override
  String get txType => 'Tipo di evento';

  @override
  String get txPaymentStatus => 'Stato del pagamento';

  @override
  String get txAmount => 'Importo';

  @override
  String get txReportAmount => 'Importo nella valuta del report';
}
