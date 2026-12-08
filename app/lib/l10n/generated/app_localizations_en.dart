// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabCombined => 'Total';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transactions';

  @override
  String get tabSettings => 'Settings';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Demo mode – synthetic data';

  @override
  String notConnectedTitle(Object source) {
    return '$source not connected';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Connect $source to see your figures here.';
  }

  @override
  String get connect => 'Connect';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get done => 'Done';

  @override
  String asOf(Object time) {
    return 'As of $time';
  }

  @override
  String offlineAsOf(Object time) {
    return 'Offline – as of $time';
  }

  @override
  String get staleHint => 'Update failed – showing last saved data';

  @override
  String get never => 'never';

  @override
  String get loading => 'Loading …';

  @override
  String get notAvailable => 'not available';

  @override
  String get unknownValue => 'unknown';

  @override
  String get provisional => 'provisional';

  @override
  String get incomplete => 'incomplete';

  @override
  String get noData => 'No data for this period';

  @override
  String get noDataAvailable => 'No data available';

  @override
  String get periodLabel => 'Period';

  @override
  String get metricLabel => 'Metric';

  @override
  String get resolutionLabel => 'Resolution';

  @override
  String get periodCurrentMonth => 'This month to yesterday';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodDays30 => 'Last 30 days';

  @override
  String get periodDays90 => 'Last 90 days';

  @override
  String periodMonths(int count) {
    return 'Last $count months';
  }

  @override
  String get resolutionDay => 'Day';

  @override
  String get resolutionWeek => 'Week';

  @override
  String get resolutionMonth => 'Month';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Gross revenue';

  @override
  String get metricNet => 'Net (model)';

  @override
  String get metricNewCustomers => 'New customers';

  @override
  String get metricActiveCustomers => 'Active customers';

  @override
  String get metricMrr => 'MRR';

  @override
  String get metricSubscriptions => 'Active paid subscriptions';

  @override
  String get metricChurn => 'Churn rate';

  @override
  String get metricArpu => 'Revenue per user';

  @override
  String get descGross =>
      'Subscription and purchase revenue after refunds in the report currency, as reported by RevenueCat.';

  @override
  String get descNet =>
      'Estimate: gross ÷ (1 + VAT) × (1 − store fee) with your saved percentages. Not a payout and not tax advice.';

  @override
  String get descNewCustomers =>
      'Newly recorded RevenueCat customers by cohort date. Not installs and not only paying users.';

  @override
  String get descActiveCustomers =>
      'Unique customers with RevenueCat SDK activity per day, regardless of purchases. Only the last 28 completed days are reliably available.';

  @override
  String get descMrr =>
      'Monthly recurring revenue at the end of each period. A stock value – never summed over periods.';

  @override
  String get descSubscriptions =>
      'Active paid subscriptions at the end of each period. A stock value; cancelled subscriptions stay active until access ends.';

  @override
  String get descChurn =>
      'Net loss of paid subscriptions ÷ active subscriptions at period start × 100. RevenueCat\'s native rate per day, week or month – never an average of daily rates.';

  @override
  String get descArpu =>
      '30-day ARPU by new-customer cohort: revenue on days 0–30 per new customer. Immature cohorts are excluded.';

  @override
  String get metricAdRevenue => 'Ad revenue';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Impressions';

  @override
  String get metricRequests => 'Ad requests';

  @override
  String get metricMatchRate => 'Match rate';

  @override
  String get metricShowRate => 'Show rate';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Revenue Android';

  @override
  String get metricIosRevenue => 'Revenue iOS';

  @override
  String get descAdRevenue => 'Estimated AdMob earnings of the selected apps. No store fees or VAT deductions.';

  @override
  String get descEcpm =>
      'Earnings per 1,000 impressions, calculated from the totals of the period (weighted by impressions).';

  @override
  String get descImpressions => 'Ad impressions actually served.';

  @override
  String get descRequests => 'Number of ad requests.';

  @override
  String get descMatchRate =>
      'Matched requests ÷ ad requests × 100, calculated from totals – never an average of rates.';

  @override
  String get descShowRate => 'Impressions ÷ matched requests × 100.';

  @override
  String get descCtr => 'Clicks ÷ impressions × 100.';

  @override
  String get descAndroidRevenue => 'Estimated AdMob earnings of the selected Android apps.';

  @override
  String get descIosRevenue => 'Estimated AdMob earnings of the selected iOS apps.';

  @override
  String get metricInfo => 'About this metric';

  @override
  String get window28 => '28-day window';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incomplete periods excluded',
      one: '1 incomplete period excluded',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Could not load the chart.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, $start to $end. Minimum $min, maximum $max, latest $last.';
  }

  @override
  String chartPoint(Object date, Object value) {
    return '$date: $value';
  }

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get tileGross => 'Gross revenue';

  @override
  String get tileNet => 'Net (model)';

  @override
  String get tileMrr => 'MRR now';

  @override
  String get tileSubscriptions => 'Active subscriptions';

  @override
  String get tileActiveCustomers => 'Active customers (28 days)';

  @override
  String get tileAdRevenue => 'Ad revenue';

  @override
  String get tileEcpm => 'eCPM';

  @override
  String get tileImpressions => 'Impressions';

  @override
  String tilePlatformSplit(Object android, Object ios) {
    return 'Android $android · iOS $ios';
  }

  @override
  String get tileTotal => 'Total revenue';

  @override
  String get tileSubscriptionShare => 'Subscriptions';

  @override
  String get tileAdShare => 'Ads';

  @override
  String get tileAdSharePercent => 'Ad share';

  @override
  String get tileChange => 'vs. previous period';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Model · VAT $vat % · store fee $fee %';
  }

  @override
  String get netModelDisclaimer => 'Estimate – not a payout and not tax advice.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected of $total apps';
  }

  @override
  String get admobDelay => 'AdMob data arrives with a delay of a few hours; recent days are provisional.';

  @override
  String admobTimezone(Object tz) {
    return 'Report days in $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Loading history … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Last complete day: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob delivered amounts in $currency instead of the report currency.';
  }

  @override
  String get newAppsHint => 'New apps in your AdMob account are not included yet.';

  @override
  String historyUnavailable(Object date) {
    return 'No data available before $date';
  }

  @override
  String get mixedBasisHint => 'Total = booked subscription revenue + estimated ad revenue. Mixed basis, not a payout.';

  @override
  String tzHint(Object tz) {
    return 'AdMob days in $tz, RevenueCat days in UTC';
  }

  @override
  String get connectAdMobHint => 'Connect AdMob to include ad revenue';

  @override
  String get connectRcHint => 'Connect RevenueCat to include subscription revenue';

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'AdMob amounts are in $adCurrency, subscriptions in $rcCurrency – no total is formed.';
  }

  @override
  String get basisGross => 'Gross';

  @override
  String get basisNet => 'Net model';

  @override
  String get firstLoad => 'Loading your data for the first time …';

  @override
  String get seriesSubscriptions => 'Subscriptions';

  @override
  String get seriesAds => 'Ads';

  @override
  String txCoverageComplete(Object time) {
    return 'Fully checked · $time';
  }

  @override
  String get txCoveragePartial => 'Possibly incomplete – full sync recommended';

  @override
  String txLastQuick(Object time) {
    return 'Last quick sync: $time';
  }

  @override
  String get quickSync => 'Quick sync';

  @override
  String get fullSync => 'Full sync';

  @override
  String get fullSyncResume => 'Resume full sync';

  @override
  String get fullSyncResumeHint => 'A full sync was interrupted.';

  @override
  String syncProgress(Object done, Object total) {
    return '$done of $total customers checked';
  }

  @override
  String get syncRunning => 'Syncing …';

  @override
  String get filterToday => 'Today';

  @override
  String get filter7 => '7 days';

  @override
  String get filter30 => '30 days';

  @override
  String get filterAllStores => 'All stores';

  @override
  String get filterAllTypes => 'All types';

  @override
  String get filterAllCountries => 'All countries';

  @override
  String get searchHint => 'Product, customer or transaction ID';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count payments', one: '1 payment');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count payments', one: '1 payment');
    return '$_temp0 in total · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'No transactions for this filter';

  @override
  String get loadMore => 'Load more';

  @override
  String get eventRenewal => 'Renewal';

  @override
  String get eventInitial => 'First purchase';

  @override
  String get eventOneTime => 'One-time purchase';

  @override
  String get eventChange => 'Product change';

  @override
  String get eventRefund => 'Refund';

  @override
  String get eventUnknown => 'Unknown';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusRefunded => 'Refunded';

  @override
  String get statusUnknown => 'Status unknown';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Other store';

  @override
  String get txDetailTitle => 'Transaction';

  @override
  String get txIdentifiers => 'Identifiers';

  @override
  String get txId => 'Transaction ID';

  @override
  String get txCustomer => 'Customer (pseudonymised)';

  @override
  String get txProduct => 'Product';

  @override
  String get txSubscription => 'Subscription ID';

  @override
  String get txPurchasedAt => 'Purchased';

  @override
  String get txExpiresAt => 'Expires';

  @override
  String get txEvent => 'Event';

  @override
  String get txCountry => 'Country';

  @override
  String get txComponents => 'Provider amounts (original currency)';

  @override
  String get txGross => 'Gross';

  @override
  String get txTax => 'Tax';

  @override
  String get txCommission => 'Commission';

  @override
  String get txProceeds => 'Proceeds';

  @override
  String get txNetModel => 'Net model';

  @override
  String get txNetModelUnavailable => 'Only for amounts in the report currency';

  @override
  String get txSubscriptionState => 'Subscription (current snapshot)';

  @override
  String get txSubStatus => 'Status';

  @override
  String get txAutoRenew => 'Auto-renewal';

  @override
  String get txAccess => 'Grants access';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String txIndexAsOf(Object time) {
    return 'Index as of $time';
  }

  @override
  String get settingsConnections => 'Connections';

  @override
  String get settingsDisplay => 'Display & calculation';

  @override
  String get settingsPrivacy => 'Privacy & security';

  @override
  String get settingsAbout => 'About';

  @override
  String get rcConnectTitle => 'Connect RevenueCat';

  @override
  String get rcKeyLabel => 'Secret API key (v2)';

  @override
  String get rcGuide =>
      'In RevenueCat open Project settings → API keys and create a new secret key (API v2) with read-only access to Charts & metrics, Customer information and Project configuration. The key is stored only in your device\'s secure storage and is sent only to api.revenuecat.com.';

  @override
  String get rcKeyEmpty => 'Please enter a key.';

  @override
  String get rcKeyPublic => 'This is a public SDK key. RevenueWatch needs a secret API key (v2).';

  @override
  String get rcKeyFormat => 'This does not look like a secret API key (v2).';

  @override
  String get rcKeyInvalid => 'Key invalid or without permission';

  @override
  String get rcNoProjects => 'This key cannot access any project.';

  @override
  String get rcChooseProject => 'Choose project';

  @override
  String get rcProjectSwitchWarn => 'Switching to another project deletes all data of the previous project.';

  @override
  String get rcCheck => 'Check key';

  @override
  String get rcDisconnect => 'Disconnect RevenueCat';

  @override
  String get rcDisconnectBody =>
      'The key will be removed. Keep the cached RevenueCat data and transaction index as historical data?';

  @override
  String get disconnectKeep => 'Keep data';

  @override
  String get disconnectDelete => 'Delete data';

  @override
  String get historicalBadge => 'Disconnected – historical data';

  @override
  String get rcReauth => 'Key invalid – reconnect';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get project => 'Project';

  @override
  String get apiKey => 'API key';

  @override
  String get reportCurrency => 'Report currency';

  @override
  String get reportCurrencyHint => 'RevenueCat figures are requested in this currency. Changing it reloads them.';

  @override
  String get admobConnectTitle => 'Connect AdMob';

  @override
  String get admobConnectBody =>
      'Sign in with Google and allow read-only access to AdMob reports. No password is entered in RevenueWatch.';

  @override
  String get admobScopeDenied => 'Access to AdMob reports is required to show your ad revenue.';

  @override
  String get admobNoAccount => 'No AdMob account found for this Google account';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Publisher $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Apps to include';

  @override
  String get admobMinOneApp => 'Select at least one app';

  @override
  String get admobPermissionMissing => 'Permission missing';

  @override
  String get admobReauth => 'AdMob access expired – reconnect';

  @override
  String admobAccountSwitch(Object id) {
    return 'This Google account belongs to another AdMob account ($id). Replace the existing AdMob data?';
  }

  @override
  String get admobReplace => 'Replace data';

  @override
  String get admobLocalDisconnect => 'Disconnected locally – revocation at Google not confirmed';

  @override
  String get googlePermissions => 'Open Google account permissions';

  @override
  String get admobDisconnect => 'Disconnect AdMob';

  @override
  String get admobDisconnectBody => 'Access will be revoked at Google. Keep the cached AdMob data as historical data?';

  @override
  String get publisherId => 'Publisher ID';

  @override
  String get currency => 'Currency';

  @override
  String get timezone => 'Time zone';

  @override
  String get lastFetch => 'Last fetch';

  @override
  String lastError(Object kind, Object time) {
    return 'Last error: $kind, $time';
  }

  @override
  String get statusConnected => 'Connected';

  @override
  String get statusNotConnected => 'Not connected';

  @override
  String get errAuth => 'Authorization';

  @override
  String get errForbidden => 'Permission';

  @override
  String get errRateLimit => 'Temporarily too many requests';

  @override
  String get errNetwork => 'Network';

  @override
  String get errServer => 'Server';

  @override
  String get errInvalid => 'Invalid response';

  @override
  String get errUnknown => 'Unknown';

  @override
  String get netModelTitle => 'Net model';

  @override
  String get vatLabel => 'VAT (%)';

  @override
  String get feeLabel => 'Store fee (%)';

  @override
  String get invalidPercent => 'Enter a value between 0 and 100';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'System language';

  @override
  String get backgroundRefresh => 'Background refresh';

  @override
  String get backgroundRefreshDesc => 'About hourly, when the system allows it';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockDesc => 'Require Face ID, fingerprint or device code';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get terms => 'Terms of use';

  @override
  String get deleteAll => 'Delete all local data';

  @override
  String get deleteAllBody =>
      'Removes cached data, the transaction index, sync states and all access keys. Premium stays active.';

  @override
  String get demoStart => 'View demo';

  @override
  String get demoEnd => 'Connect real data';

  @override
  String get demoActive => 'Demo mode is active';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Remove ads';

  @override
  String get rateApp => 'Rate app';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get adPrivacyOptions => 'Ad privacy options';

  @override
  String get syncStatus => 'Sync status';

  @override
  String get welcomeTitle => 'All your app revenue at a glance';

  @override
  String get welcomeBody =>
      'Subscriptions from RevenueCat and ad revenue from AdMob – combined, read-only and offline-capable.';

  @override
  String get noBackend => 'No backend of our own – your data stays on your device.';

  @override
  String get onboardingRcBody => 'Connect your RevenueCat project with a read-only secret key.';

  @override
  String get onboardingAdBody => 'Connect your AdMob account via Google sign-in.';

  @override
  String get onboardingNeedOne => 'Connect at least one source or view the demo.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'One-time purchase, valid forever. Removes all ads and supports further development. All features stay free.';

  @override
  String buy(Object price) {
    return 'Buy for $price';
  }

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get purchasePending => 'Purchase pending';

  @override
  String get purchaseThanks => 'Thank you! Premium is active.';

  @override
  String get nothingToRestore => 'No purchase found';

  @override
  String get purchaseError => 'The purchase could not be completed. Please try again later.';

  @override
  String get premiumActive => 'Premium active – thank you!';

  @override
  String get priceUnavailable => 'Price currently unavailable';

  @override
  String get lockedTitle => 'RevenueWatch is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockReason => 'Unlock to view your revenue';

  @override
  String get feedbackSubject => 'RevenueWatch feedback';

  @override
  String get csvDemoNote => 'DEMO – synthetic data';

  @override
  String get unitPercent => 'Percent';

  @override
  String get unitCount => 'Count';

  @override
  String get networkError => 'No connection to the server. Please try again.';

  @override
  String get showKey => 'Show key';

  @override
  String get hideKey => 'Hide key';

  @override
  String get paste => 'Paste';

  @override
  String rcConnectedTo(String project) {
    return 'Connected to $project';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get admobSignIn => 'Sign in with Google';

  @override
  String get admobChooseAccount => 'AdMob account';

  @override
  String get admobNoApps => 'There are no apps in this AdMob account yet.';

  @override
  String get admobAuthFailed => 'Google sign-in failed. Please try again.';

  @override
  String get admobFirstReport => 'Loading the first report …';

  @override
  String get admobPermissionMissingBody =>
      'Google sign-in worked, but AdMob refused access to the reports. Check that this Google account has access to the AdMob account.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get statusLabel => 'Status';

  @override
  String get includedApps => 'Included apps';

  @override
  String get lastCompleteDayLabel => 'Last complete day';

  @override
  String get newBadge => 'New';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get googleNotConfigured => 'Google sign-in is not configured in this build (client ID missing).';

  @override
  String get saved => 'Saved';

  @override
  String get filterCurrentMonth => 'This month';

  @override
  String get txNotFound => 'This transaction is no longer in the index.';

  @override
  String get txStore => 'Store';

  @override
  String get txType => 'Event type';

  @override
  String get txPaymentStatus => 'Payment status';

  @override
  String get txAmount => 'Amount';

  @override
  String get txReportAmount => 'Amount in report currency';
}
