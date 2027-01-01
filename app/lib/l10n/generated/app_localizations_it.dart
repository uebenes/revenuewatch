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
  String get periodLabel => 'Periodo';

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
  String get metricMrr => 'Ricavi ricorrenti mensili (MRR)';

  @override
  String get metricArr => 'Ricavi ricorrenti annuali (ARR)';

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
      'Ricavi ricorrenti da abbonamenti alla fine di ogni periodo, normalizzati a un mese: un abbonamento annuale conta per un dodicesimo. Gli acquisti singoli non sono inclusi. Lordo, prima di detrarre IVA e commissione dello store. Valore di stock – mai sommato tra periodi.';

  @override
  String get descArr =>
      'MRR × 12: estrapola a un anno i ricavi ricorrenti mensili attuali. È un\'estrapolazione, non una previsione. Lordo, prima di detrarre IVA e commissione dello store. Valore di stock – mai sommato tra periodi.';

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
  String get exportCsv => 'Esporta CSV';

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
  String txCoverageComplete(Object time) {
    return 'Verificato completamente · $time';
  }

  @override
  String get txCoveragePartial => 'Cronologia non ancora verificata completamente – completamento in background';

  @override
  String txScanProgress(Object count) {
    return 'Completamento della cronologia in background · $count clienti controllati';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Completamento della cronologia in background · $count clienti paganti controllati';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Aggiornamento dei clienti paganti · $done di $total';
  }

  @override
  String get txTodayProgress => 'Caricamento degli acquisti di oggi';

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
  String get settingsAbout => 'Informazioni';

  @override
  String get rcConnectTitle => 'Collega RevenueCat';

  @override
  String get rcKeyLabel => 'Chiave API segreta (v2)';

  @override
  String get rcGuide =>
      'In RevenueCat apri Project settings → API keys e crea una nuova chiave segreta (API v2) con accesso in sola lettura a Charts & metrics, Customer information, Audiences e Project configuration. La chiave viene salvata solo nell\'archivio sicuro del tuo dispositivo e inviata solo ad api.revenuecat.com. Una chiave appartiene a un solo progetto: crea una chiave separata per ogni progetto aggiuntivo.';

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
  String get rcAudienceHint =>
      'A questa chiave manca l\'accesso in lettura ad Audiences. Le transazioni vengono comunque completate, ma molto più velocemente con l\'accesso in lettura ad Audiences.';

  @override
  String get txAudienceHint =>
      'Con l\'accesso in lettura ad Audiences per la chiave RevenueCat, il completamento della cronologia sarebbe molto più veloce.';

  @override
  String get rcCheck => 'Verifica chiave';

  @override
  String get rcDisconnect => 'Scollega RevenueCat';

  @override
  String get rcDisconnectBody =>
      'Le chiavi di tutti i progetti verranno rimosse. Conservare i dati RevenueCat in cache e l\'indice delle transazioni di tutti i progetti come dati storici?';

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
  String get appLock => 'Blocco app';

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

  @override
  String get appearance => 'Aspetto';

  @override
  String get appearanceSystem => 'Sistema';

  @override
  String get appearanceLight => 'Chiaro';

  @override
  String get appearanceDark => 'Scuro';

  @override
  String deltaUp(String value) {
    return 'Aumento di $value';
  }

  @override
  String deltaDown(String value) {
    return 'Calo di $value';
  }

  @override
  String deltaFlat(String value) {
    return 'Invariato ($value)';
  }

  @override
  String get deltaNoBase => 'Nessun valore di confronto';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Confronto non disponibile';

  @override
  String get periodDays7 => 'Ultimi 7 giorni';

  @override
  String get tabOverview => 'Panoramica';

  @override
  String metaUpdated(String time) {
    return 'Aggiornato $time';
  }

  @override
  String metaStale(String time) {
    return 'Non aggiornato · al $time';
  }

  @override
  String metaOffline(String time) {
    return 'Offline · al $time';
  }

  @override
  String get metaUpdating => 'Aggiornamento …';

  @override
  String get cardToday => 'Oggi';

  @override
  String get cardYesterday => 'Ieri';

  @override
  String get cardThisMonth => 'Questo mese';

  @override
  String get cardThisYear => 'Quest’anno';

  @override
  String get cardLastYear => 'Anno scorso';

  @override
  String get cmpSameWeekday => 'vs. stesso giorno sett. scorsa';

  @override
  String get cmpPrev7 => 'vs. 7 giorni precedenti';

  @override
  String get cmpPrevMonthSame => 'vs. stesso periodo mese scorso';

  @override
  String get cmpPrevMonth => 'vs. mese precedente';

  @override
  String get cmpPrevYearSame => 'vs. stesso periodo anno scorso';

  @override
  String get cmpPrevYear => 'vs. anno precedente';

  @override
  String get sectionPeriods => 'Periodi';

  @override
  String todayAsOf(String time) {
    return 'Alle $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count acquisti in altre valute',
      one: '+ 1 acquisto in altra valuta',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'Informazioni su questi dati';

  @override
  String todayTzShort(String tz) {
    return 'Giorno AdMob in $tz';
  }

  @override
  String get kpiCurrent => 'Attuale';

  @override
  String get kpiCurrentGross => 'Attuale · lordo';

  @override
  String kpiDataUntil(String date) {
    return 'Dati fino al $date';
  }

  @override
  String get windowLast28 => 'Ultimi 28 giorni';

  @override
  String get windowArpu30 => 'ARPU 30 giorni';

  @override
  String get kpiLoadError => 'Impossibile caricare';

  @override
  String get legendPeriod => 'Periodo';

  @override
  String get previousPeriod => 'Periodo precedente';

  @override
  String get statSum => 'Somma';

  @override
  String statAverage(String unit) {
    return 'Media per $unit';
  }

  @override
  String get statMax => 'Massimo';

  @override
  String get statMin => 'Minimo';

  @override
  String get statLast => 'Ultimo valore';

  @override
  String get basisLabel => 'Base';

  @override
  String get filterLabel => 'Filtro';

  @override
  String get compareLabel => 'Confronto';

  @override
  String get filterAllProducts => 'Tutti i prodotti';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return '$n min fa';
  }

  @override
  String relHours(int n) {
    return '$n h fa';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n giorni fa', one: '1 giorno fa');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Stato';

  @override
  String get filterAllStatuses => 'Tutti gli stati';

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
    return '$product, $amount, $status, $type, $store, paese $country, $time';
  }

  @override
  String get tabAnalysis => 'Analisi';

  @override
  String adTodayProvisional(String tz) {
    return 'Provvisorio · ora account $tz';
  }

  @override
  String get metricClicks => 'Clic';

  @override
  String get metricMatched => 'Richieste abbinate';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => 'Per app';

  @override
  String get filterApp => 'App';

  @override
  String get filterPlatform => 'Piattaforma';

  @override
  String get filterAll => 'Tutte';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app: $amount, $share delle entrate';
  }

  @override
  String get settingsDataSources => 'Origini dati';

  @override
  String get settingsPresentation => 'Visualizzazione';

  @override
  String get settingsSecurity => 'Sicurezza';

  @override
  String get settingsData => 'Dati';

  @override
  String get customersOpen => 'Clienti';

  @override
  String get customersTitle => 'Clienti';

  @override
  String get customerStateActive => 'Attivo';

  @override
  String get customerStateCancelled => 'Disdetto – ancora attivo';

  @override
  String get customerStateBillingIssue => 'Problema di pagamento';

  @override
  String get customerStatePaused => 'In pausa';

  @override
  String get customerStateExpired => 'Scaduto';

  @override
  String get customerStateOneTime => 'Solo acquisto singolo';

  @override
  String get customerTrial => 'Prova';

  @override
  String get customerWithAccess => 'con accesso';

  @override
  String get customerWithoutAccess => 'senza accesso';

  @override
  String get customerEndingSoon => 'Termina entro 7 giorni';

  @override
  String get customerReasonVoluntary => 'volontario';

  @override
  String get customerReasonBillingError => 'errore di pagamento';

  @override
  String get customerReasonUnknown => 'motivo sconosciuto';

  @override
  String customerExpiredReason(String reason) {
    return 'Scaduto – $reason';
  }

  @override
  String customerUntil(String date) {
    return 'fino al $date';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Caricamento clienti: $done di $total';
  }

  @override
  String get customersLoadingHint => 'I numeri compaiono quando tutti i clienti paganti sono stati verificati.';

  @override
  String get customersEmpty => 'Nessun cliente corrisponde a questi filtri.';

  @override
  String get customerFilterState => 'Stato';

  @override
  String get customerFilterAllStates => 'Tutti gli stati';

  @override
  String get customerSort => 'Ordina';

  @override
  String get customerSortRevenue => 'Ricavi';

  @override
  String get customerSortActiveTime => 'Tempo attivo';

  @override
  String get customerSortLastPurchase => 'Ultimo acquisto';

  @override
  String get customerSortEndsAt => 'Prossima scadenza';

  @override
  String get customerSearchHint => 'Cerca ID cliente';

  @override
  String customersCount(String count) {
    return '$count clienti';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Terminato: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Tempo attivo: $range';
  }

  @override
  String get customerFilterClear => 'Rimuovi filtro';

  @override
  String customerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count giorni', one: '1 giorno');
    return '$_temp0';
  }

  @override
  String customerMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count mesi', one: '1 mese');
    return '$_temp0';
  }

  @override
  String get customersReasonsTitle => 'Perché gli abbonamenti sono terminati';

  @override
  String get customersActiveTitle => 'Tempo attivo dei clienti';

  @override
  String get customerBucketUnder1 => '< 1 mese';

  @override
  String get customerBucket1to3 => '1–3 mesi';

  @override
  String get customerBucket3to12 => '3–12 mesi';

  @override
  String get customerBucketOver12 => '> 12 mesi';

  @override
  String get customerWindow30 => '30 giorni';

  @override
  String get customerWindow90 => '90 giorni';

  @override
  String get customerWindow12m => '12 mesi';

  @override
  String get customerDetailTitle => 'Cliente';

  @override
  String get customerIdLabel => 'ID cliente';

  @override
  String get customerCopyId => 'Copia ID cliente';

  @override
  String get customerIdCopied => 'ID cliente copiato';

  @override
  String get customerStatus => 'Stato';

  @override
  String get customerActiveTime => 'Tempo attivo';

  @override
  String get customerRevenue => 'Ricavi';

  @override
  String get customerRenewals => 'Rinnovi';

  @override
  String get customerSince => 'Cliente dal';

  @override
  String get customerEndsAt => 'Termina';

  @override
  String get customerCancelledAt => 'Disdetto il';

  @override
  String get customerTimeline => 'Cronologia';

  @override
  String get customerSectionSubscription => 'Abbonamento';

  @override
  String get customerSectionUsage => 'Utilizzo';

  @override
  String get customerLastOpened => 'Ultima apertura';

  @override
  String get customerLastSeenCountry => 'Ultimo accesso da';

  @override
  String get customerStoreCountry => 'Paese (store)';

  @override
  String get customerAppVersion => 'Versione dell\'app';

  @override
  String get customerUsageAsOf => 'Aggiornato al';

  @override
  String get customerUsageLoading => 'Caricamento';

  @override
  String get customerUsageFailed => 'Impossibile caricare i dati di utilizzo';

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
    return '$product iniziato';
  }

  @override
  String timelineEnded(String product) {
    return '$product terminato';
  }

  @override
  String timelineCancelled(String reason) {
    return 'Disdetto ($reason)';
  }

  @override
  String get timelineUncancelled => 'Disdetta revocata';

  @override
  String timelineExpired(String reason) {
    return 'Scaduto ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Problema di pagamento';

  @override
  String timelineProductChange(String from, String to) {
    return 'Passato da $from a $to';
  }

  @override
  String get timelinePaused => 'Messo in pausa';

  @override
  String get customerOpenDashboard => 'Apri in RevenueCat';

  @override
  String get customerDashboardDemo => 'Non disponibile in modalità demo';

  @override
  String get customerDashboardFailed => 'Impossibile aprire il browser';

  @override
  String get txShowCustomer => 'Mostra cliente';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, attivo per $time, ricavi $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label: $count clienti';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date: $event';
  }

  @override
  String get rcAddProject => 'Aggiungi progetto';

  @override
  String get rcAddAnotherProject => 'Aggiungi un altro progetto';

  @override
  String get rcReplaceKey => 'Sostituisci chiave';

  @override
  String get rcEnterKey => 'Inserisci chiave';

  @override
  String get rcKeyDeveloper =>
      'Questa è una chiave sviluppatore. RevenueWatch richiede una chiave API segreta (v2) per ogni progetto.';

  @override
  String get rcKeyOtherProject => 'Questa chiave appartiene a un altro progetto. Non è stato salvato nulla.';

  @override
  String get rcRemoveProject => 'Rimuovi';

  @override
  String rcRemoveProjectTitle(String project) {
    return 'Rimuovere $project?';
  }

  @override
  String get rcRemoveProjectBody =>
      'Chiave, icona, metriche, transazioni e clienti di questo progetto verranno eliminati da questo dispositivo. Gli altri progetti restano invariati.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count progetti', one: '1 progetto');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'Tutti i progetti';

  @override
  String get perProject => 'per progetto';

  @override
  String withoutProjects(String projects) {
    return 'senza il progetto $projects';
  }

  @override
  String staleProjects(String projects) {
    return 'Non aggiornato: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Ancora in verifica: $projects';
  }

  @override
  String get filterNeedsProject => 'Store, paese e prodotto si possono filtrare solo per un singolo progetto.';

  @override
  String approxValue(String value) {
    return 'ca. $value';
  }

  @override
  String get deltaUnchanged => 'invariato';

  @override
  String get cmpSameTime => 'vs. sett. scorsa, stessa ora';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, approssimativo, $comparison';
  }

  @override
  String get todayApproxHint =>
      'Il confronto per oggi è un\'approssimazione: riguarda lo stesso giorno della settimana scorsa fino all\'ora del valore mostrato.';

  @override
  String get todayApproxAdHint =>
      'Il valore di confronto AdMob è calcolato in proporzione all\'ora, perché AdMob non fornisce valori orari.';

  @override
  String get overviewBasis => 'Ricavi nella panoramica';

  @override
  String overviewBasisInfo(String basis) {
    return 'Quota RevenueCat: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Sett. scorsa fino alle $time';
  }

  @override
  String get lastWeekFullDay => 'Sett. scorsa, giorno intero';

  @override
  String get comparisonValue => 'Valore di confronto';

  @override
  String get sectionFromIndex => 'Dall\'indice delle transazioni';

  @override
  String get indexIncompleteHint =>
      'incompleto – la cronologia delle transazioni non è ancora stata verificata del tutto';

  @override
  String get countNewPurchases => 'Nuovi acquisti';

  @override
  String get countRenewals => 'Rinnovi';

  @override
  String get countOneTime => 'Acquisti una tantum';

  @override
  String get countOther => 'Altri acquisti';

  @override
  String get countRefunded => 'Rimborsati';

  @override
  String get sectionTopProducts => 'Prodotti con più ricavi';

  @override
  String get sectionByProject => 'Per progetto';

  @override
  String get sectionLatestPurchases => 'Ultimi acquisti di oggi';

  @override
  String get noPurchasesToday => 'Ancora nessun acquisto oggi';
}
