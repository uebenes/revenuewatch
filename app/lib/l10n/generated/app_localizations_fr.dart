// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transactions';

  @override
  String get tabSettings => 'Réglages';

  @override
  String get demoBadge => 'DÉMO';

  @override
  String get demoBanner => 'Mode démo – données synthétiques';

  @override
  String notConnectedTitle(Object source) {
    return '$source non connecté';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Connectez $source pour voir vos chiffres ici.';
  }

  @override
  String get connect => 'Connecter';

  @override
  String get retry => 'Réessayer';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get close => 'Fermer';

  @override
  String get next => 'Suivant';

  @override
  String get skip => 'Passer';

  @override
  String get done => 'Terminé';

  @override
  String asOf(Object time) {
    return 'État : $time';
  }

  @override
  String get staleHint => 'Échec de la mise à jour – dernières données enregistrées affichées';

  @override
  String get never => 'jamais';

  @override
  String get loading => 'Chargement …';

  @override
  String get notAvailable => 'non disponible';

  @override
  String get unknownValue => 'inconnu';

  @override
  String get provisional => 'provisoire';

  @override
  String get incomplete => 'incomplet';

  @override
  String get noData => 'Aucune donnée pour cette période';

  @override
  String get periodLabel => 'Période';

  @override
  String get resolutionLabel => 'Granularité';

  @override
  String get periodCurrentMonth => 'Ce mois jusqu\'à hier';

  @override
  String get periodLastMonth => 'Mois dernier';

  @override
  String get periodDays30 => '30 derniers jours';

  @override
  String get periodDays90 => '90 derniers jours';

  @override
  String periodMonths(int count) {
    return '$count derniers mois';
  }

  @override
  String get resolutionDay => 'Jour';

  @override
  String get resolutionWeek => 'Semaine';

  @override
  String get resolutionMonth => 'Mois';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Revenu brut';

  @override
  String get metricNet => 'Net (modèle)';

  @override
  String get metricNewCustomers => 'Nouveaux clients';

  @override
  String get metricActiveCustomers => 'Clients actifs';

  @override
  String get metricMrr => 'Revenu mensuel récurrent (MRR)';

  @override
  String get metricArr => 'Revenu annuel récurrent (ARR)';

  @override
  String get metricSubscriptions => 'Abonnements payants actifs';

  @override
  String get metricChurn => 'Taux d\'attrition';

  @override
  String get metricArpu => 'Revenu par utilisateur';

  @override
  String get descGross =>
      'Revenus d\'abonnements et d\'achats après remboursements, dans la devise de rapport, tels que fournis par RevenueCat.';

  @override
  String get descNet =>
      'Estimation : brut ÷ (1 + TVA) × (1 − commission du store) avec vos pourcentages enregistrés. Ni un versement, ni un conseil fiscal.';

  @override
  String get descNewCustomers =>
      'Nouveaux clients RevenueCat enregistrés, par date de cohorte. Ni des installations, ni uniquement des clients payants.';

  @override
  String get descActiveCustomers =>
      'Clients uniques avec une activité du SDK RevenueCat par jour, indépendamment des achats. Seuls les 28 derniers jours complets sont disponibles de façon fiable.';

  @override
  String get descMrr =>
      'Revenu récurrent des abonnements à la fin de chaque période, ramené à un mois : un abonnement annuel compte pour un douzième. Les achats uniques ne sont pas inclus. Brut, avant déduction de la TVA et de la commission du store. Valeur de stock – jamais additionnée sur plusieurs périodes.';

  @override
  String get descArr =>
      'MRR × 12 : extrapole sur un an le revenu mensuel récurrent actuel. Il s\'agit d\'une extrapolation, pas d\'une prévision. Brut, avant déduction de la TVA et de la commission du store. Valeur de stock – jamais additionnée sur plusieurs périodes.';

  @override
  String get descSubscriptions =>
      'Abonnements payants actifs à la fin de chaque période. Valeur de stock ; les abonnements résiliés restent actifs jusqu\'à la fin de l\'accès.';

  @override
  String get descChurn =>
      'Perte nette d\'abonnements payants ÷ abonnements actifs en début de période × 100. Taux natif de RevenueCat par jour, semaine ou mois – jamais une moyenne de taux journaliers.';

  @override
  String get descArpu =>
      'ARPU sur 30 jours par cohorte de nouveaux clients : revenus des jours 0 à 30 par nouveau client. Les cohortes non mûres sont exclues.';

  @override
  String get metricAdRevenue => 'Revenus publicitaires';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Impressions';

  @override
  String get metricRequests => 'Demandes d\'annonces';

  @override
  String get metricMatchRate => 'Taux de correspondance';

  @override
  String get metricShowRate => 'Taux d\'affichage';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Revenus Android';

  @override
  String get metricIosRevenue => 'Revenus iOS';

  @override
  String get descAdRevenue =>
      'Revenus AdMob estimés des applications sélectionnées. Sans déduction de commission ni de TVA.';

  @override
  String get descEcpm =>
      'Revenus pour 1 000 impressions, calculés à partir des totaux de la période (pondérés par les impressions).';

  @override
  String get descImpressions => 'Impressions publicitaires effectivement diffusées.';

  @override
  String get descRequests => 'Nombre de demandes d\'annonces.';

  @override
  String get descMatchRate =>
      'Demandes satisfaites ÷ demandes d\'annonces × 100, calculé à partir des totaux – jamais une moyenne de taux.';

  @override
  String get descShowRate => 'Impressions ÷ demandes satisfaites × 100.';

  @override
  String get descCtr => 'Clics ÷ impressions × 100.';

  @override
  String get descAndroidRevenue => 'Revenus AdMob estimés des applications Android sélectionnées.';

  @override
  String get descIosRevenue => 'Revenus AdMob estimés des applications iOS sélectionnées.';

  @override
  String get metricInfo => 'À propos de cet indicateur';

  @override
  String get window28 => 'Fenêtre de 28 jours';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count périodes incomplètes exclues',
      one: '1 période incomplète exclue',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Impossible de charger le graphique.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, du $start au $end. Minimum $min, maximum $max, dernière valeur $last.';
  }

  @override
  String get exportCsv => 'Exporter en CSV';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Modèle · TVA $vat % · commission $fee %';
  }

  @override
  String get netModelDisclaimer => 'Estimation – ni un versement, ni un conseil fiscal.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected sur $total applications';
  }

  @override
  String get admobDelay =>
      'Les données AdMob arrivent avec quelques heures de retard ; les derniers jours sont provisoires.';

  @override
  String admobTimezone(Object tz) {
    return 'Jours de rapport en $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Chargement de l\'historique … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Dernier jour complet : $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob a fourni des montants en $currency au lieu de la devise de rapport.';
  }

  @override
  String get newAppsHint => 'Les nouvelles applications de votre compte AdMob ne sont pas encore incluses.';

  @override
  String historyUnavailable(Object date) {
    return 'Aucune donnée disponible avant le $date';
  }

  @override
  String get mixedBasisHint =>
      'Total = revenus d\'abonnements comptabilisés + revenus publicitaires estimés. Bases mixtes, pas un versement.';

  @override
  String tzHint(Object tz) {
    return 'Jours AdMob en $tz, jours RevenueCat en UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'Les montants AdMob sont en $adCurrency, les abonnements en $rcCurrency – aucun total n\'est calculé.';
  }

  @override
  String get basisGross => 'Brut';

  @override
  String get basisNet => 'Modèle net';

  @override
  String get firstLoad => 'Premier chargement de vos données …';

  @override
  String txCoverageComplete(Object time) {
    return 'Entièrement vérifié · $time';
  }

  @override
  String get txCoveragePartial => 'Historique pas encore entièrement vérifié – complété en arrière-plan';

  @override
  String txScanProgress(Object count) {
    return 'Historique complété en arrière-plan · $count clients vérifiés';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Historique complété en arrière-plan · $count clients payants vérifiés';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Mise à jour des clients payants · $done sur $total';
  }

  @override
  String get txTodayProgress => 'Chargement des achats du jour';

  @override
  String get syncRunning => 'Synchronisation …';

  @override
  String get filterToday => 'Aujourd\'hui';

  @override
  String get filter7 => '7 jours';

  @override
  String get filter30 => '30 jours';

  @override
  String get filterAllStores => 'Tous les stores';

  @override
  String get filterAllTypes => 'Tous les types';

  @override
  String get filterAllCountries => 'Tous les pays';

  @override
  String get searchHint => 'Produit, client ou ID de transaction';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count paiements', one: '1 paiement');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count paiements', one: '1 paiement');
    return '$_temp0 au total · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'Aucune transaction pour ce filtre';

  @override
  String get loadMore => 'Charger plus';

  @override
  String get eventRenewal => 'Renouvellement';

  @override
  String get eventInitial => 'Premier achat';

  @override
  String get eventOneTime => 'Achat unique';

  @override
  String get eventChange => 'Changement de produit';

  @override
  String get eventRefund => 'Remboursement';

  @override
  String get eventUnknown => 'Inconnu';

  @override
  String get statusPaid => 'Payé';

  @override
  String get statusRefunded => 'Remboursé';

  @override
  String get statusUnknown => 'Statut inconnu';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Autre store';

  @override
  String get txDetailTitle => 'Transaction';

  @override
  String get txIdentifiers => 'Identifiants';

  @override
  String get txId => 'ID de transaction';

  @override
  String get txCustomer => 'Client (pseudonymisé)';

  @override
  String get txProduct => 'Produit';

  @override
  String get txSubscription => 'ID d\'abonnement';

  @override
  String get txPurchasedAt => 'Acheté le';

  @override
  String get txExpiresAt => 'Expire le';

  @override
  String get txCountry => 'Pays';

  @override
  String get txComponents => 'Montants du fournisseur (devise d\'origine)';

  @override
  String get txGross => 'Brut';

  @override
  String get txTax => 'Taxes';

  @override
  String get txCommission => 'Commission';

  @override
  String get txProceeds => 'Recettes';

  @override
  String get txNetModel => 'Modèle net';

  @override
  String get txNetModelUnavailable => 'Uniquement pour les montants dans la devise de rapport';

  @override
  String get txSubscriptionState => 'Abonnement (état actuel)';

  @override
  String get txSubStatus => 'Statut';

  @override
  String get txAutoRenew => 'Renouvellement automatique';

  @override
  String get txAccess => 'Donne accès';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String txIndexAsOf(Object time) {
    return 'Index au $time';
  }

  @override
  String get settingsAbout => 'À propos';

  @override
  String get rcConnectTitle => 'Connecter RevenueCat';

  @override
  String get rcKeyLabel => 'Clé API secrète (v2)';

  @override
  String get rcGuide =>
      'Dans RevenueCat, ouvrez Project settings → API keys et créez une nouvelle clé secrète (API v2) en lecture seule pour Charts & metrics, Customer information, Audiences et Project configuration. La clé est stockée uniquement dans le stockage sécurisé de votre appareil et n\'est envoyée qu\'à api.revenuecat.com. Une clé appartient à un seul projet : créez une clé distincte pour chaque projet supplémentaire.';

  @override
  String get rcKeyEmpty => 'Veuillez saisir une clé.';

  @override
  String get rcKeyPublic => 'Ceci est une clé SDK publique. RevenueWatch a besoin d\'une clé API secrète (v2).';

  @override
  String get rcKeyFormat => 'Cela ne ressemble pas à une clé API secrète (v2).';

  @override
  String get rcKeyInvalid => 'Clé invalide ou sans autorisation';

  @override
  String get rcNoProjects => 'Cette clé n\'a accès à aucun projet.';

  @override
  String get rcChooseProject => 'Choisir le projet';

  @override
  String get rcAudienceHint =>
      'Cette clé n\'a pas l\'accès en lecture à Audiences. Les transactions sont tout de même complétées, mais bien plus vite avec l\'accès en lecture à Audiences.';

  @override
  String get txAudienceHint =>
      'Avec l\'accès en lecture à Audiences pour la clé RevenueCat, l\'historique serait complété bien plus vite.';

  @override
  String get rcCheck => 'Vérifier la clé';

  @override
  String get rcDisconnect => 'Déconnecter RevenueCat';

  @override
  String get rcDisconnectBody =>
      'Les clés de tous les projets seront supprimées. Conserver les données RevenueCat en cache et l\'index des transactions de tous les projets comme données historiques ?';

  @override
  String get disconnectKeep => 'Conserver les données';

  @override
  String get disconnectDelete => 'Supprimer les données';

  @override
  String get historicalBadge => 'Déconnecté – données historiques';

  @override
  String get rcReauth => 'Clé invalide – reconnecter';

  @override
  String get reconnect => 'Reconnecter';

  @override
  String get project => 'Projet';

  @override
  String get apiKey => 'Clé API';

  @override
  String get reportCurrency => 'Devise de rapport';

  @override
  String get admobConnectTitle => 'Connecter AdMob';

  @override
  String get admobConnectBody =>
      'Connectez-vous avec Google et autorisez l\'accès en lecture seule aux rapports AdMob. Aucun mot de passe n\'est saisi dans RevenueWatch.';

  @override
  String get admobScopeDenied => 'L\'accès aux rapports AdMob est nécessaire pour afficher vos revenus publicitaires.';

  @override
  String get admobNoAccount => 'Aucun compte AdMob trouvé pour ce compte Google';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Éditeur $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Applications à inclure';

  @override
  String get admobMinOneApp => 'Sélectionnez au moins une application';

  @override
  String get admobPermissionMissing => 'Autorisation manquante';

  @override
  String get admobReauth => 'Accès AdMob expiré – reconnecter';

  @override
  String admobAccountSwitch(Object id) {
    return 'Ce compte Google appartient à un autre compte AdMob ($id). Remplacer les données AdMob existantes ?';
  }

  @override
  String get admobReplace => 'Remplacer les données';

  @override
  String get admobLocalDisconnect => 'Déconnecté localement – révocation chez Google non confirmée';

  @override
  String get googlePermissions => 'Ouvrir les autorisations du compte Google';

  @override
  String get admobDisconnect => 'Déconnecter AdMob';

  @override
  String get admobDisconnectBody =>
      'L\'accès sera révoqué chez Google. Conserver les données AdMob en cache comme données historiques ?';

  @override
  String get publisherId => 'ID d\'éditeur';

  @override
  String get currency => 'Devise';

  @override
  String get timezone => 'Fuseau horaire';

  @override
  String get lastFetch => 'Dernière récupération';

  @override
  String lastError(Object kind, Object time) {
    return 'Dernière erreur : $kind, $time';
  }

  @override
  String get statusConnected => 'Connecté';

  @override
  String get statusNotConnected => 'Non connecté';

  @override
  String get errAuth => 'Autorisation';

  @override
  String get errForbidden => 'Permission';

  @override
  String get errRateLimit => 'Trop de requêtes pour le moment';

  @override
  String get errNetwork => 'Réseau';

  @override
  String get errServer => 'Serveur';

  @override
  String get errInvalid => 'Réponse invalide';

  @override
  String get errUnknown => 'Inconnu';

  @override
  String get netModelTitle => 'Modèle net';

  @override
  String get vatLabel => 'TVA (%)';

  @override
  String get feeLabel => 'Commission du store (%)';

  @override
  String get invalidPercent => 'Saisissez une valeur entre 0 et 100';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Langue du système';

  @override
  String get backgroundRefresh => 'Actualisation en arrière-plan';

  @override
  String get appLock => 'Verrouillage de l\'app';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get terms => 'Conditions d\'utilisation';

  @override
  String get deleteAll => 'Supprimer toutes les données locales';

  @override
  String get deleteAllBody =>
      'Supprime les données en cache, l\'index des transactions, les états de synchronisation et toutes les clés d\'accès. Premium reste actif.';

  @override
  String get demoStart => 'Voir la démo';

  @override
  String get demoEnd => 'Connecter les vraies données';

  @override
  String get demoActive => 'Le mode démo est actif';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Supprimer la publicité';

  @override
  String get rateApp => 'Noter l\'app';

  @override
  String get sendFeedback => 'Envoyer un avis';

  @override
  String get adPrivacyOptions => 'Options de confidentialité publicitaire';

  @override
  String get welcomeTitle => 'Tous les revenus de vos apps en un coup d\'œil';

  @override
  String get welcomeBody =>
      'Abonnements RevenueCat et revenus publicitaires AdMob – combinés, en lecture seule et disponibles hors ligne.';

  @override
  String get noBackend => 'Aucun serveur à nous – vos données restent sur votre appareil.';

  @override
  String get onboardingRcBody => 'Connectez votre projet RevenueCat avec une clé secrète en lecture seule.';

  @override
  String get onboardingAdBody => 'Connectez votre compte AdMob via la connexion Google.';

  @override
  String get onboardingNeedOne => 'Connectez au moins une source ou regardez la démo.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'Achat unique, valable pour toujours. Supprime toute publicité et soutient le développement. Toutes les fonctions restent gratuites.';

  @override
  String buy(Object price) {
    return 'Acheter pour $price';
  }

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get purchasePending => 'Achat en attente';

  @override
  String get purchaseThanks => 'Merci ! Premium est actif.';

  @override
  String get nothingToRestore => 'Aucun achat trouvé';

  @override
  String get purchaseError => 'L\'achat n\'a pas pu être finalisé. Veuillez réessayer plus tard.';

  @override
  String get premiumActive => 'Premium actif – merci !';

  @override
  String get priceUnavailable => 'Prix actuellement indisponible';

  @override
  String get lockedTitle => 'RevenueWatch est verrouillé';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get unlockReason => 'Déverrouillez pour voir vos revenus';

  @override
  String get feedbackSubject => 'Avis sur RevenueWatch';

  @override
  String get networkError => 'Pas de connexion au serveur. Veuillez réessayer.';

  @override
  String get showKey => 'Afficher la clé';

  @override
  String get hideKey => 'Masquer la clé';

  @override
  String get paste => 'Coller';

  @override
  String rcConnectedTo(String project) {
    return 'Connecté à $project';
  }

  @override
  String get confirm => 'Confirmer';

  @override
  String get admobSignIn => 'Se connecter avec Google';

  @override
  String get admobChooseAccount => 'Compte AdMob';

  @override
  String get admobNoApps => 'Ce compte AdMob ne contient encore aucune application.';

  @override
  String get admobAuthFailed => 'La connexion Google a échoué. Veuillez réessayer.';

  @override
  String get admobFirstReport => 'Chargement du premier rapport …';

  @override
  String get admobPermissionMissingBody =>
      'La connexion Google a réussi, mais AdMob a refusé l\'accès aux rapports. Vérifiez que ce compte Google a accès au compte AdMob.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => 'Applications incluses';

  @override
  String get lastCompleteDayLabel => 'Dernier jour complet';

  @override
  String get newBadge => 'Nouveau';

  @override
  String get disconnected => 'Déconnecté';

  @override
  String get googleNotConfigured =>
      'La connexion Google n\'est pas configurée dans cette version (ID client manquant).';

  @override
  String get saved => 'Enregistré';

  @override
  String get filterCurrentMonth => 'Ce mois-ci';

  @override
  String get txNotFound => 'Cette transaction ne figure plus dans l\'index.';

  @override
  String get txStore => 'Store';

  @override
  String get txType => 'Type d\'événement';

  @override
  String get txPaymentStatus => 'Statut du paiement';

  @override
  String get txAmount => 'Montant';

  @override
  String get txReportAmount => 'Montant dans la devise de rapport';

  @override
  String get appearance => 'Apparence';

  @override
  String get appearanceSystem => 'Système';

  @override
  String get appearanceLight => 'Clair';

  @override
  String get appearanceDark => 'Sombre';

  @override
  String deltaUp(String value) {
    return 'Hausse de $value';
  }

  @override
  String deltaDown(String value) {
    return 'Baisse de $value';
  }

  @override
  String deltaFlat(String value) {
    return 'Inchangé ($value)';
  }

  @override
  String get deltaNoBase => 'Aucune valeur de comparaison';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Comparaison indisponible';

  @override
  String get periodDays7 => '7 derniers jours';

  @override
  String get tabOverview => 'Aperçu';

  @override
  String metaUpdated(String time) {
    return 'Mis à jour à $time';
  }

  @override
  String metaStale(String time) {
    return 'Obsolète · au $time';
  }

  @override
  String metaOffline(String time) {
    return 'Hors ligne · au $time';
  }

  @override
  String get metaUpdating => 'Mise à jour …';

  @override
  String get cardToday => 'Aujourd’hui';

  @override
  String get cardYesterday => 'Hier';

  @override
  String get cardThisMonth => 'Ce mois-ci';

  @override
  String get cardThisYear => 'Cette année';

  @override
  String get cardLastYear => 'Année dernière';

  @override
  String get cmpSameWeekday => 'vs. même jour sem. dernière';

  @override
  String get cmpPrev7 => 'vs. 7 jours précédents';

  @override
  String get cmpPrevMonthSame => 'vs. même période mois dernier';

  @override
  String get cmpPrevMonth => 'vs. mois précédent';

  @override
  String get cmpPrevYearSame => 'vs. même période an dernier';

  @override
  String get cmpPrevYear => 'vs. année précédente';

  @override
  String get sectionPeriods => 'Périodes';

  @override
  String todayAsOf(String time) {
    return 'À $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count achats en autres devises',
      one: '+ 1 achat en autre devise',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'À propos de ces chiffres';

  @override
  String todayTzShort(String tz) {
    return 'Jour AdMob en $tz';
  }

  @override
  String get kpiCurrent => 'Actuel';

  @override
  String get kpiCurrentGross => 'Actuel · brut';

  @override
  String kpiDataUntil(String date) {
    return 'Données jusqu\'au $date';
  }

  @override
  String get windowLast28 => '28 derniers jours';

  @override
  String get windowArpu30 => 'ARPU 30 jours';

  @override
  String get kpiLoadError => 'Chargement impossible';

  @override
  String get legendPeriod => 'Période';

  @override
  String get previousPeriod => 'Période précédente';

  @override
  String get statSum => 'Somme';

  @override
  String statAverage(String unit) {
    return 'Moy. par $unit';
  }

  @override
  String get statMax => 'Maximum';

  @override
  String get statMin => 'Minimum';

  @override
  String get statLast => 'Dernière valeur';

  @override
  String get basisLabel => 'Base';

  @override
  String get filterLabel => 'Filtre';

  @override
  String get compareLabel => 'Comparaison';

  @override
  String get filterAllProducts => 'Tous les produits';

  @override
  String filterChipValue(String name, String value) {
    return '$name : $value';
  }

  @override
  String relMinutes(int n) {
    return 'il y a $n min';
  }

  @override
  String relHours(int n) {
    return 'il y a $n h';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'il y a $n jours', one: 'il y a 1 jour');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Statut';

  @override
  String get filterAllStatuses => 'Tous les statuts';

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
    return '$product, $amount, $status, $type, $store, pays $country, $time';
  }

  @override
  String get tabAnalysis => 'Analyse';

  @override
  String adTodayProvisional(String tz) {
    return 'Provisoire · heure du compte $tz';
  }

  @override
  String get metricClicks => 'Clics';

  @override
  String get metricMatched => 'Requêtes correspondantes';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => 'Par app';

  @override
  String get filterApp => 'App';

  @override
  String get filterPlatform => 'Plateforme';

  @override
  String get filterAll => 'Tous';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app : $amount, $share des revenus';
  }

  @override
  String get settingsDataSources => 'Sources de données';

  @override
  String get settingsPresentation => 'Affichage';

  @override
  String get settingsSecurity => 'Sécurité';

  @override
  String get settingsData => 'Données';

  @override
  String get customersOpen => 'Clients';

  @override
  String get customersTitle => 'Clients';

  @override
  String get customerStateActive => 'Actif';

  @override
  String get customerStateCancelled => 'Résilié – encore actif';

  @override
  String get customerStateBillingIssue => 'Problème de paiement';

  @override
  String get customerStatePaused => 'En pause';

  @override
  String get customerStateExpired => 'Expiré';

  @override
  String get customerStateOneTime => 'Achat unique uniquement';

  @override
  String get customerTrial => 'Essai';

  @override
  String get customerWithAccess => 'avec accès';

  @override
  String get customerWithoutAccess => 'sans accès';

  @override
  String get customerEndingSoon => 'Se termine sous 7 jours';

  @override
  String get customerReasonVoluntary => 'volontaire';

  @override
  String get customerReasonBillingError => 'échec de paiement';

  @override
  String get customerReasonUnknown => 'raison inconnue';

  @override
  String customerExpiredReason(String reason) {
    return 'Expiré – $reason';
  }

  @override
  String customerUntil(String date) {
    return 'jusqu\'au $date';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Chargement des clients : $done sur $total';
  }

  @override
  String get customersLoadingHint => 'Les chiffres apparaissent dès que tous les clients payants ont été vérifiés.';

  @override
  String get customersEmpty => 'Aucun client ne correspond à ces filtres.';

  @override
  String get customerFilterState => 'Statut';

  @override
  String get customerFilterAllStates => 'Tous les statuts';

  @override
  String get customerSort => 'Tri';

  @override
  String get customerSortRevenue => 'Chiffre d\'affaires';

  @override
  String get customerSortActiveTime => 'Durée d\'activité';

  @override
  String get customerSortLastPurchase => 'Dernier achat';

  @override
  String get customerSortEndsAt => 'Prochaine échéance';

  @override
  String get customerSearchHint => 'Rechercher un ID client';

  @override
  String customersCount(String count) {
    return '$count clients';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Terminé : $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Durée d\'activité : $range';
  }

  @override
  String get customerFilterClear => 'Retirer le filtre';

  @override
  String customerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count jours', one: '1 jour');
    return '$_temp0';
  }

  @override
  String customerMonths(int count) {
    return '$count mois';
  }

  @override
  String get customersReasonsTitle => 'Pourquoi les abonnements ont pris fin';

  @override
  String get customersActiveTitle => 'Durée d\'activité des clients';

  @override
  String get customerBucketUnder1 => '< 1 mois';

  @override
  String get customerBucket1to3 => '1–3 mois';

  @override
  String get customerBucket3to12 => '3–12 mois';

  @override
  String get customerBucketOver12 => '> 12 mois';

  @override
  String get customerWindow30 => '30 jours';

  @override
  String get customerWindow90 => '90 jours';

  @override
  String get customerWindow12m => '12 mois';

  @override
  String get customerDetailTitle => 'Client';

  @override
  String get customerIdLabel => 'ID client';

  @override
  String get customerCopyId => 'Copier l\'ID client';

  @override
  String get customerIdCopied => 'ID client copié';

  @override
  String get customerStatus => 'Statut';

  @override
  String get customerActiveTime => 'Durée d\'activité';

  @override
  String get customerRevenue => 'Chiffre d\'affaires';

  @override
  String get customerRenewals => 'Renouvellements';

  @override
  String get customerSince => 'Client depuis';

  @override
  String get customerEndsAt => 'Fin';

  @override
  String get customerCancelledAt => 'Résilié le';

  @override
  String get customerTimeline => 'Chronologie';

  @override
  String get customerSectionSubscription => 'Abonnement';

  @override
  String get customerSectionUsage => 'Utilisation';

  @override
  String get customerLastOpened => 'Dernière ouverture';

  @override
  String get customerLastSeenCountry => 'Vu en dernier en';

  @override
  String get customerStoreCountry => 'Pays (store)';

  @override
  String get customerAppVersion => 'Version de l\'app';

  @override
  String get customerUsageAsOf => 'Actualisé le';

  @override
  String get customerUsageLoading => 'Chargement';

  @override
  String get customerUsageFailed => 'Impossible de charger les données d\'utilisation';

  @override
  String timelineApp(String version) {
    return 'App $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date : $event, $product, $amount';
  }

  @override
  String timelineStarted(String product) {
    return '$product commencé';
  }

  @override
  String timelineEnded(String product) {
    return '$product terminé';
  }

  @override
  String timelineCancelled(String reason) {
    return 'Résilié ($reason)';
  }

  @override
  String get timelineUncancelled => 'Résiliation annulée';

  @override
  String timelineExpired(String reason) {
    return 'Expiré ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Problème de paiement';

  @override
  String timelineProductChange(String from, String to) {
    return 'Passage de $from à $to';
  }

  @override
  String get timelinePaused => 'Mis en pause';

  @override
  String get customerOpenDashboard => 'Ouvrir dans RevenueCat';

  @override
  String get customerDashboardDemo => 'Indisponible en mode démo';

  @override
  String get customerDashboardFailed => 'Impossible d\'ouvrir le navigateur';

  @override
  String get txShowCustomer => 'Afficher le client';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, actif depuis $time, chiffre d\'affaires $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label : $count clients';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date : $event';
  }

  @override
  String get rcAddProject => 'Ajouter un projet';

  @override
  String get rcAddAnotherProject => 'Ajouter un autre projet';

  @override
  String get rcReplaceKey => 'Remplacer la clé';

  @override
  String get rcEnterKey => 'Saisir la clé';

  @override
  String get rcKeyDeveloper =>
      'C\'est une clé développeur. RevenueWatch a besoin d\'une clé API secrète (v2) par projet.';

  @override
  String get rcKeyOtherProject => 'Cette clé appartient à un autre projet. Rien n\'a été enregistré.';

  @override
  String get rcRemoveProject => 'Retirer';

  @override
  String rcRemoveProjectTitle(String project) {
    return 'Retirer $project ?';
  }

  @override
  String get rcRemoveProjectBody =>
      'La clé, l\'icône, les indicateurs, les transactions et les clients de ce projet seront supprimés de cet appareil. Les autres projets restent inchangés.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count projets', one: '1 projet');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'Tous les projets';

  @override
  String get perProject => 'par projet';

  @override
  String withoutProjects(String projects) {
    return 'sans le projet $projects';
  }

  @override
  String staleProjects(String projects) {
    return 'Obsolète : $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Vérification en cours : $projects';
  }

  @override
  String get filterNeedsProject => 'Store, pays et produit ne peuvent être filtrés que pour un seul projet.';

  @override
  String approxValue(String value) {
    return 'env. $value';
  }

  @override
  String get deltaUnchanged => 'inchangé';

  @override
  String get cmpSameTime => 'vs. sem. dernière, même heure';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, approximatif, $comparison';
  }

  @override
  String get todayApproxHint =>
      'La comparaison pour aujourd\'hui est une approximation : elle porte sur le même jour de la semaine dernière, jusqu\'à l\'heure de la valeur affichée.';

  @override
  String get todayApproxAdHint =>
      'La valeur de comparaison AdMob est calculée au prorata de l\'heure, car AdMob ne fournit pas de valeurs horaires.';

  @override
  String get overviewBasis => 'Revenus dans l\'aperçu';

  @override
  String overviewBasisInfo(String basis) {
    return 'Part RevenueCat : $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Sem. dernière jusqu\'à $time';
  }

  @override
  String get lastWeekFullDay => 'Sem. dernière, jour entier';

  @override
  String get comparisonValue => 'Valeur de comparaison';

  @override
  String get sectionFromIndex => 'D\'après l\'index des transactions';

  @override
  String get indexIncompleteHint => 'incomplet – l\'historique des transactions n\'est pas encore entièrement vérifié';

  @override
  String get countNewPurchases => 'Nouveaux achats';

  @override
  String get countRenewals => 'Renouvellements';

  @override
  String get countOneTime => 'Achats uniques';

  @override
  String get countOther => 'Autres achats';

  @override
  String get countRefunded => 'Remboursés';

  @override
  String get sectionTopProducts => 'Produits aux revenus les plus élevés';

  @override
  String get sectionByProject => 'Par projet';

  @override
  String get sectionLatestPurchases => 'Derniers achats du jour';

  @override
  String get noPurchasesToday => 'Pas encore d\'achat aujourd\'hui';
}
